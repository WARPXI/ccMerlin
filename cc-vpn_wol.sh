#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
[ -f ${ADDON_DIR}/dev_rules.conf ] && . ${ADDON_DIR}/dev_rules.conf
DEV_DB="${ADDON_DIR}/cc_vpn_wol_devices.db"
HIST_LOG="${ADDON_DIR}/cc_vpn_wol_history.log"
LWAKE_DB="${ADDON_DIR}/cc_vpn_wol_lastwake.db"
[ -f "$LWAKE_DB" ] || touch "$LWAKE_DB"
MON_DB="/tmp/cc_wol_mon_state.db"
OUT_JSON="/www/user/cc_vpn_wol_data.json"
mkdir -p "$ADDON_DIR" /www/user
[ -f "$DEV_DB" ] || touch "$DEV_DB"
[ -f "$HIST_LOG" ] || touch "$HIST_LOG"

json_esc() { cc_json_esc "$1"; }

get_bcast() {
  BC=$(ip -4 addr show br0 2>/dev/null | awk '/inet /{for(i=1;i<=NF;i++) if($i=="brd") print $(i+1); exit}')
  [ -z "$BC" ] && BC=$(nvram get lan_ipaddr 2>/dev/null | awk -F. '{print $1"."$2"."$3".255"}')
  echo "${BC:-192.168.50.255}"
}

