#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
U="https://raw"; H="githubusercontent.com"; R="WARPXI/ccMerlin/main"
GITHUB_RAW="${U}.${H}/${R}"
mkdir -p "$ADDON_DIR" /jffs/scripts /jffs/configs /www/user
echo "Installing ccMerlin Command Center..."
for f in command-center.sh command-center.asp cc-health.sh node-manager.sh save_tag.sh run_node_cmd.sh; do
  if ! curl -fsSL --retry 2 "${GITHUB_RAW}/${f}" -o "${ADDON_DIR}/${f}.tmp"; then
    echo "Error downloading ${f}. Aborting."
    rm -f "${ADDON_DIR}"/*.tmp
    exit 1
  fi
  mv -f "${ADDON_DIR}/${f}.tmp" "${ADDON_DIR}/${f}"
done
chmod +x "$ADDON_DIR"/*.sh
[ -d /opt/bin ] && ln -sf "$ADDON_DIR/command-center.sh" /opt/bin/cc
[ -f /jffs/configs/profile.add ] || touch /jffs/configs/profile.add
grep -q "alias cc=" /jffs/configs/profile.add || echo "alias cc='/jffs/addons/command-center/command-center.sh'" >> /jffs/configs/profile.add
for hook in /jffs/scripts/service-event /jffs/scripts/services-start /jffs/scripts/firewall-start; do
  [ -f "$hook" ] || printf '#!/bin/sh\n' > "$hook"
  chmod +x "$hook"
done
grep -q "command-center.sh" /jffs/scripts/services-start || echo "/jffs/addons/command-center/command-center.sh mount &" >> /jffs/scripts/services-start
grep -q "command-center.sh" /jffs/scripts/firewall-start || echo "/jffs/addons/command-center/command-center.sh reapply_blocks &" >> /jffs/scripts/firewall-start
if ! grep -q "command-center.sh" /jffs/scripts/service-event; then
  cat << 'HOOK' >> /jffs/scripts/service-event
case "$2" in
  command_center_*|start_command_center_*) /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
  cc_h_*|start_cc_h_*) /jffs/addons/command-center/cc-health.sh service_event "$1" "$2" & ;;
  cc_d_*|start_cc_d_*|cc_t*|start_cc_t*|cc_n*|start_cc_n*) /jffs/addons/command-center/command-center.sh service_event "$1" "$2" & ;;
esac
HOOK
fi
"$ADDON_DIR/command-center.sh" mount
"$ADDON_DIR/command-center.sh" refresh
echo "✔ ccMerlin installed! Run 'cc' in SSH or refresh your router WebUI to open Addons -> ccMerlin."
