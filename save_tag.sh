#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
exec 9>/tmp/cc_save_tag.fd
_w=0; while ! flock -n 9; do [ $_w -ge 15 ] && exit 0; sleep 1; _w=$((_w+1)); done
TAG_DB="$ADDON_DIR/device_tags.db"
CUSTOM_TAG_DB="$ADDON_DIR/custom_labels.db"
DATA_OUT="/www/user/command_center_data.json"
CMAC=$(cat /tmp/cc_tag_mac 2>/dev/null)
HEX=$(tr -cd '0-9A-Fa-f' < /tmp/cc_tag_hex 2>/dev/null)
[ -z "$CMAC" ] && exit 0
NEW_TAG=$(echo "$HEX" | sed 's/../\\x&/g' | xargs -0 printf "%b" 2>/dev/null | tr -cd 'A-Za-z0-9 &/_-')
if [ "$CMAC" = "DEL" ]; then
  touch "$CUSTOM_TAG_DB"
  grep -Fxv "$NEW_TAG" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp.$$" || true
  mv -f "${CUSTOM_TAG_DB}.tmp.$$" "$CUSTOM_TAG_DB"
  NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB")
  sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":[${NL}]/" "$DATA_OUT"
  ${ADDON_DIR}/command-center.sh refresh &
  exit 0
fi
MAC=$(echo "$CMAC" | sed 's/../&:/g; s/:$//' | tr 'a-z' 'A-Z')
case "$NEW_TAG" in
  SPD_*)
    LDB="$ADDON_DIR/link_overrides.db"; touch "$LDB"
    SVAL="${NEW_TAG#SPD_}"
    grep -vi "^${MAC}|" "$LDB" > "${LDB}.tmp.$$" || true
    [ "$SVAL" != "AUTO" ] && [ -n "$SVAL" ] && echo "${MAC}|${SVAL}" >> "${LDB}.tmp.$$"
    mv -f "${LDB}.tmp.$$" "$LDB"
    ${ADDON_DIR}/command-center.sh refresh &
    exit 0
    ;;
esac
touch "$TAG_DB"
awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp.$$"
[ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && [ "$NEW_TAG" != "NONE" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp.$$"
mv -f "${TAG_DB}.tmp.$$" "$TAG_DB"
touch "$CUSTOM_TAG_DB"
case "$NEW_TAG" in
  ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;;
  *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;;
esac
NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB")
sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":[${NL}]/" "$DATA_OUT"
${ADDON_DIR}/command-center.sh refresh &
