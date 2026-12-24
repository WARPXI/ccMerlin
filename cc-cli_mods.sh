#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
CONF="$ADDON_DIR/cc.conf"
badge() { [ "$1" = "1" ] && printf '\033[1;32mON\033[0m' || printf '\033[1;33mOFF\033[0m'; }
while true; do
  MOD_HEALTH_TAB="1"; MOD_DEVICES_TAB="1"
  ADMIN_LOCK_ENABLED="0"; MOD_NTP="0"; MOD_IPV6_DNS="0"
  MOD_WOL_TAB="0"; MOD_SCHED_TAB="0"; MOD_SCRIPTS_TAB="0"
  MOD_EMAIL_TAB="0"; MOD_PUSHOVER="0"; MOD_PORTAL_TAB="0"
  EMAIL_ALERTS_EN="0"; EMAIL_DIGEST_MODE="off"
  [ -f "$CONF" ] && . "$CONF"
  DIG_ON="0"; [ "$EMAIL_DIGEST_MODE" != "off" ] && DIG_ON="1"
  printf '\033[2J\033[H\033[1;36m====================================================================\033[0m\n'
  printf '  \033[1;37mccMerlin Modules Manager (Toggle On/Off; Configure in WebUI)\033[0m\n'
  printf '\033[1;36m====================================================================\033[0m\n'
  printf '  \033[1;32m 1)\033[0m Health & Hardware Telemetry Top Tab   [%b]\n' "$(badge "$MOD_HEALTH_TAB")"
  printf '  \033[1;32m 2)\033[0m Wi-Fi & LAN Devices Top Tab           [%b]\n' "$(badge "$MOD_DEVICES_TAB")"
  printf '  \033[1;32m 3)\033[0m Admin WebUI & SSH Access Control        [%b]\n' "$(badge "$ADMIN_LOCK_ENABLED")"
  printf '  \033[1;32m 4)\033[0m Dynamic Time Scheduling Tab         [%b]\n' "$(badge "$MOD_SCHED_TAB")"
  printf '  \033[1;32m 5)\033[0m ccMerlin User Portal (LAN / VPN)    [%b]\n' "$(badge "$MOD_PORTAL_TAB")"
  printf '  \033[1;32m 6)\033[0m VPN Wake on LAN Tab & Watchdog      [%b]\n' "$(badge "$MOD_WOL_TAB")"
  printf '  \033[1;32m 7)\033[0m Guest/IoT Dual-Stack NTP Relay      [%b]\n' "$(badge "$MOD_NTP")"
  printf '  \033[1;32m 8)\033[0m IPv6 DNS Sync (dnsmasq & Unbound)   [%b]\n' "$(badge "$MOD_IPV6_DNS")"
  printf '  \033[1;32m 9)\033[0m Scripts, Hooks & Logs Top Tab       [%b]\n' "$(badge "$MOD_SCRIPTS_TAB")"
  printf '  \033[1;32m10)\033[0m Notifications Tab (Digests/Alerts)  [%b]\n' "$(badge "$MOD_EMAIL_TAB")"
  printf '  \033[1;32m11)\033[0m Pushover Notification Profiles      [%b]\n' "$(badge "$MOD_PUSHOVER")"
  printf '  \033[1;32m12)\033[0m Critical Health & Service Alerts    [%b]\n' "$(badge "$EMAIL_ALERTS_EN")"
  printf '  \033[1;32m13)\033[0m Scheduled HTML Health Digest        [%b] (%s)\n' "$(badge "$DIG_ON")" "$EMAIL_DIGEST_MODE"
  printf '  \033[1;32m14)\033[0m Send Test HTML Health Email Now\n'
  printf '\033[0;36m--------------------------------------------------------------------\033[0m\n'
  printf '  \033[1;36m e)\033[0m Back to Main Menu\n\033[1;36m====================================================================\033[0m\n'
  echo ""
  printf 'Select [1-14, e]: '; read -r C
  case "$C" in
    1) N=0; [ "$MOD_HEALTH_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set health "$N" ;;
    2) N=0; [ "$MOD_DEVICES_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set devices "$N" ;;
    3) N=0; [ "$ADMIN_LOCK_ENABLED" != "1" ] && N=1; sed -i '/^ADMIN_LOCK_ENABLED=/d' "$CONF" 2>/dev/null; printf 'ADMIN_LOCK_ENABLED="%s"\n' "$N" >> "$CONF"; "$ADDON_DIR/cc-admin_lock.sh" apply ;;
    4) N=0; [ "$MOD_SCHED_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set sched "$N" ;;
    5) N=0; [ "$MOD_PORTAL_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set portal "$N" ;;
    6) N=0; [ "$MOD_WOL_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set wol "$N" ;;
    7) N=0; [ "$MOD_NTP" != "1" ] && N=1; "$ADDON_DIR/cc-ntp.sh" service_event start "cc_ntp_tog_${N}" ;;
    8) N=0; [ "$MOD_IPV6_DNS" != "1" ] && N=1; "$ADDON_DIR/cc-ipv6_dns.sh" toggle "$N" ;;
    9) N=0; [ "$MOD_SCRIPTS_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set scripts "$N" ;;
    10) N=0; [ "$MOD_EMAIL_TAB" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set email "$N" ;;
    11) N=0; [ "$MOD_PUSHOVER" != "1" ] && N=1; "$ADDON_DIR/cc-tab_mods.sh" set pushover "$N" ;;
    12) N=0; [ "$EMAIL_ALERTS_EN" != "1" ] && N=1; touch "$CONF"; sed -i '/^EMAIL_ALERTS_EN=/d' "$CONF"; printf 'EMAIL_ALERTS_EN="%s"\n' "$N" >> "$CONF"; "$ADDON_DIR/cc-email.sh" ;;
    13) M="daily"; [ "$EMAIL_DIGEST_MODE" != "off" ] && M="off"; touch "$CONF"; sed -i '/^EMAIL_DIGEST_MODE=/d' "$CONF"; printf 'EMAIL_DIGEST_MODE="%s"\n' "$M" >> "$CONF"; "$ADDON_DIR/cc-email.sh" ;;
    14) echo "Sending test email via amtm Mail..."; "$ADDON_DIR/cc-email.sh" test && echo "[OK] Test email sent!" || echo "[ERR] Check amtm -> em"; printf "Press Enter..."; read -r _ ;;
    e|E) break ;;
  esac
done
