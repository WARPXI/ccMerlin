#!/bin/sh
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
CONF_FILE="$ADDON_DIR/cc.conf"
STATUS_JSON="/www/user/cc_admin_lock.json"

[ -f "$CONF_FILE" ] && . "$CONF_FILE"
ADMIN_LOCK_ENABLED="${ADMIN_LOCK_ENABLED:-0}"
ADMIN_LOCK_MODE="${ADMIN_LOCK_MODE:-auto}"
ADMIN_LOCK_BR0_IFACES="${ADMIN_LOCK_BR0_IFACES:-}"
ADMIN_LOCK_BR0_MACS="${ADMIN_LOCK_BR0_MACS:-}"
ADMIN_LOCK_IFACES="${ADMIN_LOCK_IFACES:-}"
ADMIN_LOCK_SUBNETS="${ADMIN_LOCK_SUBNETS:-}"
ADMIN_LOCK_AP_IFACES="${ADMIN_LOCK_AP_IFACES:-}"
SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
SAT_PORT="${SEC_PORT:-22}"
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"

json_esc() { cc_json_esc "$1"; }

is_wl_cand() { case "$1" in wl[0-9]*|eth[1-9]*) [ -d "/sys/class/net/$1/wireless" ] || wl -i "$1" ssid >/dev/null 2>&1 ;; *) return 1 ;; esac; }
get_if_ssid() {
  is_wl_cand "$1" || return 1
  S=$(wl -i "$1" ssid 2>/dev/null | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
  [ -n "$S" ] || return 1
  printf '%s' "$S" | grep -qE '^[0-9A-Fa-f]{32}$' && return 1
  printf '%s' "$S"
}
discover_br0_ssids() {
  B0SUB=$(ip -4 route show dev br0 proto kernel 2>/dev/null | awk '{print $1; exit}')
  for p in /sys/class/net/br0/brif/*; do
    [ -e "$p" ] || continue
    IFC=$(basename "$p")
    SSID=$(get_if_ssid "$IFC") || continue
    printf '%s|%s|%s\n' "$IFC" "$SSID" "$B0SUB"
  done
}

discover_vlan_bridges() {
  for b in /sys/class/net/br[1-9]*; do
    [ -e "$b" ] || continue
    BR=$(basename "$b"); SSIDS=""
    for p in "/sys/class/net/$BR/brif/"*; do
      [ -e "$p" ] || continue
      PS=$(get_if_ssid "$(basename "$p")") || continue
      case ",$SSIDS," in *,"$PS",*) ;; *) SSIDS="${SSIDS:+$SSIDS / }$PS" ;; esac
    done
    VSUB=$(ip -4 route show dev "$BR" proto kernel 2>/dev/null | awk '{print $1; exit}')
    [ -z "$VSUB" ] && [ "$BR" = "br53" ] && VSUB=$(nvram get chilli_net 2>/dev/null)
    printf '%s|%s|%s\n' "$BR" "${SSIDS:-Isolated VLAN}" "$VSUB"
  done
}

discover_guest_subnets() {
  MS=$(ip -4 route show dev br0 proto kernel 2>/dev/null | awk '{print $1; exit}')
  {
    ip -4 route show proto kernel 2>/dev/null | awk '$3 ~ /^br[1-9]/ {print $1}'
    for cs in $(echo "$ADMIN_LOCK_SUBNETS" | tr ',' ' '); do [ -n "$cs" ] && echo "$cs"; done
  } | awk -v ms="$MS" 'NF>0 && $0!=ms && !seen[$0]++'
}

discover_target_ips() {
  {
    MIP=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{sub(/\/.*/,"",$2); print $2; exit}')
    [ -z "$MIP" ] && MIP=$(nvram get lan_ipaddr 2>/dev/null)
    [ -n "$MIP" ] && echo "$MIP"
    for sip in $SAT_IPS; do [ -n "$sip" ] && echo "$sip"; done
    nvram get cfg_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=3 && $3 ~ /^[0-9]+\./ {print $3}'
  } | awk 'NF>0 && $0!="0.0.0.0" && !seen[$0]++'
}
discover_ap_nodes() {
  [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ] || return 0
  TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout 4"
  for sip in $SAT_IPS; do
    HOME=/tmp/home/root DROPBEAR_PASSWORD="" $TO dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" \
      "${SAT_USER:+$SAT_USER@}${sip}" '
      [ "$(nvram get re_mode 2>/dev/null)" = "1" ] && exit 0
      SWM=$(nvram get sw_mode 2>/dev/null)
      [ "$SWM" = "2" ] || [ "$SWM" = "3" ] || exit 0
      NM=$(nvram get odmpid 2>/dev/null); [ -z "$NM" ] && NM=$(nvram get productid 2>/dev/null)
      for p in /sys/class/net/br0/brif/*; do
        [ -e "$p" ] || continue
        I=${p##*/}
        wl -i "$I" isup >/dev/null 2>&1 || continue
        S=$(wl -i "$I" ssid 2>/dev/null | sed -n "s/^Current SSID: \"\(.*\)\"$/\1/p")
        [ -n "$S" ] || continue
        printf "%s" "$S" | grep -qE "^[0-9A-Fa-f]{32}$" && continue
        printf "%s|%s|%s|%s|%s\n" "'"$sip"'" "${NM:-Node}" "$SWM" "$I" "$S"
      done' </dev/null 2>/dev/null
  done
}
sync_remote_aps() {
  MODE_ACT="$1"; T_LIST="$2"; P_LIST="$3"; M_LIST="$4"
  AP_RULES_TOT=0; AP_STAT_STR=""
  [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ] || return 0
  TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout 6"
  for sip in $SAT_IPS; do
    SEL_IFS=""
    for tok in $(echo "$ADMIN_LOCK_AP_IFACES" | tr ',' ' '); do
      case "$tok" in "${sip}:"*) SEL_IFS="$SEL_IFS ${tok#${sip}:}" ;; esac
    done
    HDR="MODE_ACT='$MODE_ACT'; T_LIST='$T_LIST'; P_LIST='$P_LIST'; M_LIST='$M_LIST'; SEL_IFS='$SEL_IFS'; MY_IP='$sip'"
    OUT=$( { printf '%s\n' "$HDR"; cat << 'REOF'
[ "$(nvram get re_mode 2>/dev/null)" = "1" ] && exit 0
SWM=$(nvram get sw_mode 2>/dev/null)
[ "$SWM" = "2" ] || [ "$SWM" = "3" ] || exit 0
for C in INPUT FORWARD; do
  while ebtables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  while iptables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  while ip6tables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
done
while ebtables -t broute -D BROUTING -j CC_ADMIN_LOCK_BR 2>/dev/null; do :; done
for EC in CC_ADMIN_LOCK CC_AL_PORTS; do
  ebtables -F "$EC" 2>/dev/null; ebtables -X "$EC" 2>/dev/null
done
ebtables -t broute -F CC_ADMIN_LOCK_BR 2>/dev/null; ebtables -t broute -X CC_ADMIN_LOCK_BR 2>/dev/null
iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null
ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null
if [ "$MODE_ACT" != "1" ] || { [ -z "$SEL_IFS" ] && [ -z "$M_LIST" ]; }; then
  if [ -f /jffs/addons/command-center/.orig_hw_accel ]; then
    . /jffs/addons/command-center/.orig_hw_accel
    [ "$ORIG_FC" = "1" ] && fc enable >/dev/null 2>&1
    [ "$ORIG_RN" = "1" ] && runner enable >/dev/null 2>&1
    rm -f /jffs/addons/command-center/.orig_hw_accel
    RESTORED_HW=1
  fi
fi
for _f in /jffs/scripts/services-start /jffs/scripts/service-event-end; do [ -f "$_f" ] && awk '/^# \[ccMerlin\] /{h=$0;if(getline n>0){if(n~/cc_admin_lock_ap\.sh/)next;print h;print n;next}} /cc_admin_lock_ap\.sh/{next} {a[++k]=$0} END{while(k>0 && a[k]=="")k--; for(i=1;i<=k;i++)print a[i]}' "$_f" > /tmp/cc_ap_hk && cat /tmp/cc_ap_hk > "$_f"; done; rm -f /tmp/cc_ap_hk
rm -f /jffs/addons/command-center/cc_admin_lock_ap.sh 2>/dev/null
rmdir /jffs/addons/command-center 2>/dev/null
[ "$MODE_ACT" = "1" ] || { echo "CLR|${RESTORED_HW:-0}"; exit 0; }
[ -n "$SEL_IFS" ] || [ -n "$M_LIST" ] || { echo "IDLE|${RESTORED_HW:-0}"; exit 0; }
mkdir -p /jffs/addons/command-center /jffs/scripts
if [ ! -f /jffs/addons/command-center/.orig_hw_accel ]; then
  OFC=1; fc status 2>/dev/null | grep -qi 'Flow Learning Disabled' && OFC=0
  ORN=1; runner status 2>/dev/null | grep -qi 'disabled' && ORN=0
  printf 'ORIG_FC="%s"\nORIG_RN="%s"\n' "$OFC" "$ORN" > /jffs/addons/command-center/.orig_hw_accel
fi
{
  printf '#!/bin/sh\n'
  printf 'SEL_IFS="%s"; T_LIST="%s"; P_LIST="%s"; M_LIST="%s"; MY_IP="%s"\n' "$SEL_IFS" "$T_LIST" "$P_LIST" "$M_LIST" "$MY_IP"
  cat << 'APBODY'
[ "$1" = "boot" ] && { UP=$(cut -d. -f1 /proc/uptime 2>/dev/null); [ "${UP:-99}" -lt 90 ] && (sleep 18; "$0") & }
[ "$1" = "ev" ] && { case "$2" in wireless|firewall|net_and_phy|wan) sleep 5 ;; *) exit 0 ;; esac; }
for C in INPUT FORWARD; do
  while ebtables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  while iptables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  while ip6tables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
done
while ebtables -t broute -D BROUTING -j CC_ADMIN_LOCK_BR 2>/dev/null; do :; done
for EC in CC_ADMIN_LOCK CC_AL_PORTS; do
  ebtables -F "$EC" 2>/dev/null; ebtables -X "$EC" 2>/dev/null
done
ebtables -t broute -F CC_ADMIN_LOCK_BR 2>/dev/null; ebtables -t broute -X CC_ADMIN_LOCK_BR 2>/dev/null
iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null
ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null
for EC in CC_AL_PORTS CC_ADMIN_LOCK; do
  ebtables -N "$EC" -P RETURN 2>/dev/null || ebtables -N "$EC" 2>/dev/null
done
ebtables -t broute -N CC_ADMIN_LOCK_BR -P RETURN 2>/dev/null || ebtables -t broute -N CC_ADMIN_LOCK_BR 2>/dev/null
iptables -N CC_ADMIN_LOCK 2>/dev/null; ip6tables -N CC_ADMIN_LOCK 2>/dev/null
ebtables -I INPUT 1 -j CC_ADMIN_LOCK 2>/dev/null; ebtables -I FORWARD 1 -j CC_ADMIN_LOCK 2>/dev/null
ebtables -t broute -I BROUTING 1 -j CC_ADMIN_LOCK_BR 2>/dev/null
iptables -I INPUT 1 -j CC_ADMIN_LOCK 2>/dev/null; ip6tables -I INPUT 1 -j CC_ADMIN_LOCK 2>/dev/null
fc disable >/dev/null 2>&1; fc flush >/dev/null 2>&1; runner disable >/dev/null 2>&1
RC=0
for P in $P_LIST; do
  for D in $T_LIST; do
    [ "$D" = "$MY_IP" ] && continue
    ebtables -A CC_AL_PORTS -p IPv4 --ip-dst "$D" --ip-proto tcp --ip-dport "$P" -j DROP 2>/dev/null && RC=$((RC+1))
  done
  ebtables -A CC_AL_PORTS -p IPv6 --ip6-proto tcp --ip6-dport "$P" -j DROP 2>/dev/null && RC=$((RC+1))
done
for I in $SEL_IFS; do
  [ -d "/sys/class/net/$I" ] || continue
  ebtables -t broute -A CC_ADMIN_LOCK_BR -i "$I" -j mark --mark-or 0x1c0 --mark-target CONTINUE 2>/dev/null
  ebtables -A CC_ADMIN_LOCK -i "$I" -j CC_AL_PORTS 2>/dev/null && RC=$((RC+1))
done
for M in $M_LIST; do
  ebtables -t broute -A CC_ADMIN_LOCK_BR -s "$M" -j mark --mark-or 0x1c0 --mark-target CONTINUE 2>/dev/null
  ebtables -A CC_ADMIN_LOCK -s "$M" -j CC_AL_PORTS 2>/dev/null && RC=$((RC+1))
done
MP=$(echo "$P_LIST" | tr ' \n' ',' | sed 's/,,*/,/g; s/^,//; s/,$//')
iptables -A CC_ADMIN_LOCK -m mark --mark 0x1c0/0x1c0 -p tcp -m multiport --dports "$MP" -j DROP 2>/dev/null && RC=$((RC+1))
ip6tables -A CC_ADMIN_LOCK -m mark --mark 0x1c0/0x1c0 -p tcp -m multiport --dports "$MP" -j DROP 2>/dev/null && RC=$((RC+1))
if command -v conntrack >/dev/null 2>&1; then
  for D in $T_LIST; do conntrack -D -d "$D" >/dev/null 2>&1; done
fi
echo "OK|$RC"
APBODY
} > /jffs/addons/command-center/cc_admin_lock_ap.sh
chmod 755 /jffs/addons/command-center/cc_admin_lock_ap.sh
S1=/jffs/scripts/services-start; S2=/jffs/scripts/service-event-end
AP=/jffs/addons/command-center/cc_admin_lock_ap.sh
for S in "$S1" "$S2"; do [ -f "$S" ] || { printf '#!/bin/sh\n' > "$S"; chmod 755 "$S"; }
  [ -s "$S" ] && [ -n "$(tail -c 1 "$S")" ] && printf '\n' >> "$S"; done
