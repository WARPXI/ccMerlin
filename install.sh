#!/bin/sh
# ccMerlin v1.2.0 Installer for Asuswrt-Merlin
VERSION="1.2.0"
ADDON_DIR="/jffs/addons/command-center"
H="raw.""githubusercontent.com"
GITHUB_RAW="https://${H}/WARPXI/ccMerlin/${CC_BRANCH:-main}"; CB="?t=$(date +%s)"
BAR="================================================================================================"

C_CYN='\033[1;36m'
C_YEL='\033[1;33m'
C_GRN='\033[1;32m'
C_RED='\033[1;31m'
C_WHT='\033[1;37m'
C_RST='\033[0m'

clear
printf "${C_CYN}%s\n" "$BAR"
printf "  ccMerlin v%s — Single/Multi-Node Command Center — Telemetry, Health, Security & Scripts\n" "$VERSION"
printf "%s${C_RST}\n" "$BAR"
printf "${C_YEL}  DISCLAIMER & BACKUP NOTICE:${C_RST}\n"
printf "  ccMerlin is an independent community addon provided \"AS IS\"\n"
printf "  without warranty of any kind. It is not affiliated with or\n"
printf "  endorsed by ASUS or Eric Sauvageau (RMerl).\n\n"
printf "  You assume all risk for installing and using third-party\n"
printf "  scripts on your router. Always save a current JFFS & NVRAM\n"
printf "  backup (Administration -> Restore/Save/Upload Setting or\n"
printf "  BACKUPMON) before installing or updating router addons.\n"
printf "${C_CYN}%s${C_RST}\n" "$BAR"
printf "${C_WHT}Do you accept and wish to install ccMerlin v%s? [y/N]: ${C_RST}" "$VERSION"
read -r ACCEPT
case "$ACCEPT" in
    y|Y|yes|YES) ;;
    *) printf "${C_RED}Installation cancelled. No changes were made.${C_RST}\n"; exit 0 ;;
esac

echo ""
printf "${C_CYN}Downloading ccMerlin v%s files...${C_RST}\n" "$VERSION"
mkdir -p "$ADDON_DIR"
FILES="command-center.sh cc-lib.sh cc-notify.sh cc-portal.sh cc-portal-render.sh cc-portal-render-sub.sh cc-portal-ui.js command-center.asp cc-health.sh cc-vpn_wol.sh cc-historic_devices.sh node-manager.sh save_tag.sh run_node_cmd.sh cc-timesched.sh cc-ntp.sh cc-admin_lock.sh cc-modules.js cc-tab_mods.sh cc-ipv6_dns.sh cc-email.sh cc-cli_mods.sh cc-stability.sh cc-ui_plugins.js"
TOT=$(echo $FILES | wc -w); CUR=0
for f in command-center.sh cc-lib.sh cc-notify.sh cc-portal.sh cc-portal-render.sh cc-portal-render-sub.sh cc-portal-ui.js command-center.asp cc-health.sh cc-vpn_wol.sh cc-historic_devices.sh node-manager.sh save_tag.sh run_node_cmd.sh cc-timesched.sh cc-ntp.sh cc-admin_lock.sh cc-modules.js cc-tab_mods.sh cc-ipv6_dns.sh cc-email.sh cc-cli_mods.sh cc-stability.sh cc-ui_plugins.js; do
    CUR=$((CUR+1))
    printf "\r  [%2d/%2d] Downloading %-28s" "$CUR" "$TOT" "$f"
    if ! curl -fsSL --retry 2 "${GITHUB_RAW}/${f}${CB}" -o "${ADDON_DIR}/${f}" || [ ! -s "${ADDON_DIR}/${f}" ]; then
        printf " ${C_RED}✖\n  [ERR] Failed to download %s${C_RST}\n" "$f"; exit 1
    fi
    printf " ${C_GRN}✔${C_RST}"
done; echo ""

printf "  [ 10%%] Verifying SHA-256 checksums...\r"
if ! curl -fsSL --retry 2 "${GITHUB_RAW}/SHA256SUMS${CB}" -o "${ADDON_DIR}/SHA256SUMS" || [ ! -s "${ADDON_DIR}/SHA256SUMS" ]; then
    printf "\n  ${C_RED}[ERR] Failed to download SHA256SUMS. Aborting.${C_RST}\n"; rm -rf "$ADDON_DIR"; exit 1
fi
cc_sha256() { which sha256sum >/dev/null 2>&1 && sha256sum "$1" 2>/dev/null | awk '{print $1}' || openssl dgst -sha256 "$1" 2>/dev/null | awk '{print $NF}'; }
while read -r _exp _fn; do
    [ -z "$_exp" ] || [ -z "$_fn" ] && continue
    _got=$(cc_sha256 "${ADDON_DIR}/${_fn}")
    if [ "$_got" != "$_exp" ]; then
        printf "\n  ${C_RED}[ERR] SHA-256 checksum mismatch on %s. Aborting.${C_RST}\n" "$_fn"; rm -rf "$ADDON_DIR"; exit 1
    fi
