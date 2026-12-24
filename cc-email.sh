#!/bin/sh
export PATH="/opt/bin:/opt/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
CC_IDLE_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
CONF_FILE="$ADDON_DIR/cc.conf"
STATUS_JSON="/www/user/cc_email.json"
EMAIL_CONF="/jffs/addons/amtm/mail/email.conf"
COOLDOWN_DIR="/tmp/cc_email_cd"
[ -f "$ADDON_DIR/dev_rules.conf" ] && . "$ADDON_DIR/dev_rules.conf"; [ -f "$CONF_FILE" ] && . "$CONF_FILE"

EMAIL_DIGEST_MODE="${EMAIL_DIGEST_MODE:-off}"
EMAIL_DIGEST_HOUR="${EMAIL_DIGEST_HOUR:-8}"
EMAIL_DIGEST_MIN="${EMAIL_DIGEST_MIN:-0}"
EMAIL_DIGEST_DOW="${EMAIL_DIGEST_DOW:-0}"
EMAIL_SECTIONS="${EMAIL_SECTIONS:-hw,wan,storage,clients}"
EMAIL_ALERTS_EN="${EMAIL_ALERTS_EN:-0}"
EMAIL_TEMP_MAX="${EMAIL_TEMP_MAX:-85}"
EMAIL_RAM_MAX="${EMAIL_RAM_MAX:-${EMAIL_DISK_MAX:-85}}"
EMAIL_DISK_MAX="${EMAIL_DISK_MAX:-85}"
ALERT_VIA_EMAIL="${ALERT_VIA_EMAIL:-1}"
ALERT_VIA_PUSHOVER="${ALERT_VIA_PUSHOVER:-1}"
DIGEST_VIA_EMAIL="${DIGEST_VIA_EMAIL:-1}"
DIGEST_VIA_PUSHOVER="${DIGEST_VIA_PUSHOVER:-0}"
EMAIL_ALERT_OFFLINE="${EMAIL_ALERT_OFFLINE:-1}"
EMAIL_ALERT_MODS="${EMAIL_ALERT_MODS:-1}"
EMAIL_COOLDOWN_MIN="${EMAIL_COOLDOWN_MIN:-60}"
EMAIL_CHK_INT_MIN="${EMAIL_CHK_INT_MIN:-60}"
EMAIL_SVC_ALERTS="${EMAIL_SVC_ALERTS:-crons,wol,ntp,lock,v6dns}"

json_esc() { cc_json_esc "$1"; }
html_esc() { cc_html_esc "$1"; }

sync_cron() {
  cru d ccMerlin_email 2>/dev/null; cru d ccMerlin_alertchk 2>/dev/null
  [ "$EMAIL_ALERTS_EN" = "1" ] && cru a ccMerlin_alertchk "*/15 * * * * nice -n 15 $ADDON_DIR/cc-email.sh check"
  if [ -f "$EMAIL_CONF" ]; then
    case "$EMAIL_DIGEST_MODE" in
      daily) cru a ccMerlin_email "${EMAIL_DIGEST_MIN} ${EMAIL_DIGEST_HOUR} * * * $ADDON_DIR/cc-email.sh digest" ;;
      weekly) cru a ccMerlin_email "${EMAIL_DIGEST_MIN} ${EMAIL_DIGEST_HOUR} * * ${EMAIL_DIGEST_DOW} $ADDON_DIR/cc-email.sh digest" ;;
    esac
  fi
}