grep -q cc_admin_lock_ap.sh "$S1" || \
  printf '\n# [ccMerlin] Enforce AP Admin Lock on boot\n%s boot >/dev/null 2>&1 &\n' "$AP" >> "$S1"
grep -q cc_admin_lock_ap.sh "$S2" || \
  printf '\n# [ccMerlin] Re-enforce AP Admin Lock on network/wireless events\n%s ev "$2" >/dev/null 2>&1 &\n' "$AP" >> "$S2"
/jffs/addons/command-center/cc_admin_lock_ap.sh
REOF
    } | HOME=/tmp/home/root DROPBEAR_PASSWORD="" $TO dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sip}" "sh -s" 2>/dev/null)
    case "$OUT" in
      *OK\|*) C=${OUT##*OK|}; AP_RULES_TOT=$((AP_RULES_TOT + ${C:-0})); AP_STAT_STR="${AP_STAT_STR}${AP_STAT_STR:+, }${sip}: ${C} rules (Flow Cache off)" ;;
      *CLR\|1*|*IDLE\|1*) AP_STAT_STR="${AP_STAT_STR}${AP_STAT_STR:+, }${sip}: Flow Cache restored" ;;
    esac
  done
}

clear_chains() {
  for CHN in INPUT FORWARD; do
    while ebtables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
    while iptables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
    while ip6tables -D "$CHN" -j CC_ADMIN_LOCK 2>/dev/null; do :; done
  done
  for EC in CC_ADMIN_LOCK CC_AL_PORTS; do
    ebtables -F "$EC" 2>/dev/null; ebtables -X "$EC" 2>/dev/null
  done
  iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null
  ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null
}

