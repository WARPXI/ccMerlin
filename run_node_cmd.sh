#!/bin/sh
[ -f /tmp/cc_node_hex ] || exit 0
HEX=$(cat /tmp/cc_node_hex)
rm -f /tmp/cc_node_hex
[ -z "$HEX" ] && exit 0
STR=$(printf '%b' "$(echo "$HEX" | sed 's/../\\x&/g')")
case "$STR" in
  test_ip\|*) /jffs/addons/command-center/node-manager.sh test_ip "${STR#test_ip|}"; exit 0 ;;
  del_ip\|*) /jffs/addons/command-center/node-manager.sh del_ip "${STR#del_ip|}"; exit 0 ;;
esac
OLD_IP=$(echo "$STR" | awk -F'|' '{print $2}')
TIP=$(echo "$STR" | awk -F'|' '{print $3}')
NUSER=$(echo "$STR" | awk -F'|' '{print $4}')
NPORT=$(echo "$STR" | awk -F'|' '{print $5}')
NKEY=$(echo "$STR" | awk -F'|' '{print $6}')
NPASS=$(echo "$STR" | awk -F'|' '{print $7}')
/jffs/addons/command-center/node-manager.sh save_node "$OLD_IP" "$TIP" "$NUSER" "$NPORT" "$NKEY" "$NPASS"
