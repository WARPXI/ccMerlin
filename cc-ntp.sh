#!/bin/sh
export PATH="/opt/bin:/opt/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
# ccMerlin - Dynamic Dual-Stack Guest / IoT / VPN NTP Relay (UDP:123)

ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
CONF_FILE="$ADDON_DIR/cc.conf"
STATUS_OUT="/www/user/cc_ntp_status.json"
DIAG_OUT="/www/user/cc_ntp_diag.json"

[ -f "$CONF_FILE" ] && . "$CONF_FILE"
MOD_NTP="${MOD_NTP:-0}"

json_esc() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\r\n'
}

json_esc_ml() {
  printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g' | awk '{printf "%s%s", (NR>1?"\\n":""), $0}'
}

write_status() {
  NOW_S=$(date '+%b %d, %Y %I:%M:%S %p')
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  NTP_ON=$(nvram get ntpd_enable 2>/dev/null)
  REDIR_ON=$(nvram get ntpd_server_redir 2>/dev/null)
  IPV6_SVC=$(nvram get ipv6_service 2>/dev/null)
  NTP_PAUSED="false"; [ -f "$ADDON_DIR/cc_ntp_paused" ] && NTP_PAUSED="true"
  V4_CNT=$(ps w | awk '/[s]ocat/ && !/\/bin\/sh/ && /UDP4-LISTEN:123,/ {match($0,/bind=[^,]+/); b=substr($0,RSTART,RLENGTH); if(!seen4[b]++){c++}} END{print c+0}')
  V6_CNT=$(ps w | awk '/[s]ocat/ && !/\/bin\/sh/ && /UDP6-LISTEN:123,/ {match($0,/bind=[^,]+/); b=substr($0,RSTART,RLENGTH); if(!seen6[b]++){c++}} END{print c+0}')
  RELAYS=""
  FIRST=1
  OLD_IFS="$IFS"; IFS='
'
  SEEN_B="|"
  for LINE in $(ps w | awk '/[s]ocat/ && !/\/bin\/sh/ && /UDP[46]-LISTEN:123,/ {print $0}'); do
    PROTO="IPv4"; echo "$LINE" | grep -q "UDP6-LISTEN" && PROTO="IPv6"
    BIND=$(echo "$LINE" | sed -n 's/.*LISTEN:123,bind=\([^,]*\).*/\1/p')
    [ -z "$BIND" ] && continue
    case "$SEEN_B" in *"|${PROTO}:${BIND}|"*) continue ;; esac; SEEN_B="${SEEN_B}${PROTO}:${BIND}|"
    [ "$FIRST" -eq 0 ] && RELAYS="${RELAYS},"
    FIRST=0
    RELAYS="${RELAYS}{\"proto\":\"${PROTO}\",\"bind\":\"$(json_esc "$BIND")\",\"target\":\"$(json_esc "${LAN_IP}:123")\"}"
  done
  IFS="$OLD_IFS"
  printf '{"updated":"%s","enabled":%s,"paused":%s,"lan_ip":"%s","ntpd_enable":%s,"ntpd_redir":%s,"ipv6":"%s","v4_count":%s,"v6_count":%s,"relays":[%s]}\n' \
    "$(json_esc "$NOW_S")" "${MOD_NTP:-1}" "$NTP_PAUSED" "$(json_esc "$LAN_IP")" "${NTP_ON:-0}" "${REDIR_ON:-0}" "$(json_esc "${IPV6_SVC:-disabled}")" "$V4_CNT" "$V6_CNT" "$RELAYS" > "${STATUS_OUT}.tmp.$$" && mv -f "${STATUS_OUT}.tmp.$$" "$STATUS_OUT"
}

stop_relays() {
  iptables -t nat -D PREROUTING -i br+ -p udp --dport 123 -j REDIRECT --to-ports 123 2>/dev/null
  PIDS=$(ps w | awk '/[s]ocat/ && !/\/bin\/sh/ && /UDP[46]-LISTEN:123,/ {print $1}')
  PCNT=$(echo "$PIDS" | wc -w)
  if [ -n "$PIDS" ]; then
    kill $PIDS 2>/dev/null
    if [ "$1" = "disable" ]; then
      logger -t ccMerlin_NTP "Disabled dynamic NTP relay (terminated ${PCNT} active UDP:123 listener(s))"
    else
      logger -t ccMerlin_NTP "Stopped dynamic NTP relay (terminated ${PCNT} active UDP:123 listener(s))"
    fi
  elif [ "$1" = "disable" ]; then
    logger -t ccMerlin_NTP "Disabled dynamic NTP relay (0 active listeners)"
  fi
  write_status
}