apply_lockdown() {
  clear_chains
  HP=$(nvram get http_lanport 2>/dev/null); [ -z "$HP" ] && HP=80
  HSP=$(nvram get https_lanport 2>/dev/null); [ -z "$HSP" ] && HSP=8443
  SP=$(nvram get sshd_port 2>/dev/null); [ -z "$SP" ] && SP=22
  PRI_P="${HP}/${HSP}, SSH ${SP}"
  ALL_P=$(printf '%s\n%s\n%s\n' "$HP" "$HSP" "$SP")
  NODE_TARGETS_J=""; NT_F=1
  MIP=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{sub(/\/.*/,"",$2); print $2; exit}')
  [ -z "$MIP" ] && MIP=$(nvram get lan_ipaddr 2>/dev/null)
  MNM=$(nvram get odmpid 2>/dev/null); [ -z "$MNM" ] && MNM=$(nvram get productid 2>/dev/null)
  NODE_TARGETS_J="{\"role\":\"Primary Router\",\"name\":\"$(json_esc "${MNM:-Router}")\",\"ip\":\"$(json_esc "$MIP")\",\"ports\":\"WebUI ${HP}/${HSP}, SSH ${SP}\"}"
  TO_N=""; command -v timeout >/dev/null 2>&1 && TO_N="timeout 3"
  for sip in $SAT_IPS; do
    [ -n "$sip" ] || continue
    NRAW=""
    [ -f "$SAT_KEY" ] && NRAW=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" $TO_N dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sip}" 'nm=$(nvram get odmpid 2>/dev/null); [ -z "$nm" ] && nm=$(nvram get productid 2>/dev/null); hp=$(nvram get http_lanport 2>/dev/null); hsp=$(nvram get https_lanport 2>/dev/null); sp=$(nvram get sshd_port 2>/dev/null); printf "%s|%s|%s|%s\n" "${nm:-Node}" "${hp:-80}" "${hsp:-8443}" "${sp:-22}"' </dev/null 2>/dev/null | head -n 1)
    NNM=$(printf '%s' "$NRAW" | cut -d'|' -f1); [ -z "$NNM" ] && NNM=$(awk -F'"' -v ip="$sip" '$0 ~ ip {for(i=1;i<=NF;i++) if($i=="name"){print $(i+2); exit}}' /www/user/cc_health_data.json 2>/dev/null)
    NHP=$(printf '%s' "$NRAW" | cut -d'|' -f2); [ -z "$NHP" ] && NHP="$HP"
    NHSP=$(printf '%s' "$NRAW" | cut -d'|' -f3); [ -z "$NHSP" ] && NHSP="$HSP"
    NSP=$(printf '%s' "$NRAW" | cut -d'|' -f4); [ -z "$NSP" ] && NSP="$SP"
    ALL_P=$(printf '%s\n%s\n%s\n%s\n' "$ALL_P" "$NHP" "$NHSP" "$NSP")
    NODE_TARGETS_J="${NODE_TARGETS_J},{\"role\":\"Managed Node\",\"name\":\"$(json_esc "${NNM:-Node}")\",\"ip\":\"$(json_esc "$sip")\",\"ports\":\"WebUI ${NHP}/${NHSP}, SSH ${NSP}\"}"
  done
  PORTS=$(printf '%s\n' "$ALL_P" | awk 'NF>0 && !seen[$0]++')
  L3_IFS=$(echo "$ADMIN_LOCK_IFACES" | tr ',' '\n' | awk 'NF>0 && $0!="br0" && !seen[$0]++')
  SUBS=$(echo "$ADMIN_LOCK_SUBNETS" | tr ',' '\n' | awk 'NF>0 && !seen[$0]++')
  MPORTS=$(echo "$PORTS" | tr '\n' ',' | sed 's/,$//')
  B0_IFS=$(echo "$ADMIN_LOCK_BR0_IFACES" | tr ',' '\n' | awk 'NF>0 && $0!="br0" && !seen[$0]++')
  B0_MACS=$(echo "$ADMIN_LOCK_BR0_MACS" | tr ',' '\n' | tr 'a-f' 'A-F' | \
    awk '/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/ && !seen[$0]++')
  TIPS=$(discover_target_ips)
  TNAMES=""
  MIP=$(nvram get lan_ipaddr 2>/dev/null)
  MNM=$(nvram get odmpid 2>/dev/null); [ -z "$MNM" ] && MNM=$(nvram get productid 2>/dev/null)
  for tip in $TIPS; do
    nm=""
    [ "$tip" = "$MIP" ] && nm="$MNM"
    [ -z "$nm" ] && [ -s "$ADDON_DIR/cc_nodes.db" ] && \
      nm=$(awk -F'|' -v ip="$tip" '$1==ip && $2!="" {print $2; exit}' "$ADDON_DIR/cc_nodes.db")
    [ -z "$nm" ] && nm=$(nvram get cfg_clientlist 2>/dev/null | tr '<' '\n' | \
      awk -F'>' -v ip="$tip" '$2==ip && $1!="" {print $1; exit}')
    lbl="$tip"; [ -n "$nm" ] && lbl="$nm ($tip)"
    TNAMES="${TNAMES}${TNAMES:+, }${lbl}"
  done
  RCNT=0; AP_RULES_TOT=0; AP_STAT_STR=""
  if [ "$ADMIN_LOCK_ENABLED" = "1" ]; then
    for EC in CC_AL_PORTS CC_ADMIN_LOCK; do
      ebtables -N "$EC" -P RETURN 2>/dev/null || ebtables -N "$EC" 2>/dev/null
    done
    iptables -N CC_ADMIN_LOCK 2>/dev/null; ip6tables -N CC_ADMIN_LOCK 2>/dev/null
    for CHN in INPUT FORWARD; do
      ebtables -I "$CHN" 1 -j CC_ADMIN_LOCK 2>/dev/null
      iptables -I "$CHN" 1 -j CC_ADMIN_LOCK 2>/dev/null
      ip6tables -I "$CHN" 1 -j CC_ADMIN_LOCK 2>/dev/null
    done
    if [ -n "$B0_IFS" ] || [ -n "$B0_MACS" ]; then
      for P in $PORTS; do
        for D in $TIPS; do
          ebtables -A CC_AL_PORTS -p IPv4 --ip-dst "$D" --ip-proto tcp --ip-dport "$P" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
        done
        ebtables -A CC_AL_PORTS -p IPv6 --ip6-proto tcp --ip6-dport "$P" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
      done
    fi
    for IFC in $L3_IFS; do
      for D in $TIPS; do
        iptables -A CC_ADMIN_LOCK -i "$IFC" -d "$D" -p tcp -m multiport --dports "$MPORTS" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
      done
      ip6tables -A CC_ADMIN_LOCK -i "$IFC" -p tcp -m multiport --dports "$MPORTS" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
    done
    for BIFC in $B0_IFS; do
      ebtables -A CC_ADMIN_LOCK -i "$BIFC" -j CC_AL_PORTS 2>/dev/null && RCNT=$((RCNT+1))
    done
    for BM in $B0_MACS; do
      ebtables -A CC_ADMIN_LOCK -s "$BM" -j CC_AL_PORTS 2>/dev/null && RCNT=$((RCNT+1))
      for D in $TIPS; do
        iptables -A CC_ADMIN_LOCK -m mac --mac-source "$BM" -d "$D" -p tcp -m multiport --dports "$MPORTS" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
      done
      ip6tables -A CC_ADMIN_LOCK -m mac --mac-source "$BM" -p tcp -m multiport --dports "$MPORTS" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
    done
    for SB in $SUBS; do
      for D in $TIPS; do
        iptables -A CC_ADMIN_LOCK -s "$SB" -d "$D" -p tcp -m multiport --dports "$MPORTS" -j DROP 2>/dev/null && RCNT=$((RCNT+1))
      done
    done
    sync_remote_aps "1" "$(echo $TIPS)" "$(echo $PORTS)" "$(echo $B0_MACS)"
    RCNT=$((RCNT + AP_RULES_TOT))
    logger -p user.notice -t ccMerlin_ADMIN_LOCK \
      "Enforced Admin/SSH lock (${RCNT} total rules; APs: ${AP_STAT_STR:-none})"
  else
    sync_remote_aps "0" "" "" ""
  fi
  B0J=""; F1=1; OIFS="$IFS"; IFS='
