#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.0"
# ccMerlin - Dynamic Time Scheduling Session Flusher & Monitor

ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
CONF_FILE="$ADDON_DIR/cc.conf"
DATA_JSON="/www/user/cc_timesched_data.json"
LOG_FILE="$ADDON_DIR/cc_timesched.log"
STATE_FILE="/tmp/cc_timesched_state.db"
NOTIFY_DB="$ADDON_DIR/cc_timesched_notify.db"; [ -f "$NOTIFY_DB" ] || touch "$NOTIFY_DB"
GRANTS_DB="$ADDON_DIR/cc_timesched_grants.db"; [ -f "$GRANTS_DB" ] || touch "$GRANTS_DB"
LOCK_DIR="/tmp/cc_timesched.lock"

[ -f "$CONF_FILE" ] && . "$CONF_FILE"
TS_ENABLED="${TS_ENABLED:-1}"
TS_LINK_INJECT="${TS_LINK_INJECT:-1}"

log_ts() {
  STAMP=$(date '+%Y-%m-%d %H:%M:%S')
  printf '%s | %s\n' "$STAMP" "$1" >> "$LOG_FILE"
  if [ -f "$LOG_FILE" ]; then
    LINES=$(wc -l < "$LOG_FILE" 2>/dev/null)
    [ "${LINES:-0}" -gt 250 ] && tail -n 200 "$LOG_FILE" > "${LOG_FILE}.tmp" && mv -f "${LOG_FILE}.tmp" "$LOG_FILE"
  fi
}

json_esc() { cc_json_esc "$1"; }

eval_daytime_v2() {
  awk -v raw="$1" -v dow="$(date +%w)" -v hm="$(date +%H%M)" 'BEGIN {
    now_m = int(substr(hm,1,2)) * 60 + int(substr(hm,3,2))
    blocked = 0; human = ""
    n = split(raw, arr, "<")
    for (i = 1; i <= n; i++) {
      r = arr[i]; if (length(r) < 10 || substr(r,1,1) != "W") continue
      eh = substr(r, length(r)-3, 4)
      sh = substr(r, length(r)-7, 4)
      hdr = substr(r, 2, length(r)-9)
      hexstr = substr(hdr, length(hdr)-1, 2)
      mask = 0
      for (k = 1; k <= length(hexstr); k++) {
        c = toupper(substr(hexstr, k, 1))
        v = index("0123456789ABCDEF", c) - 1
        if (v >= 0) mask = mask * 16 + v
      }
      if (mask == 127) dl = "Daily"
      else if (mask == 31 || mask == 62) dl = "Mon-Fri"
      else if (mask == 65 || mask == 96) dl = "Weekend"
      else {
        dl = ""; split("Sun,Mon,Tue,Wed,Thu,Fri,Sat", dn, ",")
        for (d = 0; d < 7; d++) {
          bit = int(mask / (2^d)) % 2
          if (bit == 1) dl = (dl == "" ? dn[d+1] : dl "/" dn[d+1])
        }
        if (dl == "") dl = "Scheduled"
      }
      sh_h = int(substr(sh,1,2)); sh_m = substr(sh,3,2); sh_ap = (sh_h >= 12 ? "PM" : "AM"); sh_h12 = sh_h % 12; if (sh_h12 == 0) sh_h12 = 12
      eh_h = int(substr(eh,1,2)); eh_m = substr(eh,3,2); eh_ap = (eh_h >= 12 ? "PM" : "AM"); eh_h12 = eh_h % 12; if (eh_h12 == 0) eh_h12 = 12
      t_str = dl " • " sh_h12 ":" sh_m " " sh_ap " – " eh_h12 ":" eh_m " " eh_ap
      human = (human == "" ? t_str : human ", " t_str)
      sm = int(substr(sh,1,2)) * 60 + int(substr(sh,3,2))
      em = int(substr(eh,1,2)) * 60 + int(substr(eh,3,2))
      td_bit = int(mask / (2^dow)) % 2
      yd_bit = int(mask / (2^((dow + 6) % 7))) % 2
      if (sm < em) { if (td_bit == 1 && now_m >= sm && now_m < em) blocked = 1 }
      else if (sm > em) {
        if (now_m >= sm && td_bit == 1) blocked = 1
        else if (now_m < em && yd_bit == 1) blocked = 1
      }
    }
    if (human == "") human = "No window set"
    printf "%d|%s", blocked, human
  }'
}