done < "${ADDON_DIR}/SHA256SUMS"
printf "  [ 15%%] Verifying script syntax...   \r"
B64_OK=0; for _u in base64 openssl jq; do which "$_u" >/dev/null 2>&1 && B64_OK=1; done
[ "$B64_OK" = "1" ] || printf "\n  ${C_YEL}[WARN] Neither base64, openssl, nor jq found; script cache encoding may fail.${C_RST}\n"
chmod 755 "${ADDON_DIR}/"*.sh
chmod 644 "${ADDON_DIR}/"*.js "${ADDON_DIR}/"*.asp
for s in "${ADDON_DIR}/"*.sh; do
    if ! sh -n "$s"; then
        printf "\n  ${C_RED}[ERR] Syntax check failed in %s. Aborting.${C_RST}\n" "$(basename "$s")"
        exit 1
    fi
done

printf "  [ 35%%] Registering CLI & Merlin hooks...\r"
if [ -d /opt/bin ]; then
    ln -sf "${ADDON_DIR}/command-center.sh" /opt/bin/ccmerlin
    ln -sf "${ADDON_DIR}/command-center.sh" /opt/bin/rcc
fi
touch /jffs/configs/profile.add
sed -i '/command-center\.sh/d' /jffs/configs/profile.add
printf "alias ccmerlin='/jffs/addons/command-center/command-center.sh'\nalias rcc='/jffs/addons/command-center/command-center.sh'\n" >> /jffs/configs/profile.add

[ -f "${ADDON_DIR}/cc.conf" ] || printf 'ADMIN_LOCK_ENABLED="0"\nMOD_NTP="0"\nMOD_IPV6_DNS="0"\nMOD_WOL_TAB="0"\nMOD_SCHED_TAB="0"\nMOD_SCRIPTS_TAB="0"\nMOD_EMAIL_TAB="0"\nTS_ENABLED="0"\nTS_LINK_INJECT="0"\n' > "${ADDON_DIR}/cc.conf"

for HK in /jffs/scripts/services-start /jffs/scripts/firewall-start /jffs/scripts/service-event /jffs/scripts/service-event-end; do
    [ -f "$HK" ] || printf '#!/bin/sh\n' > "$HK"
    chmod 755 "$HK"
done

sed -i '/\/jffs\/addons\/command-center/d; /ccMerlin/d' /jffs/scripts/services-start /jffs/scripts/firewall-start /jffs/scripts/service-event /jffs/scripts/service-event-end
printf '\n# [ccMerlin] Boot & WebUI startup\n/jffs/addons/command-center/command-center.sh mount &\n' >> /jffs/scripts/services-start
printf '\n# [ccMerlin] Firewall rules enforcement\n/jffs/addons/command-center/command-center.sh reapply_blocks &\n/jffs/addons/command-center/cc-admin_lock.sh apply &\n/jffs/addons/command-center/cc-portal.sh watchdog &\n' >> /jffs/scripts/firewall-start
cat << 'SEEOF' >> /jffs/scripts/service-event

# [ccMerlin] WebUI & module service-event dispatcher
case "$2" in
  command_center_*|start_command_center_*)
    /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
  cc_h_*|start_cc_h_*)
    /jffs/addons/command-center/cc-health.sh service_event "$1" "$2" & ;;
  cc_hist_*|start_cc_hist_*)
    /jffs/addons/command-center/cc-historic_devices.sh service_event "$1" "$2" & ;;
  cc_w_*|start_cc_w_*)
    /jffs/addons/command-center/cc-vpn_wol.sh service_event "$1" "$2" & ;;
  cc_d_*|start_cc_d_*|cc_t*|start_cc_t*|cc_ntp_*|start_cc_ntp_*|cc_n*|start_cc_n*)
    /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
  *ipv6*|*wan*|*dnsmasq*|*unbound*)
    [ -x /jffs/addons/command-center/cc-ipv6_dns.sh ] && /jffs/addons/command-center/cc-ipv6_dns.sh & ;;
esac # [/ccMerlin]
SEEOF

printf "  [ 55%%] Mounting WebUI tab & services...   \r"
"${ADDON_DIR}/command-center.sh" mount >/dev/null 2>&1
printf "  [ 75%%] Scanning initial client telemetry...\r"
"${ADDON_DIR}/command-center.sh" refresh >/dev/null 2>&1
printf "  [ 90%%] Collecting router & addon health... \r"
"${ADDON_DIR}/cc-health.sh" refresh >/dev/null 2>&1
printf "  [100%%] Setup complete!                     \n\n"
printf "${C_GRN}✔ ccMerlin v%s installed!${C_RST} Open ${C_WHT}Addons -> ccMerlin${C_RST} in the WebUI, or run ${C_WHT}ccmerlin${C_RST} / ${C_WHT}rcc${C_RST} in SSH.\n" "$VERSION"
