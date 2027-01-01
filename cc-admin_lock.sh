#!/bin/sh
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
CONF_FILE="$ADDON_DIR/cc.conf"; STATUS_JSON="/www/user/cc_admin_lock.json"
[ -f "$CONF_FILE" ] && . "$CONF_FILE"
ADMIN_LOCK_ENABLED="${ADMIN_LOCK_ENABLED:-0}"
ADMIN_LOCK_WL_EN="${ADMIN_LOCK_WL_EN:-1}"
ADMIN_LOCK_VPN_EN="${ADMIN_LOCK_VPN_EN:-1}"
ADMIN_LOCK_ALLOW_MACS="${ADMIN_LOCK_ALLOW_MACS:-}"
ADMIN_LOCK_VPN_DENY="${ADMIN_LOCK_VPN_DENY:-}"
SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
SAT_PORT="${SEC_PORT:-22}"
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
json_esc() { cc_json_esc "$1"; }

discover_target_ips() {
  {
    MIP=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{sub(/\/.*/,"",$2); print $2; exit}')
    [ -z "$MIP" ] && MIP=$(nvram get lan_ipaddr 2>/dev/null); [ -n "$MIP" ] && echo "$MIP"
    for sip in $SAT_IPS; do [ -n "$sip" ] && echo "$sip"; done
    nvram get cfg_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=3 && $3 ~ /^[0-9]+\./ {print $3}'
  } | awk 'NF>0 && $0!="0.0.0.0" && !seen[$0]++'
}
discover_vpn_clients() {
  for S in 1 2; do
    [ "$(nvram get wgs${S}_enable 2>/dev/null)" = "1" ] || continue
    for C in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
      CA=$(nvram get wgs${S}_c${C}_addr 2>/dev/null | cut -d"/" -f1); [ -z "$CA" ] && break
      CN=$(nvram get wgs${S}_c${C}_name 2>/dev/null); [ -z "$CN" ] && CN="WireGuard Peer $C"
      printf "WireGuard (wgs%s)|%s|%s|static\n" "$S" "$CN" "$CA"
    done
  done
  for S in 1 2; do
    ST=$(nvram get vpn_server${S}_state 2>/dev/null)
    if [ "$ST" = "1" ] || [ "$ST" = "2" ] || ps w | grep -q "[o]penvpn.*server${S}"; then
      CCD=$(nvram get vpn_server${S}_ccd_val 2>/dev/null); [ -z "$CCD" ] && [ -s "/jffs/nvram/vpn_server${S}_ccd_val" ] && CCD=$(cat "/jffs/nvram/vpn_server${S}_ccd_val" 2>/dev/null)
      [ -n "$CCD" ] && printf "%s" "$CCD" | tr "<" "\n" | awk -F">" -v s="$S" 'NF>=3 && $2!="" && $3 ~ /^[0-9]+\./ {printf "OpenVPN (tun2%s)|%s|%s|static\n", s, $2, $3}'
      SF="/etc/openvpn/server${S}/status"; [ -f "$SF" ] || SF="/tmp/etc/openvpn/server${S}/status"
      [ -f "$SF" ] && awk -F"," -v s="$S" '/^ROUTING_TABLE/ && $2 ~ /^[0-9]+\./ {printf "OpenVPN (tun2%s)|%s (Connected)|%s|dynamic\n", s, $3, $2}' "$SF" 2>/dev/null
      OV_CNT=0
      [ -n "$CCD" ] && OV_CNT=1
      [ -f "$SF" ] && grep -q "^ROUTING_TABLE" "$SF" 2>/dev/null && OV_CNT=1
      USRS=$(nvram get vpn_server${S}_userlist 2>/dev/null); [ -z "$USRS" ] && USRS=$(nvram get vpn_server${S}_clientlist 2>/dev/null)
      [ -n "$USRS" ] && printf "%s" "$USRS" | tr "<" "\n" | awk -F">" -v s="$S" 'NF>=1 && $1!="" {printf "OpenVPN (tun2%s)|%s (No Static IP)|dynamic-ovpn-%s-%s|nostatic\n", s, $1, s, $1}'
      [ -z "$USRS" ] && [ "$OV_CNT" = "0" ] && printf "OpenVPN (tun2%s)|OpenVPN Server %s (No Static Client IPs)|dynamic-ovpn-%s|nostatic\n" "$S" "$S" "$S"
    fi
  done
  if [ "$(nvram get ipsec_server_enable 2>/dev/null)" = "1" ] || [ "$(nvram get ig_enable 2>/dev/null)" = "1" ] || pidof charon >/dev/null 2>&1; then
    [ -x /usr/sbin/ipsec ] && /usr/sbin/ipsec statusall 2>/dev/null | awk '/ESTABLISHED/{id="";if(match($0,/\[[^]]+\]$/))id=substr($0,RSTART+1,RLENGTH-2)} /Remote (EAP|XAuth) identity:/{sub(/^.*identity:[ \t]*/,"");id=$0} /===/{if(match($0,/10\.[0-9]+\.[0-9]+\.[0-9]+/)){ip=substr($0,RSTART,RLENGTH);srv=(id!=""?"IPsec":"Instant Guard");nm=(id!=""?id:"Instant Guard Peer");printf "%s|%s (Connected)|%s|dynamic\n",srv,nm,ip}}'
    for P in 1 2 3 4 5; do nvram get ipsec_client_list_${P} 2>/dev/null; done | tr "<" "\n" | awk -F">" 'NF>=1 && $1!="" && !seen[$1]++ {printf "IPsec Server|%s (No Static IP)|dynamic-ipsec-%s|nostatic\n", $1, $1}'
    IGL=$(nvram get ig_client_list 2>/dev/null)
    [ -n "$IGL" ] && printf "%s" "$IGL" | tr "<" "\n" | awk -F">" 'NF>=3 && $3!="" {printf "Instant Guard|%s (No Static IP)|dynamic-ig-%s|nostatic\n", $3, $3}'
  if [ "$(nvram get pptpd_enable 2>/dev/null)" = "1" ] || pidof pptpd >/dev/null 2>&1; then
    ip -4 addr show 2>/dev/null | awk '/inet / && $NF ~ /^ppp[0-9]/ {split($4,a,"/"); if(a[1]~/^[0-9]+\./) printf "PPTP (%s)|PPTP Peer (%s)|%s|dynamic\n", $NF, $NF, a[1]}'
    PPTL=$(nvram get pptpd_clientlist 2>/dev/null)
    [ -n "$PPTL" ] && printf "%s" "$PPTL" | tr "<" "\n" | awk -F">" 'NF>=1 && $1!="" {printf "PPTP Server|%s (No Static IP)|dynamic-pptp-%s|nostatic\n", $1, $1}'
  fi
  fi
}
clear_chains() {

  modprobe xt_REJECT 2>/dev/null
      for CHN in INPUT FORWARD; do
    while ebtables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
    while iptables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
    while ip6tables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  done
  for EC in CC_ADMIN_LOCK CC_AL_PORTS; do ebtables -F "$EC" 2>/dev/null; ebtables -X "$EC" 2>/dev/null; done
  iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null
  ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null
}
apply_lockdown() {
  exec 9>/tmp/cc_admin_lock.fd; flock -n 9 || exit 0; sleep 2

  clear_chains
  HP=$(nvram get http_lanport 2>/dev/null); [ -z "$HP" ] && HP=80
  HSP=$(nvram get https_lanport 2>/dev/null); [ -z "$HSP" ] && HSP=8443
  SP=$(nvram get sshd_port 2>/dev/null); [ -z "$SP" ] && SP=22
  ALL_P=$(printf '%s\n%s\n%s\n' "$HP" "$HSP" "$SP")
  MIP=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{sub(/\/.*/,"",$2); print $2; exit}')
  [ -z "$MIP" ] && MIP=$(nvram get lan_ipaddr 2>/dev/null)
  MNM=$(nvram get odmpid 2>/dev/null); [ -z "$MNM" ] && MNM=$(nvram get productid 2>/dev/null)
  NODE_TARGETS_J="{\"role\":\"Primary Router\",\"name\":\"$(json_esc "${MNM:-Router}")\",\"ip\":\"$(json_esc "$MIP")\",\"ports\":\"WebUI ${HP}/${HSP}, SSH ${SP}\"}"
  TO_N=""; command -v timeout >/dev/null 2>&1 && TO_N="timeout 3"
  for sip in $SAT_IPS; do
    [ -n "$sip" ] || continue; NRAW=""
    [ -f "$SAT_KEY" ] && NRAW=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" $TO_N dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sip}" 'nm=$(nvram get odmpid 2>/dev/null); [ -z "$nm" ] && nm=$(nvram get productid 2>/dev/null); hp=$(nvram get http_lanport 2>/dev/null); hsp=$(nvram get https_lanport 2>/dev/null); sp=$(nvram get sshd_port 2>/dev/null); printf "%s|%s|%s|%s\n" "${nm:-Node}" "${hp:-80}" "${hsp:-8443}" "${sp:-22}"' </dev/null 2>/dev/null | head -n 1)
    NNM=$(printf '%s' "$NRAW"|cut -d'|' -f1); [ -z "$NNM" ] && NNM="Node"
    NHP=$(printf '%s' "$NRAW"|cut -d'|' -f2); [ -z "$NHP" ] && NHP="$HP"
    NHSP=$(printf '%s' "$NRAW"|cut -d'|' -f3); [ -z "$NHSP" ] && NHSP="$HSP"
    NSP=$(printf '%s' "$NRAW"|cut -d'|' -f4); [ -z "$NSP" ] && NSP="$SP"
    ALL_P=$(printf '%s\n%s\n%s\n%s\n' "$ALL_P" "$NHP" "$NHSP" "$NSP")
    NODE_TARGETS_J="${NODE_TARGETS_J},{\"role\":\"Managed Node\",\"name\":\"$(json_esc "$NNM")\",\"ip\":\"$(json_esc "$sip")\",\"ports\":\"WebUI ${NHP}/${NHSP}, SSH ${NSP}\"}"
  done
  PORTS=$(printf '%s\n' "$ALL_P" | awk 'NF>0 && !seen[$0]++'); MPORTS=$(echo "$PORTS" | tr '\n' ',' | sed 's/,$//')
  ALW_MACS=$(echo "$ADMIN_LOCK_ALLOW_MACS" | tr ',' '\n' | tr 'a-f' 'A-F' | awk '/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/ && !seen[$0]++')
  VPN_DENY=$(echo "$ADMIN_LOCK_VPN_DENY" | tr ',' '\n' | awk '/^[0-9a-fA-F.:\/]+$/ && !seen[$0]++')
  TIPS=$(discover_target_ips); RCNT=0; WL_CNT=0; VD_CNT=0
  for AM in $ALW_MACS; do WL_CNT=$((WL_CNT+1)); done
  for VD in $VPN_DENY; do VD_CNT=$((VD_CNT+1)); done
  if [ "$ADMIN_LOCK_ENABLED" = "1" ] && { [ "$ADMIN_LOCK_WL_EN" = "1" ] || [ "$ADMIN_LOCK_VPN_EN" = "1" ]; }; then
    for EC in CC_AL_PORTS CC_ADMIN_LOCK; do ebtables -N "$EC" -P RETURN 2>/dev/null || ebtables -N "$EC" 2>/dev/null; done
    iptables -N CC_ADMIN_LOCK 2>/dev/null; ip6tables -N CC_ADMIN_LOCK 2>/dev/null
    modprobe xt_REJECT 2>/dev/null
      ebtables -I FORWARD 1 -j CC_ADMIN_LOCK 2>/dev/null
      for CHN in INPUT FORWARD; do
      
      iptables -I "$CHN" 1 -j CC_ADMIN_LOCK 2>/dev/null
      ip6tables -I "$CHN" 1 -j CC_ADMIN_LOCK 2>/dev/null
    done
    if [ "$ADMIN_LOCK_VPN_EN" = "1" ] && [ -n "$VPN_DENY" ]; then
      for VD in $VPN_DENY; do
        for D in $TIPS; do
          case "$VD" in
            *:*) ip6tables -A CC_ADMIN_LOCK -s "$VD" -p tcp -m multiport --dports "$MPORTS" -j REJECT --reject-with icmp6-adm-prohibited 2>/dev/null && RCNT=$((RCNT+1)) ;;
            *) iptables -A CC_ADMIN_LOCK -s "$VD" -d "$D" -p tcp -m multiport --dports "$MPORTS" -j REJECT --reject-with icmp-host-prohibited 2>/dev/null && RCNT=$((RCNT+1)) ;;
          esac
        done
      done
    fi
    if [ "$ADMIN_LOCK_WL_EN" = "1" ]; then
      if [ -z "$ALW_MACS" ]; then
        logger -p user.err -t ccMerlin_ADMIN_LOCK "WARNING: Whitelist enabled with 0 Trusted MACs; skipping local drop to prevent lockout."
      else
        for P in $PORTS; do
          for D in $TIPS; do ebtables -A CC_AL_PORTS -p IPv4 --ip-dst "$D" --ip-proto tcp --ip-dport "$P" -j DROP 2>/dev/null && RCNT=$((RCNT+1)); done
          ebtables -A CC_AL_PORTS -p IPv6 --ip6-proto tcp --ip6-dport "$P" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
        done
        for VIF in wgs+ tun+ ipsec+; do
          iptables -A CC_ADMIN_LOCK -i "$VIF" -j RETURN 2>/dev/null && RCNT=$((RCNT+1))
          ip6tables -A CC_ADMIN_LOCK -i "$VIF" -j RETURN 2>/dev/null && RCNT=$((RCNT+1))
        done
        for AM in $ALW_MACS; do
          ebtables -A CC_ADMIN_LOCK -s "$AM" -j RETURN 2>/dev/null && RCNT=$((RCNT+1))
          iptables -A CC_ADMIN_LOCK -m mac --mac-source "$AM" -j RETURN 2>/dev/null && RCNT=$((RCNT+1))
          ip6tables -A CC_ADMIN_LOCK -m mac --mac-source "$AM" -j RETURN 2>/dev/null && RCNT=$((RCNT+1))
        done
        ebtables -A CC_ADMIN_LOCK -j CC_AL_PORTS 2>/dev/null && RCNT=$((RCNT+1))
        for D in $TIPS; do iptables -A CC_ADMIN_LOCK -d "$D" -p tcp -m multiport --dports "$MPORTS" -j REJECT --reject-with icmp-host-prohibited 2>/dev/null && RCNT=$((RCNT+1)); done
        ip6tables -A CC_ADMIN_LOCK -p tcp -m multiport --dports "$MPORTS" -j REJECT --reject-with icmp6-adm-prohibited 2>/dev/null && RCNT=$((RCNT+1))
      fi
    fi
    logger -p user.notice -t ccMerlin_ADMIN_LOCK "Enforced Admin Lock (wl=${ADMIN_LOCK_WL_EN}:${WL_CNT}, vpn=${ADMIN_LOCK_VPN_EN}:${VD_CNT}, rules=${RCNT})"
  fi
  VPJ=""; F4=1; OIFS="$IFS"; IFS='