start_relays() {
  exec 9>/tmp/cc_ntp.fd
  flock -n 9 || { write_status; return 0; }
  if [ "$(nvram get ntpd_enable 2>/dev/null)" = "1" ] && [ "$(nvram get ntpd_server_redir 2>/dev/null)" = "1" ]; then
    iptables -t nat -C PREROUTING -i br+ -p udp --dport 123 -j REDIRECT --to-ports 123 2>/dev/null || iptables -t nat -I PREROUTING 1 -i br+ -p udp --dport 123 -j REDIRECT --to-ports 123 2>/dev/null
  fi
  if [ "$MOD_NTP" != "1" ] || [ -f "$ADDON_DIR/cc_ntp_paused" ]; then
    stop_relays
    return 0
  fi
  if [ "$(nvram get ntpd_enable 2>/dev/null)" != "1" ]; then
    write_status
    return 0
  fi
  which socat >/dev/null 2>&1 || { write_status; return 1; }
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  [ -z "$LAN_IP" ] && return 1

  GUEST_V4=$(ip -4 addr show 2>/dev/null | awk '/inet / && ($NF ~ /^br[1-9]/ || $NF ~ /^tun2[2-9]/) {sub(/\/.*/,"",$2); print $2}')
  for GIP in $GUEST_V4; do
    [ "$GIP" = "$LAN_IP" ] && continue
    if ! ps w | grep -q "[U]DP4-LISTEN:123,bind=${GIP},"; then
      socat -T 5 "UDP4-LISTEN:123,bind=${GIP},reuseaddr,fork" "UDP4:${LAN_IP}:123" </dev/null >/dev/null 2>&1 9>&- &
      logger -t ccMerlin_NTP "Started dynamic IPv4 NTP relay on ${GIP}:123 -> ${LAN_IP}:123"
    fi
  done

  if [ "$(nvram get ipv6_service 2>/dev/null)" != "disabled" ]; then
    GUEST_V6=$(ip -6 addr show scope global 2>/dev/null | awk '/inet6 / && ($NF ~ /^br[1-9]/ || $NF ~ /^tun2[2-9]/) {sub(/\/.*/,"",$2); print $2}')
    for GIP6 in $GUEST_V6; do
      if ! ps w | grep -q "[U]DP6-LISTEN:123,bind=\[${GIP6}\],"; then
        socat -T 5 "UDP6-LISTEN:123,bind=[${GIP6}],reuseaddr,fork" "UDP4:${LAN_IP}:123" </dev/null >/dev/null 2>&1 9>&- &
        logger -t ccMerlin_NTP "Started dynamic IPv6 NTP relay on [${GIP6}]:123 -> ${LAN_IP}:123"
      fi
    done
  fi
  sleep 1
  write_status
}

