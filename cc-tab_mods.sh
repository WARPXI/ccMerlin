#!/bin/sh
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
CONF_FILE="$ADDON_DIR/cc.conf"
OUT_JSON="/www/user/cc_tab_mods.json"
[ -f "$CONF_FILE" ] && . "$CONF_FILE"
MOD_WOL_TAB="${MOD_WOL_TAB:-0}"
MOD_SCHED_TAB="${MOD_SCHED_TAB:-0}"
MOD_SCRIPTS_TAB="${MOD_SCRIPTS_TAB:-0}"
MOD_PUSHOVER="${MOD_PUSHOVER:-0}"
MOD_PORTAL_TAB="${MOD_PORTAL_TAB:-${PORTAL_ENABLED:-0}}"
if [ -z "$MOD_EMAIL_TAB" ]; then
  if [ "${EMAIL_DIGEST_MODE:-off}" != "off" ] || [ "${EMAIL_ALERTS_EN:-0}" = "1" ]; then
    MOD_EMAIL_TAB="1"
  else
    MOD_EMAIL_TAB="0"
  fi
fi

write_json() {
  printf '{"wol_tab":%s,"sched_tab":%s,"scripts_tab":%s,"email_tab":%s,"pushover_tab":%s,"portal_tab":%s,"updated":"%s"}\n' \
    "$([ "$MOD_WOL_TAB" = "1" ] && echo true || echo false)" \
    "$([ "$MOD_SCHED_TAB" = "1" ] && echo true || echo false)" \
    "$([ "$MOD_SCRIPTS_TAB" = "1" ] && echo true || echo false)" \
    "$([ "$MOD_EMAIL_TAB" = "1" ] && echo true || echo false)" \
    "$([ "$MOD_PUSHOVER" = "1" ] && echo true || echo false)" \
    "$([ "$MOD_PORTAL_TAB" = "1" ] && echo true || echo false)" \
    "$(date '+%b %d, %Y %I:%M:%S %p')" > "${OUT_JSON}.tmp.$$"
  mv -f "${OUT_JSON}.tmp.$$" "$OUT_JSON" && chmod 644 "$OUT_JSON"
}

set_mod() {
  KEY="$1"; VAL="$2"; [ "$VAL" != "0" ] && VAL="1"
  touch "$CONF_FILE"
  case "$KEY" in
    wol)
      sed -i '/^MOD_WOL_TAB=/d' "$CONF_FILE"
      printf 'MOD_WOL_TAB="%s"\n' "$VAL" >> "$CONF_FILE"
      MOD_WOL_TAB="$VAL"
      if [ "$VAL" = "0" ]; then
        touch "$ADDON_DIR/cc_wol_paused"
        kill $(ps w | awk '/[s]ocat.*RECVFROM:9,/ {print $1}') 2>/dev/null
      else
        rm -f "$ADDON_DIR/cc_wol_paused"
        [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 &
      fi ;;
    sched)
      sed -i '/^MOD_SCHED_TAB=/d; /^TS_LINK_INJECT=/d; /^TS_ENABLED=/d' "$CONF_FILE"
      printf 'MOD_SCHED_TAB="%s"\nTS_LINK_INJECT="%s"\nTS_ENABLED="%s"\n' \
        "$VAL" "$VAL" "$VAL" >> "$CONF_FILE"
      MOD_SCHED_TAB="$VAL"
      if [ "$VAL" = "0" ]; then
        umount /www/ParentalControl.asp 2>/dev/null; rm -f /tmp/cc_ParentalControl.asp
      else
        "$ADDON_DIR/command-center.sh" mount >/dev/null 2>&1 &
      fi
      [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1 & ;;
    portal)
      sed -i '/^MOD_PORTAL_TAB=/d; /^PORTAL_ENABLED=/d' "$CONF_FILE"
      printf 'MOD_PORTAL_TAB="%s"\nPORTAL_ENABLED="%s"\n' "$VAL" "$VAL" >> "$CONF_FILE"
      MOD_PORTAL_TAB="$VAL"; [ "$VAL" = "1" ] && rm -f "$ADDON_DIR/cc_portal_paused"
      [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1
      [ -x "$ADDON_DIR/cc-notify.sh" ] && "$ADDON_DIR/cc-notify.sh" >/dev/null 2>&1 ;;
    pushover)
      sed -i '/^MOD_PUSHOVER=/d' "$CONF_FILE"
      printf 'MOD_PUSHOVER="%s"\n' "$VAL" >> "$CONF_FILE"
      MOD_PUSHOVER="$VAL"
      [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1
      [ -x "$ADDON_DIR/cc-notify.sh" ] && "$ADDON_DIR/cc-notify.sh" >/dev/null 2>&1 ;;
    scripts)
      sed -i '/^MOD_SCRIPTS_TAB=/d' "$CONF_FILE"
      printf 'MOD_SCRIPTS_TAB="%s"\n' "$VAL" >> "$CONF_FILE"
      MOD_SCRIPTS_TAB="$VAL" ;;
    email)
      sed -i '/^MOD_EMAIL_TAB=/d' "$CONF_FILE"
      printf 'MOD_EMAIL_TAB="%s"\n' "$VAL" >> "$CONF_FILE"
      MOD_EMAIL_TAB="$VAL"
      if [ "$VAL" = "0" ]; then
        cru d ccMerlin_email 2>/dev/null
        sed -i '/^EMAIL_DIGEST_MODE=/d; /^EMAIL_ALERTS_EN=/d' "$CONF_FILE"
        printf 'EMAIL_DIGEST_MODE="off"\nEMAIL_ALERTS_EN="0"\n' >> "$CONF_FILE"
        [ -x "$ADDON_DIR/cc-email.sh" ] && "$ADDON_DIR/cc-email.sh" >/dev/null 2>&1 &
      fi ;;
  esac
  write_json
}

case "$1" in
  set) set_mod "$2" "$3" ;;
  *) write_json ;;
esac