'
  for R in $(discover_br0_ssids); do
    [ -z "$R" ] && continue
    [ "$F1" -eq 0 ] && B0J="${B0J},"; F1=0
    RI=$(printf '%s' "$R" | cut -d'|' -f1)
    RS=$(printf '%s' "$R" | cut -d'|' -f2)
    RB=$(printf '%s' "$R" | cut -d'|' -f3)
    B0J="${B0J}{\"ifc\":\"$(json_esc "$RI")\",\"ssid\":\"$(json_esc "$RS")\",\"sub\":\"$(json_esc "$RB")\"}"
  done
  VLJ=""; F2=1
  for V in $(discover_vlan_bridges); do
    [ -z "$V" ] && continue
    [ "$F2" -eq 0 ] && VLJ="${VLJ},"; F2=0
    VI=$(printf '%s' "$V" | cut -d'|' -f1)
    VS=$(printf '%s' "$V" | cut -d'|' -f2)
    VB=$(printf '%s' "$V" | cut -d'|' -f3)
    VLJ="${VLJ}{\"ifc\":\"$(json_esc "$VI")\",\"ssid\":\"$(json_esc "$VS")\",\"sub\":\"$(json_esc "$VB")\"}"
  done
  APJ=""; F3=1
  for A in $(discover_ap_nodes); do
    [ -z "$A" ] && continue
    [ "$F3" -eq 0 ] && APJ="${APJ},"; F3=0
    AIP=$(printf '%s' "$A" | cut -d'|' -f1)
    ANM=$(printf '%s' "$A" | cut -d'|' -f2)
    AMD=$(printf '%s' "$A" | cut -d'|' -f3)
    AIF=$(printf '%s' "$A" | cut -d'|' -f4)
    ASS=$(printf '%s' "$A" | cut -d'|' -f5)
    ML="AP"; [ "$AMD" = "2" ] && ML="Repeater"
    APJ="${APJ}{\"key\":\"$(json_esc "${AIP}:${AIF}")\",\"ip\":\"$(json_esc "$AIP")\","
    APJ="${APJ}\"node\":\"$(json_esc "$ANM")\",\"mode\":\"$ML\","
    APJ="${APJ}\"ifc\":\"$(json_esc "$AIF")\",\"ssid\":\"$(json_esc "$ASS")\"}"
  done
  IFS="$OIFS"
  DSUB=$(discover_guest_subnets | tr '\n' ',' | sed 's/,$//')
  AL3=$(echo "$L3_IFS" | tr '\n' ',' | sed 's/,$//')
  AB0=$(echo "$B0_IFS" | tr '\n' ',' | sed 's/,$//')
  AMC=$(echo "$B0_MACS" | tr '\n' ',' | sed 's/,$//')
  ASB=$(echo "$SUBS" | tr '\n' ',' | sed 's/,$//')
  TSTR=$(echo "$TIPS" | tr '\n' ',' | sed 's/,$//')
  PSTR=$(echo "$PORTS" | tr '\n' ',' | sed 's/,$//')
  UPD=$(date '+%b %d, %Y %I:%M:%S %p')
  {
    printf '{"enabled":%s,"mode":"%s",' \
      "$([ "$ADMIN_LOCK_ENABLED" = "1" ] && echo true || echo false)" "$(json_esc "$ADMIN_LOCK_MODE")"
    printf '"br0_ifaces":"%s","br0_macs":"%s","ifaces":"%s","subnets":"%s","ap_ifaces":"%s",' \
      "$(json_esc "$ADMIN_LOCK_BR0_IFACES")" "$(json_esc "$ADMIN_LOCK_BR0_MACS")" \
      "$(json_esc "$ADMIN_LOCK_IFACES")" "$(json_esc "$ADMIN_LOCK_SUBNETS")" \
      "$(json_esc "$ADMIN_LOCK_AP_IFACES")"
    printf '"br0_list":[%s],"vlan_list":[%s],"ap_list":[%s],' "$B0J" "$VLJ" "$APJ"
    printf '"target_list":[%s],' "$NODE_TARGETS_J"
    printf '"detected_subnets":"%s","active_l3":"%s","active_br0":"%s","active_macs":"%s",' \
      "$(json_esc "$DSUB")" "$(json_esc "$AL3")" "$(json_esc "$AB0")" "$(json_esc "$AMC")"
    printf '"active_subnets":"%s","ap_status":"%s","target_ips":"%s","target_names":"%s",' \
      "$(json_esc "$ASB")" "$(json_esc "$AP_STAT_STR")" "$(json_esc "$TSTR")" "$(json_esc "$TNAMES")"
    printf '"ports":"%s","rules":%s,"updated":"%s"}\n' \
      "$(json_esc "$PSTR")" "$RCNT" "$(json_esc "$UPD")"
  } > "${STATUS_JSON}.tmp.$$" && mv -f "${STATUS_JSON}.tmp.$$" "$STATUS_JSON" && chmod 644 "$STATUS_JSON"
}