'
  for VP in $(discover_vpn_clients); do
    [ -z "$VP" ] && continue; [ "$F4" -eq 0 ] && VPJ="${VPJ},"; F4=0
    VPJ="${VPJ}{\"srv\":\"$(json_esc "$(printf '%s' "$VP"|cut -d'|' -f1)")\",\"name\":\"$(json_esc "$(printf '%s' "$VP"|cut -d'|' -f2)")\",\"ip\":\"$(json_esc "$(printf '%s' "$VP"|cut -d'|' -f3)")\",\"type\":\"$(json_esc "$(printf '%s' "$VP"|cut -d'|' -f4)")\"}"
  done
  IFS="$OIFS"
  {
  HP_V=$(nvram get http_lanport 2>/dev/null); [ -z "$HP_V" ] && HP_V=80
  HSP_V=$(nvram get https_lanport 2>/dev/null); [ -z "$HSP_V" ] && HSP_V=8443
  CLI_IP=$(netstat -tn 2>/dev/null | awk -v p1=":"$HP_V -v p2=":"$HSP_V '$6=="ESTABLISHED" && ($4 ~ p1"$" || $4 ~ p2"$") {sub(/:[0-9]+$/,"",$5); if($5!="127.0.0.1"){print $5; exit}}')
  CLI_VPN=false; CLI_MAC=""
  if [ -n "$CLI_IP" ]; then
    LAN_PFX=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{sub(/\.[0-9]+\/.*/,"",$2); print $2; exit}')
    case "$CLI_IP" in
      10.6.*|10.8.*|10.10.10.*|10.16.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*) CLI_VPN=true ;;
      *) [ -n "$LAN_PFX" ] && [ "${CLI_IP%.*}" != "$LAN_PFX" ] && CLI_VPN=true ;;
    esac
    if [ "$CLI_VPN" = "false" ]; then
      CLI_MAC=$(awk -v ip="$CLI_IP" '$1==ip && $4!="00:00:00:00:00:00"{print toupper($4); exit}' /proc/net/arp 2>/dev/null)
      [ -z "$CLI_MAC" ] && CLI_MAC=$(ip neigh show "$CLI_IP" 2>/dev/null | awk '$5 ~ /:/{print toupper($5); exit}')
    fi
  fi
  [ -f "$ADDON_DIR/purged_macs.db" ] || touch "$ADDON_DIR/purged_macs.db"
  NVC=$( { nvram get dhcp_staticlist 2>/dev/null | tr "<" "\n" | awk -F">" 'NF>=3 && $1 ~ /:/ && $3!="" {printf "%s|%s|%s\n", toupper($1), $3, $2}'; nvram get custom_clientlist 2>/dev/null | tr "<" "\n" | awk -F">" 'NF>=2 && $2 ~ /:/ && $1!="" {printf "%s|%s|\n", toupper($2), $1}'; [ -s /jffs/nvram/custom_clientlist ] && tr "<" "\n" < /jffs/nvram/custom_clientlist | awk -F">" 'NF>=2 && $2 ~ /:/ && $1!="" {printf "%s|%s|\n", toupper($2), $1}'; } | awk -F"|" 'NR==FNR{pg[toupper($1)]=1;next} !(pg[$1]) && !seen[$1]++ {gsub(/\\/,"\\\\",$2); gsub(/"/,"\\\"",$2); if(c++)printf ","; printf "{\"mac\":\"%s\",\"name\":\"%s\",\"ip\":\"%s\"}", $1, $2, $3}' "$ADDON_DIR/purged_macs.db" - )
    printf '{"enabled":%s,"client_ip":"%s","client_mac":"%s","client_is_vpn":%s,"wl_en":%s,"vpn_en":%s,"wl_count":%s,"vpn_deny_count":%s,"allow_macs":"%s","vpn_deny":"%s","vpn_clients":[%s],"nvram_clients":[%s],"target_list":[%s],"ports":"%s","rules":%s,"updated":"%s"}\n' \
      "$([ "$ADMIN_LOCK_ENABLED" = "1" ] && echo true || echo false)" "$(json_esc "$CLI_IP")" "$(json_esc "$CLI_MAC")" "$CLI_VPN" "$([ "$ADMIN_LOCK_WL_EN" = "1" ] && echo true || echo false)" "$([ "$ADMIN_LOCK_VPN_EN" = "1" ] && echo true || echo false)" \
      "$WL_CNT" "$VD_CNT" "$(json_esc "$ADMIN_LOCK_ALLOW_MACS")" "$(json_esc "$ADMIN_LOCK_VPN_DENY")" \
      "$VPJ" "$NVC" "$NODE_TARGETS_J" "$(json_esc "$(echo "$PORTS"|tr '\n' ','|sed 's/,$//')")" "$RCNT" "$(json_esc "$(date '+%b %d, %Y %I:%M:%S %p')")"
  } > "${STATUS_JSON}.tmp.$$" && mv -f "${STATUS_JSON}.tmp.$$" "$STATUS_JSON" && chmod 644 "$STATUS_JSON"
}
save_config() {
  EN="$1"; AMAC="$2"; VDENY="$3"; WLEN="${4:-1}"; VPNEN="${5:-1}"
  [ "$EN" != "1" ] && EN="0"; [ "$WLEN" != "0" ] && WLEN="1"; [ "$VPNEN" != "0" ] && VPNEN="1"
  AMAC=$(printf '%s' "$AMAC"|tr 'a-f' 'A-F'|tr -cd '0-9A-F:,')
  VDENY=$(printf '%s' "$VDENY"|tr -cd '0-9a-fA-F.:/,')
  [ -z "$AMAC" ] && WLEN="0"
  touch "$CONF_FILE"; sed -i '/^ADMIN_LOCK_/d' "$CONF_FILE"
  printf 'ADMIN_LOCK_ENABLED="%s"\nADMIN_LOCK_WL_EN="%s"\nADMIN_LOCK_VPN_EN="%s"\nADMIN_LOCK_ALLOW_MACS="%s"\nADMIN_LOCK_VPN_DENY="%s"\n' "$EN" "$WLEN" "$VPNEN" "$AMAC" "$VDENY" >> "$CONF_FILE"
  ADMIN_LOCK_ENABLED="$EN"; ADMIN_LOCK_WL_EN="$WLEN"; ADMIN_LOCK_VPN_EN="$VPNEN"; ADMIN_LOCK_ALLOW_MACS="$AMAC"; ADMIN_LOCK_VPN_DENY="$VDENY"
  apply_lockdown; [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1
}
case "$1" in
  apply|sync|refresh|"") apply_lockdown ;;
  clear|stop) clear_chains ;;
  restore) cp -pf "$ADDON_DIR/backups/v1.2.1_clean/"* "$ADDON_DIR/" && chmod 755 "$ADDON_DIR/"*.sh && "$ADDON_DIR/cc-admin_lock.sh" apply && "$ADDON_DIR/command-center.sh" mount && echo "ROLLED_BACK_TO_V1_2_1" ;;
  status) [ -f "$STATUS_JSON" ] || apply_lockdown ;;
  save_raw) R="$2"; save_config "$(printf '%s' "$R"|cut -d'|' -f1)" "$(printf '%s' "$R"|cut -d'|' -f2)" "$(printf '%s' "$R"|cut -d'|' -f3)" "$(printf '%s' "$R"|cut -d'|' -f4)" "$(printf '%s' "$R"|cut -d'|' -f5)" ;;
esac