lookup_dev() {
  TMAC=$(echo "$1" | tr 'a-f' 'A-F')
  LINE=$(awk -F'|' -v m="$TMAC" 'toupper($1)==m {print $0; exit}' "$DEV_DB" 2>/dev/null)
  if [ -n "$LINE" ]; then
    SIP=$(echo "$LINE" | cut -d'|' -f2); SNAME=$(echo "$LINE" | cut -d'|' -f3)
    [ -z "$SIP" ] && SIP=$(discover_ip_by_mac "$TMAC")
    echo "${TMAC}|${SIP}|${SNAME}"; return
  fi
  LIP=$(discover_ip_by_mac "$TMAC")
  LNAME=$(awk -F'|' -v m="$TMAC" 'toupper($1)==m && $2!="" {print $2; exit}' "${ADDON_DIR}/device_overrides.db" 2>/dev/null)
  [ -z "$LNAME" ] && LNAME=$(nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' -v m="$TMAC" 'toupper($1)==m && $3!="" {print $3; exit}')
  [ -z "$LNAME" ] && LNAME=$(nvram get custom_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' -v m="$TMAC" 'toupper($2)==m && $1!="" {print $1; exit}')
  [ -z "$LNAME" ] && [ -s /jffs/nvram/custom_clientlist ] && LNAME=$(tr '<' '\n' < /jffs/nvram/custom_clientlist | awk -F'>' -v m="$TMAC" 'toupper($2)==m && $1!="" {print $1; exit}')
  [ -z "$LNAME" ] && LNAME=$(awk -v m="$TMAC" 'toupper($2)==m {print $4; exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
  [ "$LNAME" = "*" ] && LNAME=""
  echo "${TMAC}|${LIP}|${LNAME:-Unknown Device}"
}

discover_ip_by_mac() { cc_discover_ip_by_mac "$1"; }

sync_dhcp_ip() {
  DMAC=$(echo "$1" | tr 'a-f' 'A-F'); CUR_IP="$2"
  NEW_IP=$(discover_ip_by_mac "$DMAC")
  if [ -n "$NEW_IP" ] && [ "$NEW_IP" != "$CUR_IP" ]; then
    awk -F'|' -v OFS='|' -v m="$DMAC" -v ip="$NEW_IP" '{if(toupper($1)==m) $2=ip; print}' "$DEV_DB" > "${DEV_DB}.tmp" && mv -f "${DEV_DB}.tmp" "$DEV_DB"
    echo "$NEW_IP"; return
  fi
  echo "$CUR_IP"
}

save_discovered_ip() {
  DMAC=$(echo "$1" | tr 'a-f' 'A-F'); DIP="$2"
  [ -z "$DMAC" ] || [ -z "$DIP" ] && return
  if awk -F'|' -v m="$DMAC" 'toupper($1)==m {f=1} END{exit !f}' "$DEV_DB" 2>/dev/null; then
    awk -F'|' -v OFS='|' -v m="$DMAC" -v ip="$DIP" '{if(toupper($1)==m && $2=="") $2=ip; print}' "$DEV_DB" > "${DEV_DB}.tmp" && mv -f "${DEV_DB}.tmp" "$DEV_DB"
  fi
}

check_online() {
  [ "$CC_WOL_FAST" = "1" ] && return 1
  TIP="$1"; CMAC=$(echo "$2" | tr 'a-f' 'A-F')
  if [ -n "$CMAC" ]; then
    ip neigh show 2>/dev/null | awk -v m="$CMAC" 'toupper($5)==m && $NF ~ /^(REACHABLE|DELAY|PROBE)$/{f=1} END{exit !f}' && return 0
  fi
  [ -z "$TIP" ] && return 1
  ping -c 1 -W 1 "$TIP" >/dev/null 2>&1 && return 0
  ip neigh show "$TIP" 2>/dev/null | grep -qw REACHABLE && return 0
  return 1
}
is_whitelisted() {
  WM=$(echo "$1" | tr 'a-f' 'A-F')
  [ -n "$WM" ] && awk -F'|' -v m="$WM" 'toupper($1)==m {f=1} END{exit !f}' "$DEV_DB" 2>/dev/null
}
set_last_wake() {
  WM=$(echo "$1" | tr 'a-f' 'A-F'); WMSG="$2"
  [ -z "$WM" ] && return
  awk -F'|' -v m="$WM" 'toupper($1)!=m && NF>0' "$LWAKE_DB" > "${LWAKE_DB}.tmp.$$" 2>/dev/null
  printf '%s|%s\n' "$WM" "$WMSG" >> "${LWAKE_DB}.tmp.$$"
  mv -f "${LWAKE_DB}.tmp.$$" "$LWAKE_DB"
}
mark_wol_online() {
  WM=$(echo "$1" | tr 'a-f' 'A-F'); [ -z "$WM" ] && return 0
  [ -f "$MON_DB" ] || touch "$MON_DB"
  awk -F'|' -v m="$WM" 'toupper($1)!=m && NF>0' "$MON_DB" > "${MON_DB}.tmp.$$" 2>/dev/null
  printf '%s|CONNECTED|%s\n' "$WM" "$(date +%s)" >> "${MON_DB}.tmp.$$"
  mv -f "${MON_DB}.tmp.$$" "$MON_DB"
}
clear_wol_cooldown() {
  WM=$(echo "$1" | tr 'a-f' 'A-F'); [ -z "$WM" ] && return 0
  [ -f "$MON_DB" ] || return 0
  OST=$(awk -F'|' -v m="$WM" 'toupper($1)==m{print $2;exit}' "$MON_DB")
  awk -F'|' -v m="$WM" 'toupper($1)!=m && NF>0' "$MON_DB" > "${MON_DB}.tmp.$$" 2>/dev/null
  printf '%s|%s|0\n' "$WM" "${OST:-OFFLINE}" >> "${MON_DB}.tmp.$$"
  mv -f "${MON_DB}.tmp.$$" "$MON_DB"
}
set_wol_watch_tok() {
  _wm=$(echo "$1" | tr -cd '0-9A-Fa-f' | tr 'a-f' 'A-F')
  [ -n "$_wm" ] && printf '%s' "$2" > "/tmp/cc_wol_w_${_wm}"
}
chk_wol_watch_tok() {
  _wm=$(echo "$1" | tr -cd '0-9A-Fa-f' | tr 'a-f' 'A-F')
  [ -n "$_wm" ] && [ "$(cat "/tmp/cc_wol_w_${_wm}" 2>/dev/null)" = "$2" ]
}
mark_wol_attempt() {
  WM=$(echo "$1" | tr 'a-f' 'A-F'); [ -z "$WM" ] && return 0
  [ -f "$MON_DB" ] || touch "$MON_DB"
  OST=$(awk -F'|' -v m="$WM" 'toupper($1)==m{print $2;exit}' "$MON_DB")
  awk -F'|' -v m="$WM" 'toupper($1)!=m && NF>0' "$MON_DB" > "${MON_DB}.tmp.$$" 2>/dev/null
  printf '%s|%s|%s\n' "$WM" "${OST:-OFFLINE}" "$(date +%s)" >> "${MON_DB}.tmp.$$"
  mv -f "${MON_DB}.tmp.$$" "$MON_DB"
}
notify_wol_event() {
  KIND="$1"; PMAC=$(echo "$2" | tr 'a-f' 'A-F'); PNAME="$3"; PIP="$4"
  PSRC="$5"; PPEER="$6"; PMETH="$7"; PST="$8"; PEL="$9"; PSENT="${10}"; PWHY="${11}"
  [ -x "$ADDON_DIR/cc-notify.sh" ] || return 0
  if [ -z "$PNAME" ] || [ "$PNAME" = "$PMAC" ]; then
    LINF=$(lookup_dev "$PMAC")
    [ -z "$PIP" ] && PIP=$(printf '%s' "$LINF" | cut -d'|' -f2)
    LN=$(printf '%s' "$LINF" | cut -d'|' -f3)
    [ -n "$LN" ] && [ "$LN" != "Unknown Device" ] && PNAME="$LN"
  fi
  [ -z "$PNAME" ] && PNAME="$PMAC"
  PCOL=4; ECOL=6; [ "$KIND" = "mon" ] && { PCOL=5; ECOL=7; }
  PTGTS=$(awk -F'|' -v m="$PMAC" -v c="$PCOL" 'toupper($1)==m{print $c;exit}' "$DEV_DB" 2>/dev/null)
  ETGTS=$(awk -F'|' -v m="$PMAC" -v c="$ECOL" 'toupper($1)==m{print $c;exit}' "$DEV_DB" 2>/dev/null)
  HAS_PMAC=0
  [ -f "$ADDON_DIR/cc_pushover_profiles.db" ] && grep -qi "$PMAC" "$ADDON_DIR/cc_pushover_profiles.db" && HAS_PMAC=1
  if [ "$KIND" = "wol" ]; then
    [ -z "$PTGTS" ] && PTGTS="admin"; { [ "$PTGTS" = "0" ] || [ "$PTGTS" = "off" ]; } && PTGTS=""
  elif [ "$HAS_PMAC" = 0 ]; then
    { [ -z "$PTGTS" ] || [ "$PTGTS" = "0" ] || [ "$PTGTS" = "off" ]; } && PTGTS=""
  fi
  { [ "$ETGTS" = "0" ] || [ "$ETGTS" = "off" ]; } && ETGTS=""
  [ -z "$PTGTS" ] && [ -z "$ETGTS" ] && return 0
  RTR=$(nvram get odmpid 2>/dev/null); [ -z "$RTR" ] && RTR=$(nvram get productid 2>/dev/null)
  NOW_P=$(date '+%b %d, %Y %I:%M:%S %p'); SF_TXT="${PPEER}"
  if [ "$PSRC" = "ccMerlin WebUI" ] || [ "$PSRC" = "Stock ASUS WebUI" ] || [ "$PSRC" = "User Portal" ]; then
    SF_TXT="${PPEER}"; TM_LBL="Triggered"
  else
    TM_LBL="Packet Sent"; SN_ONLY=$(lookup_sender "$PPEER" 2>/dev/null)
    NET_CLEAN=$(printf '%s' "$PSRC" | sed 's/ (.*//')
    [ -n "$SN_ONLY" ] && SF_TXT="${SN_ONLY} (${PPEER} via ${NET_CLEAN})" || SF_TXT="${PPEER} (via ${NET_CLEAN})"
  fi
  PRIO="0"
  if [ "$KIND" = "mon" ]; then
    TIT="[${RTR:-ccMerlin}] ${PNAME} Came Online (Manual Power-On)"
    MSG=$(printf '• Device: %s (%s / %s)
• Detected Online: %s
• Trigger: Manual Power Button / OS Wake' "$PNAME" "${PIP:-LAN}" "$PMAC" "$NOW_P")
  elif [ "$PST" = "SUCCESS" ]; then
    ALR_TH="${DEV_WOL_ALREADY_ON_SEC:-5}"; EL_N=$(printf '%s' "$PEL" | tr -cd '0-9')
    if [ "${ALR_TH:-0}" -gt 0 ] && [ -n "$EL_N" ] && [ "$EL_N" -le "$ALR_TH" ]; then
      TIT="[${RTR:-ccMerlin}] ${PNAME} Responded Immediately (${PEL} — Likely Already On)"
      MSG=$(printf '%s responded in %s (<= %ss threshold) — computer was likely already powered on!
• Device: %s (%s / %s)
• %s: %s
• Online Confirmed: %s (%s)
• Sent From: %s
• Method: %s' "$PNAME" "$PEL" "$ALR_TH" "$PNAME" "${PIP:-LAN}" "$PMAC" "$TM_LBL" "${PSENT:-$NOW_P}" "$NOW_P" "$PEL" "$SF_TXT" "$PMETH")
    else
      TIT="[${RTR:-ccMerlin}] ${PNAME} Woke Successfully (${PEL})"
      MSG=$(printf '%s came online after Wake-on-LAN!
• Device: %s (%s / %s)
• %s: %s
• Wake Detected: %s (%s)
• Sent From: %s
• Method: %s' "$PNAME" "$PNAME" "${PIP:-LAN}" "$PMAC" "$TM_LBL" "${PSENT:-$NOW_P}" "$NOW_P" "$PEL" "$SF_TXT" "$PMETH")
    fi
  else
    PRIO="1"; TIT="[${RTR:-ccMerlin}] ${PNAME} Failed to Wake"
    MSG=$(printf '%s did NOT come online (%s).
• Reason: %s
• Device: %s (%s / %s)
• %s: %s
• Checked Until: %s
• Sent From: %s
• Method: %s' "$PNAME" "$PEL" "${PWHY:-Host did not respond to ping or ARP within timeout.}" "$PNAME" "${PIP:-Unassigned}" "$PMAC" "$TM_LBL" "${PSENT:-$NOW_P}" "$NOW_P" "$SF_TXT" "$PMETH")
  fi
  [ -n "$PTGTS" ] && "$ADDON_DIR/cc-notify.sh" event_po "$KIND" "$PMAC" "$PTGTS" "$TIT" "$MSG" "$PRIO"
  [ -n "$ETGTS" ] && "$ADDON_DIR/cc-notify.sh" event_em "em_${KIND}" "$PMAC" "$ETGTS" "$TIT" "$MSG" "$PRIO"
}
check_pc_monitor_passive() {
  [ "$(cut -d. -f1 /proc/uptime 2>/dev/null)" -lt 180 ] 2>/dev/null && return 0
  { [ -f "$DEV_DB" ] && cat "$DEV_DB"; [ -f "$ADDON_DIR/cc_pushover_profiles.db" ] && awk -F'|' 'NR>1 && $6!=""{n=split($6,a,",");for(i=1;i<=n;i++)print a[i]"||"a[i]"|0|0"}' "$ADDON_DIR/cc_pushover_profiles.db"; } | awk -F'|' '$1!="" && !seen[toupper($1)]++' > /tmp/cc_mon_all.$$
  [ -s /tmp/cc_mon_all.$$ ] || { rm -f /tmp/cc_mon_all.$$; return 0; }
  [ -f "$MON_DB" ] || touch "$MON_DB"
  ON_SET=$( { [ -s /www/user/command_center_data.json ] && tr '{' '\n' < /www/user/command_center_data.json | awk -F'"' '/"mac":/ && !/"blocked":true/{for(i=1;i<=NF;i++)if($i=="mac")print toupper($(i+2))}'; ip neigh show 2>/dev/null | awk '($NF ~ /^(REACHABLE|DELAY|PROBE)$/) && $5 ~ /:/{print toupper($5)}'; } | sort -u )
  NOW_E=$(date +%s)
  while IFS='|' read -r SMAC SIP SNAME PWOL PMON EWOL EMON; do
    [ -z "$SMAC" ] && continue
    SMAC=$(echo "$SMAC" | tr 'a-f' 'A-F')
    CST="OFFLINE"; printf '%s\n' "$ON_SET" | grep -Fxq "$SMAC" && CST="CONNECTED"
    PROW=$(awk -F'|' -v m="$SMAC" 'toupper($1)==m{print $0;exit}' "$MON_DB")
    PST=$(printf '%s' "$PROW" | cut -d'|' -f2); WTS=$(printf '%s' "$PROW" | cut -d'|' -f3)
    if [ "$CST" != "${PST:-INIT}" ]; then
      awk -F'|' -v m="$SMAC" 'toupper($1)!=m && NF>0' "$MON_DB" > "${MON_DB}.tmp.$$" 2>/dev/null
      printf '%s|%s|%s\n' "$SMAC" "$CST" "${WTS:-0}" >> "${MON_DB}.tmp.$$"
      mv -f "${MON_DB}.tmp.$$" "$MON_DB"
      if [ "$PST" = "OFFLINE" ] && [ "$CST" = "CONNECTED" ] && [ $((NOW_E - ${WTS:-0})) -ge 120 ]; then
        SIP=$(sync_dhcp_ip "$SMAC" "$SIP")
        notify_wol_event "mon" "$SMAC" "${SNAME:-$SMAC}" "$SIP" "" "" "" "ONLINE" ""
      fi
    fi
  done < /tmp/cc_mon_all.$$; rm -f /tmp/cc_mon_all.$$
}
append_hist() {
  TS=$(date "+%b %d, %Y %I:%M:%S %p")
  printf '%s|%s|%s|%s|%s|%s|%s|%s\n' "$TS" "$1" "$2" "$3" "$4" "$5" "$6" "$7" >> "$HIST_LOG"
  tail -n 100 "$HIST_LOG" > "${HIST_LOG}.tmp" 2>/dev/null && mv -f "${HIST_LOG}.tmp" "$HIST_LOG"
}

run_watchdog() {
  exec 9>/tmp/cc_wol_start.fd
  flock -n 9 || return 0
  [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"; { [ "${MOD_WOL_TAB:-0}" != "1" ] || [ -f "${ADDON_DIR}/cc_wol_paused" ]; } && return 0
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  WG_IPS=""
  for N in 1 2; do [ "$(nvram get wgs${N}_enable 2>/dev/null)" = "1" ] && WIP=$(nvram get wgs${N}_addr 2>/dev/null | cut -d'/' -f1) && [ -n "$WIP" ] && WG_IPS="$WG_IPS $WIP"; done
  OVPN_IPS=""
  for N in 1 2; do ST=$(nvram get vpn_server${N}_state 2>/dev/null); [ "$ST" = "1" -o "$ST" = "2" ] && OIP=$(nvram get vpn_server${N}_sn 2>/dev/null | sed "s/\.0$/.1/") && [ -n "$OIP" ] && OVPN_IPS="$OVPN_IPS $OIP"; done
  check_sock() {
    BIP="$1"; LBL="$2"
    [ -z "$BIP" ] && return
    if ! ps w | grep -q "[U]DP4-RECVFROM:9,bind=${BIP}"; then
      /usr/sbin/socat UDP4-RECVFROM:9,bind="${BIP}",reuseaddr,fork SYSTEM:"/bin/sh ${ADDON_DIR}/cc-vpn_wol.sh packet ${LBL}" </dev/null >/dev/null 2>&1 9>&- &
      logger -p kern.crit -t VPN_WOL "VPN_WOL: Watchdog started UDP:9 listener on ${BIP} (${LBL})"
    fi
  }
  check_sock "$LAN_IP" "LAN-Unicast"
  if ! ps w | grep -q "[U]DP4-RECVFROM:9,bind=0.0.0.0,broadcast.*so-bindtodevice=br0"; then
    /usr/sbin/socat UDP4-RECVFROM:9,bind=0.0.0.0,broadcast,ip-pktinfo,so-bindtodevice=br0,reuseaddr,fork SYSTEM:"/bin/sh ${ADDON_DIR}/cc-vpn_wol.sh packet Broadcast" </dev/null >/dev/null 2>&1 9>&- &
    logger -p kern.crit -t VPN_WOL "VPN_WOL: Watchdog started UDP:9 broadcast listener on br0 (LAN-Broadcast)"
  fi
  for wip in $WG_IPS; do check_sock "$wip" "WireGuard"; done
  for oip in $OVPN_IPS; do check_sock "$oip" "OpenVPN"; done
}

lookup_sender() {
  PIP="$1"
  [ -z "$PIP" ] || [ "$PIP" = "unknown" ] && return
  SNM=""
  PMAC=$(awk -v ip="$PIP" '$3==ip {print toupper($2); exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
  [ -z "$PMAC" ] && PMAC=$(ip neigh show "$PIP" 2>/dev/null | awk '$5 ~ /:/ {print toupper($5); exit}')
  if [ -n "$PMAC" ]; then
    SNM=$(awk -F'|' -v m="$PMAC" 'toupper($1)==m && $2!="" {print $2; exit}' "${ADDON_DIR}/device_overrides.db" 2>/dev/null)
    [ -z "$SNM" ] && SNM=$(nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' -v m="$PMAC" 'toupper($1)==m && $3!="" {print $3; exit}')
    [ -z "$SNM" ] && SNM=$(nvram get custom_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' -v m="$PMAC" 'toupper($2)==m && $1!="" {print $1; exit}')
    [ -z "$SNM" ] && [ -s /jffs/nvram/custom_clientlist ] && SNM=$(tr '<' '\n' < /jffs/nvram/custom_clientlist | awk -F'>' -v m="$PMAC" 'toupper($2)==m && $1!="" {print $1; exit}')
  fi
  [ -z "$SNM" ] && SNM=$(awk -v ip="$PIP" '$3==ip && $4!="*" && $4!="" {print $4; exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
  if [ -z "$SNM" ]; then
    for S in 1 2; do
      for C in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
        CA=$(nvram get wgs${S}_c${C}_addr 2>/dev/null | cut -d'/' -f1)
        [ -z "$CA" ] && break
        if [ "$CA" = "$PIP" ]; then SNM=$(nvram get wgs${S}_c${C}_name 2>/dev/null); break 2; fi
      done
    done
  fi
  if [ -z "$SNM" ]; then
    SNM=$(awk -F',' -v ip="$PIP" '$1==ip && $2!="" {print $2; exit}' /etc/openvpn/server*/status /tmp/etc/openvpn/server*/status 2>/dev/null)
    [ -z "$SNM" ] && SNM=$(awk -v ip="$PIP" '/^ROUTING_TABLE/ {split($0,a,","); if(a[2]==ip && a[3]!="") {print a[3]; exit}}' /etc/openvpn/server*/status /tmp/etc/openvpn/server*/status 2>/dev/null)
  fi
  if [ -z "$SNM" ] && [ -x /usr/sbin/ipsec ]; then
    SNM=$(/usr/sbin/ipsec statusall 2>/dev/null | awk -v ip="$PIP" '/ESTABLISHED/ {id=""; if(match($0,/\[[^]]+\]$/)) id=substr($0,RSTART+1,RLENGTH-2)} /Remote (EAP|XAuth) identity:/ {sub(/^.*identity:[ 	]*/,""); id=$0} index($0, ip"/32")>0 && id!="" && (length(id)<28 || id ~ /[^0-9a-fA-F]/) {print id; exit}')
  fi
  echo "$SNM"
}
handle_packet() {
  RAW_SRC="${1:-VPN}"
  PKT_MODE="Unicast"
  LAN_CHK=$(nvram get lan_ipaddr 2>/dev/null)
  [ "$RAW_SRC" = "Broadcast" ] && [ "${SOCAT_IP_DSTADDR:-}" != "$LAN_CHK" ] && PKT_MODE="Broadcast"
  VPN_SRC="$RAW_SRC"
  [ "$VPN_SRC" = "LAN-Unicast" ] && VPN_SRC="LAN Relay"
  if [ "$RAW_SRC" = "Broadcast" ] && [ "${SOCAT_IP_DSTADDR:-}" = "255.255.255.255" ]; then VPN_SRC="LAN Broadcast"; PKT_MODE="Direct LAN Broadcast"; elif [ "$VPN_SRC" = "Broadcast" ]; then VPN_SRC="LAN Relay"; fi
  PEER_IP="${SOCAT_PEERADDR:-unknown}"
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  if [ "$RAW_SRC" = "Broadcast" ] && [ "$PEER_IP" = "$LAN_IP" ]; then VPN_SRC="Stock ASUS WebUI"; PKT_MODE="Stock ASUS WebUI"; fi
  WG_SN=$(nvram get wgs1_addr 2>/dev/null | cut -d. -f1-3)
  OVPN1_SN=$(nvram get vpn_server1_sn 2>/dev/null | cut -d. -f1-3)
  OVPN2_SN=$(nvram get vpn_server2_sn 2>/dev/null | cut -d. -f1-3)
  PEER_SN=$(echo "$PEER_IP" | cut -d. -f1-3)
  if [ -n "$WG_SN" ] && [ "$PEER_SN" = "$WG_SN" ]; then VPN_SRC="WireGuard"
  elif [ -n "$OVPN1_SN" ] && [ "$PEER_SN" = "$OVPN1_SN" ]; then VPN_SRC="OpenVPN"
  elif [ -n "$OVPN2_SN" ] && [ "$PEER_SN" = "$OVPN2_SN" ]; then VPN_SRC="OpenVPN"
  else case "$PEER_IP" in 10.6.*) VPN_SRC="WireGuard";; 10.8.*|10.16.*) VPN_SRC="OpenVPN";; 10.10.10.*) VPN_SRC="IPsec";; esac; fi
  SENDER_NM=$(lookup_sender "$PEER_IP")
  if [ -n "$SENDER_NM" ]; then
    case "$VPN_SRC" in *\(*) VPN_SRC=$(echo "$VPN_SRC" | sed "s/)/ - ${SENDER_NM})/") ;; *) VPN_SRC="${VPN_SRC} (${SENDER_NM})" ;; esac
  fi
  HEX=$(dd bs=1 count=102 2>/dev/null | hexdump -v -e '/1 "%02X"')
  case "$HEX" in
    FFFFFFFFFFFF*)
      MAC=$(echo "$HEX" | sed 's/^.\{12\}\(..\)\(..\)\(..\)\(..\)\(..\)\(..\).*/\1:\2:\3:\4:\5:\6/' | tr 'a-f' 'A-F')
          [ "$RAW_SRC" = "Broadcast" ] && sleep 1
          LOCKD="/tmp/cc_vpn_wol_debounce.d"
          NOW=$(date +%s)
          if ! mkdir "$LOCKD" 2>/dev/null; then
            LAST=$(cat "$LOCKD/ts" 2>/dev/null || echo 0)
            [ $((NOW - LAST)) -lt 5 ] && exit 0
          fi
          echo "$NOW" > "$LOCKD/ts"
      INFO=$(lookup_dev "$MAC")
      TIP=$(echo "$INFO" | cut -d'|' -f2)
      TNAME=$(echo "$INFO" | cut -d'|' -f3)
      if [ "$PKT_MODE" = "Direct LAN Broadcast" ]; then
        is_whitelisted "$MAC" && ether-wake -i br0 "$MAC" >/dev/null 2>&1
        logger -p kern.crit -t VPN_WOL "VPN_WOL: LOCAL - Direct 255.255.255.255 broadcast observed from $PEER_IP for $TNAME ($MAC) (bypassed router relay)."
        mark_wol_attempt "$MAC"
        WTOK="$$_$(date +%s)"; set_wol_watch_tok "$MAC" "$WTOK"
        SENT_TS=$(date '+%b %d, %Y %I:%M:%S %p')
        append_hist "$TNAME" "$MAC" "${TIP:--}" "$VPN_SRC" "$PEER_IP" "LOCAL" "Bypassed Relay"
        set_last_wake "$MAC" "LAN Broadcast via $VPN_SRC ($(date '+%b %d, %Y %I:%M:%S %p')) (LOCAL)"
        CC_WOL_FAST=1 collect_wol >/dev/null 2>&1; unset CC_WOL_FAST
        (
          ELAPSED=0; ONLINE=0
          [ -n "$TIP" ] && ip neigh flush to "$TIP" >/dev/null 2>&1
          while [ "$ELAPSED" -lt "${DEV_WOL_WAIT_SEC:-45}" ]; do
            chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
            sleep 3; ELAPSED=$((ELAPSED + 3))
            [ "$TNAME" != "Unknown Device" ] && TIP=$(sync_dhcp_ip "$MAC" "$TIP")
            if [ -n "$TIP" ] && check_online "$TIP" "${MAC:-$TMAC}"; then ONLINE=1; break; fi
          done
          [ -z "$TIP" ] && ONLINE=2
          chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
          if [ "$ONLINE" -eq 1 ]; then
            logger -p kern.crit -t VPN_WOL "VPN_WOL: SUCCESS - $TNAME ($TIP / $MAC) woke up via $VPN_SRC ($PEER_IP) in ~${ELAPSED}s."
          DISP_EL="${ELAPSED}s"; [ "${DEV_WOL_ALREADY_ON_SEC:-5}" -gt 0 ] && [ "$ELAPSED" -le "${DEV_WOL_ALREADY_ON_SEC:-5}" ] && DISP_EL="${ELAPSED}s (Likely Already On)"
            append_hist "$TNAME" "$MAC" "$TIP" "$VPN_SRC" "$PEER_IP" "SUCCESS" "$DISP_EL"
            set_last_wake "$MAC" "Woke $(date '+%b %d, %Y %I:%M:%S %p') (${DISP_EL:-${ELAPSED}s}) (SUCCESS)"
            notify_wol_event "wol" "$MAC" "$TNAME" "$TIP" "$VPN_SRC" "$PEER_IP" "Direct LAN (Broadcast)" "SUCCESS" "~${ELAPSED}s" "$SENT_TS" ""
          mark_wol_online "${MAC:-$TMAC}"
          elif [ "$ONLINE" -eq 2 ]; then
            logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - Direct broadcast via $VPN_SRC ($PEER_IP) for $TNAME ($MAC), no IP after ${DEV_WOL_WAIT_SEC:-45}s."
            append_hist "$TNAME" "$MAC" "Unassigned" "$VPN_SRC" "$PEER_IP" "FAILED" "No IP / No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
            set_last_wake "$MAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
            clear_wol_cooldown "$MAC"
            notify_wol_event "wol" "$MAC" "$TNAME" "Unassigned" "$VPN_SRC" "$PEER_IP" "Direct LAN (Broadcast)" "FAILED" "No IP (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was sent, but no IPv4 DHCP lease or static reservation exists for this MAC to verify boot."
          else
            logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - Direct broadcast via $VPN_SRC ($PEER_IP) for $TNAME ($MAC), $TIP did not respond after ${DEV_WOL_WAIT_SEC:-45}s."
            append_hist "$TNAME" "$MAC" "$TIP" "$VPN_SRC" "$PEER_IP" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
            set_last_wake "$MAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
            clear_wol_cooldown "$MAC"
            notify_wol_event "wol" "$MAC" "$TNAME" "$TIP" "$VPN_SRC" "$PEER_IP" "Direct LAN (Broadcast)" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was broadcast on br0, but host never answered ping or Layer-2 ARP (check PC power/PSU, BIOS Wake-on-PCIe/ErP, or Windows NIC Wake-on-Magic-Packet)."
          fi
          ${ADDON_DIR}/cc-vpn_wol.sh refresh >/dev/null 2>&1
        ) &
        exit 0
      fi
      if ! is_whitelisted "$MAC"; then
        logger -p kern.crit -t VPN_WOL "VPN_WOL: BLOCKED - Magic packet via $VPN_SRC ($PEER_IP) for $TNAME ($MAC) (not in saved WoL whitelist)."
        BLK_NOTE="Not Whitelisted"; [ "$PKT_MODE" = "Direct LAN Broadcast" ] && BLK_NOTE="Not Whitelisted (Direct LAN)"
        append_hist "$TNAME" "$MAC" "${TIP:--}" "$VPN_SRC" "$PEER_IP" "BLOCKED" "$BLK_NOTE"
        CC_WOL_FAST=1 collect_wol >/dev/null 2>&1; unset CC_WOL_FAST
        (
          ELAPSED=0; ONLINE=0
          while [ "$ELAPSED" -lt "${DEV_WOL_BLOCK_VERIFY_SEC:-15}" ]; do
            sleep 3; ELAPSED=$((ELAPSED + 3))
            [ "$TNAME" != "Unknown Device" ] && TIP=$(sync_dhcp_ip "$MAC" "$TIP")
            if [ -n "$TIP" ] && check_online "$TIP" "${MAC:-$TMAC}"; then ONLINE=1; break; fi
          done
          chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
          if [ "$ONLINE" -eq 1 ]; then
            logger -p kern.crit -t VPN_WOL "VPN_WOL: BYPASSED - $TNAME ($TIP / $MAC) still came online in ~${ELAPSED}s despite whitelist block."
            append_hist "$TNAME" "$MAC" "$TIP" "$VPN_SRC" "$PEER_IP" "BYPASSED" "${ELAPSED}s (Woke Anyway)"
            ${ADDON_DIR}/cc-vpn_wol.sh refresh >/dev/null 2>&1
          fi
        ) &
        exit 0
      fi
      BCAST=$(get_bcast)
      logger -p kern.crit -t VPN_WOL "VPN_WOL: Magic packet received via $VPN_SRC ($PEER_IP) for $TNAME ($MAC) - broadcasting to $BCAST and verifying wake-up..."
      SENT_TS=$(date '+%b %d, %Y %I:%M:%S %p')
      if ! ( echo "$HEX" | sed 's/../\\x&/g' | xargs -0 printf "%b" | /usr/sbin/socat -T 5 - "UDP4-DATAGRAM:${BCAST}:9,broadcast" >/dev/null 2>&1 ); then
        logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - socat broadcast transmit error to ${BCAST}:9 for $TNAME ($MAC)."
        append_hist "$TNAME" "$MAC" "${TIP:--}" "$VPN_SRC" "$PEER_IP" "FAILED" "Packet Send Failed"
        set_last_wake "$MAC" "Packet Send Failed ($SENT_TS) (FAILED)"
        notify_wol_event "wol" "$MAC" "$TNAME" "${TIP:-Unassigned}" "$VPN_SRC" "$PEER_IP" "socat Relay (${PKT_MODE})" "FAILED" "Send Error" "$SENT_TS" "Router socat failed to transmit UDP broadcast magic packet to ${BCAST}:9 (check br0 interface)."
        collect_wol >/dev/null 2>&1; exit 1
      fi
      mark_wol_attempt "$MAC"
        WTOK="$$_$(date +%s)"; set_wol_watch_tok "$MAC" "$WTOK"
      append_hist "$TNAME" "$MAC" "${TIP:--}" "$VPN_SRC" "$PEER_IP" "SENT" "Packet Sent ($PKT_MODE)"
      set_last_wake "$MAC" "Packet Sent via $VPN_SRC ($(date '+%b %d, %Y %I:%M:%S %p')) (SENT)"
      CC_WOL_FAST=1 collect_wol >/dev/null 2>&1; unset CC_WOL_FAST
      (
        ELAPSED=0; ONLINE=0
          [ -n "$TIP" ] && ip neigh flush to "$TIP" >/dev/null 2>&1
        while [ "$ELAPSED" -lt "${DEV_WOL_WAIT_SEC:-45}" ]; do
            chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
          sleep 3; ELAPSED=$((ELAPSED + 3))
          [ "$TNAME" != "Unknown Device" ] && TIP=$(sync_dhcp_ip "$MAC" "$TIP")
          if [ -n "$TIP" ] && check_online "$TIP" "${MAC:-$TMAC}"; then ONLINE=1; break; fi
        done
        [ -z "$TIP" ] && ONLINE=2
          chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
        if [ "$ONLINE" -eq 1 ]; then
          logger -p kern.crit -t VPN_WOL "VPN_WOL: SUCCESS - $TNAME ($TIP / $MAC) woke up and is ONLINE via $VPN_SRC ($PEER_IP) in ~${ELAPSED}s."
          DISP_EL="${ELAPSED}s"; [ "${DEV_WOL_ALREADY_ON_SEC:-5}" -gt 0 ] && [ "$ELAPSED" -le "${DEV_WOL_ALREADY_ON_SEC:-5}" ] && DISP_EL="${ELAPSED}s (Likely Already On)"
          append_hist "$TNAME" "$MAC" "$TIP" "$VPN_SRC" "$PEER_IP" "SUCCESS" "$DISP_EL"
          M_S="socat Relay (${PKT_MODE})"; [ "$PKT_MODE" = "Direct LAN Broadcast" ] && M_S="Direct LAN (Broadcast)"
          notify_wol_event "wol" "$MAC" "$TNAME" "$TIP" "$VPN_SRC" "$PEER_IP" "$M_S" "SUCCESS" "~${ELAPSED}s" "$SENT_TS" ""
          mark_wol_online "${MAC:-$TMAC}"
          set_last_wake "$MAC" "Woke $(date '+%b %d, %Y %I:%M:%S %p') (${DISP_EL:-${ELAPSED}s}) (SUCCESS)"
        elif [ "$ONLINE" -eq 2 ]; then
          logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - Magic packet sent via $VPN_SRC ($PEER_IP) for $TNAME ($MAC), no IP registered after ${DEV_WOL_WAIT_SEC:-45}s."
          append_hist "$TNAME" "$MAC" "Unassigned" "$VPN_SRC" "$PEER_IP" "FAILED" "No IP / No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
          M_S="socat Relay (${PKT_MODE})"; [ "$PKT_MODE" = "Direct LAN Broadcast" ] && M_S="Direct LAN (Broadcast)"
          notify_wol_event "wol" "$MAC" "$TNAME" "Unassigned" "$VPN_SRC" "$PEER_IP" "$M_S" "FAILED" "No IP (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was sent, but no IPv4 DHCP lease or static reservation exists for this MAC to verify boot."
          set_last_wake "$MAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
            clear_wol_cooldown "$MAC"
        else
          logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - Magic packet sent via $VPN_SRC ($PEER_IP) for $TNAME ($MAC), but $TIP did not respond after ${DEV_WOL_WAIT_SEC:-45}s."
          append_hist "$TNAME" "$MAC" "$TIP" "$VPN_SRC" "$PEER_IP" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
          M_S="socat Relay (${PKT_MODE})"; [ "$PKT_MODE" = "Direct LAN Broadcast" ] && M_S="Direct LAN (Broadcast)"
          notify_wol_event "wol" "$MAC" "$TNAME" "$TIP" "$VPN_SRC" "$PEER_IP" "$M_S" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was broadcast on br0, but host never answered ping or Layer-2 ARP (check PC power/PSU, BIOS Wake-on-PCIe/ErP, or Windows NIC Wake-on-Magic-Packet)."
          set_last_wake "$MAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
            clear_wol_cooldown "$MAC"
        fi
        ${ADDON_DIR}/cc-vpn_wol.sh refresh >/dev/null 2>&1
      ) &
      ;;
    *)
      logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - Invalid UDP port 9 packet via $VPN_SRC ($PEER_IP) (len=${#HEX})."
      append_hist "Invalid Packet" "-" "-" "$VPN_SRC" "$PEER_IP" "FAILED" "-"
      ;;
  esac
}

wake_local() {
  WSRC_LBL="${2:-ccMerlin WebUI}"; WWHO_LBL="${3:-Router Admin}"
  WMETH_LBL="WebUI Direct (ether-wake)"; [ "$WSRC_LBL" = "User Portal" ] && WMETH_LBL="Portal Direct (ether-wake)"; [ "$WSRC_LBL" = "Stock ASUS WebUI" ] && WMETH_LBL="Stock ASUS (ether-wake)"
  TMAC_CHK=$(echo "$1" | tr 'a-f' 'A-F')
  if ! is_whitelisted "$TMAC_CHK"; then
    logger -p kern.crit -t VPN_WOL "VPN_WOL: BLOCKED - WebUI wake rejected for $TMAC_CHK (not in saved WoL whitelist)."
    append_hist "Blocked Target" "$TMAC_CHK" "-" "$WSRC_LBL" "$WWHO_LBL" "BLOCKED" "Not Whitelisted"
    collect_wol >/dev/null 2>&1
    return 1
  fi
  TMAC=$(echo "$1" | tr 'a-f' 'A-F')
  [ -z "$TMAC" ] && return 1
  INFO=$(lookup_dev "$TMAC")
  TIP=$(echo "$INFO" | cut -d'|' -f2)
  TNAME=$(echo "$INFO" | cut -d'|' -f3)
  SENT_TS=$(date '+%b %d, %Y %I:%M:%S %p')
  if ! ether-wake -i br0 "$TMAC" >/dev/null 2>&1; then
    append_hist "$TNAME" "$TMAC" "${TIP:--}" "$WSRC_LBL" "$WWHO_LBL" "FAILED" "ether-wake Failed"
    set_last_wake "$TMAC" "Packet Send Failed ($SENT_TS) (FAILED)"
    notify_wol_event "wol" "$TMAC" "$TNAME" "${TIP:-Unassigned}" "$WSRC_LBL" "$WWHO_LBL" "$WMETH_LBL" "FAILED" "Send Error" "$SENT_TS" "Router ether-wake failed to transmit magic packet on br0."
    collect_wol >/dev/null 2>&1; return 1
  fi
  logger -p kern.crit -t VPN_WOL "VPN_WOL: WebUI Wake-on-LAN triggered for $TNAME ($TMAC)..."
  mark_wol_attempt "$TMAC"
  WTOK="$$_$(date +%s)"; set_wol_watch_tok "$TMAC" "$WTOK"
  append_hist "$TNAME" "$TMAC" "${TIP:--}" "$WSRC_LBL" "$WWHO_LBL" "SENT" "Packet Sent (${WSRC_LBL})"
  set_last_wake "$TMAC" "Packet Sent via ${WSRC_LBL} ($(date '+%b %d, %Y %I:%M:%S %p')) (SENT)"
  CC_WOL_FAST=1 collect_wol >/dev/null 2>&1; unset CC_WOL_FAST
  (
    ELAPSED=0; ONLINE=0
          [ -n "$TIP" ] && ip neigh flush to "$TIP" >/dev/null 2>&1
        while [ "$ELAPSED" -lt "${DEV_WOL_WAIT_SEC:-45}" ]; do
            chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
          sleep 3; ELAPSED=$((ELAPSED + 3))
          TIP=$(sync_dhcp_ip "$TMAC" "$TIP")
          if [ -n "$TIP" ] && check_online "$TIP" "${MAC:-$TMAC}"; then ONLINE=1; break; fi
        done
        [ -z "$TIP" ] && ONLINE=2
          chk_wol_watch_tok "${MAC:-$TMAC}" "$WTOK" || exit 0
    if [ "$ONLINE" -eq 1 ]; then
      logger -p kern.crit -t VPN_WOL "VPN_WOL: SUCCESS - $TNAME ($TIP / $TMAC) woke up via WebUI in ~${ELAPSED}s."
          DISP_EL="${ELAPSED}s"; [ "${DEV_WOL_ALREADY_ON_SEC:-5}" -gt 0 ] && [ "$ELAPSED" -le "${DEV_WOL_ALREADY_ON_SEC:-5}" ] && DISP_EL="${ELAPSED}s (Likely Already On)"
      append_hist "$TNAME" "$TMAC" "$TIP" "$WSRC_LBL" "$WWHO_LBL" "SUCCESS" "$DISP_EL"
      set_last_wake "$TMAC" "Woke $(date '+%b %d, %Y %I:%M:%S %p') (${DISP_EL:-${ELAPSED}s}) (SUCCESS)"
      notify_wol_event "wol" "$TMAC" "$TNAME" "$TIP" "$WSRC_LBL" "$WWHO_LBL" "$WMETH_LBL" "SUCCESS" "~${ELAPSED}s" "$SENT_TS" ""
          mark_wol_online "${MAC:-$TMAC}"
    elif [ "$ONLINE" -eq 2 ]; then
      logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - WebUI wake sent for $TNAME ($TMAC), no IP registered after ${DEV_WOL_WAIT_SEC:-45}s."
      append_hist "$TNAME" "$TMAC" "Unassigned" "$WSRC_LBL" "$WWHO_LBL" "FAILED" "No IP / No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
      notify_wol_event "wol" "$TMAC" "$TNAME" "Unassigned" "$WSRC_LBL" "$WWHO_LBL" "$WMETH_LBL" "FAILED" "No IP (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was sent, but no IPv4 DHCP lease or static reservation exists for this MAC to verify boot."
      set_last_wake "$TMAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
      clear_wol_cooldown "$TMAC"
    else
      logger -p kern.crit -t VPN_WOL "VPN_WOL: FAILED - WebUI wake sent for $TNAME ($TIP / $TMAC), did not respond after ${DEV_WOL_WAIT_SEC:-45}s."
      append_hist "$TNAME" "$TMAC" "$TIP" "$WSRC_LBL" "$WWHO_LBL" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)"
      notify_wol_event "wol" "$TMAC" "$TNAME" "$TIP" "$WSRC_LBL" "$WWHO_LBL" "$WMETH_LBL" "FAILED" "No Response (${DEV_WOL_WAIT_SEC:-45}s+)" "$SENT_TS" "Magic packet was broadcast on br0, but host never answered ping or Layer-2 ARP (check PC power/PSU, BIOS Wake-on-PCIe/ErP, or Windows NIC Wake-on-Magic-Packet)."
      set_last_wake "$TMAC" "Wake Timed Out $(date '+%b %d, %Y %I:%M:%S %p') (${DEV_WOL_WAIT_SEC:-45}s+) (FAILED)"
      clear_wol_cooldown "$TMAC"
    fi
    ${ADDON_DIR}/cc-vpn_wol.sh refresh >/dev/null 2>&1
  ) </dev/null >/dev/null 2>&1 &
}

collect_wol() {
  UPD=$(date "+%b %d, %Y %I:%M:%S %p")
  BCAST=$(get_bcast)
  LISTENERS_JSON=""; FIRST_L=1
  for BIP in $(ps w | grep '[U]DP4-RECVFROM:9,bind=' | sed -n 's/.*bind=\([^,]*\).*/\1/p' | sort -u); do
  [ "$BIP" = "0.0.0.0" ] && continue
    LBL="UDP:9"
    case "$BIP" in 192.168.*) LBL="LAN / IPsec" ;; 10.6.*) LBL="WireGuard" ;; 10.8.*) LBL="OpenVPN" ;; esac
    [ $FIRST_L -eq 0 ] && LISTENERS_JSON="${LISTENERS_JSON},"
    FIRST_L=0
    LISTENERS_JSON="${LISTENERS_JSON}{\"ip\":\"$(json_esc "$BIP")\",\"label\":\"$LBL\"}"
  done
  SAVED_JSON=""; FIRST_S=1
  while IFS='|' read -r SMAC SIP SNAME PWOL PMON EWOL EMON; do
    [ -z "$SMAC" ] && continue
    SMAC=$(echo "$SMAC" | tr 'a-f' 'A-F')
    SIP=$(sync_dhcp_ip "$SMAC" "$SIP")
    if [ "$CC_WOL_FAST" = "1" ] && [ -s "$OUT_JSON" ]; then
      ST=$(grep -oE "\"mac\":\"${SMAC}\"[^}]*\"status\":\"[^\"]*\"" "$OUT_JSON" 2>/dev/null | sed -n 's/.*"status":"\([^"]*\)".*/\1/p' | head -n 1)
      [ -z "$ST" ] && ST="OFFLINE"
    else
      ST="OFFLINE"
      if check_online "$SIP"; then
        _am=$(awk -v ip="$SIP" '$1==ip && $4!="00:00:00:00:00:00"{print toupper($4); exit}' /proc/net/arp 2>/dev/null)
        [ "$_am" = "$SMAC" ] && ST="CONNECTED"
      fi
    fi
    LWAKE=$(awk -F'|' -v m="$SMAC" 'toupper($1)==m {print $2; exit}' "$LWAKE_DB" 2>/dev/null)
    [ -z "$LWAKE" ] && LWAKE=$(awk -F'|' -v m="$SMAC" 'toupper($3)==m {if($7=="SENT") lw="Packet Sent via "$5" ("$1") (SENT)"; else if($7=="SUCCESS") lw="Woke "$1" ("$8") (SUCCESS)"; else lw=$7" ("$1")"} END{print lw}' "$HIST_LOG" 2>/dev/null)
    [ $FIRST_S -eq 0 ] && SAVED_JSON="${SAVED_JSON},"
    FIRST_S=0
    SAVED_JSON="${SAVED_JSON}{\"mac\":\"$(json_esc "$SMAC")\",\"ip\":\"$(json_esc "$SIP")\",\"name\":\"$(json_esc "$SNAME")\",\"po_wol\":\"$(json_esc "${PWOL:-0}")\",\"po_mon\":\"$(json_esc "${PMON:-0}")\",\"em_wol\":\"$(json_esc "${EWOL:-0}")\",\"em_mon\":\"$(json_esc "${EMON:-0}")\",\"status\":\"$ST\",\"last_wake\":\"$(json_esc "${LWAKE:-Never}")\"}"
  done < "$DEV_DB"

  KNOWN_JSON=""

  HIST_JSON=""; FIRST_H=1
  if [ -s "$HIST_LOG" ]; then
    awk '{lines[NR]=$0} END{for(i=NR;i>=1;i--) print lines[i]}' "$HIST_LOG" | head -n 50 > /tmp/cc_wol_hist_rev.tmp
    while IFS='|' read -r HTS HNAME HMAC HIP HSRC HPEER HST HELAP; do
      [ -z "$HTS" ] && continue
      [ $FIRST_H -eq 0 ] && HIST_JSON="${HIST_JSON},"
      FIRST_H=0
      HIST_JSON="${HIST_JSON}{\"time\":\"$(json_esc "$HTS")\",\"name\":\"$(json_esc "$HNAME")\",\"mac\":\"$(json_esc "$HMAC")\",\"ip\":\"$(json_esc "$HIP")\",\"source\":\"$(json_esc "$HSRC")\",\"peer\":\"$(json_esc "$HPEER")\",\"status\":\"$(json_esc "$HST")\",\"elapsed\":\"$(json_esc "$HELAP")\"}"
    done < /tmp/cc_wol_hist_rev.tmp
    rm -f /tmp/cc_wol_hist_rev.tmp
  fi

  P_FLAG="false"; [ -f ${ADDON_DIR}/cc_wol_paused ] && P_FLAG="true"
  WD_INT=$(cat ${ADDON_DIR}/cc_wol_interval 2>/dev/null | tr -cd '0-9')
  case "$WD_INT" in 5|15|30|60|120) ;; *) WD_INT=15 ;; esac
  PL_INT=$(cat ${ADDON_DIR}/cc_wol_poll_interval 2>/dev/null | tr -cd '0-9.')
  case "$PL_INT" in 0|[1-9]*|[0-9]*.[0-9]*) ;; *) PL_INT=10 ;; esac
  printf '{"paused":%s,"wd_interval":%s,"poll_interval":%s,"updated":"%s","broadcast":"%s","listeners":[%s],"saved":[%s],"known":[%s],"history":[%s]}\n' \
    "$P_FLAG" "$WD_INT" "$PL_INT" "$(json_esc "$UPD")" "$(json_esc "$BCAST")" "$LISTENERS_JSON" "$SAVED_JSON" "$KNOWN_JSON" "$HIST_JSON" > "$OUT_JSON.tmp"
  mv -f "${OUT_JSON}.tmp" "$OUT_JSON"
}