flush_device_flows() {
  TARGET_MAC=$(printf '%s' "$1" | tr 'a-f' 'A-F')
  FLUSH_CNT=0
  IPS=$( {
    ip neigh show 2>/dev/null | awk -v m="$TARGET_MAC" 'toupper($0) ~ m {print $1}'
    awk -v m="$TARGET_MAC" 'toupper($2) == m {print $3}' /var/lib/misc/dnsmasq.leases 2>/dev/null
  } | sort -u )
  if which conntrack >/dev/null 2>&1; then
    for IP in $IPS; do
      [ -z "$IP" ] && continue
      case "$IP" in
        *:*) C1=$(conntrack -f ipv6 -D -s "$IP" 2>/dev/null | wc -l); C2=$(conntrack -f ipv6 -D -d "$IP" 2>/dev/null | wc -l) ;;
        *) C1=$(conntrack -D -s "$IP" 2>/dev/null | wc -l); C2=$(conntrack -D -d "$IP" 2>/dev/null | wc -l) ;;
      esac
      FLUSH_CNT=$(( FLUSH_CNT + ${C1:-0} + ${C2:-0} ))
    done
  fi
  if which fcctl >/dev/null 2>&1; then fcctl flush --mac "$TARGET_MAC" >/dev/null 2>&1
  elif which fc >/dev/null 2>&1; then fc flush --mac "$TARGET_MAC" >/dev/null 2>&1; fi
  printf '%s' "$FLUSH_CNT"
}

