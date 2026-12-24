#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f /tmp/cc_node_hex ] || exit 0
HEX=$(tr -cd '0-9A-Fa-f' < /tmp/cc_node_hex)
rm -f /tmp/cc_node_hex
[ -z "$HEX" ] && exit 0
STR=$(printf '%b' "$(echo "$HEX" | sed 's/../\\x&/g')")
case "$STR" in
  wol_set_po\|*) /jffs/addons/command-center/cc-vpn_wol.sh set_po "${STR#wol_set_po|}"; exit 0 ;;
  wol_set_em\|*) /jffs/addons/command-center/cc-vpn_wol.sh set_em "${STR#wol_set_em|}"; exit 0 ;;
  po_ptl_wd) /jffs/addons/command-center/cc-portal.sh start; exit 0 ;;
  po_ptl_pause) /jffs/addons/command-center/cc-portal.sh pause; exit 0 ;;
  po_ptl_gwifi\|*) /jffs/addons/command-center/cc-portal.sh set_gwifi "${STR#po_ptl_gwifi|}"; exit 0 ;;
  po_ptl_tog\|*) /jffs/addons/command-center/cc-portal.sh toggle "${STR#po_ptl_tog|}"; exit 0 ;;
  po_ptl_auth\|*) /jffs/addons/command-center/cc-portal.sh set_auth "${STR#po_ptl_auth|}"; exit 0 ;;
  po_ptl_en\|*) /jffs/addons/command-center/cc-portal.sh set_ptl_en "${STR#po_ptl_en|}"; exit 0 ;;
  po_prof_save\|*) /jffs/addons/command-center/cc-notify.sh save_prof "${STR#po_prof_save|}"; exit 0 ;;
  po_prof_del\|*) /jffs/addons/command-center/cc-notify.sh del_prof "${STR#po_prof_del|}"; exit 0 ;;
  po_prof_flags\|*) /jffs/addons/command-center/cc-notify.sh set_flags "${STR#po_prof_flags|}"; exit 0 ;;
  po_prof_test\|*) /jffs/addons/command-center/cc-notify.sh test "${STR#po_prof_test|}"; exit 0 ;;
  po_prof_import) /jffs/addons/command-center/cc-notify.sh import_cm; exit 0 ;;
  save_em_dig\|*) /jffs/addons/command-center/cc-email.sh save_dig "${STR#save_em_dig|}"; exit 0 ;;
  save_em_alrt\|*) /jffs/addons/command-center/cc-email.sh save_alrt "${STR#save_em_alrt|}"; exit 0 ;;
  save_email_mod\|*) /jffs/addons/command-center/cc-email.sh save "${STR#save_email_mod|}"; exit 0 ;;
  test_email_mod) /jffs/addons/command-center/cc-email.sh test_email; exit 0 ;;
  test_po_sum) /jffs/addons/command-center/cc-email.sh test_po; exit 0 ;;
  toggle_ipv6_dns\|*) /jffs/addons/command-center/cc-ipv6_dns.sh toggle "${STR#toggle_ipv6_dns|}"; exit 0 ;;
  set_tab_mod\|*) R="${STR#set_tab_mod|}"; /jffs/addons/command-center/cc-tab_mods.sh set "${R%%|*}" "${R#*|}"; exit 0 ;;
  save_admin_lock\|*) /jffs/addons/command-center/cc-admin_lock.sh save_raw "${STR#save_admin_lock|}"; exit 0 ;;
  test_ip\|*) ${ADDON_DIR}/node-manager.sh test_ip "${STR#test_ip|}"; exit 0 ;;
  del_ip\|*) ${ADDON_DIR}/node-manager.sh del_ip "${STR#del_ip|}"; exit 0 ;;
  save_dev_colors\|*)
    IFS='|' read -r SW SR RW RR NW NR CW CR DW DR PW PR VW VR << EOP