check_saved_fast() {
  CC_WOL_QUICK=1
  TMP_P="/tmp/cc_wol_p_$$"
  mkdir -p "$TMP_P"
  while IFS='|' read -r SMAC SIP SNAME; do
    [ -z "$SMAC" ] && continue
    SMAC=$(echo "$SMAC" | tr 'a-f' 'A-F')
    SIP=$(sync_dhcp_ip "$SMAC" "$SIP")
    (
      ST="OFFLINE"
      if [ -n "$SIP" ]; then
        if ping -c 1 -W 1 "$SIP" >/dev/null 2>&1; then
          _am=$(awk -v ip="$SIP" '$1==ip && $4!="00:00:00:00:00:00"{print toupper($4); exit}' /proc/net/arp 2>/dev/null)
          if [ "$_am" = "$SMAC" ]; then ST="CONNECTED"; else awk -F'|' -v OFS='|' -v m="$SMAC" '{if(toupper($1)==m) $2=""; print}' "$DEV_DB" > "${DEV_DB}.tmp" && mv -f "${DEV_DB}.tmp" "$DEV_DB"; fi
        else
          ARP_B=$(which arping 2>/dev/null)
          [ -n "$ARP_B" ] && "$ARP_B" -c 1 -w 1 -I br0 "$SIP" >/dev/null 2>&1 && ST="CONNECTED"
        fi
      fi
      printf '%s' "$ST" > "${TMP_P}/${SMAC}"
    ) &
  done < "$DEV_DB"
  wait
  SJ=""; F=1
  while IFS='|' read -r SMAC SIP SNAME; do
    [ -z "$SMAC" ] && continue
    SMAC=$(echo "$SMAC" | tr 'a-f' 'A-F')
    ST="OFFLINE"; [ -f "${TMP_P}/${SMAC}" ] && ST=$(cat "${TMP_P}/${SMAC}")
    [ $F -eq 0 ] && SJ="${SJ},"
    F=0
    SJ="${SJ}{\"mac\":\"$(json_esc "$SMAC")\",\"status\":\"$ST\"}"
  done < "$DEV_DB"
  rm -rf "$TMP_P"
  LISTENERS_JSON=""; FIRST_L=1
  for BIP in $(ps w | grep '[U]DP4-RECVFROM:9,bind=' | sed -n 's/.*bind=\([^,]*\).*/\1/p' | sort -u); do
  [ "$BIP" = "0.0.0.0" ] && continue
    LBL="UDP:9"
    case "$BIP" in 192.168.*) LBL="LAN / IPsec" ;; 10.6.*) LBL="WireGuard" ;; 10.8.*) LBL="OpenVPN" ;; esac
    [ $FIRST_L -eq 0 ] && LISTENERS_JSON="${LISTENERS_JSON},"
    FIRST_L=0
    LISTENERS_JSON="${LISTENERS_JSON}{\"ip\":\"$(json_esc "$BIP")\",\"label\":\"$LBL\"}"
  done
  P_FLAG="false"; [ -f ${ADDON_DIR}/cc_wol_paused ] && P_FLAG="true"
  WD_INT=$(cat ${ADDON_DIR}/cc_wol_interval 2>/dev/null | tr -cd '0-9')
  printf '{"ts":%s,"paused":%s,"statuses":[%s],"listeners":[%s]}\n' "$(date +%s)" "$P_FLAG" "$SJ" "$LISTENERS_JSON" > /www/user/cc_vpn_wol_status.json.tmp
  mv -f /www/user/cc_vpn_wol_status.json.tmp /www/user/cc_vpn_wol_status.json
  check_pc_monitor_passive >/dev/null 2>&1 &
  unset CC_WOL_QUICK
}

