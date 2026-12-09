#!/bin/sh
# ============================================================================
# ccMerlin Installer (v1.1.0) - Router Command Center for Asuswrt-Merlin
# ============================================================================
GITHUB_RAW="https://raw.githubusercontent.com/WARPXI/ccMerlin/main"
ADDON_DIR="/jffs/addons/command-center"

if [ "$1" != "-y" ] && [ "$1" != "--yes" ]; then
    printf '\n\033[1;36m============================================================\033[0m\n'
    printf '  \033[1;37mccMerlin v1.1.0 — Router Command Center for Asuswrt-Merlin\033[0m\n'
    printf '\033[1;36m============================================================\033[0m\n'
    printf '  \033[1;33mDISCLAIMER & BACKUP NOTICE:\033[0m\n'
    printf '  ccMerlin is an independent community addon provided "AS IS"\n'
    printf '  without warranty of any kind. It is not affiliated with or\n'
    printf '  endorsed by ASUS or Eric Sauvageau (RMerl).\n\n'
    printf '  You assume all risk for installing and using third-party\n'
    printf '  scripts on your router. Always save a current JFFS & NVRAM\n'
    printf '  backup (Administration -> Restore/Save/Upload Setting or\n'
    printf '  BACKUPMON) before installing or updating router addons.\n'
    printf '\033[1;36m============================================================\033[0m\n'
    printf 'Do you accept and wish to install ccMerlin v1.1.0? [y/N]: '
    if [ -r /dev/tty ]; then read -r ACCEPT < /dev/tty; else read -r ACCEPT; fi
    case "$ACCEPT" in
        y|Y|yes|YES) ;;
        *) echo "Installation cancelled. No changes were made."; exit 0 ;;
    esac
fi

if ! which socat >/dev/null 2>&1; then
    if [ -x /opt/bin/opkg ]; then
        if [ "$1" = "-y" ] || [ "$1" = "--yes" ]; then
            INST_SOC="y"
        else
            printf '\n\033[1;33msocat\033[0m (used for VPN-to-LAN Wake-on-LAN relay) is not installed.\n'
            printf 'Install socat via Entware now? [Y/n]: '
            if [ -r /dev/tty ]; then read -r INST_SOC < /dev/tty; else read -r INST_SOC; fi
        fi
        case "$INST_SOC" in
            n|N|no|NO) echo "Skipping socat (WebUI direct Wake Now will still work via ether-wake)." ;;
            *) echo "Installing socat via Entware..."; /opt/bin/opkg update && /opt/bin/opkg install socat ;;
        esac
    else
        printf '\n\033[1;33mNote:\033[0m Entware is not installed. Core ccMerlin features & direct WebUI Wake Now\n'
        printf 'work without Entware, but Entware + socat (via amtm -> ep) is recommended for\n'
        printf 'remote VPN magic-packet Wake-on-LAN relaying.\n'
    fi
fi

mkdir -p "$ADDON_DIR"
echo ""
echo "Downloading ccMerlin v1.1.0 files..."
for f in command-center.sh command-center.asp cc-health.sh cc-vpn_wol.sh cc-historic_devices.sh node-manager.sh save_tag.sh run_node_cmd.sh; do
    if ! curl -fsSL --retry 2 "${GITHUB_RAW}/${f}" -o "${ADDON_DIR}/${f}"; then
        echo "Failed to download ${f}. Aborting."
        exit 1
    fi
done

chmod +x "${ADDON_DIR}/"*.sh
for s in command-center.sh cc-health.sh cc-vpn_wol.sh cc-historic_devices.sh node-manager.sh save_tag.sh run_node_cmd.sh; do
    if ! sh -n "${ADDON_DIR}/${s}"; then
        echo "Syntax check failed on ${s}. Aborting."
        exit 1
    fi
done

if [ -d /opt/bin ]; then
    ln -sf "${ADDON_DIR}/command-center.sh" /opt/bin/rcc
    ln -sf "${ADDON_DIR}/command-center.sh" /opt/bin/ccmerlin
    [ -L /opt/bin/cc ] && readlink /opt/bin/cc 2>/dev/null | grep -q "command-center.sh" && rm -f /opt/bin/cc
fi

for H in /jffs/scripts/services-start /jffs/scripts/service-event /jffs/scripts/firewall-start; do
    if [ ! -f "$H" ]; then printf '#!/bin/sh\n' > "$H"; chmod +x "$H"; fi
done

sed -i '/command-center/d' /jffs/scripts/services-start /jffs/scripts/service-event /jffs/scripts/firewall-start 2>/dev/null
awk '/^case "\$2" in[[:space:]]*$/{buf=$0; getline; if($0 ~ /^esac[[:space:]]*$/) next; print buf} {print}' /jffs/scripts/service-event > /tmp/cc_se_cln.$$ && [ -s /tmp/cc_se_cln.$$ ] && cat /tmp/cc_se_cln.$$ > /jffs/scripts/service-event; rm -f /tmp/cc_se_cln.$$
printf '/jffs/addons/command-center/command-center.sh mount &\n' >> /jffs/scripts/services-start
printf '/jffs/addons/command-center/command-center.sh reapply_blocks &\n' >> /jffs/scripts/firewall-start
cat << 'EVEOF' >> /jffs/scripts/service-event
case "$2" in # command-center
  command_center_*|start_command_center_*) /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
  cc_h_*|start_cc_h_*) /jffs/addons/command-center/cc-health.sh service_event "$1" "$2" & ;;
  cc_hist_*|start_cc_hist_*) /jffs/addons/command-center/cc-historic_devices.sh service_event "$1" "$2" & ;;
  cc_w_*|start_cc_w_*) /jffs/addons/command-center/cc-vpn_wol.sh service_event "$1" "$2" & ;;
  cc_d_*|start_cc_d_*|cc_t*|start_cc_t*|cc_n*|start_cc_n*) /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
esac # command-center
EVEOF

"${ADDON_DIR}/command-center.sh" mount
"${ADDON_DIR}/command-center.sh" refresh
"${ADDON_DIR}/cc-health.sh" refresh
echo "✔ ccMerlin v1.1.0 installed! Refresh your router WebUI and open Addons -> ccMerlin."
