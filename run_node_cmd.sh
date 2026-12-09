#!/bin/sh
[ -f /tmp/cc_node_hex ] || exit 0
HEX=$(tr -cd '0-9A-Fa-f' < /tmp/cc_node_hex)
rm -f /tmp/cc_node_hex
[ -z "$HEX" ] && exit 0
STR=$(printf '%b' "$(echo "$HEX" | sed 's/../\\x&/g')")
case "$STR" in
  test_ip\|*) /jffs/addons/command-center/node-manager.sh test_ip "${STR#test_ip|}"; exit 0 ;;
  del_ip\|*) /jffs/addons/command-center/node-manager.sh del_ip "${STR#del_ip|}"; exit 0 ;;
  save_dev_rules\|*)
    PAY="${STR#save_dev_rules|}"
    CONF="/jffs/addons/command-center/dev_rules.conf"
    JOUT="/www/user/cc_dev_rules.json"
    IK=$(printf '%s' "$PAY" | awk -F'|' '{print $1}' | tr -d '"\\`$')
    IS=$(printf '%s' "$PAY" | awk -F'|' '{print $2}' | tr -d '"\\`$')
    ID=$(printf '%s' "$PAY" | awk -F'|' '{print $3}' | tr -d '"\\`$')
    WK=$(printf '%s' "$PAY" | awk -F'|' '{print $4}' | tr -d '"\\`$')
    WB=$(printf '%s' "$PAY" | awk -F'|' '{print $5}' | tr -d '"\\`$')
    WE=$(printf '%s' "$PAY" | awk -F'|' '{print $6}' | tr -d '"\\`$')
    WW=$(printf '%s' "$PAY" | awk -F'|' '{print $7}' | tr -cd '0-9'); [ -z "$WW" ] && WW=45
    WV=$(printf '%s' "$PAY" | awk -F'|' '{print $8}' | tr -cd '0-9'); [ -z "$WV" ] && WV=15
    NT=$(printf '%s' "$PAY" | awk -F'|' '{print $9}' | tr -cd '0-9'); [ -z "$NT" ] && NT=5
    HW=$(printf '%s' "$PAY" | awk -F'|' '{print $10}' | tr -cd '0-9'); [ -z "$HW" ] && HW=85
        PO=$(printf '%s' "$PAY" | awk -F'|' '{print $11}' | tr -cd '0-9.,'); [ -z "$PO" ] && PO="3,5,10,15,30,0"
    cat << RCEOF > "${CONF}.tmp"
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
RCEOF
    mv -f "${CONF}.tmp" "$CONF"
    printf '{"ok":true,"iot_kw":"%s","iot_sub":"%s","iot_ssid":"%s","wol_kw":"%s","wol_br":"%s","wol_ex":"%s","wol_wait":%s,"wol_blk":%s,"node_to":%s,"hlt_warn":%s,"wol_poll_opts":"%s"}\n' \
      "$IK" "$IS" "$ID" "$WK" "$WB" "$WE" "$WW" "$WV" "$NT" "$HW" "$PO" > "${JOUT}.tmp" && mv -f "${JOUT}.tmp" "$JOUT"
    printf "{"ok":true,"msg":"Saved"}" > /www/user/cc_node_res.json.tmp && mv -f /www/user/cc_node_res.json.tmp /www/user/cc_node_res.json
    /jffs/addons/command-center/command-center.sh refresh >/dev/null 2>&1 &
    exit 0 ;;
esac
OLD_IP=$(echo "$STR" | awk -F'|' '{print $2}')
TIP=$(echo "$STR" | awk -F'|' '{print $3}')
NUSER=$(echo "$STR" | awk -F'|' '{print $4}')
NPORT=$(echo "$STR" | awk -F'|' '{print $5}')
NKEY=$(echo "$STR" | awk -F'|' '{print $6}')
NPASS=$(echo "$STR" | awk -F'|' '{print $7}')
/jffs/addons/command-center/node-manager.sh save_node "$OLD_IP" "$TIP" "$NUSER" "$NPORT" "$NKEY" "$NPASS"