case "$1" in
  portal_wake) wake_local "$2" "User Portal" "$3"; exit 0 ;;
  status) check_saved_fast ;;
  watchdog) run_watchdog ;;
  packet) handle_packet "$2" ;;
  wake) wake_local "$2" ;;
  add)
    AMAC=$(printf '%s' "$2" | cut -d'|' -f1 | tr 'a-f' 'A-F')
    AIP=$(printf '%s' "$2" | cut -d'|' -f2)
    ANAME=$(printf '%s' "$2" | cut -d'|' -f3)
    [ -z "$AIP" ] && AIP=$(discover_ip_by_mac "$AMAC")
    if [ -n "$AMAC" ]; then
      awk -F'|' -v m="$AMAC" 'toupper($1)!=m' "$DEV_DB" > "${DEV_DB}.tmp" 2>/dev/null
      OPW=$(awk -F'|' -v m="$AMAC" 'toupper($1)==m{print $4;exit}' "$DEV_DB" 2>/dev/null)
      OPM=$(awk -F'|' -v m="$AMAC" 'toupper($1)==m{print $5;exit}' "$DEV_DB" 2>/dev/null)
      OEW=$(awk -F'|' -v m="$AMAC" 'toupper($1)==m{print $6;exit}' "$DEV_DB" 2>/dev/null)
      OEM=$(awk -F'|' -v m="$AMAC" 'toupper($1)==m{print $7;exit}' "$DEV_DB" 2>/dev/null)
      printf '%s|%s|%s|%s|%s|%s|%s\n' "$AMAC" "$AIP" "${ANAME:-PC}" "${OPW:-0}" "${OPM:-0}" "${OEW:-0}" "${OEM:-0}" >> "${DEV_DB}.tmp"
      mv -f "${DEV_DB}.tmp" "$DEV_DB"
      check_saved_fast
      collect_wol
    fi ;;
  del)
    DMAC=$(echo "$2" | tr 'a-f' 'A-F')
    if [ -n "$DMAC" ]; then
      awk -F'|' -v m="$DMAC" 'toupper($1)!=m' "$DEV_DB" > "${DEV_DB}.tmp" 2>/dev/null
      mv -f "${DEV_DB}.tmp" "$DEV_DB"; collect_wol
    fi ;;
  clear_history) : > "$HIST_LOG"; CC_WOL_FAST=1 collect_wol; unset CC_WOL_FAST ;;
  refresh|"") run_watchdog; collect_wol ;;
  mon_check) check_pc_monitor_passive ;;
  set_em)
    printf '%s\n' "$2" | tr ';' '\n' | while IFS='|' read -r PMAC EWOL EMON; do
      [ -z "$PMAC" ] && continue; PMAC=$(echo "$PMAC" | tr 'a-f' 'A-F')
      EWOL=$(printf '%s' "$EWOL" | tr -cd 'A-Za-z0-9,_'); [ -z "$EWOL" ] && EWOL="0"
      EMON=$(printf '%s' "$EMON" | tr -cd 'A-Za-z0-9,_'); [ -z "$EMON" ] && EMON="0"
      awk -F'|' -v OFS='|' -v m="$PMAC" -v w="$EWOL" -v n="$EMON" '{if(toupper($1)==m){$6=w;$7=n} print}' "$DEV_DB" > "${DEV_DB}.tmp" && mv -f "${DEV_DB}.tmp" "$DEV_DB"
    done
    CC_WOL_FAST=1 collect_wol; unset CC_WOL_FAST ;;
  set_po)
    printf '%s\n' "$2" | tr ';' '\n' | while IFS='|' read -r PMAC PWOL PMON; do
      [ -z "$PMAC" ] && continue; PMAC=$(echo "$PMAC" | tr 'a-f' 'A-F')
      PWOL=$(printf '%s' "$PWOL" | tr -cd 'A-Za-z0-9,_'); [ -z "$PWOL" ] && PWOL="0"
      PMON=$(printf '%s' "$PMON" | tr -cd 'A-Za-z0-9,_'); [ -z "$PMON" ] && PMON="0"
      awk -F'|' -v OFS='|' -v m="$PMAC" -v w="$PWOL" -v n="$PMON" '{if(toupper($1)==m){$4=w;$5=n} print}' "$DEV_DB" > "${DEV_DB}.tmp" && mv -f "${DEV_DB}.tmp" "$DEV_DB"
    done
    CC_WOL_FAST=1 collect_wol; unset CC_WOL_FAST ;;
  stock_wol)
    WM=$(grep -oE "([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}" /tmp/script_webs_page.sh 2>/dev/null | head -n1 | tr "a-f" "A-F")
    [ -z "$WM" ] && WM=$(nvram get wol_mac 2>/dev/null | tr "a-f" "A-F")
    [ -n "$WM" ] && { wake_local "$WM" "Stock ASUS WebUI" "Router Admin"; collect_wol; } ;;
  service_event)
    ACT="${3#start_}"
    case "$ACT" in
    cc_w_watchdog) rm -f ${ADDON_DIR}/cc_wol_paused; run_watchdog; check_saved_fast; collect_wol ;;
    cc_w_pause) touch ${ADDON_DIR}/cc_wol_paused; check_saved_fast; collect_wol ;;
    cc_w_refresh) check_saved_fast; collect_wol ;;
    cc_w_poll_*) NEW_P=$(echo "$ACT" | sed 's/^cc_w_poll_//' | tr -cd '0-9.'); [ -n "$NEW_P" ] && echo "$NEW_P" > ${ADDON_DIR}/cc_wol_poll_interval; collect_wol ;;
    cc_w_interval_*) NEW_I=$(echo "$ACT" | sed 's/^cc_w_interval_//' | tr -cd '0-9'); case "$NEW_I" in 5|15|30|60|120) echo "$NEW_I" > ${ADDON_DIR}/cc_wol_interval; [ ! -f ${ADDON_DIR}/cc_wol_paused ] && run_watchdog; check_saved_fast; collect_wol ;; esac ;;
      cc_w_status) check_saved_fast ;;
      cc_w_stock_*) MAC=$(echo "${ACT#cc_w_stock_}" | sed "s/\(..\)\(..\)\(..\)\(..\)\(..\)\(..\)/\1:\2:\3:\4:\5:\6/"); wake_local "$MAC" "Stock ASUS WebUI" "Router Admin"; collect_wol ;;
      cc_w_wake_*) MAC=$(echo "${ACT#cc_w_wake_}" | sed 's/\(..\)\(..\)\(..\)\(..\)\(..\)\(..\)/\1:\2:\3:\4:\5:\6/'); wake_local "$MAC"; collect_wol ;;
      cc_w_del_*) MAC=$(echo "${ACT#cc_w_del_}" | sed 's/\(..\)\(..\)\(..\)\(..\)\(..\)\(..\)/\1:\2:\3:\4:\5:\6/'); "$0" del "$MAC" ;;
      cc_w_clear) "$0" clear_history ;;
      cc_w_add_*) HEX_A=$(printf '%s' "${ACT#cc_w_add_}" | tr -cd '0-9A-Fa-f'); RAW_ADD=$(printf '%s' "$HEX_A" | sed 's/../\\x&/g' | xargs -0 printf '%b'); "$0" add "$RAW_ADD" ;;
    cc_w_order_*)
      ORD_RAW="${ACT#cc_w_order_}"
      if [ -s "$DEV_DB" ] && [ -n "$ORD_RAW" ]; then
        TMP_ORD="${DEV_DB}.ord"
        : > "$TMP_ORD"
        for HM in $(echo "$ORD_RAW" | tr '_' ' '); do
          FM=$(echo "$HM" | sed 's/\(..\)\(..\)\(..\)\(..\)\(..\)\(..\)/\1:\2:\3:\4:\5:\6/' | tr 'a-f' 'A-F')
          awk -F'|' -v m="$FM" 'toupper($1)==m {print; exit}' "$DEV_DB" >> "$TMP_ORD"
        done
        awk -F'|' 'NR==FNR{seen[toupper($1)]=1; next} !seen[toupper($1)]{print}' "$TMP_ORD" "$DEV_DB" >> "$TMP_ORD"
        [ -s "$TMP_ORD" ] && mv -f "$TMP_ORD" "$DEV_DB"
        collect_wol
      fi
      ;;
    esac ;;
esac