save_config() {
  EN="$1"; MD="$2"; BI="$3"; BM="$4"; IFCS="$5"; SUBS="$6"; APIF="$7"
  [ "$EN" != "1" ] && EN="0"; [ "$MD" != "custom" ] && MD="auto"
  BI=$(printf '%s' "$BI" | tr -cd 'A-Za-z0-9._,-')
  BM=$(printf '%s' "$BM" | tr 'a-f' 'A-F' | tr -cd '0-9A-F:,')
  IFCS=$(printf '%s' "$IFCS" | tr -cd 'A-Za-z0-9._,-')
  SUBS=$(printf '%s' "$SUBS" | tr -cd '0-9a-fA-F.:/,')
  APIF=$(printf '%s' "$APIF" | tr -cd 'A-Za-z0-9.:_,-')
  touch "$CONF_FILE"; sed -i '/^ADMIN_LOCK_/d' "$CONF_FILE"
  {
    printf 'ADMIN_LOCK_ENABLED="%s"\n' "$EN"
    printf 'ADMIN_LOCK_MODE="%s"\n' "$MD"
    printf 'ADMIN_LOCK_BR0_IFACES="%s"\n' "$BI"
    printf 'ADMIN_LOCK_BR0_MACS="%s"\n' "$BM"
    printf 'ADMIN_LOCK_IFACES="%s"\n' "$IFCS"
    printf 'ADMIN_LOCK_SUBNETS="%s"\n' "$SUBS"
    printf 'ADMIN_LOCK_AP_IFACES="%s"\n' "$APIF"
  } >> "$CONF_FILE"
  ADMIN_LOCK_ENABLED="$EN"; ADMIN_LOCK_MODE="$MD"; ADMIN_LOCK_BR0_IFACES="$BI"
  ADMIN_LOCK_BR0_MACS="$BM"; ADMIN_LOCK_IFACES="$IFCS"; ADMIN_LOCK_SUBNETS="$SUBS"
  ADMIN_LOCK_AP_IFACES="$APIF"
  apply_lockdown
}

case "$1" in
  apply|sync|"") apply_lockdown ;;
  clear|stop) clear_chains; sync_remote_aps "0" "" "" "" ;;
  status) [ -f "$STATUS_JSON" ] || apply_lockdown ;;
  save_raw)
    R="$2"
    save_config \
      "$(printf '%s' "$R"|cut -d'|' -f1)" "$(printf '%s' "$R"|cut -d'|' -f2)" \
      "$(printf '%s' "$R"|cut -d'|' -f3)" "$(printf '%s' "$R"|cut -d'|' -f4)" \
      "$(printf '%s' "$R"|cut -d'|' -f5)" "$(printf '%s' "$R"|cut -d'|' -f6)" \
      "$(printf '%s' "$R"|cut -d'|' -f7)"
    ;;
esac
