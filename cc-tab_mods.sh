#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
CONF="$ADDON_DIR/cc.conf"
OUT_JSON="/www/user/cc_tab_mods.json"

[ -f "$CONF" ] || touch "$CONF"
. "$CONF"

set_cfg() {
  K="$1"; V="$2"
  sed -i "/^${K}=/d" "$CONF"
  printf '%s="%s"\n' "$K" "$V" >> "$CONF"
}

write_status() {
  . "$CONF"
  b() { [ "$1" = "1" ] && echo true || echo false; }
  printf '{"health_tab":%s,"devices_tab":%s,"wol_tab":%s,"sched_tab":%s,"scripts_tab":%s,"email_tab":%s,"portal_tab":%s,"pushover_tab":%s}\n' \
    "$(b "${MOD_HEALTH_TAB:-1}")" "$(b "${MOD_DEVICES_TAB:-1}")" "$(b "${MOD_WOL_TAB:-0}")" "$(b "${MOD_SCHED_TAB:-0}")" \
    "$(b "${MOD_SCRIPTS_TAB:-0}")" "$(b "${MOD_EMAIL_TAB:-0}")" "$(b "${MOD_PORTAL_TAB:-0}")" "$(b "${MOD_PUSHOVER:-0}")" > "${OUT_JSON}.tmp.$$"
  mv -f "${OUT_JSON}.tmp.$$" "$OUT_JSON" && chmod 644 "$OUT_JSON"
}

toggle_mod() {
  MOD="$1"; VAL="$2"
  case "$MOD" in
    health)
      set_cfg MOD_HEALTH_TAB "$VAL"
      if [ "$VAL" = "0" ] && [ "${MOD_SCRIPTS_TAB:-0}" != "1" ] && [ "${EMAIL_ALERTS_EN:-0}" != "1" ]; then
        cru d ccMerlin_health 2>/dev/null
      else
        cru a ccMerlin_health "*/5 * * * * /jffs/addons/command-center/cc-health.sh cron"
        [ "$VAL" = "1" ] && [ -x "$ADDON_DIR/cc-health.sh" ] && "$ADDON_DIR/cc-health.sh" refresh >/dev/null 2>&1 &
      fi ;;
    devices)
      set_cfg MOD_DEVICES_TAB "$VAL"
      if [ "$VAL" = "0" ]; then
        cru d ccMerlin_telemetry 2>/dev/null
      else
        cru a ccMerlin_telemetry "*/2 * * * * /jffs/addons/command-center/command-center.sh cron_refresh"
        [ "$VAL" = "1" ] && [ -x "$ADDON_DIR/command-center.sh" ] && "$ADDON_DIR/command-center.sh" refresh >/dev/null 2>&1 &
      fi ;;
    wol)
      if [ "$VAL" = "0" ]; then
        set_cfg MOD_WOL_TAB 0
        touch "$ADDON_DIR/cc_wol_paused"
        umount /www/Main_WOL_Content.asp 2>/dev/null
        for _wp in $(ps w | awk '/cc_wol_paused|cc_wol_loop|UDP4-RECVFROM:9/{print $1}'); do kill -9 "$_wp" 2>/dev/null; done
        rm -f /tmp/cc_wol_loop.pid
        logger -t ccMerlin "Disabled VPN Wake-on-LAN module"
      else
        set_cfg MOD_WOL_TAB 1
        rm -f "$ADDON_DIR/cc_wol_paused"
        [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 &
        if ! ps w | grep -q "[c]c_wol_paused"; then
          /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 &
        fi
        logger -t ccMerlin "Enabled VPN Wake-on-LAN module"
      fi ;;
    sched)
      if [ "$VAL" = "0" ]; then
        set_cfg MOD_SCHED_TAB 0
        set_cfg TS_ENABLED 0
        umount /www/ParentalControl.asp 2>/dev/null
        cru d ccMerlin_timesched 2>/dev/null
        [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1 &
        logger -t ccMerlin "Disabled Dynamic Time Scheduling module"
      else
        set_cfg MOD_SCHED_TAB 1
        set_cfg TS_ENABLED 1
        cru a ccMerlin_timesched "* * * * * /jffs/addons/command-center/cc-timesched.sh sync"
        [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1 &
        "$ADDON_DIR/command-center.sh" mount >/dev/null 2>&1 & logger -t ccMerlin "Enabled Dynamic Time Scheduling module"
      fi ;;
    scripts)
      set_cfg MOD_SCRIPTS_TAB "$VAL"
      if [ "$VAL" = "1" ]; then
        cru a ccMerlin_health "*/5 * * * * /jffs/addons/command-center/cc-health.sh cron"
      elif [ "${MOD_HEALTH_TAB:-1}" != "1" ] && [ "${EMAIL_ALERTS_EN:-0}" != "1" ]; then
        cru d ccMerlin_health 2>/dev/null
      fi ;;
    email)
      if [ "$VAL" = "0" ]; then
        set_cfg MOD_EMAIL_TAB 0
        set_cfg EMAIL_DIGEST_MODE off
        set_cfg EMAIL_ALERTS_EN 0
        cru d ccMerlin_email 2>/dev/null
        cru d ccMerlin_alertchk 2>/dev/null
        [ "${MOD_HEALTH_TAB:-1}" != "1" ] && [ "${MOD_SCRIPTS_TAB:-0}" != "1" ] && cru d ccMerlin_health 2>/dev/null
        logger -t ccMerlin "Disabled Notifications module"
      else
        set_cfg MOD_EMAIL_TAB 1
        [ -x "$ADDON_DIR/cc-email.sh" ] && "$ADDON_DIR/cc-email.sh" sync_cron >/dev/null 2>&1 &
        logger -t ccMerlin "Enabled Notifications module"
      fi ;;
    pushover)
      set_cfg MOD_PUSHOVER "$VAL"
      [ -x "$ADDON_DIR/cc-notify.sh" ] && "$ADDON_DIR/cc-notify.sh" >/dev/null 2>&1 & ;;
    admin_lock)
      set_cfg ADMIN_LOCK_ENABLED "$VAL"
      [ -x "$ADDON_DIR/cc-admin_lock.sh" ] && "$ADDON_DIR/cc-admin_lock.sh" apply >/dev/null 2>&1 & ;;
    portal)
      set_cfg MOD_PORTAL_TAB "$VAL"
      set_cfg PORTAL_ENABLED "$VAL"
      [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1 & ;;
  esac
  write_status
}

[ "$1" = "set" ] && shift
case "$1" in
  status|"") write_status ;;
  health|devices|wol|sched|scripts|email|portal|pushover|admin_lock) toggle_mod "$1" "${2:-0}" ;;
esac