${STR#save_dev_colors|}
EOP
    CONF="${ADDON_DIR}/dev_rules.conf"; touch "$CONF"; sed -i '/^DEV_\(STAB\|RSSI\|SNR\|CPU\|RAD\|PCT\|NVR\)_/d' "$CONF"
    printf 'DEV_STAB_WARN_MIN="%s"\nDEV_STAB_RED_MIN="%s"\nDEV_RSSI_WARN="%s"\nDEV_RSSI_RED="%s"\nDEV_SNR_WARN="%s"\nDEV_SNR_RED="%s"\nDEV_CPU_WARN="%s"\nDEV_CPU_RED="%s"\nDEV_RAD_WARN="%s"\nDEV_RAD_RED="%s"\nDEV_PCT_WARN="%s"\nDEV_PCT_RED="%s"\nDEV_NVR_WARN="%s"\nDEV_NVR_RED="%s"\n' "${SW:-1}" "${SR:-10}" "${RW:--67}" "${RR:--73}" "${NW:-24}" "${NR:-15}" "${CW:-78}" "${CR:-90}" "${DW:-65}" "${DR:-78}" "${PW:-70}" "${PR:-85}" "${VW:-92}" "${VR:-96}" >> "$CONF"
    ${ADDON_DIR}/command-center.sh mount >/dev/null 2>&1; exit 0 ;;
  save_dev_rules\|*)
    PAY="${STR#save_dev_rules|}"
    CONF="${ADDON_DIR}/dev_rules.conf"
    JOUT="/www/user/cc_dev_rules.json"
    IK=$(printf '%s' "$PAY" | awk -F'|' '{print $1}' | tr -d '"\\`$\r\n')
    IS=$(printf '%s' "$PAY" | awk -F'|' '{print $2}' | tr -d '"\\`$\r\n')
    ID=$(printf '%s' "$PAY" | awk -F'|' '{print $3}' | tr -d '"\\`$\r\n')
    WK=$(printf '%s' "$PAY" | awk -F'|' '{print $4}' | tr -d '"\\`$\r\n')
    WB=$(printf '%s' "$PAY" | awk -F'|' '{print $5}' | tr -d '"\\`$\r\n')
    WE=$(printf '%s' "$PAY" | awk -F'|' '{print $6}' | tr -d '"\\`$\r\n')
    WW=$(printf '%s' "$PAY" | awk -F'|' '{print $7}' | tr -cd '0-9'); [ -z "$WW" ] && WW=45
    WV=$(printf '%s' "$PAY" | awk -F'|' '{print $8}' | tr -cd '0-9'); [ -z "$WV" ] && WV=15
    NT=$(printf '%s' "$PAY" | awk -F'|' '{print $9}' | tr -cd '0-9'); [ -z "$NT" ] && NT=5
    HW=$(printf '%s' "$PAY" | awk -F'|' '{print $10}' | tr -cd '0-9'); [ -z "$HW" ] && HW=85
        PO=$(printf '%s' "$PAY" | awk -F'|' '{print $11}' | tr -cd '0-9.,'); [ -z "$PO" ] && PO="3,5,10,15,30,0"
    EC=$(printf '%s' "$PAY" | awk -F'|' '{print $12}' | tr -cd '0-9,'); [ -z "$EC" ] && EC="15,30,60,360"
    ET=$(printf '%s' "$PAY" | awk -F'|' '{print $13}' | tr -cd '0-9'); [ -z "$ET" ] && ET=85
    ED=$(printf '%s' "$PAY" | awk -F'|' '{print $14}' | tr -cd '0-9'); [ -z "$ED" ] && ED=85
    ECD=$(printf '%s' "$PAY" | awk -F'|' '{print $15}' | tr -cd '0-9')
    SRM=$(printf '%s' "$PAY" | awk -F'|' '{print $16}' | tr -cd '0-9'); [ -z "$SRM" ] && SRM=10; [ -z "$ECD" ] && ECD=60
    WAO=$(printf '%s' "$PAY" | awk -F'|' '{print $17}' | tr -cd '0-9'); [ -z "$WAO" ] && WAO=5
    [ -f "$CONF" ] && grep -v '^DEV_' "$CONF" > "${CONF}.tmp" || : > "${CONF}.tmp"
    cat << RCEOF >> "${CONF}.tmp"
DEV_IOT_KEYWORDS="${IK}"
DEV_IOT_SUBNETS="${IS}"
DEV_IOT_SSIDS="${ID}"
DEV_WOL_INC_KW="${WK}"
DEV_WOL_INC_BR="${WB}"
DEV_WOL_EXC_KW="${WE}"
DEV_WOL_WAIT_SEC="${WW}"
DEV_WOL_BLOCK_VERIFY_SEC="${WV}"
DEV_NODE_SSH_TIMEOUT="${NT}"
DEV_HEALTH_WARN_PCT="${HW}"
DEV_WOL_POLL_OPTS="${PO}"
DEV_EM_CHK_OPTS="${EC}"
DEV_EM_DEF_TEMP="${ET}"
DEV_EM_DEF_DISK="${ED}"
DEV_EM_DEF_CD="${ECD}"
DEV_STAB_RED_MIN="${SRM}"
DEV_WOL_ALREADY_ON_SEC="${WAO}"
RCEOF
    mv -f "${CONF}.tmp" "$CONF"
    ${ADDON_DIR}/command-center.sh mount >/dev/null 2>&1
    printf '{"ok":true,"msg":"Saved"}' > /www/user/cc_node_res.json.tmp && mv -f /www/user/cc_node_res.json.tmp /www/user/cc_node_res.json
    ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 &
    exit 0 ;;
esac
OLD_IP=$(echo "$STR" | awk -F'|' '{print $2}')
TIP=$(echo "$STR" | awk -F'|' '{print $3}')
NUSER=$(echo "$STR" | awk -F'|' '{print $4}')
NPORT=$(echo "$STR" | awk -F'|' '{print $5}')
NKEY=$(echo "$STR" | awk -F'|' '{print $6}')
NPASS=$(echo "$STR" | awk -F'|' '{print $7}')
${ADDON_DIR}/node-manager.sh save_node "$OLD_IP" "$TIP" "$NUSER" "$NPORT" "$NKEY" "$NPASS"