sync_and_enforce() {
  FORCE_MAC=$(printf '%s' "$1" | tr 'a-f' 'A-F')
  exec 9>/tmp/cc_timesched.fd
  flock -n 9 || return 0

  M_ALL=$(nvram get MULTIFILTER_ALL 2>/dev/null); [ -z "$M_ALL" ] && M_ALL="0"
  M_EN=$(nvram get MULTIFILTER_ENABLE 2>/dev/null)
  M_MAC=$(nvram get MULTIFILTER_MAC 2>/dev/null)
  M_NAME=$(nvram get MULTIFILTER_DEVICENAME 2>/dev/null)
  M_TIME=$(nvram get MULTIFILTER_MACFILTER_DAYTIME_V2 2>/dev/null)
  [ -z "$M_TIME" ] && M_TIME=$(nvram get MULTIFILTER_MACFILTER_DAYTIME 2>/dev/null)
  PCTRL_RULES=$(iptables -S PControls 2>/dev/null)
  ASSOC_MACS=$(
    for p in /sys/class/net/eth* /sys/class/net/wl*; do
      [ -e "$p" ] || continue
      wl -i "${p##*/}" assoclist 2>/dev/null | awk '{print toupper($2)}'
    done
    [ -f /jffs/addons/command-center/cc.conf ] && . /jffs/addons/command-center/cc.conf
    SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
    SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
    SAT_PORT="${SEC_PORT:-22}"
    [ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
    if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
      TO_S=""; command -v timeout >/dev/null 2>&1 && TO_S="timeout 4"
      for sip in $SAT_IPS; do
        HOME=/tmp/home/root DROPBEAR_PASSWORD="" $TO_S dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sip}" 'for p in /sys/class/net/eth* /sys/class/net/wl*; do [ -e "$p" ] && wl -i "${p##*/}" assoclist 2>/dev/null; done' </dev/null 2>/dev/null | awk '{print toupper($2)}'
      done
    fi
    brctl showmacs br0 2>/dev/null | awk '$3=="no"{print toupper($2)}'
    ip neigh show 2>/dev/null | awk '($NF ~ /^(REACHABLE|DELAY|PROBE)$/) && $5 ~ /:/ {print toupper($5)}'
  )

  touch "$STATE_FILE"; NEW_STATE="/tmp/cc_ts_state_new.$$"; : > "$NEW_STATE"
  TOTAL_CNT=0; BLOCKED_CNT=0; ALLOWED_CNT=0; DISABLED_CNT=0; JSON_ITEMS=""

  PARSED=$(awk -v en="$M_EN" -v mac="$M_MAC" -v nm="$M_NAME" -v tm="$M_TIME" '
  BEGIN {
    split(en, a_en, ">"); n_mac = split(mac, a_mac, ">"); split(nm, a_nm, ">"); split(tm, a_tm, ">")
    for (i = 1; i <= n_mac; i++) if (a_mac[i] != "") print a_en[i] "\t" toupper(a_mac[i]) "\t" a_nm[i] "\t" a_tm[i]
  }')

  OLD_IFS="$IFS"; IFS='
'
  for LINE in $PARSED; do
    [ -z "$LINE" ] && continue
    DEV_EN=$(printf '%s' "$LINE" | cut -f1); [ -z "$DEV_EN" ] && DEV_EN="0"
    DEV_MAC=$(printf '%s' "$LINE" | cut -f2)
    DEV_NAME=$(printf '%s' "$LINE" | cut -f3); [ -z "$DEV_NAME" ] && DEV_NAME="$DEV_MAC"
    DEV_SCHED=$(printf '%s' "$LINE" | cut -f4)
    TOTAL_CNT=$(( TOTAL_CNT + 1 ))

    TAG_NAME=$(awk -F'|' -v m="$DEV_MAC" 'toupper($1)==m && $3!="" {print $3; exit}' "$ADDON_DIR/device_tags.db" 2>/dev/null)
    [ -n "$TAG_NAME" ] && DEV_NAME="$TAG_NAME"

    DEV_IP=$(ip neigh show 2>/dev/null | awk -v m="$DEV_MAC" 'toupper($0) ~ m && $1 !~ /:/ {print $1; exit}')
    [ -z "$DEV_IP" ] && DEV_IP=$(awk -v m="$DEV_MAC" 'toupper($2)==m {print $3; exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
    [ -z "$DEV_IP" ] && DEV_IP="Offline / No IP"
    IS_ONLINE="false"
    if printf '%s\n' "$ASSOC_MACS" | grep -Fxq "$DEV_MAC"; then
      IS_ONLINE="true"
    elif [ -n "$DEV_IP" ] && [ "$DEV_IP" != "Offline / No IP" ]; then
      if ping -c 1 -W 1 "$DEV_IP" >/dev/null 2>&1 || ip neigh show "$DEV_IP" 2>/dev/null | grep -qE 'REACHABLE|DELAY|PROBE'; then
        IS_ONLINE="true"
      fi
    fi

    EVAL_RES=$(eval_daytime_v2 "$DEV_SCHED")
    IN_BLOCK_WIN="${EVAL_RES%%|*}"; SCHED_HUMAN="${EVAL_RES#*|}"

    NOW_G=$(date +%s)
    G_EXP=$(awk -F'|' -v m="$DEV_MAC" 'toupper($1)==m{print $2+0;exit}' "$GRANTS_DB" 2>/dev/null)
    GRANT_REM=""
    if [ "${G_EXP:-0}" -gt "$NOW_G" ]; then
      REM_M=$(( (G_EXP - NOW_G + 59) / 60 )); GRANT_REM="${REM_M}m"
      iptables -C PControls -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null || iptables -I PControls 1 -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null
      ip6tables -C PControls -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null || ip6tables -I PControls 1 -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null
    elif [ "${G_EXP:-0}" -gt 0 ]; then
      while iptables -D PControls -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null; do :; done
      while ip6tables -D PControls -m mac --mac-source "$DEV_MAC" -j ACCEPT 2>/dev/null; do :; done
      awk -F'|' -v m="$DEV_MAC" 'toupper($1)!=m && NF>0' "$GRANTS_DB" > "${GRANTS_DB}.tmp" && mv -f "${GRANTS_DB}.tmp" "$GRANTS_DB"
      log_ts "[TIME GRANT EXPIRED] $DEV_NAME ($DEV_MAC) - temporary unlock ended"
    fi
    PREV_LINE=$(awk -F'|' -v m="$DEV_MAC" '$1==m {print $0; exit}' "$STATE_FILE")
    PREV_STAT="${PREV_LINE#*|}"; PREV_STAT="${PREV_STAT%%|*}"
    LAST_RESULT="${PREV_LINE##*|}"; [ -z "$LAST_RESULT" ] && LAST_RESULT="Monitoring"

    if [ "$M_ALL" != "1" ] || [ "$DEV_EN" != "1" ]; then
      CUR_STAT="DISABLED"; DISABLED_CNT=$(( DISABLED_CNT + 1 ))
    elif [ -n "$GRANT_REM" ]; then
      CUR_STAT="GRANTED"; ALLOWED_CNT=$(( ALLOWED_CNT + 1 ))
      LAST_RESULT="Temp Unlocked (${GRANT_REM} remaining)"
    elif [ "$IN_BLOCK_WIN" = "1" ]; then
      CUR_STAT="BLOCKED"; BLOCKED_CNT=$(( BLOCKED_CNT + 1 ))
      if [ "$IS_ONLINE" = "true" ] && [ "$PREV_STAT" = "BLOCKED" ]; then
        ACT_FL=0; [ "$DEV_IP" != "Offline / No IP" ] && ACT_FL=$(grep -F "src=${DEV_IP} " /proc/net/nf_conntrack 2>/dev/null | grep -vc "dst=192\.168\.")
        PC_MISS=0; printf '%s' "$PCTRL_RULES" | grep -iq "$DEV_MAC" || PC_MISS=1
        if [ "${ACT_FL:-0}" -gt 2 ] || [ "$PC_MISS" = "1" ]; then
          FLUSHED=$(flush_device_flows "$DEV_MAC")
          WHY_B="${ACT_FL} active WAN flows"; [ "$PC_MISS" = "1" ] && WHY_B="PControls iptables rule missing (${ACT_FL} flows)"
          LAST_RESULT="Bypass caught (${WHY_B}; re-flushed ${FLUSHED})"
          mkdir -p /tmp/cc_ts_byp_cd; BF="/tmp/cc_ts_byp_cd/$(echo "$DEV_MAC"|tr -d ':')"; NOW_B=$(date +%s); PRV_B=$(cat "$BF" 2>/dev/null||echo 0)
          if [ $((NOW_B - PRV_B)) -ge 900 ]; then
            echo "$NOW_B" > "$BF"
            log_ts "[BYPASS DETECTED] $DEV_NAME ($DEV_IP / $DEV_MAC) online during block (${WHY_B}) - re-flushed $FLUSHED flows"
            RTR_B=$(cc_router_name)
            BYP_TGT=$(awk -F'|' -v m="$DEV_MAC" 'toupper($1)==m{print $2;exit}' "$NOTIFY_DB" 2>/dev/null); [ -z "$BYP_TGT" ] && BYP_TGT="admin"
            [ "$BYP_TGT" != "0" ] && [ "$BYP_TGT" != "off" ] && [ -x "$ADDON_DIR/cc-notify.sh" ] && "$ADDON_DIR/cc-notify.sh" ts_bypass "$DEV_MAC" "$BYP_TGT" "[${RTR_B}] Schedule Bypass: ${DEV_NAME}" "$(printf '• Device: %s (%s / %s)\n• Blocked Window: %s\n• Bypass Reason: %s\n• Action Taken: Re-flushed %s active flows' "$DEV_NAME" "$DEV_IP" "$DEV_MAC" "$SCHED_HUMAN" "$WHY_B" "$FLUSHED")"
          fi
        fi
      fi
      if [ "$TS_ENABLED" = "1" ] && { [ "$PREV_STAT" != "BLOCKED" ] || [ "$FORCE_MAC" = "$DEV_MAC" ]; }; then
        FLUSHED=$(flush_device_flows "$DEV_MAC")
        LAST_RESULT="Kicked (${FLUSHED} flows flushed)"
        log_ts "[BLOCKED / KICKED] $DEV_NAME ($DEV_IP / $DEV_MAC) - flushed $FLUSHED active conntrack/hw flows"
      fi
    else
      CUR_STAT="ALLOWED"; ALLOWED_CNT=$(( ALLOWED_CNT + 1 ))
      if [ "$PREV_STAT" = "BLOCKED" ]; then
        LAST_RESULT="Unblocked (window ended)"
        log_ts "[UNBLOCKED / ALLOWED] $DEV_NAME ($DEV_IP / $DEV_MAC) - schedule block window ended"
      fi
    fi

    if [ -n "$FORCE_MAC" ] && [ "$FORCE_MAC" = "$DEV_MAC" ] && [ "$CUR_STAT" != "BLOCKED" ]; then
      FLUSHED=$(flush_device_flows "$DEV_MAC")
      LAST_RESULT="Manual kick (${FLUSHED} flows flushed)"
      log_ts "[MANUAL KICK] $DEV_NAME ($DEV_IP / $DEV_MAC) - manually flushed $FLUSHED active flows"
    fi

    printf '%s|%s|%s\n' "$DEV_MAC" "$CUR_STAT" "$LAST_RESULT" >> "$NEW_STATE"
    BYP_VAL=$(awk -F'|' -v m="$DEV_MAC" 'toupper($1)==m{print $2;exit}' "$NOTIFY_DB" 2>/dev/null); [ -z "$BYP_VAL" ] && BYP_VAL="admin"
    ITEM="{\"mac\":\"$(json_esc "$DEV_MAC")\",\"name\":\"$(json_esc "$DEV_NAME")\",\"ip\":\"$(json_esc "$DEV_IP")\",\"online\":${IS_ONLINE},\"enabled\":${DEV_EN},\"po_byp\":\"$(json_esc "$BYP_VAL")\",\"grant_rem\":\"$(json_esc "$GRANT_REM")\",\"status\":\"${CUR_STAT}\",\"schedule\":\"$(json_esc "$SCHED_HUMAN")\",\"last_result\":\"$(json_esc "$LAST_RESULT")\"}"
    [ -n "$JSON_ITEMS" ] && JSON_ITEMS="${JSON_ITEMS},"
    JSON_ITEMS="${JSON_ITEMS}${ITEM}"
  done
  IFS="$OLD_IFS"
  mv -f "$NEW_STATE" "$STATE_FILE"

  LOG_JSON=""
  if [ -f "$LOG_FILE" ]; then
    RECENT_LOGS=$(tail -n 40 "$LOG_FILE" | awk '{a[NR]=$0} END {for(i=NR;i>=1;i--) print a[i]}')
    OLD_IFS="$IFS"; IFS='
'
    for L in $RECENT_LOGS; do
      [ -z "$L" ] && continue
      [ -n "$LOG_JSON" ] && LOG_JSON="${LOG_JSON},"
      LOG_JSON="${LOG_JSON}\"$(json_esc "$L")\""
    done
    IFS="$OLD_IFS"
  fi

  NOW_STR=$(date '+%b %d, %Y %I:%M:%S %p')
  {
    printf '{\n  "updated": "%s",\n  "master_enabled": %s,\n  "flusher_enabled": %s,\n  "link_inject": %s,\n' "$(json_esc "$NOW_STR")" "${M_ALL}" "${TS_ENABLED}" "${TS_LINK_INJECT}"
    printf '  "summary": { "total": %s, "blocked": %s, "allowed": %s, "disabled": %s },\n' "${TOTAL_CNT}" "${BLOCKED_CNT}" "${ALLOWED_CNT}" "${DISABLED_CNT}"
    printf '  "devices": [%s],\n  "logs": [%s]\n}\n' "${JSON_ITEMS}" "${LOG_JSON}"
  } > "${DATA_JSON}.tmp.$$"
  mv -f "${DATA_JSON}.tmp.$$" "$DATA_JSON" && chmod 644 "$DATA_JSON"
}

case "$1" in
  sync|refresh|"") sync_and_enforce "" ;;
  kick) sync_and_enforce "$2" ;;
  grant_time)
    GMAC=$(printf '%s' "$2"|cut -d'|' -f1|tr 'a-f' 'A-F'); GMINS=$(printf '%s' "$2"|cut -d'|' -f2|tr -cd '0-9')
    [ -n "$GMAC" ] && {
      while iptables -D PControls -m mac --mac-source "$GMAC" -j ACCEPT 2>/dev/null; do :; done
      while ip6tables -D PControls -m mac --mac-source "$GMAC" -j ACCEPT 2>/dev/null; do :; done
      awk -F'|' -v m="$GMAC" 'toupper($1)!=m && NF>0' "$GRANTS_DB" > "${GRANTS_DB}.tmp" && mv -f "${GRANTS_DB}.tmp" "$GRANTS_DB"
      if [ "${GMINS:-0}" -gt 0 ]; then
        GEXP=$(( $(date +%s) + GMINS * 60 ))
        printf '%s|%s|%s\n' "$GMAC" "$GEXP" "$GMINS" >> "$GRANTS_DB"
        iptables -I PControls 1 -m mac --mac-source "$GMAC" -j ACCEPT 2>/dev/null
        ip6tables -I PControls 1 -m mac --mac-source "$GMAC" -j ACCEPT 2>/dev/null
        log_ts "[TIME GRANTED] $GMAC unlocked for ${GMINS} minute(s)"
      else
        log_ts "[TIME GRANT CLEARED] $GMAC temporary unlock cleared"
      fi
    }; sync_and_enforce "" ;;
  set_po)
    printf '%s\n' "$2" | tr ';' '\n' | while IFS='|' read -r PMAC PTGT; do
      [ -z "$PMAC" ] && continue; PMAC=$(printf '%s' "$PMAC"|tr 'a-f' 'A-F')
      PTGT=$(printf '%s' "$PTGT"|tr -cd 'A-Za-z0-9,_'); [ -z "$PTGT" ] && PTGT="0"
      awk -F'|' -v OFS='|' -v m="$PMAC" -v t="$PTGT" 'toupper($1)!=m && NF>0{print} END{print m,t}' "$NOTIFY_DB" > "${NOTIFY_DB}.tmp" && mv -f "${NOTIFY_DB}.tmp" "$NOTIFY_DB"
    done; sync_and_enforce "" ;;
  clear_log) : > "$LOG_FILE"; log_ts "[LOG CLEARED] Time Scheduling activity log cleared from WebUI"; sync_and_enforce "" ;;
  toggle)
    VAL="$2"; [ "$VAL" != "1" ] && VAL="0"
    touch "$CONF_FILE"; sed -i '/^TS_ENABLED=/d' "$CONF_FILE"
    printf 'TS_ENABLED="%s"\n' "$VAL" >> "$CONF_FILE"; TS_ENABLED="$VAL"
    log_ts "[CONFIG] Dynamic Time Scheduling flusher set to $([ "$VAL" = "1" ] && echo ENABLED || echo DISABLED)"
    sync_and_enforce ""
    ;;
esac