run_ntp_diag() {
  RID=$(echo "$1" | tr -cd 'A-Za-z0-9')
  [ -z "$RID" ] && RID="n$(date +%s)"
  NOW_D=$(date '+%b %d, %Y %I:%M:%S %p')
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  NTP_ON=$(nvram get ntpd_enable 2>/dev/null)
  REDIR_ON=$(nvram get ntpd_server_redir 2>/dev/null)
  NTP_SRV="$(nvram get ntp_server0 2>/dev/null) $(nvram get ntp_server1 2>/dev/null)"
  NTP_PID=$(ps w | awk '/[n]tpd|[c]hronyd/ && !/ntpmerlin/ && !/cc_ntp/ && !/awk/ {print $1; exit}')
  [ -z "$NTP_PID" ] && NTP_PID=$(netstat -ulnp 2>/dev/null | awk '/:123 / {sub(/\/.*/,"",$NF); print $NF; exit}')
  PROCS=$(ps w | awk '/[s]ocat/ && /UDP[46]-LISTEN:123,/ {print $0}')
  PCNT=$(printf '%s\n' "$PROCS" | awk 'NF>0{c++} END{print c+0}')
  IFACES=$(ip -4 addr show 2>/dev/null | awk '/inet / && ($NF ~ /^br[1-9]/ || $NF ~ /^tun2[2-9]/) {print $NF ": " $2}')
  NAT_R=$(iptables -t nat -S PREROUTING 2>/dev/null | grep -E 'dport 123|CC_NTP')
  SYSLOG_SRC="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && SYSLOG_SRC="/opt/var/log/messages"
  LOGS=$(ntp_log_tail "$SYSLOG_SRC" | grep -iE "ccMerlin_NTP|SocatWatchdog|ntpd" 2>/dev/null | tail -n 8)

  VERDICT="HEALTHY"
  if [ "$MOD_NTP" != "1" ] || [ -f "$ADDON_DIR/cc_ntp_paused" ]; then
    VERDICT="WARN"
    SUMMARY="Dynamic Guest/IoT NTP relay is currently disabled (${PCNT} active UDP:123 listeners). Click NTP Relay: Disabled above to re-enable."
  elif [ "$NTP_ON" != "1" ] || [ -z "$NTP_PID" ]; then
    VERDICT="WARN"
    SUMMARY="Router local NTP server (ntpd) is disabled or stopped. Enable 'Enable local NTP server' under Administration -> System."
  elif [ "$PCNT" -eq 0 ] && [ -n "$IFACES" ]; then
    VERDICT="WARN"
    SUMMARY="Isolated Guest/IoT bridges were detected, but 0 UDP:123 socat relays are bound. Click Sync Relays to bind them."
  elif [ "$PCNT" -eq 0 ]; then
    VERDICT="HEALTHY"
    SUMMARY="Local ntpd (PID ${NTP_PID}) is active. No secondary Guest/IoT VLAN bridges (br1+) are currently active requiring UDP:123 relay."
  else
    VERDICT="HEALTHY"
    SUMMARY="Dual-stack NTP relay is active with ${PCNT} bound UDP:123 listener(s) forwarding isolated Guest/IoT time requests to ${LAN_IP}:123."
  fi

  B1_T="Local Router ntpd Engine"
  B1_V="ntpd PID: ${NTP_PID:-STOPPED} | Local Server: $([ "$NTP_ON" = "1" ] && echo Enabled || echo Disabled) | Intercept: $([ "$REDIR_ON" = "1" ] && echo On || echo Off)"
  B2_T="Upstream Time Servers & Relays"
  B2_V="Active Relays: ${PCNT} | Upstream: ${NTP_SRV:-pool.ntp.org}"
  DETAIL=$(printf '--- Active UDP:123 socat Relay Listeners ---\n%s\n\n--- Detected Guest / IoT / Secondary VPN Interfaces ---\n%s\n\n--- NAT Port 123 Rules ---\n%s' \
    "${PROCS:-None bound}" "${IFACES:-None active (only primary br0 detected)}" "${NAT_R:-None}")

  printf '{"req":"%s","checked":"%s","verdict":"%s","summary":"%s","b1_t":"%s","b1_v":"%s","b2_t":"%s","b2_v":"%s","detail":"%s","logs":"%s"}\n' \
    "$(json_esc "$RID")" "$(json_esc "$NOW_D")" "$VERDICT" "$(json_esc "$SUMMARY")" \
    "$(json_esc "$B1_T")" "$(json_esc "$B1_V")" "$(json_esc "$B2_T")" "$(json_esc "$B2_V")" \
    "$(json_esc_ml "$DETAIL")" "$(json_esc_ml "$LOGS")" > "${DIAG_OUT}.tmp.$$" && mv -f "${DIAG_OUT}.tmp.$$" "$DIAG_OUT"
}

ntp_log_tail() {
  SRC="$1"; CF="/tmp/cc_logcut_ntp"
  [ -f "$SRC" ] || return 0
  TOT=$(wc -l < "$SRC" 2>/dev/null || echo 0)
  CUT=0; [ -f "$CF" ] && CUT=$(cat "$CF" 2>/dev/null || echo 0)
  [ "$CUT" -gt "$TOT" ] 2>/dev/null && CUT=0
  tail -n +"$((CUT + 1))" "$SRC" 2>/dev/null
}
clear_ntp_log() {
  SYSLOG_SRC="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && SYSLOG_SRC="/opt/var/log/messages"
  wc -l < "$SYSLOG_SRC" > /tmp/cc_logcut_ntp 2>/dev/null
  run_ntp_diag "$1"
}
set_ntp_mod() {
  rm -f "$ADDON_DIR/cc_ntp_paused"
  VAL="$1"; [ "$VAL" != "1" ] && VAL="0"
  touch "$CONF_FILE"; sed -i '/^MOD_NTP=/d' "$CONF_FILE"
  printf 'MOD_NTP="%s"\n' "$VAL" >> "$CONF_FILE"
  MOD_NTP="$VAL"
  if [ "$VAL" = "1" ]; then
    logger -t ccMerlin_NTP "Enabled dynamic NTP relay module"
    start_relays
  else
    stop_relays disable
  fi
}
case "$1" in
  stop) stop_relays ;;
  status) write_status ;;
  diag) run_ntp_diag "$2" ;;
  service_event|event)
    RAW_EV="$3"; [ -z "$RAW_EV" ] && RAW_EV="$2"; EV=$(echo "$RAW_EV" | sed 's/^start_//')
    case "$EV" in
      cc_ntp_sync) start_relays ;;
      cc_ntp_watchdog) rm -f "$ADDON_DIR/cc_ntp_paused"; start_relays ;;
      cc_ntp_pause) touch "$ADDON_DIR/cc_ntp_paused"; stop_relays ;;
      cc_ntp_tog_*) set_ntp_mod "${EV#cc_ntp_tog_}" ;;
      cc_ntp_diag_*) run_ntp_diag "${EV#cc_ntp_diag_}" ;;
      cc_ntp_clear_*) clear_ntp_log "${EV#cc_ntp_clear_}" ;;
    esac
    ;;
  start|watchdog|refresh|"") start_relays ;;
esac