can_alert() {
  KEY="$1"; mkdir -p "$COOLDOWN_DIR"
  NOW=$(date +%s); LIM=$((EMAIL_COOLDOWN_MIN * 60))
  if [ -f "$COOLDOWN_DIR/$KEY" ]; then
    PREV=$(cat "$COOLDOWN_DIR/$KEY" 2>/dev/null || echo 0)
    [ $((NOW - PREV)) -lt "$LIM" ] && return 1
  fi
  mkdir "$COOLDOWN_DIR/${KEY}.lk" 2>/dev/null || return 1
  echo "$NOW" > "$COOLDOWN_DIR/$KEY"; rmdir "$COOLDOWN_DIR/${KEY}.lk" 2>/dev/null; return 0
}
build_and_run() {
  RUN_MODE="$1"; LAST_MSG="${2:-}"
  if [ "$RUN_MODE" = "check" ]; then
    [ "$(cut -d. -f1 /proc/uptime 2>/dev/null)" -lt 120 ] 2>/dev/null && return 0
    [ "$EMAIL_ALERTS_EN" != "1" ] && return 0
    mkdir -p "$COOLDOWN_DIR"; NOW_E=$(date +%s); LCHK=$(cat "$COOLDOWN_DIR/.last_chk" 2>/dev/null || echo 0)
    [ $((NOW_E - LCHK)) -lt $((EMAIL_CHK_INT_MIN * 60 - 30)) ] && return 0
    echo "$NOW_E" > "$COOLDOWN_DIR/.last_chk"
  fi
  RNAME="${FRIENDLY_ROUTER_NAME:-$(nvram get productid 2>/dev/null)}"; [ -z "$RNAME" ] && RNAME="AsusRouter"
  NOW_STR=$(date '+%b %d, %Y %I:%M %p')
  UP_S=$(awk '{print int($1)}' /proc/uptime)
  UP_STR="$((UP_S/86400))d $(((UP_S%86400)/3600))h $(((UP_S%3600)/60))m"
  RAW_T="${CC_IDLE_TEMP:-$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0)}"
  [ "$RAW_T" -gt 1000 ] 2>/dev/null && CPU_C=$((RAW_T / 1000)) || CPU_C="$RAW_T"
  MEM_T=$(awk '/MemTotal:/{print $2}' /proc/meminfo); MEM_A=$(awk '/MemAvailable:/{print $2}' /proc/meminfo)
  MEM_PCT=0; [ "${MEM_T:-0}" -gt 0 ] && MEM_PCT=$(((MEM_T - MEM_A) * 100 / MEM_T))
  SWP_T=$(awk '/SwapTotal:/{print $2}' /proc/meminfo); SWP_F=$(awk '/SwapFree:/{print $2}' /proc/meminfo)
  SWP_PCT=0; SWP_STR="Not Active"
  if [ "${SWP_T:-0}" -gt 0 ]; then
    SWP_PCT=$(((SWP_T - SWP_F) * 100 / SWP_T))
    SWP_STR="$(((SWP_T - SWP_F)/1024)) MB / $((SWP_T/1024)) MB (${SWP_PCT}%)"
  fi
  JFFS_LINE=$(df -h /jffs 2>/dev/null | tail -n 1)
  JFFS_PCT=$(echo "$JFFS_LINE" | awk '{print $5}' | tr -dc '0-9'); [ -z "$JFFS_PCT" ] && JFFS_PCT=0
  JFFS_STR=$(echo "$JFFS_LINE" | awk '{print $3" used of "$2" ("$4" free &mdash; "$5")"}')
  WAN_IP=$(nvram get wan0_ipaddr 2>/dev/null); [ -z "$WAN_IP" ] && WAN_IP="Disconnected"
  V6_ST=$(nvram get ipv6_service 2>/dev/null); [ -z "$V6_ST" ] && V6_ST="disabled"
  SEV=0; ALERTS=""; ACT_TXT="None &mdash; all router, node, and storage checks passed cleanly."
  [ "${CPU_C:-0}" -ge "$EMAIL_TEMP_MAX" ] 2>/dev/null && { SEV=2; can_alert "cpu" && ALERTS="${ALERTS}<li><b>High CPU Temp:</b> ${CPU_C}&deg;C (Threshold: ${EMAIL_TEMP_MAX}&deg;C)</li>"; }
  [ "${MEM_PCT:-0}" -ge "$EMAIL_RAM_MAX" ] 2>/dev/null && { SEV=2; can_alert "ram" && ALERTS="${ALERTS}<li><b>High RAM Usage:</b> ${MEM_PCT}% (Threshold: ${EMAIL_DISK_MAX}%)</li>"; }
  [ "${JFFS_PCT:-0}" -ge "$EMAIL_DISK_MAX" ] 2>/dev/null && { [ "$SEV" -lt 1 ] && SEV=1; can_alert "jffs" && ALERTS="${ALERTS}<li><b>High /jffs Usage:</b> ${JFFS_PCT}% (Threshold: ${EMAIL_DISK_MAX}%)</li>"; }
  if [ "$EMAIL_ALERT_OFFLINE" = "1" ]; then
    OFF_N=$(awk 'BEGIN{RS="\\}"} /"status":"Offline"/ { if (match($0, /"name":"[^"]*"/)) print substr($0, RSTART+8, RLENGTH-9) }' /www/user/cc_health_data.json 2>/dev/null | tr '\n' ',' | sed 's/,$//')
    if [ -s /www/user/cc_health_data.json ]; then
      N_EVAL=$(awk 'BEGIN{RS="\\}"} /"name":/ && /"uptime":/ && !/"et8":/ { nm=""; st=""; tp=""; mm=""; jf=""; if(match($0,/"name":"[^"]*"/))nm=substr($0,RSTART+8,RLENGTH-9); if(match($0,/"status":"[^"]*"/))st=substr($0,RSTART+10,RLENGTH-11); if(match($0,/"temps":"[^"]*"/))tp=substr($0,RSTART+9,RLENGTH-10); if(match($0,/"mem":"[^"]*"/))mm=substr($0,RSTART+7,RLENGTH-8); if(match($0,/"jffs":"[^"]*"/))jf=substr($0,RSTART+8,RLENGTH-9); if(nm!=""&&st=="Online"&&!s[nm]++){ print nm"|"tp"|"mm"|"jf } }' /www/user/cc_health_data.json)
      O_I="$IFS"; IFS='
'
      for NL in $N_EVAL; do
        NN=$(printf '%s' "$NL"|cut -d'|' -f1); NT=$(printf '%s' "$NL"|cut -d'|' -f2); NM=$(printf '%s' "$NL"|cut -d'|' -f3); NJ=$(printf '%s' "$NL"|cut -d'|' -f4)
        NK=$(printf '%s' "$NN"|tr -cd 'A-Za-z0-9')
        NC=$(printf '%s' "$NT"|sed -n 's/.*CPU \([0-9]*\).*/\1/p')
        NMP=$(printf '%s' "$NM"|sed -n 's/^\([0-9]*\)%.*/\1/p')
        NJP=$(printf '%s' "$NJ"|sed -n 's/.*(\([0-9]*\)%).*/\1/p')
        [ "${NC:-0}" -ge "$EMAIL_TEMP_MAX" ] 2>/dev/null && { SEV=2; can_alert "ncpu_$NK" && ALERTS="${ALERTS}<li><b>[$NN] High CPU Temp:</b> ${NC}&deg;C (Threshold: ${EMAIL_TEMP_MAX}&deg;C)</li>"; }
        [ "${NMP:-0}" -ge "$EMAIL_RAM_MAX" ] 2>/dev/null && { SEV=2; can_alert "nram_$NK" && ALERTS="${ALERTS}<li><b>[$NN] High RAM Usage:</b> ${NMP}% (Threshold: ${EMAIL_RAM_MAX}%)</li>"; }
        [ "${NJP:-0}" -ge "$EMAIL_DISK_MAX" ] 2>/dev/null && { [ "$SEV" -lt 1 ] && SEV=1; can_alert "njffs_$NK" && ALERTS="${ALERTS}<li><b>[$NN] High /jffs Usage:</b> ${NJP}% (Threshold: ${EMAIL_DISK_MAX}%)</li>"; }
      done; IFS="$O_I"
    fi
    [ -n "$OFF_N" ] && can_alert "node_off" && { SEV=2; ALERTS="${ALERTS}<li><b>Mesh / AP Node Offline:</b> ${OFF_N}</li>"; }
  fi
  USB_HTML=""; DRV_LIST=""
  for mnt in /tmp/mnt/*; do
    [ -d "$mnt" ] || continue
    BDEV=$(df -P "$mnt" 2>/dev/null | tail -n 1 | awk '{print $1}')
    echo "$BDEV" | grep -q "^/dev/sd" || continue
    DN=$(basename "$mnt"); BBASE=$(basename "$BDEV" | sed 's/[0-9]*$//')
    DFL=$(df -h "$mnt" 2>/dev/null | tail -n 1)
    TSZ=$(echo "$DFL" | awk '{print $2}'); USZ=$(echo "$DFL" | awk '{print $3}')
    ASZ=$(echo "$DFL" | awk '{print $4}'); UPCT=$(echo "$DFL" | awk '{print $5}')
    UNUM=$(echo "$UPCT" | tr -dc '0-9'); [ -z "$UNUM" ] && UNUM=0
    DRV_LIST="${DRV_LIST}${DRV_LIST:+ &bull; }${DN} (${TSZ})"
    DERR=0; MSTAT="MOUNTED (Read-Write OK)"
    if ! touch "$mnt/.cc_rw_chk" 2>/dev/null; then DERR=1; SEV=2; MSTAT="MOUNTED READ-ONLY (Drive Locked / Error)"; echo ",$EMAIL_SVC_ALERTS," | grep -q ",usb," && can_alert "rw_$DN" && ALERTS="${ALERTS}<li><b>[$DN] Drive Read-Only:</b> $mnt failed write test</li>"; else rm -f "$mnt/.cc_rw_chk"; fi
    if [ "$UNUM" -ge "$EMAIL_DISK_MAX" ] 2>/dev/null; then DERR=1; [ "$SEV" -lt 1 ] && SEV=1; echo ",$EMAIL_SVC_ALERTS," | grep -q ",usb," && can_alert "df_$DN" && ALERTS="${ALERTS}<li><b>[$DN] Low Disk Space:</b> ${UPCT} (Max: ${EMAIL_DISK_MAX}%)</li>"; fi
    UDIR=$(readlink -f "/sys/block/${BBASE}/device" 2>/dev/null); for _i in 1 2 3 4 5 6 7 8 9 10 11 12; do [ -f "${UDIR}/speed" ] && break; UDIR=$(dirname "$UDIR"); done
    DSPD=$(cat "${UDIR}/speed" 2>/dev/null); USPD="Detected (${BBASE})"
    [ "$DSPD" = "5000" ] || [ "$DSPD" = "10000" ] && USPD="USB 3.0 (SuperSpeed ${DSPD} Mbps on ${BBASE})"
    UVER=$(cat "${UDIR}/version" 2>/dev/null | tr -d ' ')
    if [ "$DSPD" = "480" ] && [ "${UVER#3.}" != "$UVER" ]; then
      USPD="USB 2.0 (480 Mbps - Downgraded from USB ${UVER} on ${BBASE})"; DERR=1; [ "$SEV" -lt 1 ] && SEV=1
      echo ",$EMAIL_SVC_ALERTS," | grep -q ",usb," && can_alert "usb2_$DN" && ALERTS="${ALERTS}<li><b>[$DN] USB 3.0 Downgrade:</b> Dropped to 480 Mbps</li>"
    elif [ "$DSPD" = "480" ]; then
      USPD="USB 2.0 (480 Mbps on ${BBASE})"
    fi
    TOUT=$(/opt/sbin/tune2fs -l "$BDEV" 2>/dev/null); E4ERR=$(echo "$TOUT" | awk -F': *' '/Filesystem errors:/{print $2}'); FST=$(echo "$TOUT" | awk -F': *' '/Filesystem state:/{print $2}')
    [ -z "$E4ERR" ] && E4ERR=0; [ -z "$FST" ] && FST="clean"; E4SUM="Clean (Superblock verified) &nbsp;|&nbsp; State: ${FST} (${E4ERR} errors)"
    if [ "$E4ERR" != "0" ] || echo "$FST" | grep -qi "error"; then DERR=1; SEV=2; E4SUM="Errors detected (${E4ERR} errors, state: ${FST})"; echo ",$EMAIL_SVC_ALERTS," | grep -q ",usb," && can_alert "e4_$DN" && ALERTS="${ALERTS}<li><b>[$DN] Ext4 Superblock Error:</b> ${FST} (${E4ERR} errors)</li>"; fi
    TBG="#ffffff"; TBD="#d1d5db"; HBG="#f3f4f6"; PBG="#bbf7d0"; PTX="#1b5e20"; PBD="#1b5e20"; PLB="HEALTHY"
    [ "$DERR" -eq 1 ] && { TBG="#fee2e2"; TBD="#dc2626"; HBG="#fca5a5"; PBG="#fecaca"; PTX="#b71c1c"; PBD="#b71c1c"; PLB="ISSUE DETECTED"; }
    USB_HTML="${USB_HTML}<table role=\"presentation\" width=\"100%\" cellspacing=\"0\" cellpadding=\"0\" style=\"width:100%;background:${TBG};border:2px solid ${TBD};border-radius:6px;margin-bottom:14px;\">"
    USB_HTML="${USB_HTML}<tr><td colspan=\"2\" style=\"background:${HBG};padding:10px 14px;font-size:14px;font-weight:bold;color:#111827;border-bottom:1px solid ${TBD};\">USB DRIVE (${DN} &mdash; ${TSZ})</td></tr><tr><td colspan=\"2\" style=\"padding:10px 14px 4px;text-align:center;\"><span style=\"display:inline-block;background:${PBG};color:${PTX};border:1px solid ${PBD};padding:4px 14px;border-radius:999px;font-size:12px;font-weight:bold;\">${DN}: ${PLB}</span></td></tr>"
    USB_HTML="${USB_HTML}<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;width:34%;\"><strong>Ext4 Integrity:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">${E4SUM}</td></tr><tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;\"><strong>Mount &amp; Link:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">${MSTAT}<br><span style=\"font-size:12px;color:#4b5563;\">${USPD}</span></td></tr><tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;\"><strong>Capacity:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;\">${USZ} used of ${TSZ} (${ASZ} free &mdash; ${UPCT})$(bar_html "$UNUM")</td></tr></table>"
  done
  CC_CRON_OK="OK (ccMerlin_telemetry + ccMerlin_health)"; CC_C_ERR=0
  cru l 2>/dev/null | grep -q "ccMerlin_telemetry" && cru l 2>/dev/null | grep -q "ccMerlin_health" || { CC_CRON_OK="MISSING CRON"; CC_C_ERR=1; }
  CC_HOOK_OK="OK (services-start + firewall-start)"; CC_H_ERR=0
  grep -q "command-center.sh" /jffs/scripts/services-start 2>/dev/null && grep -q "command-center.sh" /jffs/scripts/firewall-start 2>/dev/null || { CC_HOOK_OK="MISSING HOOK"; CC_H_ERR=1; }
  WOL_S="Paused (Disabled)"; [ ! -f "$ADDON_DIR/cc_wol_paused" ] && { ps w | grep -q "[s]ocat.*:9\b\|[s]ocat.*:9 " && WOL_S="Running (UDP:9 Active)" || { WOL_S="ERROR (UDP:9 Stopped)"; CC_C_ERR=1; }; }
  NTP_S="Disabled"; [ "${MOD_NTP:-1}" = "1" ] && { ps w | grep -q "[s]ocat.*:123" && NTP_S="Running (UDP:123 Active)" || { NTP_S="ERROR (UDP:123 Stopped)"; CC_C_ERR=1; }; }
  AL_S="Disabled"
  if [ "${ADMIN_LOCK_ENABLED:-0}" = "1" ]; then
    RC_A=$(iptables -S CC_ADMIN_LOCK 2>/dev/null | grep -cE 'DROP|REJECT')
    RC_E=$(ebtables -L CC_ADMIN_LOCK 2>/dev/null | grep -cE 'DROP|REJECT')
    RC_6=$(ip6tables -S CC_ADMIN_LOCK 2>/dev/null | grep -cE 'DROP|REJECT')
    RC_TOT=$(( ${RC_A:-0} + ${RC_E:-0} + ${RC_6:-0} ))
    [ "$RC_TOT" -gt 0 ] && AL_S="Active (${RC_A} IPv4 + ${RC_E} L2 + ${RC_6} IPv6 rules)" || { AL_S="ERROR (Chain Empty)"; CC_C_ERR=1; }
  fi
  V6_H=$(grep -o '"health":"[^"]*"' /www/user/cc_ipv6_dns.json 2>/dev/null | sed 's/"health":"//;s/"$//'); [ -z "$V6_H" ] && V6_H="Disabled"
  if [ -n "$EMAIL_SVC_ALERTS" ]; then
    echo ",$EMAIL_SVC_ALERTS," | grep -q ",crons," && { [ "$CC_CRON_OK" != "OK (ccMerlin_telemetry + ccMerlin_health)" ] || [ "$CC_HOOK_OK" != "OK (services-start + firewall-start)" ]; } && can_alert "cc_cron" && { SEV=2; ALERTS="${ALERTS}<li><b>ccMerlin Crons/Hooks Error:</b> Crons=${CC_CRON_OK}, Hooks=${CC_HOOK_OK}</li>"; }
    echo ",$EMAIL_SVC_ALERTS," | grep -q ",wol," && [ ! -f "$ADDON_DIR/cc_wol_paused" ] && [ "${WOL_S#ERROR}" != "$WOL_S" ] && can_alert "cc_wol" && { SEV=2; ALERTS="${ALERTS}<li><b>VPN WoL Relay Down:</b> ${WOL_S}</li>"; }
    echo ",$EMAIL_SVC_ALERTS," | grep -q ",ntp," && [ "${MOD_NTP:-1}" = "1" ] && [ ! -f "$ADDON_DIR/cc_ntp_paused" ] && [ "${NTP_S#ERROR}" != "$NTP_S" ] && can_alert "cc_ntp" && { SEV=2; ALERTS="${ALERTS}<li><b>Guest/IoT NTP Relay Down:</b> ${NTP_S}</li>"; }
    echo ",$EMAIL_SVC_ALERTS," | grep -q ",lock," && [ "${ADMIN_LOCK_ENABLED:-0}" = "1" ] && [ "${AL_S#ERROR}" != "$AL_S" ] && can_alert "cc_lock" && { SEV=2; ALERTS="${ALERTS}<li><b>Admin GUI/SSH Lock Error:</b> ${AL_S}</li>"; }
    echo ",$EMAIL_SVC_ALERTS," | grep -q ",v6dns," && [ "${MOD_IPV6_DNS:-0}" = "1" ] && [ "${V6_H#Error}" != "$V6_H" ] && can_alert "cc_v6" && { SEV=2; ALERTS="${ALERTS}<li><b>IPv6 DNS Sync Error:</b> ${V6_H}</li>"; }
    if echo ",$EMAIL_SVC_ALERTS," | grep -q ",portal," && { [ "${MOD_PUSHOVER:-0}" = "1" ] || [ "${MOD_PORTAL_TAB:-0}" = "1" ]; } && [ "${PORTAL_ENABLED:-0}" = "1" ] && [ ! -f "$ADDON_DIR/cc_portal_paused" ]; then
      if ! ps w | grep -q "[s]ocat.*:${PORTAL_PORT:-8099}," || ! iptables -S CC_PORTAL 2>/dev/null | grep -q ACCEPT; then
        [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1; sleep 2
        if ! ps w | grep -q "[s]ocat.*:${PORTAL_PORT:-8099}," || ! iptables -S CC_PORTAL 2>/dev/null | grep -q ACCEPT; then
          can_alert "cc_portal" && { SEV=2; ALERTS="${ALERTS}<li><b>ccMerlin User Portal Down / Unprotected:</b> Listener or CC_PORTAL firewall missing on TCP:${PORTAL_PORT:-8099}</li>"; }
        fi
      fi
    fi
  fi
  [ "$RUN_MODE" = "check" ] && [ "$EMAIL_ALERTS_EN" != "1" ] && [ "$ALERT_VIA_PUSHOVER" != "1" ] && return 0
  [ "$RUN_MODE" = "check" ] && [ -z "$ALERTS" ] && { write_json "Threshold check passed (0 alerts)"; return 0; }
  HCOL="#1b5e20"; SBADGE="HEALTHY"; ICN=$(printf '\xe2\x9c\x85')
  [ "$SEV" -eq 1 ] && { HCOL="#b45309"; SBADGE="WARNING"; ICN=$(printf '\xe2\x9a\xa0\xef\xb8\x8f'); ACT_TXT="Review warning items listed above in ccMerlin."; }
  [ "$SEV" -eq 2 ] && { HCOL="#b71c1c"; SBADGE="CRITICAL ALERT"; ICN=$(printf '\xf0\x9f\x9a\xa8'); ACT_TXT="Immediate Attention Recommended: Critical threshold or service error detected."; }
  TPFX=""; case "$RUN_MODE" in test|test_email|test_po) TPFX="[TEST] " ;; esac
  ASP_PG=$(grep -o 'url: *"user[0-9]*\.asp", *tabName: *"ccMerlin' /tmp/menuTree.js 2>/dev/null | head -n 1 | grep -o 'user[0-9]*\.asp' || echo "user10.asp")
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null || echo "192.168.50.1")
  NODES_HTML=""
  if [ -s /www/user/cc_health_data.json ]; then
    NODES_HTML=$(awk 'BEGIN{RS="\\}"} /"name":/ && /"uptime":/ && !/"et8":/ {
      nm=""; ip=""; st="Online"; fw=""; up=""; mm=""; jf=""; nv=""; fl=""; sw=""; tp="";
      if (match($0, /"name":"[^"]*"/)) nm=substr($0, RSTART+8, RLENGTH-9);
      if (match($0, /"ip":"[^"]*"/)) ip=substr($0, RSTART+6, RLENGTH-7);
      if (match($0, /"status":"[^"]*"/)) st=substr($0, RSTART+10, RLENGTH-11);
      if (match($0, /"fw":"[^"]*"/)) fw=substr($0, RSTART+6, RLENGTH-7);
      if (match($0, /"uptime":"[^"]*"/)) up=substr($0, RSTART+10, RLENGTH-11);
      if (match($0, /"mem":"[^"]*"/)) mm=substr($0, RSTART+7, RLENGTH-8);
      if (match($0, /"jffs":"[^"]*"/)) jf=substr($0, RSTART+8, RLENGTH-9);
      if (match($0, /"nvram":"[^"]*"/)) nv=substr($0, RSTART+9, RLENGTH-10);
      if (match($0, /"flows":"[^"]*"/)) fl=substr($0, RSTART+9, RLENGTH-10);
      if (match($0, /"swap":"[^"]*"/)) sw=substr($0, RSTART+8, RLENGTH-9);
      if (match($0, /"temps":"[^"]*"/)) tp=substr($0, RSTART+9, RLENGTH-10);
      if (nm != "" && !seen[nm]++) {
        role = (ip == "") ? "PRIMARY ROUTER" : "MESH NODE (" ip ")";
        pbg = (st == "Online") ? "#bbf7d0" : "#fecaca"; ptx = (st == "Online") ? "#1b5e20" : "#b71c1c";
        printf "<table role=\"presentation\" width=\"100%%\" cellspacing=\"0\" cellpadding=\"0\" style=\"width:100%%;background:#ffffff;border:1px solid #d1d5db;border-radius:6px;margin-bottom:14px;\">";
        printf "<tr><td colspan=\"2\" style=\"background:#f3f4f6;padding:10px 14px;font-size:14px;font-weight:bold;color:#111827;border-bottom:1px solid #d1d5db;\">%s &mdash; %s</td></tr>", nm, role;
        printf "<tr><td colspan=\"2\" style=\"padding:10px 14px 4px;text-align:center;\"><span style=\"display:inline-block;background:%s;color:%s;border:1px solid %s;padding:4px 14px;border-radius:999px;font-size:12px;font-weight:bold;\">%s: %s</span></td></tr>", pbg, ptx, ptx, nm, toupper(st);
        printf "<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;width:34%%;\"><strong>Uptime &amp; Load:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">%s</td></tr>", up;
        printf "<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;\"><strong>Thermals:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">%s</td></tr>", tp;
        printf "<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;\"><strong>RAM &amp; NVRAM:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">RAM: <b>%s</b> &nbsp;|&nbsp; NVRAM: <b>%s</b></td></tr>", mm, nv;
        if (sw != "" || fl != "") printf "<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;\"><strong>Swap &amp; Flows:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;\">Swap: <b>%s</b> &nbsp;|&nbsp; Conntrack: <b>%s</b></td></tr>", sw, fl;
        printf "<tr><td style=\"padding:9px 14px;font-size:13px;color:#3b6998;\"><strong>/jffs &amp; Firmware:</strong></td><td style=\"padding:9px 14px;font-size:13px;color:#111827;\">/jffs: <b>%s</b>%s</td></tr></table>", jf, (fw != "" ? " &nbsp;|&nbsp; FW: " fw : "");
      }
    }' /www/user/cc_health_data.json)
  fi
  DCLOG="No disk_check.log entries yet"; DC_TBG="#bbf7d0"; DC_PBG="#bbf7d0"; DC_PTX="#1b5e20"; DC_PLB="BOOT CHECK: CLEAN"
  if [ -f /jffs/addons/amtm/disk_check.log ]; then
    DC_RAW=$(awk 'index($0, "on device /dev/sda") > 0 {buf=""} {buf=buf $0 "\n"} END{printf "%s", buf}' /jffs/addons/amtm/disk_check.log)
    [ -n "$DC_RAW" ] && DCLOG=$(echo "$DC_RAW" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/$/<br>/g')
    if echo "$DC_RAW" | grep -qiE "UNEXPECTED INCONSISTENCY|aborted|failed|cannot continue|Run e2fsck manually|still has errors"; then
      SEV=2; DC_TBG="#fecaca"; DC_PBG="#fecaca"; DC_PTX="#b71c1c"; DC_PLB="BOOT CHECK: MANUAL FIX NEEDED"
    elif echo "$DC_RAW" | grep -qiE "FILE SYSTEM WAS MODIFIED|fixed|repaired|recovered"; then
      DC_TBG="#bfdbfe"; DC_PBG="#bbf7d0"; DC_PTX="#1b5e20"; DC_PLB="BOOT CHECK: AUTO-CORRECTED"
    fi
  fi
  B_FILE="/tmp/cc_mail_body_$$.html"
  {
    printf '<!DOCTYPE html><html><body style="margin:0;padding:10px;background-color:#f4f5f7;font-family:Arial,Helvetica,sans-serif;color:#1f2937;"><table role="presentation" width="100%%" cellspacing="0" cellpadding="0"><tr><td align="center"><table role="presentation" width="100%%" cellspacing="0" cellpadding="0" style="max-width:680px;margin:0 auto;background:#ffffff;border:1px solid #d1d5db;border-radius:8px;overflow:hidden;text-align:left;">'
    printf '<tr><td style="background:%s;color:#ffffff;padding:16px 18px;"><div style="font-size:18px;font-weight:bold;letter-spacing:0.3px;">CCMERLIN ROUTER &amp; NODE HEALTH REPORT</div><div style="font-size:13px;opacity:0.95;margin-top:5px;">Router: %s &nbsp;|&nbsp; %s</div>%s</td></tr><tr><td style="padding:16px 18px;">' "$HCOL" "$RNAME" "$NOW_STR" "$([ -n "$DRV_LIST" ] && printf '<div style="font-size:13px;opacity:0.95;margin-top:4px;">Storage: %s</div>' "$DRV_LIST")"
    if [ -n "$ALERTS" ]; then
      SLOG_F="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && SLOG_F="/opt/var/log/messages"
      PAT="ccMerlin"
      echo "$ALERTS" | grep -qi "WoL" && PAT="VPN_WOL|ccMerlin_wol|RECVFROM:9"
      echo "$ALERTS" | grep -qi "NTP" && PAT="ccMerlin_NTP|UDP[46]-LISTEN:123"
      echo "$ALERTS" | grep -qi "Admin GUI/SSH Lock" && PAT="ccMerlin_ADMIN_LOCK|CC_ADMIN_LOCK|restart_firewall"
      echo "$ALERTS" | grep -qi "User Portal" && PAT="ccMerlin_portal|CC_PORTAL|:8099"
      echo "$ALERTS" | grep -qi "Offline\|Failover" && PAT="$PAT|wanduck|failover|Link Down|cfg_server|disassociated"
      echo "$ALERTS" | grep -qi "RAM\|CPU\|Disk\|USB\|Ext4\|Read-Only" && PAT="$PAT|out of memory|ext4-fs|I/O error|usb.*disconnect|read-only"
      echo "$ALERTS" | grep -qi "DNS" && PAT="$PAT|unbound|dnsmasq|ipv6"
      EV_LINES=$(grep -iE "$PAT" "$SLOG_F" 2>/dev/null | grep -vE "Sent check email|<div " | tail -n 6)
      WHEN_TS=$(printf '%s\n' "$EV_LINES" | tail -n 1 | awk '{print $1" "$2" "$3}')
      CAUSE_HINT="Detected via syslog correlation"
      printf '%s\n' "$EV_LINES" | grep -qiE 'vpnserver|openvpn|wireguard' && CAUSE_HINT="VPN server state change / tunnel restart"
      printf '%s\n' "$EV_LINES" | grep -qiE 'restart_firewall|firewall-start' && CAUSE_HINT="Firewall / NAT reload event"
      printf '%s\n' "$EV_LINES" | grep -qiE 'wanduck|failover|Link Down' && CAUSE_HINT="WAN link drop or dual-WAN failover"
      printf '%s\n' "$EV_LINES" | grep -qiE 'out of memory|killed' && CAUSE_HINT="Kernel OOM killer terminated process"
      printf '%s\n' "$EV_LINES" | grep -qiE 'ext4-fs|I/O error|usb.*disconnect|read-only' && CAUSE_HINT="USB storage disconnect or filesystem I/O error"
      EV_HTML=$(printf '%s\n' "$EV_LINES" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/$/<br>/g')
      CTX_BOX=""
      [ -n "$EV_HTML" ] && CTX_BOX=$(printf '<div style="margin-top:9px;padding:9px 11px;background:#fff5f5;border:1px solid #fca5a5;border-radius:4px;color:#7f1d1d;font-size:12px;"><strong>Incident Timeline &amp; Likely Cause:</strong> %s (Last matching event: <code>%s</code>)<div style="margin-top:6px;font-family:Consolas,monospace;font-size:11.5px;line-height:1.45;">%s</div></div>' "$CAUSE_HINT" "${WHEN_TS:-Unknown}" "$EV_HTML")
      printf '<div style="margin-bottom:14px;padding:11px 14px;background:#fecaca;border-radius:5px;border-left:4px solid #b71c1c;color:#b71c1c;font-size:13px;"><strong>Threshold Alerts Triggered:</strong><ul style="margin:6px 0 0 18px;">%s</ul>%s</div>' "$ALERTS" "$CTX_BOX"
    fi
    if [ "$RUN_MODE" != "check" ]; then
    if echo ",$EMAIL_SECTIONS," | grep -q ",hw,"; then
      printf '%s' "$NODES_HTML"
    fi
    if echo ",$EMAIL_SECTIONS," | grep -q ",wan,"; then
      ON_C=$(ip neigh show 2>/dev/null | grep -cE 'REACHABLE|STALE|DELAY')
      printf '<table role="presentation" width="100%%" cellspacing="0" cellpadding="0" style="width:100%%;background:#ffffff;border:1px solid #d1d5db;border-radius:6px;margin-bottom:14px;"><tr><td colspan="2" style="background:#f3f4f6;padding:10px 14px;font-size:14px;font-weight:bold;color:#111827;border-bottom:1px solid #d1d5db;">WAN, IPv6 &amp; CONNECTED CLIENTS</td></tr><tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;width:34%%;"><strong>WAN &amp; IPv6:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;">WAN IPv4: <b>%s</b> &nbsp;|&nbsp; IPv6: <b>%s</b></td></tr><tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;"><strong>Online Devices:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;"><b>%s</b> active clients across primary &amp; nodes</td></tr></table>' "$WAN_IP" "$V6_ST" "$ON_C"
    fi
    if echo ",$EMAIL_SECTIONS," | grep -q ",ccmerlin,"; then
      printf '<table role="presentation" width="100%%" cellspacing="0" cellpadding="0" style="width:100%%;background:#ffffff;border:1px solid #d1d5db;border-radius:6px;margin-bottom:14px;"><tr><td colspan="2" style="background:#f3f4f6;padding:10px 14px;font-size:14px;font-weight:bold;color:#111827;border-bottom:1px solid #d1d5db;">CCMERLIN SYSTEM &amp; MODULE HEALTH</td></tr>'
      printf '<tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;width:34%%;"><strong>Crons &amp; Boot Hooks:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;">Crons: <b>%s</b><br>Hooks: <b>%s</b></td></tr>' "$CC_CRON_OK" "$CC_HOOK_OK"
      printf '<tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;border-bottom:1px solid #e5e7eb;"><strong>socat Daemons:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;border-bottom:1px solid #e5e7eb;">WoL Relay: <b>%s</b> &nbsp;|&nbsp; NTP Relay: <b>%s</b></td></tr>' "$WOL_S" "$NTP_S"
      printf '<tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;"><strong>Security &amp; DNS:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;">Admin Lock: <b>%s</b> &nbsp;|&nbsp; IPv6 DNS: <b>%s</b></td></tr></table>' "$AL_S" "$V6_H"
    fi
    if echo ",$EMAIL_SECTIONS," | grep -q ",storage,"; then
      printf '%s<table role="presentation" width="100%%" cellspacing="0" cellpadding="0" style="width:100%%;background:#ffffff;border:1px solid #d1d5db;border-radius:6px;margin-bottom:14px;"><tr><td colspan="2" style="background:#f3f4f6;padding:10px 14px;font-size:14px;font-weight:bold;color:#111827;border-bottom:1px solid #d1d5db;">JFFS &amp; LAST BOOT DISK CHECK</td></tr><tr><td style="padding:9px 14px;font-size:13px;color:#3b6998;width:34%%;"><strong>/jffs Partition:</strong></td><td style="padding:9px 14px;font-size:13px;color:#111827;">%s%s</td></tr>' "$USB_HTML" "$JFFS_STR" "$(bar_html "$JFFS_PCT")"
      printf '<tr><td colspan="2" style="padding:12px 14px;font-size:12.5px;font-family:Consolas,monospace;color:#111827;border-top:1px solid #e5e7eb;line-height:1.5;"><div style="text-align:center;margin-bottom:10px;font-family:Arial,sans-serif;"><span style="display:inline-block;background:%s;color:%s;border:1px solid %s;padding:4px 14px;border-radius:999px;font-size:12px;font-weight:bold;">%s</span></div><div style="background:%s;padding:8px 10px;border-radius:4px;">%s</div></td></tr>' "$DC_PBG" "$DC_PTX" "$DC_PTX" "$DC_PLB" "$DC_TBG" "$DCLOG"
      printf '</table>'
    fi
    fi
    printf '<div style="text-align:center;margin-top:14px;"><a href="http://%s/%s" style="display:inline-block;background:#1e293b;color:#38bdf8;border:1px solid #38bdf8;padding:7px 16px;border-radius:999px;text-decoration:none;font-weight:bold;font-size:12px;">Open ccMerlin Dashboard &rarr;</a></div></td></tr></table></td></tr></table></body></html>' "$LAN_IP" "$ASP_PG"
  } > "$B_FILE"
  if [ -n "$ALERTS" ] && [ "$ALERT_VIA_PUSHOVER" = "1" ] && [ -x "$ADDON_DIR/cc-notify.sh" ]; then
    PO_CLEAN=$(printf '%s' "$ALERTS" | sed 's/<li>/• /g; s/<\/li>/|/g; s/<[^>]*>//g; s/&deg;/C/g; s/&mdash;/-/g' | tr '|' '\n')
    [ -n "$CAUSE_HINT" ] && PO_CLEAN=$(printf '%s\n• Cause: %s (%s)' "$PO_CLEAN" "$CAUSE_HINT" "${WHEN_TS:-now}")
    "$ADDON_DIR/cc-notify.sh" sys "[${RNAME}] ${SBADGE}" "$PO_CLEAN" "$([ "$SEV" -ge 2 ] && echo 1 || echo 0)"
  fi
  if [ "$RUN_MODE" != "check" ] && [ "$RUN_MODE" != "test_email" ] && { [ "$DIGEST_VIA_PUSHOVER" = "1" ] || [ "$RUN_MODE" = "test_po" ]; } && [ -x "$ADDON_DIR/cc-notify.sh" ]; then
    RNAME="${RNAME:-$(nvram get odmpid 2>/dev/null || nvram get productid 2>/dev/null || echo Router)}"
    CPU_C="${CPU_C:-$(awk '{printf "%.0f", ($1>1000?$1/1000:$1)}' /sys/class/thermal/thermal_zone0/temp 2>/dev/null)}"
    MEM_PCT="${MEM_PCT:-$(awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}END{if(t>0)printf "%.0f",((t-a)*100)/t}' /proc/meminfo 2>/dev/null)}"
    JFFS_PCT="${JFFS_PCT:-$(df -h /jffs 2>/dev/null | awk 'NR==2{gsub(/%/,"",$5);print $5}')}"
    WAN_IP="${WAN_IP:-$(nvram get wan0_ipaddr 2>/dev/null || echo Disconnected)}"
    V6_ST="${V6_ST:-$(nvram get ipv6_service 2>/dev/null || echo disabled)}"
    PO_SUM="Router: ${RNAME} | Up: ${UP_STR}"
    echo ",$EMAIL_SECTIONS," | grep -q ",hw," && PO_SUM="$(printf '%s\n• CPU: %sC | RAM: %s%% | /jffs: %s%%' "$PO_SUM" "$CPU_C" "$MEM_PCT" "$JFFS_PCT")"
    if echo ",$EMAIL_SECTIONS," | grep -q ",hw," && [ -s /www/user/cc_health_data.json ]; then
      N_SUM=$(awk 'BEGIN{RS="\\}"} /"ip":"[0-9]/ && /"name":/ { nm=""; st=""; tp=""; mm=""; jf=""; if(match($0,/"name":"[^"]*"/))nm=substr($0,RSTART+8,RLENGTH-9); if(match($0,/"status":"[^"]*"/))st=substr($0,RSTART+10,RLENGTH-11); if(match($0,/"temps":"[^"]*"/))tp=substr($0,RSTART+9,RLENGTH-10); if(match($0,/"mem":"[^"]*"/))mm=substr($0,RSTART+7,RLENGTH-8); if(match($0,/"jffs":"[^"]*"/))jf=substr($0,RSTART+8,RLENGTH-9); if(nm!=""&&!s[nm]++){ print nm": "st" | "tp" | RAM "mm" | /jffs "jf } }' /www/user/cc_health_data.json)
      [ -n "$N_SUM" ] && PO_SUM="$(printf '%s\n• %s' "$PO_SUM" "$N_SUM")"
    fi
    echo ",$EMAIL_SECTIONS," | grep -q ",wan," && PO_SUM="$(printf '%s\n• WAN: %s | IPv6: %s' "$PO_SUM" "$WAN_IP" "$V6_ST")"
    echo ",$EMAIL_SECTIONS," | grep -q ",clients," && PO_SUM="$(printf '%s\n• Active Clients: %s' "$PO_SUM" "$(ip neigh show 2>/dev/null | grep -cE 'REACHABLE|STALE|DELAY')")"
    echo ",$EMAIL_SECTIONS," | grep -q ",ccmerlin," && PO_SUM="$(printf '%s\n• WoL: %s | NTP: %s | Lock: %s' "$PO_SUM" "$WOL_S" "$NTP_S" "$AL_S")"
    [ -n "$ALERTS" ] && PO_SUM="$(printf '%s\n• Active Warnings: %s' "$PO_SUM" "$(printf '%s' "$ALERTS" | sed 's/<[^>]*>/ /g; s/&deg;/C/g; s/&mdash;/-/g' | tr -s ' ')")"
    "$ADDON_DIR/cc-notify.sh" sys "${TPFX}[${RNAME}] Health Summary (${SBADGE})" "$PO_SUM" "$([ "$SEV" -ge 2 ] && echo 1 || echo 0)"
  fi
  if [ "$RUN_MODE" = "test_po" ] || { [ "$RUN_MODE" = "check" ] && [ "$ALERT_VIA_EMAIL" != "1" ]; } || { [ "$RUN_MODE" != "check" ] && [ "$RUN_MODE" != "test_email" ] && [ "$DIGEST_VIA_EMAIL" != "1" ]; } || [ ! -f "$EMAIL_CONF" ]; then rm -f "$B_FILE"; write_json "Summary/Alert dispatched"; return 0; fi
  . "$EMAIL_CONF"
  [ -z "$PASS" ] && [ -f /jffs/addons/amtm/mail/emailpw.enc ] && PASS=$(/usr/sbin/openssl aes-256-cbc $emailPwEnc -d -in /jffs/addons/amtm/mail/emailpw.enc -pass pass:ditbabot,isoi 2>/dev/null)
  TMP_M="/tmp/cc_mail_$$.eml"
  SUBJ_B64=$(printf '%s %s[%s] Health Report: %s' "$ICN" "$TPFX" "$RNAME" "$SBADGE" | base64 | tr -d '\n')
  { printf 'From: "%s (ccMerlin)" <%s>\nTo: <%s>\nSubject: =?UTF-8?B?%s?=\nMIME-Version: 1.0\nContent-Type: text/html; charset="UTF-8"\nContent-Transfer-Encoding: base64\n\n' "$RNAME" "$FROM_ADDRESS" "$TO_ADDRESS" "$SUBJ_B64"; cc_b64_mime "$B_FILE"; } > "$TMP_M"
  if /usr/sbin/curl --connect-timeout 15 --max-time 30 --retry 2 --retry-delay 4 --url "$PROTOCOL://$SMTP:$PORT" --mail-from "$FROM_ADDRESS" --mail-rcpt "$TO_ADDRESS" --upload-file "$TMP_M" --ssl-reqd --crlf --user "$USERNAME:$PASS" $SSL_FLAG >/tmp/cc_mail_err.$$ 2>&1; then
    LAST_MSG="Sent ($NOW_STR)"; logger -t "ccMerlin_email" "Sent $RUN_MODE email to $TO_ADDRESS"
  else
    LAST_MSG="Failed: $(tr '\n' ' ' < /tmp/cc_mail_err.$$ 2>/dev/null | cut -c1-120)"; logger -p user.err -t "ccMerlin_email" "Failed $RUN_MODE email: $LAST_MSG"
  fi
  rm -f "$TMP_M" /tmp/cc_mail_err.$$ "$B_FILE"; write_json "$LAST_MSG"
}
write_json() {
  MSG="$1"; AMTM_OK="false"; TO_VAL=""
  if [ -f "$EMAIL_CONF" ]; then
    . "$EMAIL_CONF"
    [ -n "$SMTP" ] && [ -n "$TO_ADDRESS" ] && AMTM_OK="true"
    TO_VAL="$TO_ADDRESS"
  fi
  UPD=$(date '+%b %d, %Y %I:%M:%S %p')
  B_DE=$([ "$DIGEST_VIA_EMAIL" = "1" ] && echo true || echo false)
  B_DP=$([ "$DIGEST_VIA_PUSHOVER" = "1" ] && echo true || echo false)
  B_AE=$([ "$EMAIL_ALERTS_EN" = "1" ] && echo true || echo false)
  B_VE=$([ "$ALERT_VIA_EMAIL" = "1" ] && echo true || echo false)
  B_VP=$([ "$ALERT_VIA_PUSHOVER" = "1" ] && echo true || echo false)
  B_AO=$([ "$EMAIL_ALERT_OFFLINE" = "1" ] && echo true || echo false)
  B_AM=$([ "$EMAIL_ALERT_MODS" = "1" ] && echo true || echo false)
  {
    printf '{"amtm_ready":%s,"to":"%s",' "$AMTM_OK" "$(json_esc "$TO_VAL")"
    printf '"digest_mode":"%s",' "$(json_esc "$EMAIL_DIGEST_MODE")"
    printf '"digest_hour":"%s",' "$(json_esc "$EMAIL_DIGEST_HOUR")"
    printf '"digest_min":"%s",' "$(json_esc "$EMAIL_DIGEST_MIN")"
    printf '"digest_dow":"%s",' "$(json_esc "$EMAIL_DIGEST_DOW")"
    printf '"sections":"%s",' "$(json_esc "$EMAIL_SECTIONS")"
    printf '"dig_email":%s,"dig_po":%s,' "$B_DE" "$B_DP"
    printf '"alerts_en":%s,"via_email":%s,"via_po":%s,' "$B_AE" "$B_VE" "$B_VP"
    printf '"temp_max":%s,"ram_max":%s,"disk_max":%s,' "$EMAIL_TEMP_MAX" "$EMAIL_RAM_MAX" "$EMAIL_DISK_MAX"
    printf '"alert_offline":%s,"alert_mods":%s,' "$B_AO" "$B_AM"
    printf '"cooldown_min":%s,"chk_int":%s,' "$EMAIL_COOLDOWN_MIN" "$EMAIL_CHK_INT_MIN"
    printf '"svc_alerts":"%s",' "$(json_esc "$EMAIL_SVC_ALERTS")"
    printf '"last_status":"%s","updated":"%s"}\n' "$(json_esc "${MSG:-Ready}")" "$(json_esc "$UPD")"
  } > "${STATUS_JSON}.tmp.$$"
  mv -f "${STATUS_JSON}.tmp.$$" "$STATUS_JSON" && chmod 644 "$STATUS_JSON"
}
case "$1" in
  save_dig) [ -f "$ADDON_DIR/dev_rules.conf" ] && . "$ADDON_DIR/dev_rules.conf"; [ -f "$CONF_FILE" ] && . "$CONF_FILE"
    IFS='|' read -r DM DH DMI DW SEC DVE DVP << EOP
$2
EOP
    touch "$CONF_FILE"; sed -i '/^EMAIL_/d; /^ALERT_VIA_/d; /^DIGEST_VIA_/d' "$CONF_FILE"
    printf 'EMAIL_DIGEST_MODE="%s"\nEMAIL_DIGEST_HOUR="%s"\nEMAIL_DIGEST_MIN="%s"\nEMAIL_DIGEST_DOW="%s"\nEMAIL_SECTIONS="%s"\nEMAIL_ALERTS_EN="%s"\nEMAIL_TEMP_MAX="%s"\nEMAIL_RAM_MAX="%s"\nEMAIL_DISK_MAX="%s"\nEMAIL_ALERT_OFFLINE="%s"\nEMAIL_ALERT_MODS="%s"\nEMAIL_COOLDOWN_MIN="%s"\nEMAIL_CHK_INT_MIN="%s"\nEMAIL_SVC_ALERTS="%s"\nALERT_VIA_EMAIL="%s"\nALERT_VIA_PUSHOVER="%s"\nDIGEST_VIA_EMAIL="%s"\nDIGEST_VIA_PUSHOVER="%s"\n' "${DM:-off}" "${DH:-8}" "${DMI:-0}" "${DW:-0}" "$SEC" "${EMAIL_ALERTS_EN:-0}" "${EMAIL_TEMP_MAX:-85}" "${EMAIL_RAM_MAX:-85}" "${EMAIL_DISK_MAX:-85}" "${EMAIL_ALERT_OFFLINE:-1}" "1" "${EMAIL_COOLDOWN_MIN:-60}" "${EMAIL_CHK_INT_MIN:-60}" "${EMAIL_SVC_ALERTS:-crons,wol,ntp,lock,v6dns,ssh,portal,usb}" "${ALERT_VIA_EMAIL:-1}" "${ALERT_VIA_PUSHOVER:-1}" "${DVE:-1}" "${DVP:-0}" >> "$CONF_FILE"
    [ -f "$CONF_FILE" ] && . "$CONF_FILE"; sync_cron; write_json "Summary settings saved" ;;
  save_alrt) [ -f "$ADDON_DIR/dev_rules.conf" ] && . "$ADDON_DIR/dev_rules.conf"; [ -f "$CONF_FILE" ] && . "$CONF_FILE"
    IFS='|' read -r AE TM RM DKM AO CD CI SA VE VP << EOP
$2
EOP
    case "$CI" in 15|30|60|360) ;; *) CI="60" ;; esac
    case "$CD" in ""|*[!0-9]*) CD="60" ;; esac
    touch "$CONF_FILE"; sed -i '/^EMAIL_/d; /^ALERT_VIA_/d; /^DIGEST_VIA_/d' "$CONF_FILE"
    printf 'EMAIL_DIGEST_MODE="%s"\nEMAIL_DIGEST_HOUR="%s"\nEMAIL_DIGEST_MIN="%s"\nEMAIL_DIGEST_DOW="%s"\nEMAIL_SECTIONS="%s"\nEMAIL_ALERTS_EN="%s"\nEMAIL_TEMP_MAX="%s"\nEMAIL_RAM_MAX="%s"\nEMAIL_DISK_MAX="%s"\nEMAIL_ALERT_OFFLINE="%s"\nEMAIL_ALERT_MODS="%s"\nEMAIL_COOLDOWN_MIN="%s"\nEMAIL_CHK_INT_MIN="%s"\nEMAIL_SVC_ALERTS="%s"\nALERT_VIA_EMAIL="%s"\nALERT_VIA_PUSHOVER="%s"\n' "${EMAIL_DIGEST_MODE:-off}" "${EMAIL_DIGEST_HOUR:-8}" "${EMAIL_DIGEST_MIN:-0}" "${EMAIL_DIGEST_DOW:-0}" "${EMAIL_SECTIONS:-hw,wan,storage,clients,ccmerlin}" "${AE:-0}" "${TM:-85}" "${RM:-85}" "${DKM:-85}" "${AO:-1}" "1" "${CD:-60}" "${CI:-60}" "$SA" "${VE:-1}" "${VP:-1}" "${DIGEST_VIA_EMAIL:-1}" "${DIGEST_VIA_PUSHOVER:-0}" >> "$CONF_FILE"
    [ -f "$ADDON_DIR/dev_rules.conf" ] && . "$ADDON_DIR/dev_rules.conf"; [ -f "$CONF_FILE" ] && . "$CONF_FILE"; sync_cron; write_json "Alerts saved" ;;
  save) IFS='|' read -r DM DH DMI DW SEC AE TM DKM AO AM CD CI SA << EOP
$2
EOP
    touch "$CONF_FILE"; sed -i '/^EMAIL_/d' "$CONF_FILE"
    printf 'EMAIL_DIGEST_MODE="%s"\nEMAIL_DIGEST_HOUR="%s"\nEMAIL_DIGEST_MIN="%s"\nEMAIL_DIGEST_DOW="%s"\nEMAIL_SECTIONS="%s"\nEMAIL_ALERTS_EN="%s"\nEMAIL_TEMP_MAX="%s"\nEMAIL_DISK_MAX="%s"\nEMAIL_ALERT_OFFLINE="%s"\nEMAIL_ALERT_MODS="%s"\nEMAIL_COOLDOWN_MIN="%s"\nEMAIL_CHK_INT_MIN="%s"\nEMAIL_SVC_ALERTS="%s"\n' "${DM:-off}" "${DH:-8}" "${DMI:-0}" "${DW:-0}" "$SEC" "${AE:-0}" "${TM:-85}" "${DKM:-85}" "${AO:-1}" "${AM:-1}" "${CD:-60}" "${CI:-60}" "$SA" >> "$CONF_FILE"
    [ -f "$ADDON_DIR/dev_rules.conf" ] && . "$ADDON_DIR/dev_rules.conf"; [ -f "$CONF_FILE" ] && . "$CONF_FILE"; sync_cron; write_json "Settings saved" ;;
  test) build_and_run "test" ;;
  test_email) build_and_run "test_email" ;;
  test_po) build_and_run "test_po" ;;
  digest) build_and_run "digest" ;;
  check) build_and_run "check" ;;
  *) sync_cron; write_json "" ;;
esac
