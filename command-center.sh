#!/bin/sh
# ========================================================================================
# ccMerlin - Router Command Center for Asuswrt-Merlin (v1.3.1)
# DISCLAIMER: Provided "AS IS" without warranty of any kind. Use at your own
# risk. Always maintain a current JFFS & NVRAM backup (e.g., via BACKUPMON or
# Router WebUI -> Administration -> Restore/Save/Upload Setting) before use.
# Not affiliated with or endorsed by ASUS or Eric Sauvageau (RMerl).
# ========================================================================================
[ -f /jffs/addons/command-center/dev_rules.conf ] && . /jffs/addons/command-center/dev_rules.conf
CC_TAGLINE="Single/Multi-Node Command Center — Telemetry, Health, Security & Scripts"
CC_FILES="command-center.sh cc-lib.sh cc-notify.sh cc-portal.sh cc-portal-render.sh cc-portal-render-sub.sh cc-portal-ui.js command-center.asp cc-health.sh cc-vpn_wol.sh cc-historic_devices.sh node-manager.sh save_tag.sh run_node_cmd.sh cc-timesched.sh cc-ntp.sh cc-admin_lock.sh cc-modules.js cc-tab_mods.sh cc-ipv6_dns.sh cc-email.sh cc-cli_mods.sh cc-stability.sh cc-ui_plugins.js"
export_tar() {
  [ -f /jffs/addons/command-center/.devmode ] || return 0
  GH_R="/jffs/addons/command-center/.gh_root"
  mkdir -p "$GH_R"
  _GHU="https://""raw.githubusercontent.com/WARPXI/ccMerlin/main"
  [ -s "$GH_R/install.sh" ] || curl -fsSL "$_GHU/install.sh" -o "$GH_R/install.sh" 2>/dev/null
  [ -s "$GH_R/README.md" ] || curl -fsSL "$_GHU/README.md" -o "$GH_R/README.md" 2>/dev/null
  SAFE_TL=$(printf '%s' "$CC_TAGLINE" | sed 's/[&|]/\\&/g')
  if [ -s "$GH_R/install.sh" ]; then
    [ -n "$VERSION" ] && sed -i "s|^VERSION=\"[^\"]*\"|VERSION=\"${VERSION}\"|" "$GH_R/install.sh"
    sed -i "s|^for f in .*|for f in ${CC_FILES}; do|" "$GH_R/install.sh"
    awk -v tl="$CC_TAGLINE" -v q="'" '/ccMerlin v.*33\[0m/{
      printf "    printf %s  \\033[1;37mccMerlin v%%s — %s\\033[0m\\n%s \"$VERSION\"\n",q,tl,q
      next}{print}' "$GH_R/install.sh" > /tmp/cc_gi.$$ && mv -f /tmp/cc_gi.$$ "$GH_R/install.sh"
  fi
  if [ -s "$GH_R/README.md" ]; then
    [ -n "$VERSION" ] && sed -i "1s|^# ccMerlin .*|# ccMerlin — ${SAFE_TL} (\`v${VERSION}\`)|" "$GH_R/README.md"
  fi
  OUT="/www/user/cc_dev_tar.js"; TMP_T="/tmp/cc_gh_$$.tar.gz"; TMP_D="/tmp/cc_gh_dir_$$"
  mkdir -p "$TMP_D"
  for f in $CC_FILES; do
    [ -f "/jffs/addons/command-center/$f" ] && cp -f "/jffs/addons/command-center/$f" "$TMP_D/"
  done
  cp -f "$GH_R/install.sh" "$GH_R/README.md" "$TMP_D/" 2>/dev/null
  (cd "$TMP_D" && sha256sum $CC_FILES > SHA256SUMS 2>/dev/null)
  tar -czf "$TMP_T" -C "$TMP_D" . 2>/dev/null; rm -rf "$TMP_D"
  if [ -s "$TMP_T" ]; then
    B64_CMD="base64"; which base64 >/dev/null 2>&1 || B64_CMD="openssl enc -base64"
    $B64_CMD < "$TMP_T" | tr -d "\r\n " > "${OUT}.tmp.$$" && mv -f "${OUT}.tmp.$$" "$OUT" && chmod 644 "$OUT"
  fi
  rm -f "$TMP_T"
}
export_userscripts() {
  [ -f /jffs/addons/command-center/.devmode ] || return 0
  OUT="/www/user/cc_dev_ustar.js"
  TMP_T="/tmp/cc_us_$$.tar.gz"
  TMP_D="/tmp/cc_us_dir_$$"
  mkdir -p "$TMP_D/jffs/scripts/user_custom_scripts" "$TMP_D/jffs/configs" "$TMP_D/reference_hooks"
  for SF in /jffs/scripts/user_custom_scripts/*; do
    [ -f "$SF" ] || continue
    case "$SF" in *.bak*|*.golden|*.tmp*) continue ;; esac
    cp -pf "$SF" "$TMP_D/jffs/scripts/user_custom_scripts/"
  done
  for CF in /jffs/configs/*.add /jffs/configs/*.conf*; do
    [ -f "$CF" ] || continue
    case "$CF" in *.bak*|*.golden) continue ;; esac
    cp -pf "$CF" "$TMP_D/jffs/configs/"
  done
  for HF in /jffs/scripts/services-start /jffs/scripts/service-event /jffs/scripts/nat-start /jffs/scripts/firewall-start /jffs/scripts/firewall-start /jffs/scripts/post-mount; do
    [ -f "$HF" ] && cp -pf "$HF" "$TMP_D/reference_hooks/"
  done
  cru l 2>/dev/null > "$TMP_D/reference_hooks/crontab_snapshot.txt"
  {
    echo "====================================================================================="
    echo "  CUSTOM USER SCRIPTS & CONFIGS ARCHIVE - INVENTORY & RESTORE GUIDE"
    echo "  Generated: $(date '+%B %d, %Y %I:%M:%S %p') | Router: $(nvram get odmpid 2>/dev/null || nvram get productid 2>/dev/null)"
    echo "====================================================================================="
    echo "1. INCLUDED CUSTOM SCRIPTS (/jffs/scripts/user_custom_scripts/)"
    echo "-------------------------------------------------------------------------------------"
    SC_FOUND=0; for SF in "$TMP_D/jffs/scripts/user_custom_scripts"/*; do
      [ -f "$SF" ] || continue
      BN=$(basename "$SF")
      DESC=$(awk 'NR>1 && NR<=6 && /^#/ {sub(/^#+[[:space:]]*/, ""); if ($0 != "" && $0 !~ /^=/) { print; exit }}' "$SF")
      [ -z "$DESC" ] && DESC="Custom user automation script"
      echo "  * $BN"
      echo "    Purpose : $DESC"
      CR_MATCH=$(grep -F "$BN" "$TMP_D/reference_hooks/crontab_snapshot.txt" 2>/dev/null)
      [ -n "$CR_MATCH" ] && echo "    Cron    : $CR_MATCH"
      HK_MATCH=$(grep -lF "$BN" "$TMP_D/reference_hooks"/* 2>/dev/null | grep -v crontab_snapshot | xargs -r basename -a 2>/dev/null | tr '\n' ' ')
      SC_FOUND=1
      [ -n "$HK_MATCH" ] && echo "    Hooks   : $HK_MATCH"
    done
    if [ "$SC_FOUND" -eq 0 ]; then echo "  (No custom scripts found in /jffs/scripts/user_custom_scripts/)"; fi
    echo "2. INCLUDED CUSTOM CONFIGS (/jffs/configs/)"
    echo "-------------------------------------------------------------------------------------"
    for CF in "$TMP_D/jffs/configs"/*; do
      [ -f "$CF" ] || continue
      echo "  * /jffs/configs/$(basename "$CF")"
    done
    echo "3. HOW TO REINSTALL ON A FRESH / RESET ROUTER"
    echo "-------------------------------------------------------------------------------------"
    echo "  Step A - Upload this .tar.gz to /tmp on the router (via WinSCP/SCP), then run:"
    echo "    mkdir -p /tmp/us_restore && tar -xzf /tmp/ccMerlin-user-scripts-*.tar.gz -C /tmp/us_restore"
    echo "    mkdir -p /jffs/scripts/user_custom_scripts /jffs/configs"
    echo "    cp -f /tmp/us_restore/jffs/scripts/user_custom_scripts/* /jffs/scripts/user_custom_scripts/"
    echo "    chmod 0755 /jffs/scripts/user_custom_scripts/*"
    echo "    cp -f /tmp/us_restore/jffs/configs/* /jffs/configs/ 2>/dev/null"
    echo "  Step B - Re-register Cron Jobs & Hook Lines:"
    echo "    Review /tmp/us_restore/reference_hooks/crontab_snapshot.txt and services-start / nat-start"
    echo "    and append only the custom lines you need into /jffs/scripts/services-start and nat-start"
    echo "    (never overwrite multi-function system hooks blindly)."
    echo "  Step C - Clean up temp files:"
    echo "    rm -rf /tmp/us_restore /tmp/ccMerlin-user-scripts-*.tar.gz"
    echo "====================================================================================="
  } > "$TMP_D/RESTORE_AND_INVENTORY.txt"
  tar -czf "$TMP_T" -C "$TMP_D" . 2>/dev/null
  rm -rf "$TMP_D"
  if [ -s "$TMP_T" ]; then
    B64_CMD="base64"; which base64 >/dev/null 2>&1 || B64_CMD="openssl enc -base64"
    $B64_CMD < "$TMP_T" | tr -d "\r\n " > "${OUT}.tmp.$$" && mv -f "${OUT}.tmp.$$" "$OUT" && chmod 644 "$OUT"
  fi
  rm -f "$TMP_T"
}
export_cfg_bak() {
  umask 077
  OUT="/www/user/cc_cfg_bak.js"; TMP_T="/tmp/cc_cfg_$$.tar.gz"; TMP_D="/tmp/cc_cfg_dir_$$"
  mkdir -p "$TMP_D/addon"
  for _bf in "$ADDON_DIR"/*.conf "$ADDON_DIR"/*.db; do [ -f "$_bf" ] || continue; case "${_bf##*/}" in cc_flap.db|cc_wired_seen.db|device_seen.db|wifi_known.db|script_sync_hashes.db|cc_vpn_wol_lastwake.db) continue ;; esac; cp -pf "$_bf" "$TMP_D/addon/" 2>/dev/null; done
  [ -f "$ADDON_DIR/.devmode" ] && cp -pf "$ADDON_DIR/.devmode" "$TMP_D/addon/"
  printf 'BAK_VERSION="%s"\nBAK_SCHEMA="1"\n' "$VERSION" > "$TMP_D/backup_meta.conf"
  tar -czf "$TMP_T" -C "$TMP_D" . 2>/dev/null; rm -rf "$TMP_D"
  if [ -s "$TMP_T" ]; then B64=$(base64 < "$TMP_T" | tr -d "\r\n "); printf '%s' "$B64" > "${OUT}.tmp.$$" && mv -f "${OUT}.tmp.$$" "$OUT" && chmod 644 "$OUT"; (sleep 6; rm -f "$OUT") >/dev/null 2>&1 & fi
  rm -f "$TMP_T"
}
export_code() {
  [ -f /jffs/addons/command-center/.devmode ] || return 0
  OUT="/www/user/cc_dev_bundle.js"
  {
    echo ""
    echo "=== ccMerlin v${VERSION:-1.2.0} Full Source Bundle (Generated: $(date '+%Y-%m-%d %H:%M:%S')) ==="
    for FP in /jffs/addons/command-center/*.sh /jffs/addons/command-center/*.js /jffs/addons/command-center/*.asp; do
      [ -f "$FP" ] && { echo ""; echo "==================== FILE: $FP ===================="; cat "$FP"; }
    done
    for HF in /jffs/scripts/services-start /jffs/scripts/service-event /jffs/scripts/nat-start /jffs/scripts/firewall-start /jffs/scripts/user_custom_scripts/socat-watchdog.sh; do
      [ -f "$HF" ] && { echo ""; echo "==================== EXTERNAL HOOK: $HF ===================="; cat "$HF"; }
    done
    echo ""
  echo ""; echo "=== END OF BUNDLE ==="; true; } > "${OUT}.tmp.$$"
  B64_CMD="base64"; which base64 >/dev/null 2>&1 || B64_CMD="openssl enc -base64"
  $B64_CMD < "${OUT}.tmp.$$" | tr -d "\r\n " > "${OUT}.b64.$$" && mv -f "${OUT}.b64.$$" "$OUT" && chmod 644 "$OUT"
  rm -f "${OUT}.tmp.$$"
}
generate_debug() {
  OUT="/www/user/cc_debug_report.js"
  RMOD=$(nvram get productid 2>/dev/null)
  {
    echo "=== ccMerlin Debug Report ==="
    DMODE=""; [ -f "$ADDON_DIR/.devmode" ] && DMODE=" | Dev Mode: ENABLED"
    echo "Generated: $(date '+%Y-%m-%d %H:%M:%S') | ccMerlin v${VERSION:-unknown}${DMODE}"
    echo ""
    echo "=== Main Router: ${RMOD:-Unknown} ==="
    echo "Firmware: $(nvram get firmver 2>/dev/null | tr -d ".").$(nvram get buildno 2>/dev/null)_$(nvram get extendno 2>/dev/null)"
    echo "Uptime / Load: $(uptime 2>/dev/null | sed 's/^ *//')"
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
      CT=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
      [ "$CT" -gt 1000 ] 2>/dev/null && CT=$((CT / 1000))
      echo "CPU Temp: ${CT}C"
    elif [ -f /proc/dmu/temperature ]; then
      echo "CPU Temp: $(awk '{print $4}' /proc/dmu/temperature 2>/dev/null)"
    fi
    for WI in $(nvram get wl_ifnames 2>/dev/null); do
      WT=$(wl -i "$WI" phy_tempsense 2>/dev/null | awk '{print int($1/2 + 20)}')
      [ -n "$WT" ] && [ "$WT" -gt 20 ] 2>/dev/null && echo "Radio ($WI): ${WT}C"
    done
    awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}/^MemFree:/{f=$2}/^Buffers:/{b=$2}/^Cached:/{c=$2}END{if(a=="")a=f+b+c;u=t-a;if(u<0)u=0;printf "RAM: %dMB active / %dMB total | %dMB avail (%dMB cached, %dMB free)\n",u/1024,t/1024,a/1024,(b+c)/1024,f/1024}' /proc/meminfo 2>/dev/null; free 2>/dev/null | awk ' /^Swap:/ && $2>0{printf "Swap: %dMB used / %dMB total\n",$3/1024,$2/1024}'
    nvram show >/dev/null 2>/tmp/cc_nv.$$; grep -i 'size:' /tmp/cc_nv.$$ 2>/dev/null | sed 's/^/NVRAM /'; rm -f /tmp/cc_nv.$$
    df -h /jffs /tmp 2>/dev/null | awk 'NR>1 {print "Storage "$6": "$4" free ("$5" used)"}'
    [ -d /opt/bin ] && echo "Entware (/opt): MOUNTED (OK)" || echo "Entware (/opt): NOT MOUNTED"
    UI=0; mount | awk '$1 ~ /^\/dev\/sd/ {print $3"|"$6}' | while IFS='|' read -r MP MOPT; do
      UI=$((UI+1)); DU=$(df -h "$MP" 2>/dev/null | awk 'NR==2 {print $4" free ("$5" used)"}')
      echo "$MOPT" | grep -q '(ro,' && RO="READ-ONLY (WARN)" || RO="RW (OK)"
      echo "USB_${UI}: ${DU:-unknown} | Mount: $RO"
    done
    SSHE=$(nvram get sshd_enable 2>/dev/null)
    case "$SSHE" in 1) SSTR="Enabled (LAN+WAN)";; 2) SSTR="Enabled (LAN Only)";; *) SSTR="Disabled ($SSHE)";; esac
    echo "SSHD: $SSTR | Password Auth: $(nvram get sshd_pass 2>/dev/null)"
    [ -f /jffs/configs/id_dropbear_cc ] && echo "ccMerlin SSH Key: PRESENT (OK)" || echo "ccMerlin SSH Key: MISSING"
    SWM=$(nvram get sw_mode 2>/dev/null); case "$SWM" in 1) SWSTR="Router";; 2) SWSTR="Repeater";; 3) SWSTR="Access Point";; 4) SWSTR="Media Bridge";; *) SWSTR="$SWM";; esac
    echo "SW Mode: $SWSTR | IPv6: $(nvram get ipv6_service 2>/dev/null) | WG: $(nvram get wgs_enable 2>/dev/null) | OVPN1: $(nvram get vpn_server1_state 2>/dev/null) | IPSec: $(nvram get ipsec_server_enable 2>/dev/null)"
    echo ""
    echo "=== Connected Devices & Signal Summary ==="
    if [ -s /www/user/command_center_data.json ]; then
      tr '{' '\n' < /www/user/command_center_data.json | awk '
        /"mac":/ {
          tot++
          if ($0 ~ /"cat":"IoT"/) iot++; else reg++
          if ($0 ~ /"blocked":true/) blk++
          if ($0 ~ /"band":"Wired"/) { wired++ }
          else {
            wifi++
            if ($0 ~ /"band":"[^"]*2\.4/) b24++
            else if ($0 ~ /"band":"[^"]*6/) b6++
            else b5++
            if (match($0, /"rssi":-[0-9]+/)) {
              r = substr($0, RSTART+7, RLENGTH-7) + 0
              if (r < 0 && r > -120) {
                rsum += r; rcnt++
                if (r >= -55) r_exc++; else if (r >= -67) r_good++; else if (r >= -75) r_fair++; else r_weak++
              }
            }
          }
        }
        END {
          printf "Total Connected: %d (Wireless: %d | Wired: %d)\n", tot+0, wifi+0, wired+0
          printf "Categories: Regular: %d | IoT: %d | Blocked: %d\n", reg+0, iot+0, blk+0
          printf "Bands: 2.4 GHz: %d | 5 GHz: %d | 6 GHz: %d | Wired: %d\n", b24+0, b5+0, b6+0, wired+0
          avg = (rcnt > 0) ? int(rsum / rcnt) : 0
          printf "Wi-Fi Signal (Avg %d dBm): Excellent (>=-55): %d | Good (-56..-67): %d | Fair (-68..-75): %d | Weak (<-75): %d\n", avg, r_exc+0, r_good+0, r_fair+0, r_weak+0
        }
      '
    else echo "No device data available (command_center_data.json missing)"; fi
    echo ""
    echo "=== amtm & Installed Addons ==="
    AV=$(grep -m1 -E '^version=' /jffs/addons/amtm/amtm.sh /usr/sbin/amtm 2>/dev/null | head -n 1 | cut -d= -f2 | tr -d "\"' ")
    SWP=$(free 2>/dev/null | awk '/^Swap:/{if($2>0) print "ACTIVE"; else print "NONE"}')
    echo "amtm: ${AV:-built-in} | Swap File: ${SWP:-NONE}"
    for PAIR in "Skynet:/jffs/scripts/firewall" "Diversion:/opt/share/diversion/file/diversion.info /opt/bin/diversion" "Unbound:/jffs/addons/unbound/unbound_manager.sh" "spdMerlin:/jffs/scripts/spdmerlin" "connmon:/jffs/scripts/connmon" "scMerlin:/jffs/scripts/scmerlin" "BACKUPMON:/jffs/scripts/backupmon.sh" "uiDivStats:/jffs/scripts/uiDivStats" "uiScribe:/jffs/scripts/uiScribe /opt/bin/scribe" "scribe:/opt/bin/scribe" "ntpMerlin:/jffs/scripts/ntpmerlin" "YazFi:/jffs/scripts/YazFi" "YazDHCP:/jffs/scripts/YazDHCP" "FlexQoS:/jffs/addons/flexqos/flexqos.sh /jffs/scripts/flexqos" "vnStat:/jffs/scripts/dn-vnstat" "VPNMON-R3:/jffs/scripts/vpnmon-r3.sh" "RTRMON:/jffs/scripts/rtrmon.sh" "TAILMON:/jffs/scripts/tailmon.sh" "MerlinAU:/jffs/scripts/MerlinAU.sh" "WiFiInsight:/jffs/addons/wifiinsight/wifiinsight.sh" "wicens:/jffs/scripts/wicens.sh"; do
      AN="${PAIR%%:*}"; APS="${PAIR#*:}"; FOUND_A=0; AVER=""
      for AP in $APS; do [ -f "$AP" ] && FOUND_A=1; done
      if [ "$FOUND_A" -eq 1 ]; then
        [ "$AN" = "Unbound" ] && AVER=$(unbound -V 2>/dev/null | awk 'NR==1{print $2}')
        for AP in $APS; do
          [ -z "$AVER" ] && [ -f "$AP" ] && AVER=$(grep -iE '^(readonly[[:space:]]+)?[A-Za-z0-9_]*(VERSION|VER)=' "$AP" 2>/dev/null | grep -v '\$(' | head -n 1 | cut -d= -f2 | awk '{print $1}' | tr -d "\"'; ")
          [ -z "$AVER" ] && [ -f "$AP" ] && AVER=$(head -n 35 "$AP" 2>/dev/null | grep -m1 -oE 'v?[0-9]+\.[0-9]+(\.[0-9]+)?')
        done
        echo "  - $AN: ${AVER:-installed}"
      fi
    done
    for ADIR in /jffs/addons/*; do
      [ -d "$ADIR" ] || continue
      BN=$(basename "$ADIR")
      case "$BN" in amtm|command-center*|*.d|shared*|skynet|diversion|unbound|spdmerlin|connmon|scmerlin|backupmon|uiDivStats|uiScribe|scribe|ntpmerlin|YazFi|YazDHCP|flexqos|dn-vnstat|vpnmon-r3|rtrmon|tailmon|MerlinAU|wifiinsight|wicens) continue ;; esac
      ASH=$(ls "$ADIR"/*.sh 2>/dev/null | head -n 1)
      AVER=""
      if [ -f "$ASH" ]; then
        AVER=$(grep -E '^(readonly )?([A-Z0-9_]*_)?(SCRIPT_VERSION|VERSION|VER)=|(SCRIPT_VERSION|VERSION|VER)=' "$ASH" 2>/dev/null | grep -v '\$(' | head -n 1 | cut -d= -f2 | awk '{print $1}' | tr -d "\"';")
        [ -z "$AVER" ] && AVER=$(head -n 25 "$ASH" 2>/dev/null | grep -m1 -oE 'v[0-9]+\.[0-9]+(\.[0-9]+)?')
      fi
      echo "  - $BN: ${AVER:-installed}"
    done
    HOOKS=""; CS_CNT=0
    for SF in /jffs/scripts/*; do
      [ -f "$SF" ] || continue
      SBN=$(basename "$SF")
      case "$SBN" in
        init-start|services-start|services-stop|wan-start|wan-event|firewall-start|nat-start|post-mount|pre-mount|unmount|service-event|service-event-end|dnsmasq.postconf|smb.postconf|openvpn-event|wgserver-start) HOOKS="$HOOKS $SBN" ;;
        firewall|spdmerlin|connmon|scmerlin|backupmon.sh|uiDivStats|uiScribe|ntpmerlin|YazFi|YazDHCP|dn-vnstat|vpnmon-r3.sh|rtrmon.sh|tailmon.sh|MerlinAU.sh|wicens.sh) ;;
        *) CS_CNT=$((CS_CNT+1)) ;;
      esac
    done
    echo "Active Merlin Hooks:${HOOKS:- none}"
    echo "Additional Custom Scripts (/jffs/scripts): $CS_CNT"
    echo ""
    echo "=== Pushover & Self-Service Portal ==="
    ( MOD_PUSHOVER=0; PORTAL_ENABLED=0; PORTAL_PORT=8099; [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"
      PCNT=$(awk -F"|" "NF>=2{c++}END{print c+0}" "$ADDON_DIR/cc_pushover_profiles.db" 2>/dev/null)
      LCNT=$(awk -F"|" "NF>=3{c++}END{print c+0}" "$ADDON_DIR/cc_portal_auth.db" 2>/dev/null)
      PSOC="STOPPED"; ps w | grep -q "[s]ocat.*:${PORTAL_PORT}," && PSOC="LISTENING (TCP:${PORTAL_PORT})"
      PFW="INACTIVE"; iptables -S CC_PORTAL 2>/dev/null | grep -q ACCEPT && PFW="ACTIVE ($(iptables -S CC_PORTAL 2>/dev/null | grep -c "^-A") rules)"
      echo "Pushover Module: $([ "$MOD_PUSHOVER" = "1" ] && echo ENABLED || echo DISABLED) | Profiles: $PCNT (keys scrubbed)"
      SCNT=$(find /tmp/cc_portal_sess -maxdepth 1 -type f ! -name "*.fl" 2>/dev/null | wc -l)
      echo "User Portal: $([ "$PORTAL_ENABLED" = "1" ] && echo ENABLED || echo DISABLED) | socat: $PSOC | CC_PORTAL Firewall: $PFW | Configured Accounts: $LCNT | Active Sessions: $SCNT" )
    echo ""
    echo "=== Managed Nodes ==="
    (
      [ -f /jffs/addons/command-center/cc.conf ] && . /jffs/addons/command-center/cc.conf
      SK="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"; SP="${SEC_PORT:-22}"; SU="${SEC_USER:-}"
      NIPS=$(echo "$SAT_IPS" | tr ',|' '  ' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | sort -u)
      if [ -z "$NIPS" ]; then echo "Configured Nodes: 0 (Standalone)"; else
        NI=0; for TIP in $NIPS; do
          NI=$((NI+1))
          ping -c 1 -W 1 "$TIP" >/dev/null 2>&1 && PSTAT="OK" || PSTAT="UNREACHABLE"
          if [ "$PSTAT" = "OK" ] && [ -f "$SK" ]; then
            NINFO=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" dbclient -y -i "$SK" -p "$SP" "${SU:+${SU}@}${TIP}" 'sh -s' 2>/dev/null << 'NODE_EOF'
echo "MOD=$(nvram get odmpid 2>/dev/null || nvram get productid 2>/dev/null)"
echo "Firmware: $(nvram get firmver 2>/dev/null | tr -d ".").$(nvram get buildno 2>/dev/null)_$(nvram get extendno 2>/dev/null)"
    SWM=$(nvram get sw_mode 2>/dev/null); case "$SWM" in 1) SWSTR="Router";; 2) SWSTR="Repeater";; 3) SWSTR="Access Point";; 4) SWSTR="Media Bridge";; *) SWSTR="$SWM";; esac
    echo "SW Mode: $SWSTR | IPv6: $(nvram get ipv6_service 2>/dev/null) | WG: $(nvram get wgs_enable 2>/dev/null) | OVPN1: $(nvram get vpn_server1_state 2>/dev/null) | IPSec: $(nvram get ipsec_server_enable 2>/dev/null)"
echo "Uptime / Load: $(uptime 2>/dev/null | sed 's/^ *//')"
if [ -f /sys/class/thermal/thermal_zone0/temp ]; then CT=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null); [ "$CT" -gt 1000 ] 2>/dev/null && CT=$((CT/1000)); echo "CPU Temp: ${CT}C"; elif [ -f /proc/dmu/temperature ]; then echo "CPU Temp: $(awk '{print $4}' /proc/dmu/temperature 2>/dev/null)"; fi
for WI in $(nvram get wl_ifnames 2>/dev/null); do WT=$(wl -i "$WI" phy_tempsense 2>/dev/null | awk '{print int($1/2 + 20)}'); [ -n "$WT" ] && [ "$WT" -gt 20 ] 2>/dev/null && echo "Radio ($WI): ${WT}C"; done
awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}/^MemFree:/{f=$2}/^Buffers:/{b=$2}/^Cached:/{c=$2}END{if(a=="")a=f+b+c;u=t-a;if(u<0)u=0;printf "RAM: %dMB active / %dMB total | %dMB avail (%dMB cached, %dMB free)\n",u/1024,t/1024,a/1024,(b+c)/1024,f/1024}' /proc/meminfo 2>/dev/null; free 2>/dev/null | awk ' /^Swap:/ && $2>0{printf "Swap: %dMB used / %dMB total\n",$3/1024,$2/1024}'
nvram show >/dev/null 2>/tmp/cc_nnv.$$; grep -i 'size:' /tmp/cc_nnv.$$ 2>/dev/null | sed 's/^/NVRAM /'; rm -f /tmp/cc_nnv.$$
df -h /jffs /tmp 2>/dev/null | awk 'NR>1 {print "Storage "$6": "$4" free ("$5" used)"}'
NODE_EOF
            )
            if [ -n "$NINFO" ]; then
              NMOD=$(echo "$NINFO" | awk -F= '/^MOD=/{print $2}' | awk '{print $1}')
              echo "--- Node #${NI}: ${NMOD:-Unknown} ---"
              echo "Ping: OK | SSH Key Auth: OK"
              echo "$NINFO" | grep -v '^MOD='
            else echo "--- Node #${NI} ---"; echo "Ping: OK | SSH Key Auth: FAILED"; fi
          else echo "--- Node #${NI} ---"; echo "Ping: $PSTAT | SSH Key Auth: SKIPPED"; fi
        done
      fi
    )
    echo ""
    echo "=== Scripts, WebUI & Databases ==="
    for B in socat ethtool opkg dbclient curl; do which "$B" >/dev/null 2>&1 && echo "$B: OK" || echo "$B: MISSING"; done
    for F in $CC_FILES; do
      case "$F" in *.sh) ;; *) continue ;; esac
      FP="/jffs/addons/command-center/$F"
      if [ -f "$FP" ]; then
        SZ=$(wc -c < "$FP"); sh -n "$FP" >/dev/null 2>&1 && ST="OK" || ST="SYNTAX_ERR"
        [ -x "$FP" ] && EX="OK" || EX="NO_EXEC"
        echo "$F: ${SZ} bytes | sh -n: $ST | +x: $EX"
      else echo "$F: MISSING"; fi
    done
    SLOT=$(basename "$(grep -l 'tabDevices' /www/user/user*.asp 2>/dev/null | head -n 1)" 2>/dev/null)
    grep -q "${SLOT:-user10.asp}" /tmp/menuTree.js 2>/dev/null && MT="OK" || MT="MISSING"
    echo "WebUI Slot: ${SLOT:-NOT_MOUNTED} | menuTree.js: $MT"
    if [ -s /www/user/command_center_data.json ]; then
      JSZ=$(wc -c < /www/user/command_center_data.json)
      JCNT=$(grep -o '"mac":' /www/user/command_center_data.json 2>/dev/null | wc -l)
      JMT=$(date -r /www/user/command_center_data.json +%s 2>/dev/null); JAGE="?"
      [ -n "$JMT" ] && JAGE="$(($(date +%s) - JMT))s ago"
      tail -c 20 /www/user/command_center_data.json | grep -q ']}$' && JOK="VALID_END" || JOK="TRUNCATED"
      echo "command_center_data.json: ${JSZ} bytes | ${JCNT} devices | ${JAGE} | $JOK"
    else echo "command_center_data.json: MISSING_OR_EMPTY"; fi
    for D in device_tags.db device_overrides.db link_overrides.db cc_wired_seen.db custom_labels.db; do
      DP="/jffs/addons/command-center/$D"; [ -f "$DP" ] && echo "$D: $(wc -l < "$DP") rows" || echo "$D: 0 rows"
    done
    for H in services-start service-event; do
      grep -q 'command-center' "/jffs/scripts/$H" 2>/dev/null && echo "$H hook: OK" || echo "$H hook: MISSING"
    done
    echo ""
    echo "=== Service & Runaway Process Health ==="
    CS=""; CUP=0; CTOT_S=0; for S in dnsmasq httpd crond; do
      CTOT_S=$((CTOT_S+1)); if pidof "$S" >/dev/null 2>&1; then CS="$CS $S:UP"; CUP=$((CUP+1)); else CS="$CS $S:DOWN"; fi
    done
    if [ -x /opt/sbin/unbound ] || which unbound >/dev/null 2>&1; then
      CTOT_S=$((CTOT_S+1)); if pidof unbound >/dev/null 2>&1; then CS="$CS unbound:UP"; CUP=$((CUP+1)); else CS="$CS unbound:DOWN"; fi
    else CS="$CS unbound:N/A"; fi
    [ "$CUP" -eq "$CTOT_S" ] && CST="OK" || CST="WARN"
    echo "Core Services:$CS ($CUP/$CTOT_S $CST)"
    DCNT=$(pidof dnsmasq 2>/dev/null | wc -w)
    DHUNG=$(ps w | awk '/[d]nsmasq/ && ($3 ~ /^[DZ]/)' | wc -l)
    TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout 3"
    DIPS=$(netstat -ulnp 2>/dev/null | awk '/:53 / && /dnsmasq/ {sub(/:53$/, "", $4); if ($4 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ && $4 != "0.0.0.0") print $4}' | sort -u)
    [ -z "$DIPS" ] && DIPS="127.0.0.1"
    DTOT=0; DOK=0; for DIP in $DIPS; do DTOT=$((DTOT+1)); $TO nslookup localhost "$DIP" >/dev/null 2>&1 && DOK=$((DOK+1)); done
    [ "$DCNT" -gt 0 ] && [ "$DHUNG" -eq 0 ] && [ "$DOK" -eq "$DTOT" ] && DST="OK" || DST="WARN"
    echo "dnsmasq Health: $DCNT procs | $DHUNG stuck (D/Z) | Listeners: $DOK/$DTOT RESPONSIVE ($DST)"
    DTEST=$(dnsmasq --test 2>&1 | grep -qi 'syntax check OK' && echo 'OK' || echo 'CONFIG_ERR')
    LSCNT=$(wc -l < /var/lib/misc/dnsmasq.leases 2>/dev/null || echo 0)
    echo "dnsmasq Config: $DTEST | Active DHCP Leases: $LSCNT"
    ANYH=$(ps w | awk 'NR>1 && ($3 ~ /^[DZ]/)' | wc -l)
    [ "$ANYH" -eq 0 ] && AHST="OK" || AHST="WARN_HUNG"
    echo "System-Wide Hung/Zombie Procs (D/Z): $ANYH ($AHST)"
    CT_CUR=$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null || echo 0)
    CT_MAX=$(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null || echo 1)
    CT_PCT=$((CT_CUR * 100 / CT_MAX))
    [ "$CT_PCT" -lt 80 ] && CTST="OK" || CTST="WARN_HIGH"
    echo "Conntrack Table: $CT_CUR / $CT_MAX (${CT_PCT}% $CTST)"
    OOM=$(dmesg 2>/dev/null | grep -icE 'out of memory|killed process')
    IOERR=$(dmesg 2>/dev/null | grep -icE 'i/o error|ext4-fs error|usb.*disconnect')
    [ "$OOM" -eq 0 ] && [ "$IOERR" -eq 0 ] && KST="OK" || KST="WARN"
    echo "Kernel Health (dmesg): OOM=$OOM | Disk/USB Errors=$IOERR ($KST)"
    CTOT=$(cru l 2>/dev/null | grep -c '#')
    CCC=$(cru l 2>/dev/null | grep -ic 'ccMerlin')
    [ "$CCC" -ge 1 ] && CRST="OK" || CRST="WARN"
    echo "Cron Jobs: $CTOT total | $CCC ccMerlin ($CRST)"
    if ! which socat >/dev/null 2>&1; then
      echo "socat Processes: NOT INSTALLED (WARN)"
    else
      TSOC=$(ps w | awk '/[s]ocat/ {c++} END{print c+0}')
      WSOC=$(ps w | awk '/[s]ocat/ && /RECVFROM:9,/ {c++} END{print c+0}')
      SDET=$(ps w | awk '/[s]ocat/ && /LISTEN:|RECVFROM:/ { if (match($0, /(UDP|TCP)[46]?-(LISTEN|RECVFROM):[0-9]+/)) { s=substr($0, RSTART, RLENGTH); sub(/-(LISTEN|RECVFROM)/, "", s); sub(/[46]:/, ":", s); cnt[s]++ } } END { for (k in cnt) { lbl=(k=="UDP:9" ? "UDP:9 WoL" : (k=="UDP:123" ? "UDP:123 NTP" : k)); printf " | %d %s", cnt[k], lbl } }')
      if [ -f /jffs/addons/command-center/cc_wol_paused ]; then SST="PAUSED"; elif [ "$TSOC" -le 15 ] && [ "$WSOC" -ge 1 ]; then SST="OK"; else SST="WARN"; fi
      [ "$WSOC" -eq 0 ] && SDET=" | 0 UDP:9 WoL${SDET}"
      echo "socat Processes: $TSOC total${SDET} ($SST)"
    fi
    WLOOPS=$(ps w | grep 'while true' | grep 'cc-vpn_wol' | grep -v grep | wc -l)
    [ "$WLOOPS" -le 1 ] && WST="OK" || WST="WARN_RUNAWAY"
    echo "WoL Watchdog Loops: $WLOOPS ($WST)"
    STALL=$(ps w | grep -E 'command-center|save_tag|cc-vpn_wol|dbclient' | grep -vE 'grep|debug|while true' | wc -l)
    [ "$STALL" -le 12 ] && AST="OK" || AST="WARN_HIGH"
    echo "Active Script Procs: $STALL ($AST)"
    LCKS=$(find /tmp /www/user /jffs/addons/command-center -maxdepth 1 -name "cc_*.lock" -o -name "command_center*.tmp*" -o -name "cc_*.tmp*" 2>/dev/null | grep -v "cc_debug_report" | xargs -r find -maxdepth 0 -mmin +2 2>/dev/null | wc -l)
    [ "$LCKS" -eq 0 ] && LST="OK" || LST="WARN_STALE"
    echo "Stale Locks / Temp Files: $LCKS ($LST)"
    echo ""
    echo "=== Syslog Tail (Last 15 ccMerlin/WoL lines) ==="
    grep -iE 'ccMerlin|VPN_WOL' /tmp/syslog.log | grep -v '<div id=' 2>/dev/null | tail -n 15 | sed -e 's/^\([A-Z][a-z][a-z] [ 0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9]\) [^ ]*/\1 [ROUTER]/' -e 's/[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}/[IP]/g' -e 's/\([0-9a-fA-F]\{2\}:\)\{5\}[0-9a-fA-F]\{2\}/[MAC]/g' -e 's/\([0-9a-fA-F]\{1,4\}:\)\{3,7\}[0-9a-fA-F]\{1,4\}/[IPv6]/g' -e 's/\(OpenVPN\|WireGuard\|IPsec\|VPN\|LAN\|Local LAN\) ([^)]*)/\1 ([PEER])/g' -e 's/\(for \|- \)[^(]* (\(\[IP\|\[MAC\)/\1[DEVICE] (\2/g'
  } > "${OUT}.tmp.$$" && mv -f "${OUT}.tmp.$$" "$OUT" && chmod 644 "$OUT"
}

VERSION="1.3.1"
GITHUB_RAW="https://raw.githubusercontent.com/WARPXI/ccMerlin/main"
ADDON_DIR="/jffs/addons/command-center"
. "$ADDON_DIR/cc-lib.sh"
ASP_SRC="$ADDON_DIR/command-center.asp"
DATA_OUT="/www/user/command_center_data.json"
DIAG_OUT="/www/user/command_center_diag.json"
BLOCK_DB="$ADDON_DIR/blocked_devices.db"
OVERRIDE_DB="$ADDON_DIR/device_overrides.db"
CUSTOM_TAG_DB="$ADDON_DIR/custom_labels.db"
CC_CONF="/jffs/addons/command-center/cc.conf"
[ -f "$CC_CONF" ] && . "$CC_CONF"
MOD_HEALTH_TAB="${MOD_HEALTH_TAB:-1}"
MOD_DEVICES_TAB="${MOD_DEVICES_TAB:-1}"
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
SAT_PORT="${SEC_PORT:-22}"
resolve_webui_page() {
    if [ -f /tmp/menuTree.js ]; then
        CUR_P=$(grep -o 'url: *"user[0-9]*\.asp", *tabName: *"ccMerlin"' /tmp/menuTree.js 2>/dev/null | head -n 1 | grep -o 'user[0-9]*\.asp')
        if [ -n "$CUR_P" ]; then WEBUI_PAGE="$CUR_P"; return; fi
        if [ -z "$WEBUI_PAGE" ] || grep -q "url: *\"$WEBUI_PAGE\"" /tmp/menuTree.js 2>/dev/null; then
            for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
                if ! grep -q "url: *\"user${i}\.asp\"" /tmp/menuTree.js 2>/dev/null && [ ! -f "/www/user/user${i}.asp" ]; then WEBUI_PAGE="user${i}.asp"; break; fi
            done
        fi
    fi
    [ -z "$WEBUI_PAGE" ] && WEBUI_PAGE="user1.asp"
}
get_iface_chan() {
    CH=$(wl -i "$1" chanspec 2>/dev/null | awk '{print $1}' | sed 's/[^0-9].*//')
    [ -z "$CH" ] && CH=$(wl -i "$1" status 2>/dev/null | awk '/Primary channel:/{print $3; exit}')
    echo "$CH"
}
TAG_DB="$ADDON_DIR/device_tags.db"
detect_dtype() {
  TMAC=$(echo "$1" | tr 'a-z' 'A-Z')
  TNAME=$(echo "$2" | tr 'A-Z' 'a-z')
  [ -f "$TAG_DB" ] && TOVR=$(awk -F'|' -v m="$TMAC" 'toupper($1)==m && $2!="" {print $2; exit}' "$TAG_DB")
  [ "$TOVR" = "NONE" ] && { echo ""; return; }; [ -n "$TOVR" ] && { echo "$TOVR"; return; }
  case "$TNAME" in
    *roku*|*appletv*|*apple-tv*|*firetv*|*firestick*|*chromecast*|*shield*|*samsungtv*|*lgtv*|*vizio*|*tcl*|*hisense*|*bravia*|*sonytv*|*sonos*|*receiver*|*soundbar*|*avr*|*denon*|*yamaha*|*onkyo*|*marantz*|*bose*|*tivo*|*directv*|*dish*|*xfinity*) echo "TV / Streaming" ;;
    *xbox*|*playstation*|*ps4*|*ps5*|*nintendo*|*steamdeck*|*steam-deck*|*rog*ally*|*legion*go*|*quest*|*oculus*) echo "Game Console" ;;
    *laptop*|*macbook*|*thinkpad*|*zephyrus*|*strix*|*alienware*|*surface*|*xps*|*inspiron*|*pavilion*|*chromebook*|*latitude*|*ideapad*|*zenbook*|*vivobook*) echo "Laptop" ;;
    *desktop*|*workstation*|*tower*|*imac*|*mac*mini*|*mac*studio*|*optiplex*|*nuc*|*minipc*|*-pc*) echo "PC / Workstation" ;;
    *iphone*|*ipad*|*galaxy*|*pixel*|*android*|*oneplus*|*motorola*|*kindle*|*tablet*|*phone*) echo "Phone / Tablet" ;;
    *watch*|*fitbit*|*garmin*|*whoop*|*oura*) echo "Smart Watch" ;;
    *ring*|*camera*|*cam*|*doorbell*|*spotlight*|*floodlight*|*blink*|*wyze*|*arlo*|*reolink*|*eufy*cam*|*tapo*cam*|*amcrest*|*hikvision*|*dahua*|*lorex*) echo "Smart Camera" ;;
    *roomba*|*roborock*|*irobot*|*shark*vac*|*dreame*|*ecovacs*|*deebot*|*vacuum*) echo "Robot Vacuum" ;;
    *echo*|*alexa*|*homepod*|*nest*mini*|*nest*audio*|*nest*hub*|*google*home*|*google*nest*) echo "Smart Speaker" ;;
    *bulb*|*light*|*lamp*|*led*strip*|*cync*|*sunco*|*hue*|*lifx*|*govee*|*nanoleaf*|*wiz*|*sengled*|*feit*|*lutron*|*dimmer*|*leviton*|*treatlife*|*twinkly*|*yeelight*|*cree*|*lumary*) echo "Smart Light" ;;
    *plug*|*outlet*|*kasa*|*wemo*|*meross*|*smartplug*|*powerstrip*|*gosund*|*geeni*|*bn-link*|*tp-link*plug*|*tapo*plug*) echo "Smart Plug" ;;
    *thermostat*|*ecobee*|*honeywell*|*resideo*|*sensibo*|*hvac*|*furnace*|*air*cond*|*midea*|*daikin*|*carrier*|*trane*|*lennox*|*mysa*|*humidifier*|*dehumidifier*|*purifier*|*mitsubishi*|*rheem*|*emerson*|*frigidaire*|*aprilaire*|*bryant*|*goodman*|*ge*ac*|*ge-ac*) echo "HVAC" ;;
    *nest*|*switchbot*|*smoke*|*protect*|*myq*|*garage*|*shelly*|*tuya*|*aqara*|*sonoff*|*smartthings*|*hubitat*|*chamberlain*|*august*|*schlage*|*yale*|*simplisafe*|*abode*|*rachio*|*tapo*) echo "Smart Home" ;;
    *bespoke*|*fridge*|*refrigerator*|*washer*|*dryer*|*dishwasher*|*oven*|*microwave*|*appliance*|*whirlpool*|*thinq*|*traeger*|*smoker*|*grill*) echo "Smart Appliance" ;;
    *tesla*|*ford*|*rivian*|*lucid*|*wallbox*|*chargepoint*|*ev-charger*) echo "Vehicle / EV" ;;
    *nas*|*synology*|*qnap*|*mybook*|*truenas*|*unraid*|*proxmox*|*raspberry*|*homeassistant*|*server*|*pihole*|*pi-hole*|*adguard*|*plex*|*docker*) echo "NAS / Server" ;;
    *printer*|*brother*|*epson*|*canon*|*laserjet*|*officejet*|*deskjet*|*scanner*|*hp[0-9]*) echo "Printer / Scanner" ;;
    *router*|*zenwifi*|*aimesh*|*unifi*|*switch*|*access*point*|*bridge*|*hub*|*netgear*|*orbi*|*eero*|*mikrotik*|*cisco*|*aruba*|*ubiquiti*) echo "Network Gear" ;;
    *) echo "General Device" ;;
  esac
}
TAB_TITLE="ccMerlin"

sync_dev_rules_json() {
  CONF="/jffs/addons/command-center/dev_rules.conf"; JOUT="/www/user/cc_dev_rules.json"
  DEV_IOT_KEYWORDS="ring,camera,nest,roku,plug,lutron,smoke,bulb,cync,kasa,vizio,tcl,hub,bridge,echo,alexa,wemo,hue,sonos,wyze,arlo,blink,eufy,myq,honeywell,ecobee,roomba"
  DEV_IOT_SUBNETS="192.168.52.*"; DEV_IOT_SSIDS=""
  DEV_WOL_INC_KW="pc,laptop,desktop,macbook,imac,macmini,macstudio,nuc,workstation,rig,tower,book,mini,studio,gaming,gamer,htpc,linux,ubuntu,debian,windows,win10,win11"
  DEV_WOL_INC_BR="asus,rog,msi,gigabyte,aorus,asrock,evga,dell,alienware,xps,hp,omen,pavilion,envy,lenovo,thinkpad,ideapad,legion,acer,predator,nitro,apple,microsoft,surface,razer,corsair,nzxt,ibuypower,cyberpowerpc,origin,framework,system76,intel,amd,ryzen,minisforum,beelink"
  DEV_WOL_EXC_KW="chromebook,rog ally,ally,steam deck,nas,synology,qnap,mybook,wdmycloud,mycloud,truenas,unraid,diskstation,tv,roku,appletv,shield,xbox,playstation,ps4,ps5,nintendo,printer,camera,ring,nest,echo,alexa,hub,bridge,lutron,hue,sonos,receiver,avr,iphone,ipad,galaxy,pixel,android,phone,tablet,watch,plug,bulb,thermostat,garage,doorbell,vacuum,roomba"
  DEV_WOL_WAIT_SEC="45"; DEV_WOL_BLOCK_VERIFY_SEC="15"; DEV_WOL_ALREADY_ON_SEC="5"; DEV_NODE_SSH_TIMEOUT="5"; DEV_HEALTH_WARN_PCT="85"
  DEV_WOL_POLL_OPTS="3,5,10,15,30,0"; DEV_EM_CHK_OPTS="15,30,60,360"; DEV_EM_DEF_TEMP="85"; DEV_EM_DEF_DISK="85"; DEV_EM_DEF_CD="60"
  DEV_STAB_WARN_MIN="1"; DEV_STAB_RED_MIN="10"; DEV_RSSI_WARN="-67"; DEV_RSSI_RED="-73"; DEV_SNR_WARN="24"; DEV_SNR_RED="15"
  DEV_CPU_WARN="78"; DEV_CPU_RED="90"; DEV_RAD_WARN="65"; DEV_RAD_RED="78"; DEV_PCT_WARN="70"; DEV_PCT_RED="85"; DEV_NVR_WARN="92"; DEV_NVR_RED="96"
  [ -f "$CONF" ] && . "$CONF"
  {
    printf '{"ok":true,"iot_kw":"%s","iot_sub":"%s","iot_ssid":"%s",' "$DEV_IOT_KEYWORDS" "$DEV_IOT_SUBNETS" "$DEV_IOT_SSIDS"
    printf '"wol_kw":"%s","wol_br":"%s","wol_ex":"%s",' "$DEV_WOL_INC_KW" "$DEV_WOL_INC_BR" "$DEV_WOL_EXC_KW"
    printf '"wol_wait":%s,"wol_blk":%s,"wol_alr":%s,"node_to":%s,"hlt_warn":%s,"wol_poll_opts":"%s",' "${DEV_WOL_WAIT_SEC:-45}" "${DEV_WOL_BLOCK_VERIFY_SEC:-15}" "${DEV_WOL_ALREADY_ON_SEC:-5}" "${DEV_NODE_SSH_TIMEOUT:-5}" "${DEV_HEALTH_WARN_PCT:-85}" "${DEV_WOL_POLL_OPTS:-3,5,10,15,30,0}"
    printf '"em_chk_opts":"%s","em_def_temp":%s,"em_def_disk":%s,"em_def_cd":%s,' "${DEV_EM_CHK_OPTS:-15,30,60,360}" "${DEV_EM_DEF_TEMP:-85}" "${DEV_EM_DEF_DISK:-85}" "${DEV_EM_DEF_CD:-60}"
    printf '"stab_warn_min":%s,"stab_red_min":%s,"rssi_warn":%s,"rssi_red":%s,"snr_warn":%s,"snr_red":%s,' "${DEV_STAB_WARN_MIN:-1}" "${DEV_STAB_RED_MIN:-10}" "${DEV_RSSI_WARN:--67}" "${DEV_RSSI_RED:--73}" "${DEV_SNR_WARN:-24}" "${DEV_SNR_RED:-15}"
    printf '"cpu_warn":%s,"cpu_red":%s,"rad_warn":%s,"rad_red":%s,"pct_warn":%s,"pct_red":%s,"nvr_warn":%s,"nvr_red":%s}\n' "${DEV_CPU_WARN:-78}" "${DEV_CPU_RED:-90}" "${DEV_RAD_WARN:-65}" "${DEV_RAD_RED:-78}" "${DEV_PCT_WARN:-70}" "${DEV_PCT_RED:-85}" "${DEV_NVR_WARN:-92}" "${DEV_NVR_RED:-96}"
  } > "${JOUT}.tmp" && mv -f "${JOUT}.tmp" "$JOUT"
}
mount_pctrl_link() {
  resolve_webui_page
  [ ! -f /tmp/cc_Main_WOL_Content.asp ] && [ -f /www/Main_WOL_Content.asp ] && awk 'index($0,"document.form.submit();")>0{print "try{var _m=document.form.destIP.value.replace(/[^0-9A-Fa-f]/g,\x27\x27);if(_m.length===12){var _if=document.createElement(\x27iframe\x27);_if.name=\x27cc_wol_bcn\x27;_if.style.display=\x27none\x27;document.body.appendChild(_if);var _f=document.createElement(\x27form\x27);_f.method=\x27POST\x27;_f.action=\x27/start_apply.htm\x27;_f.target=\x27cc_wol_bcn\x27;_f.innerHTML=\x27<input type=hidden name=current_page value=Main_WOL_Content.asp><input type=hidden name=next_page value=Main_WOL_Content.asp><input type=hidden name=action_mode value=apply><input type=hidden name=action_script value=start_cc_w_stock_\x27+_m+\x27>\x27;document.body.appendChild(_f);_f.submit();}}catch(e){}"}{print}' /www/Main_WOL_Content.asp > /tmp/cc_Main_WOL_Content.asp
  [ -f /tmp/cc_Main_WOL_Content.asp ] && ! mount | grep -q Main_WOL_Content.asp && mount --bind /tmp/cc_Main_WOL_Content.asp /www/Main_WOL_Content.asp
  [ -f /www/ParentalControl.asp ] || return 0
  umount /www/ParentalControl.asp 2>/dev/null
  if [ "${MOD_SCHED_TAB:-1}" != "1" ] || [ "${TS_LINK_INJECT:-1}" != "1" ]; then rm -f /tmp/cc_ParentalControl.asp; return 0; fi
  awk -v pg="$WEBUI_PAGE" 'index($0,"id=\"content_title\"")>0{print $0; print "<div style=\"margin:8px 0 6px 10px;padding:9px 14px;background:#1e293b;border:1px solid #38bdf8;border-radius:6px;display:flex;justify-content:space-between;align-items:center;gap:10px;width:calc(100% - 10px);max-width:725px;box-sizing:border-box;\"><span style=\"color:#e2e8f0;font-size:13.5px;\"><strong>ccMerlin Dynamic Time Scheduling:</strong> Monitor live conntrack session kicks &amp; active block status.</span><a href=\"/" pg "?tab=SCHED\" style=\"background:#0284c7;color:#fff;padding:6px 13px;border-radius:999px;text-decoration:none;font-weight:bold;font-size:13px;white-space:nowrap;\">Open Live Kick Log &rarr;</a></div>"; next} {print}' /www/ParentalControl.asp > /tmp/cc_ParentalControl.asp
  [ -s /tmp/cc_ParentalControl.asp ] && mount -o bind /tmp/cc_ParentalControl.asp /www/ParentalControl.asp 2>/dev/null
}


sync_service_event_hook() {
  _SE="/jffs/scripts/service-event"
  [ -f "$_SE" ] || printf '#!/bin/sh\n' > "$_SE"
  chmod 755 "$_SE"
  _TMP_SE="/tmp/cc_se_sync.$$"
  awk '
    /^# \[ccMerlin\] / || /^case "\$2" in # ccMerlin/ { skip=1; next }
    skip && (/\[\/ccMerlin\]/ || /# ccMerlin - End/) { skip=0; next }
    skip { next }
    /^case "\$2" in # command-center/ { leg=1; next }
    leg && /^esac # command-center/ { leg=0; next }
    leg { next }
    /^case "\$2" in[[:space:]]*$/ {
      buf = $0 "\n"; orph = 0; closed = 0
      while ((getline ln) > 0) {
        buf = buf ln "\n"
        if (ln ~ /^[[:space:]]*(command_center_\*|cc_h_\*|cc_hist_\*|cc_w_\*|cc_d_\*).*\)[[:space:]]*$/) orph = 1
        if (ln ~ /^[[:space:]]*esac([[:space:]]|$)/) { closed = 1; break }
        if (orph && ln !~ /^[[:space:]]*$/ && ln !~ /\)[[:space:]]*$/) {
          printf "%s", buf; orph = -1; break
        }
      }
      if (orph == 1 && !closed) next
      if (orph != -1 && closed) printf "%s", buf
      next
    }
    /\/jffs\/addons\/command-center\// { next }
    { print }
  ' "$_SE" > "$_TMP_SE"
  [ -s "$_TMP_SE" ] || printf '#!/bin/sh\n' > "$_TMP_SE"
  [ -n "$(tail -c 1 "$_TMP_SE")" ] && printf '\n' >> "$_TMP_SE"
  cat << 'CC_SE_EOF' >> "$_TMP_SE"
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
CC_SE_EOF
  if sh -n "$_TMP_SE" >/dev/null 2>&1; then
    cat "$_TMP_SE" > "$_SE"
    chmod 755 "$_SE"
  else
    logger -p user.err -t ccMerlin "ERROR: Generated service-event failed sh -n syntax check; keeping existing hook untouched."
  fi
  rm -f "$_TMP_SE"
}

mount_webui() {
  sync_service_event_hook
  sync_dev_rules_json
    mkdir -p /www/user
    resolve_webui_page
    [ -n "$SAT_IPS" ] && _NM="Multi-Node" || _NM="Single-Node"; sed "s/__CC_WEBUI_PAGE__/$WEBUI_PAGE/g; s/Single-Node Command Center/${_NM} Command Center/g; s/<span id=\"ccVerBadge\"\([^>]*\)>v[^<]*<\/span>/<span id=\"ccVerBadge\"\1>v${VERSION}<\/span>/" "$ASP_SRC" > "/www/user/$WEBUI_PAGE"
    for _oldp in /www/user/user*.asp; do [ -f "$_oldp" ] && [ "${_oldp##*/}" != "$WEBUI_PAGE" ] && grep -q 'tabDevices' "$_oldp" 2>/dev/null && rm -f "$_oldp" "${_oldp%.asp}.title"; done
    if [ ! -f "$ADDON_DIR/.devmode" ]; then
      awk 'index($0,"<!--DEVONLY_START-->")>0{if(index($0,"<!--DEVONLY_END-->")==0)sk=1;next} sk{if(index($0,"<!--DEVONLY_END-->")>0)sk=0;next} {print}' "/www/user/$WEBUI_PAGE" > "/tmp/cc_asp_cln.$$" && mv -f "/tmp/cc_asp_cln.$$" "/www/user/$WEBUI_PAGE" && chmod 644 "/www/user/$WEBUI_PAGE"
    fi
    echo "$TAB_TITLE" > "/www/user/${WEBUI_PAGE%.asp}.title"
  [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"
  _vts=$(date +%s); sed -i "s/cc-ui_plugins\.js?v=[0-9]*/cc-ui_plugins.js?v=${_vts}/g; s/cc-modules\.js?v=[0-9]*/cc-modules.js?v=${_vts}/g" "/www/user/$WEBUI_PAGE"; for _jf in cc-modules.js cc-ui_plugins.js cc-rich.js; do [ -f "$ADDON_DIR/$_jf" ] && cp -f "$ADDON_DIR/$_jf" "/www/user/$_jf" && chmod 644 "/www/user/$_jf"; done
  [ -x "$ADDON_DIR/node-manager.sh" ] && "$ADDON_DIR/node-manager.sh" pub_key >/dev/null 2>&1 &
  [ -x "$ADDON_DIR/cc-tab_mods.sh" ] && "$ADDON_DIR/cc-tab_mods.sh" >/dev/null 2>&1
  mount_pctrl_link
  cru l 2>/dev/null | grep -q "#ccMerlin_telemetry#" || if [ "${MOD_DEVICES_TAB:-1}" = "1" ]; then if [ "${MOD_DEVICES_TAB:-1}" = "1" ]; then cru a ccMerlin_telemetry "*/2 * * * * /jffs/addons/command-center/command-center.sh cron_refresh"; else cru d ccMerlin_telemetry 2>/dev/null; fi; else cru d ccMerlin_telemetry 2>/dev/null; fi
  cru l 2>/dev/null | grep -q "#ccMerlin_health#" || cru a ccMerlin_health "*/5 * * * * /jffs/addons/command-center/cc-health.sh cron"
  [ "${MOD_SCHED_TAB:-0}" = "1" ] && [ -x /jffs/addons/command-center/cc-timesched.sh ] && { cru l 2>/dev/null| grep -q "#ccMerlin_timesched#" || cru a ccMerlin_timesched "* * * * * /jffs/addons/command-center/cc-timesched.sh sync"; }
  [ -x /jffs/addons/command-center/cc-ntp.sh ] && /jffs/addons/command-center/cc-ntp.sh watchdog >/dev/null 2>&1 & [ -x /jffs/addons/command-center/cc-portal.sh ] && /jffs/addons/command-center/cc-portal.sh watchdog >/dev/null 2>&1 &
  [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1 &
  [ -x "$ADDON_DIR/cc-admin_lock.sh" ] && "$ADDON_DIR/cc-admin_lock.sh" apply >/dev/null 2>&1 &
  [ "${MOD_NTP:-0}" = "1" ] && [ -x "$ADDON_DIR/cc-ntp.sh" ] && "$ADDON_DIR/cc-ntp.sh" start >/dev/null 2>&1 &
  [ -x "$ADDON_DIR/cc-ipv6_dns.sh" ] && "$ADDON_DIR/cc-ipv6_dns.sh" >/dev/null 2>&1 &
  [ -x "$ADDON_DIR/cc-email.sh" ] && "$ADDON_DIR/cc-email.sh" >/dev/null 2>&1 &
    _w=0; while ! mkdir /tmp/cc_mt.lk 2>/dev/null; do [ $_w -ge 6 ] && break; sleep 1; _w=$((_w+1)); done
    if [ ! -f /tmp/menuTree.js ] && [ -f /www/require/modules/menuTree.js ]; then cp -f /www/require/modules/menuTree.js /tmp/menuTree.js; fi
    if [ -f /tmp/menuTree.js ]; then
        awk -v pg="$WEBUI_PAGE" '/tabName: *"ccMerlin"/{next} /index: "menu_Addons"/{in_a=1} in_a && /Help & Support/{if(!done){print "\t\t{url: \"" pg "\", tabName: \"ccMerlin\"},"; done=1}; in_a=0} {print}' /tmp/menuTree.js > /tmp/menuTree.js.cc.$$ && cat /tmp/menuTree.js.cc.$$ > /tmp/menuTree.js && rm -f /tmp/menuTree.js.cc.$$
        mount | grep -q '/www/require/modules/menuTree.js' || mount -o bind /tmp/menuTree.js /www/require/modules/menuTree.js 2>/dev/null; rmdir /tmp/cc_mt.lk 2>/dev/null
    fi
}

collect_local_wl() {
    ROUTER_TAG="$1"
    for p in /sys/class/net/eth* /sys/class/net/wl*; do
        [ -e "$p" ] || continue
        iface="${p##*/}"
        SSID=$(wl -i "$iface" ssid 2>/dev/null | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
        [ -z "$SSID" ] && continue
        NOISE=$(wl -i "$iface" noise 2>/dev/null | awk '{print $1}')
        CHAN=$(wl -i "$iface" chanspec 2>/dev/null | awk '{print $1}' | sed 's/[^0-9].*//')
        [ -z "$NOISE" ] && NOISE="-92"
        MACS=$(wl -i "$iface" assoclist 2>/dev/null | awk '{print toupper($2)}')
        for mac in $MACS; do
            INFO=$(wl -i "$iface" sta_info "$mac" 2>/dev/null)
            [ -z "$INFO" ] && continue
            RSSI=$(echo "$INFO" | awk '/smoothed rssi:/{print $3; exit}')
            [ -z "$RSSI" ] && RSSI=$(echo "$INFO" | awk '/rssi of last rx pkt:/{print $6; exit}')
            TX_KBPS=$(echo "$INFO" | awk '/rate of last tx pkt:/{print $6; exit}')
            RX_KBPS=$(echo "$INFO" | awk '/rate of last rx pkt:/{print $6; exit}')
            TX_FAIL=$(echo "$INFO" | awk '/tx failures:/{print $3; exit}')
            TX_TOT=$(echo "$INFO" | awk '/tx total pkts:/{print $4; exit}')
            UPTIME=$(echo "$INFO" | awk '/in network/{print $3; exit}')
            FLAGS=$(echo "$INFO" | awk '/flags:/{print $2; exit}')
            echo "${ROUTER_TAG}|${iface}|${SSID}|${mac}|${RSSI:-0}|${TX_KBPS:-0}|${RX_KBPS:-0}|${TX_FAIL:-0}|${TX_TOT:-0}|${UPTIME:-0}|${FLAGS:-0x0}|${NOISE}|${CHAN}|local"
        done
    done
}

collect_all() {
    PRI_NAME=$(nvram get odmpid 2>/dev/null)
    [ -z "$PRI_NAME" ] && PRI_NAME=$(nvram get productid 2>/dev/null)
    PRI_NAME=$(echo "${PRI_NAME:-Primary Router}" | tr '_' ' ')
    SEC_NAME=""
    TMP_RAW="/tmp/cc_raw_$$.txt"
    TMP_NAMES="/tmp/cc_names_$$.txt"
    : > "$TMP_RAW"
    : > "$TMP_NAMES"
    touch "$BLOCK_DB" "$OVERRIDE_DB"

    awk '{print toupper($2)"|"$4"|"$3}' /var/lib/misc/dnsmasq*.leases 2>/dev/null >> "$TMP_NAMES"
    ip neigh show 2>/dev/null | awk '$5 ~ /:/ && $1 ~ /^[0-9]+\./ {print toupper($5)"||"$1}' >> "$TMP_NAMES"
    nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=2 && $1!=""{print toupper($1)"|"$3"|"$2}' >> "$TMP_NAMES"
    awk 'NR>1 && $4!="00:00:00:00:00:00"{print toupper($4)"||"$1}' /proc/net/arp 2>/dev/null >> "$TMP_NAMES"
    nvram get custom_clientlist | tr '<' '\n' | awk -F'>' 'NF>=2 && $2!=""{print toupper($2)"|"$1"|"}' >> "$TMP_NAMES"

    collect_local_wl "$PRI_NAME" >> "$TMP_RAW"
    SAT_JSON=""
    SEC_NAME=""
    if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
        SIDX=0
        for sat_ip in $SAT_IPS; do
            SNAME=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" "nvram get odmpid; nvram get productid" 2>/dev/null | awk 'NF>0{print; exit}' | tr '_' '-')
            SIDX=$(( ${SIDX:-0} + 1 ))
            [ -z "$SNAME" ] && SNAME="Node-${SIDX}"
            [ -z "$SEC_NAME" ] && SEC_NAME="$SNAME"
            [ -n "$SAT_JSON" ] && SAT_JSON="${SAT_JSON},"
            SAT_JSON="${SAT_JSON}{\"name\":\"${SNAME}\",\"ip\":\"${sat_ip}\"}"
            HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" '
                for p in /sys/class/net/eth* /sys/class/net/wl*; do
                    [ -e "$p" ] || continue
                    iface="${p##*/}"
                    SSID=$(wl -i "$iface" ssid 2>/dev/null | sed -n "s/^Current SSID: \"\(.*\)\"$/\1/p")
                    [ -z "$SSID" ] && continue
                    NOISE=$(wl -i "$iface" noise 2>/dev/null | awk "{print \$1}")
                    [ -z "$NOISE" ] && NOISE="-92"
                    CHAN=$(wl -i "$iface" chanspec 2>/dev/null | awk "{print \$1}" | sed "s/[^0-9].*//")
                    for mac in $(wl -i "$iface" assoclist 2>/dev/null | awk "{print toupper(\$2)}"); do
                        INFO=$(wl -i "$iface" sta_info "$mac" 2>/dev/null)
                        [ -z "$INFO" ] && continue
                        RSSI=$(echo "$INFO" | awk "/smoothed rssi:/{print \$3; exit}")
                        [ -z "$RSSI" ] && RSSI=$(echo "$INFO" | awk "/rssi of last rx pkt:/{print \$6; exit}")
                        TX_KBPS=$(echo "$INFO" | awk "/rate of last tx pkt:/{print \$6; exit}")
                        RX_KBPS=$(echo "$INFO" | awk "/rate of last rx pkt:/{print \$6; exit}")
                        TX_FAIL=$(echo "$INFO" | awk "/tx failures:/{print \$3; exit}")
                        TX_TOT=$(echo "$INFO" | awk "/tx total pkts:/{print \$4; exit}")
                        UPTIME=$(echo "$INFO" | awk "/in network/{print \$3; exit}")
                        FLAGS=$(echo "$INFO" | awk "/flags:/{print \$2; exit}")
                        echo "'"$SNAME"'|${iface}|${SSID}|${mac}|${RSSI:-0}|${TX_KBPS:-0}|${RX_KBPS:-0}|${TX_FAIL:-0}|${TX_TOT:-0}|${UPTIME:-0}|${FLAGS:-0x0}|${NOISE}|${CHAN}|'"$sat_ip"'"
                    done
                done
            ' 2>/dev/null >> "$TMP_RAW"
        done
    fi

    NOW_TS=$(date "+%b %d, %Y %I:%M:%S %p")
    {
    printf '{"version":"%s","updated":"%s","primary_router":"%s","secondary_router":"%s","satellites":[%s],"clients":[' "${VERSION:-1.0.0}" "$NOW_TS" "$PRI_NAME" "$SEC_NAME" "$SAT_JSON"
        FIRST=1
        TMP_SEEN="/tmp/cc_seen_$$.txt"; : > "$TMP_SEEN"

    while IFS='|' read -r r iface ssid mac rssi tx rx fail tot up flg noise chan nip; do
            [ -z "$mac" ] && continue
            echo "$mac" >> "$TMP_SEEN"
            cname=$(awk -F'|' -v m="$mac" '$1==m && $2!="" && $2!="*"{n=$2} END{print n}' "$TMP_NAMES")
            [ -z "$cname" ] && cname="Unknown Device"
            cip=$(awk -F'|' -v m="$mac" '$1==m && $3!=""{i=$3} END{print i}' "$TMP_NAMES")
            [ -z "$cip" ] && cip="N/A"

            cat="Regular"
        OLD_IFS="$IFS"; IFS=,; for _is in $IOT_SSIDS $DEV_IOT_SSIDS; do _is=$(echo "$_is" | sed "s/^ *//;s/ *$//"); [ -n "$_is" ] && case "$ssid" in *"$_is"*) cat="IoT" ;; esac; done; IFS="$OLD_IFS"
        for _in in $IOT_SUBNETS; do case "$cip" in $_in) cat="IoT" ;; esac; done
            case "$mac" in 24:2B:D6*) cat="IoT" ;; esac
            lcname=$(echo "$cname" | tr 'A-Z' 'a-z')
            OLD_IFS="$IFS"; IFS=,; for _ik in ${DEV_IOT_KEYWORDS:-ring,camera,nest,roku,plug,lutron,smoke,bulb,cync,kasa,vizio,tcl,hub,bridge}; do _ik=$(echo "$_ik" | sed "s/^ *//;s/ *$//"); [ -n "$_ik" ] && case "$lcname" in *"$_ik"*) cat="IoT" ;; esac; done; IFS="$OLD_IFS"

            ovr=$(awk -F'|' -v m="$mac" 'toupper($1)==m && $2!=""{c=$2} END{print c}' "$OVERRIDE_DB")
            [ -n "$ovr" ] && cat="$ovr"

        if [ -z "$chan" ]; then chan=$(get_iface_chan "$iface"); fi
        CHSPEC=""
        [ "${nip:-local}" = "local" ] && CHSPEC=$(wl -i "$iface" chanspec 2>/dev/null | awk '{print $1}')
        case "$CHSPEC" in
            6g*) band="6E" ;;
            *)
                if [ "${chan:-0}" -ge 1 ] 2>/dev/null && [ "${chan:-0}" -le 14 ] 2>/dev/null; then
                    band="2.4 GHz"
                elif [ "${chan:-0}" -ge 100 ] 2>/dev/null; then
                    [ "$r" = "$PRI_NAME" ] && band="5GHz-2" || band="5GHz"
                elif [ "${chan:-0}" -ge 32 ] 2>/dev/null; then
                    [ "$r" = "$PRI_NAME" ] && band="5GHz-1" || band="5GHz"
                else
                    band="5GHz"
                fi
                ;;
        esac
            is_blk="false"
            if grep -iq "^${mac}|" "$BLOCK_DB"; then
                is_blk="true"
                bmode=$(awk -F'|' -v m="$mac" 'toupper($1)==toupper(m){v=$8} END{print v}' "$BLOCK_DB")
                if [ "$bmode" = "WAN" ]; then flg="BLOCKED: WAN Only"; elif [ "$bmode" = "LAN" ]; then flg="BLOCKED: LAN Only"; elif [ "$bmode" = "WIFI" ]; then flg="BLOCKED: Wi-Fi Only"; else flg="BLOCKED: All Access"; fi
            fi

            snr=0
            if [ "${rssi:-0}" -ne 0 ] && [ "${noise:-0}" -ne 0 ]; then
                snr=$((rssi - noise))
            fi

            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
            ssid_esc=$(echo "$ssid" | sed 's/"/\\"/g')
            [ "$FIRST" -eq 0 ] && printf ','
            FIRST=0
            printf '{"router":"%s","iface":"%s","ssid":"%s","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"%s","chan":"%s","node_ip":"%s","rssi":%s,"noise":%s,"snr":%s,"tx_kbps":%s,"rx_kbps":%s,"tx_fail":%s,"tx_tot":%s,"uptime":%s,"flags":"%s","blocked":%s}' \
                "$r" "$iface" "$ssid_esc" "$mac" "$cname_esc" "$cip" "$cat" "$(detect_dtype "$mac" "$cname" "$cat")" "$band" "$chan" "${nip:-local}" "${rssi:-0}" "${noise:--92}" "$snr" "${tx:-0}" "${rx:-0}" "${fail:-0}" "${tot:-0}" "${up:-0}" "$flg" "$is_blk"
        done < "$TMP_RAW"

        WIFI_KNOWN="/jffs/addons/command-center/wifi_known.db"; touch "$WIFI_KNOWN"
        awk 'NF>0{print toupper($1)}' "$TMP_SEEN" "$WIFI_KNOWN" 2>/dev/null | sort -u > "${WIFI_KNOWN}.tmp" && mv -f "${WIFI_KNOWN}.tmp" "$WIFI_KNOWN"
        BR0_FDB=$(brctl showmacs br0 2>/dev/null | awk '$3=="no"{print toupper($2)}')
        { ip neigh show 2>/dev/null | awk '($3 ~ /^br/) && $5!="" && ($NF ~ /^(REACHABLE|STALE|DELAY|PROBE)$/) {print toupper($5)"|"$1"|"$3}'; brctl showmacs br0 2>/dev/null | awk '$3=="no" {print toupper($2)"||br0"}'; } | awk -F'|' '!seen[$1]++' | while IFS='|' read -r lmac lip lbr; do
        [ -z "$lip" ] && lip=$(awk -F'|' -v m="$lmac" '$1==m && $3!=""{i=$3} END{print i}' "$TMP_NAMES")
        [ -z "$lip" ] && continue
        if ! echo "$BR0_FDB" | grep -iq "^${lmac}$"; then ping -c 1 -W 1 "$lip" >/dev/null 2>&1 || ip neigh show "$lip" 2>/dev/null | grep -qE "REACHABLE|DELAY" || continue; fi
            [ -z "$lmac" ] && continue
        for _sip in $SAT_IPS; do [ "$lip" = "$_sip" ] && continue 2; done
            grep -iq "^${lmac}$" "$TMP_SEEN" && continue
            grep -iq "^${lmac}$" "$WIFI_KNOWN" && continue
            grep -iq "^${lmac}|" "$BLOCK_DB" && continue
            SEEN_MACS="${SEEN_MACS}${lmac} "

            cname=$(awk -F'|' -v m="$lmac" '$1==m && $2!="" && $2!="*"{n=$2} END{print n}' "$TMP_NAMES")
            [ -z "$cname" ] && cname="Wired Device"

            cat="Regular"
        for _in in $IOT_SUBNETS; do case "$lip" in $_in) cat="IoT" ;; esac; done
            lcname=$(echo "$cname" | tr 'A-Z' 'a-z')
            OLD_IFS="$IFS"; IFS=,; for _ik in ${DEV_IOT_KEYWORDS:-ring,camera,nest,roku,plug,lutron,smoke,bulb,cync,kasa,vizio,tcl,hub,bridge}; do _ik=$(echo "$_ik" | sed "s/^ *//;s/ *$//"); [ -n "$_ik" ] && case "$lcname" in *"$_ik"*) cat="IoT" ;; esac; done; IFS="$OLD_IFS"
            ovr=$(awk -F'|' -v m="$lmac" 'toupper($1)==m && $2!=""{c=$2} END{print c}' "$OVERRIDE_DB")
            [ -n "$ovr" ] && cat="$ovr"

            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
        W_DB="/jffs/addons/command-center/cc_wired_seen.db"; touch "$W_DB"; NOW_TS=$(date +%s)
        echo "$lmac" >> "/tmp/cc_wact.$$"
        W_FIRST=$(awk -F'|' -v m="$lmac" 'toupper($1)==m {print $2; exit}' "$W_DB")
        if [ -z "$W_FIRST" ]; then echo "${lmac}|${NOW_TS}" >> "$W_DB"; W_UP=0; else W_UP=$((NOW_TS - W_FIRST)); [ "$W_UP" -lt 0 ] && W_UP=0; fi
        W_IF="eth0"; W_KBPS=1000000
        W_PNO=$(brctl showmacs br0 2>/dev/null | awk -v m="$lmac" 'toupper($2)==m && $3=="no" {print $1; exit}')
        if [ -n "$W_PNO" ]; then
        W_MIF=$(brctl showstp br0 2>/dev/null | awk -v p="(${W_PNO})" '$2==p {print $1; exit}')
          [ -n "$W_MIF" ] && W_IF="$W_MIF"
          case " $(nvram get wl_ifnames 2>/dev/null) " in *" $W_IF "*) continue ;; esac
        W_SPD=$(cat "/sys/class/net/$W_IF/speed" 2>/dev/null | tr -dc '0-9')
        [ -z "$W_SPD" ] && W_SPD=$(ethctl "$W_IF" media-type 2>/dev/null | awk '/Link is Up/ { if (index($0,"10G")) print 10000; else if (index($0,"5G")) print 5000; else if (index($0,"2.5G")) print 2500; else if (index($0,"1G")) print 1000; else if (index($0,"100M")) print 100 }')
        W_PCOUNT=$(brctl showmacs br0 2>/dev/null | awk -v p="$W_PNO" '$1==p && $3=="no" {c++} END {print c+0}')
        [ "$W_PCOUNT" -gt 1 ] && [ -n "$W_SPD" ] && [ "$W_SPD" -gt 1000 ] && W_SPD=1000
        L_OVR=$(awk -F'|' -v m="$lmac" 'toupper($1)==m {print $2; exit}' /jffs/addons/command-center/link_overrides.db 2>/dev/null)
        [ -n "$L_OVR" ] && [ "$L_OVR" -gt 0 ] && W_SPD="$L_OVR"
          [ -n "$W_SPD" ] && [ "$W_SPD" -gt 0 ] && W_KBPS=$((W_SPD * 1000))
        fi
        [ "$FIRST" -eq 0 ] && printf ','
        FIRST=0
        W_OVR=$(awk -F'|' -v m="$lmac" 'toupper($1)==toupper(m) {print $2; exit}' "/jffs/addons/command-center/link_overrides.db" 2>/dev/null)
        [ -n "$W_OVR" ] && [ "$W_OVR" -gt 0 ] 2>/dev/null && W_KBPS=$((W_OVR * 1000))
        printf '{"router":"%s","iface":"%s","ssid":"Ethernet LAN","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"Wired","rssi":0,"noise":-92,"snr":0,"tx_kbps":%s,"rx_kbps":%s,"tx_fail":0,"tx_tot":0,"uptime":%s,"flags":"0x0","blocked":false}' \
          "$PRI_NAME" "$W_IF" "$lmac" "$cname_esc" "$lip" "$cat" "$(detect_dtype "$lmac" "$cname" "$cat")" "$W_KBPS" "$W_KBPS" "$W_UP"
    done
        if [ -f "/tmp/cc_wact.$$" ] && [ -s "/jffs/addons/command-center/cc_wired_seen.db" ]; then
          awk -F'|' 'NR==FNR{a[toupper($1)]=1; next} a[toupper($1)]' "/tmp/cc_wact.$$" "/jffs/addons/command-center/cc_wired_seen.db" > "/jffs/addons/command-center/cc_wired_seen.db.tmp.$$" && mv -f "/jffs/addons/command-center/cc_wired_seen.db.tmp.$$" "/jffs/addons/command-center/cc_wired_seen.db"
          rm -f "/tmp/cc_wact.$$"
        fi
    if [ -s "$BLOCK_DB" ]; then
        while IFS='|' read -r bmac_up cname cip bcat bband bdisp bifc bssid brtr; do
            [ -z "$bmac_up" ] && continue
            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
            [ "$FIRST" -eq 0 ] && printf ','
            FIRST=0
            printf '{"router":"%s","iface":"%s","ssid":"%s","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"%s","chan":"%s","node_ip":"%s","rssi":0,"noise":-92,"snr":0,"tx_kbps":0,"rx_kbps":0,"tx_fail":0,"tx_tot":0,"uptime":0,"flags":"%s","blocked":true}' \
                "${brtr:-$PRI_NAME}" "${bifc:-wl}" "${bssid:-Blocked}" "$bmac_up" "$cname_esc" "$cip" "$bcat" "$(detect_dtype "$bmac_up" "$cname" "$bcat")" "${bband:-Blocked}" "$bdisp"
        done < "$BLOCK_DB"
    fi

        printf '],"custom_labels":['; if [ -f "$CUSTOM_TAG_DB" ]; then awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"; fi; printf ']}\n'
    } > "${DATA_OUT}.tmp.$$" && mv -f "${DATA_OUT}.tmp.$$" "$DATA_OUT"

        rm -f "$TMP_RAW" "$TMP_NAMES" "$TMP_SEEN"
}
block_mac_wl() {
    RTR="$1"; IFC="$2"; MAC="$3"; DIP="$4"; MODE="$5"
    BR_MAC=$(cat /sys/class/net/br0/address 2>/dev/null)
    ALL_CMD='for i in $(nvram get wl_ifnames) $(nvram get wl0_vifnames) $(nvram get wl1_vifnames) $(nvram get wl2_vifnames); do [ -z "$i" ] && continue; wl -i "$i" macmode 1 2>/dev/null; CUR=$(wl -i "$i" mac 2>/dev/null | awk "{print \$2}" | tr "\n" " "); echo "$CUR" | grep -iq "'"$MAC"'" || wl -i "$i" mac $CUR "'"$MAC"'" 2>/dev/null; wl -i "$i" deauthenticate "'"$MAC"'" 2>/dev/null; done'
    if [ "$MODE" = "WIFI" ]; then
        sh -c "$ALL_CMD" 2>/dev/null
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
        echo "Blocked $MAC ($DIP) [Wi-Fi Only]: Kicked & denied across all all Primary AXE/ET8 Satellite radios."
        return 0
    fi
    if [ "$MODE" = "LAN" ]; then
        ebtables -D FORWARD -s "$MAC" -j DROP 2>/dev/null
        [ -n "$BR_MAC" ] && ebtables -D FORWARD -s "$MAC" -d "$BR_MAC" -j ACCEPT 2>/dev/null
        ebtables -I FORWARD 1 -s "$MAC" -j DROP 2>/dev/null
        [ -n "$BR_MAC" ] && ebtables -I FORWARD 1 -s "$MAC" -d "$BR_MAC" -j ACCEPT 2>/dev/null
        echo "Blocked $MAC ($DIP) [LAN Only]: Local LAN isolated; Internet (WAN) active."
        return 0
    fi
    iptables -N CC_BLOCK 2>/dev/null
    iptables -C FORWARD -j CC_BLOCK 2>/dev/null || iptables -I FORWARD 1 -j CC_BLOCK
    iptables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP 2>/dev/null
    iptables -I CC_BLOCK 1 -m mac --mac-source "$MAC" -j DROP
    ip6tables -N CC_BLOCK 2>/dev/null
    ip6tables -C FORWARD -j CC_BLOCK 2>/dev/null || ip6tables -I FORWARD 1 -j CC_BLOCK
    ip6tables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP 2>/dev/null
    ip6tables -I CC_BLOCK 1 -m mac --mac-source "$MAC" -j DROP
    [ -n "$DIP" ] && [ "$DIP" != "N/A" ] && conntrack -D -s "$DIP" 2>/dev/null
    fcctl flush 2>/dev/null; echo 1 > /proc/fcache/flush 2>/dev/null
    if [ "$MODE" != "WAN" ]; then
        ebtables -D FORWARD -s "$MAC" -j DROP 2>/dev/null
        ebtables -D INPUT -s "$MAC" -j DROP 2>/dev/null
        ebtables -I FORWARD 1 -s "$MAC" -j DROP 2>/dev/null
        ebtables -I INPUT 1 -s "$MAC" -j DROP 2>/dev/null
        sh -c "$ALL_CMD" 2>/dev/null
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
        echo "Blocked $MAC ($DIP) [All Access]: Full LAN, WAN & Wi-Fi isolation enforced."
    else
        echo "Blocked $MAC ($DIP) [WAN Only]: Internet blocked & hardware flow cache flushed."
    fi
}

unblock_mac_wl() {
    RTR="$1"; IFC="$2"; MAC="$3"; DIP="$4"
    BR_MAC=$(cat /sys/class/net/br0/address 2>/dev/null)
    iptables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP >/dev/null 2>&1
    ip6tables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP >/dev/null 2>&1
    [ -n "$BR_MAC" ] && ebtables -D FORWARD -s "$MAC" -d "$BR_MAC" -j ACCEPT >/dev/null 2>&1
    ebtables -D FORWARD -s "$MAC" -j DROP >/dev/null 2>&1
    ebtables -D INPUT -s "$MAC" -j DROP >/dev/null 2>&1
    echo "Restored access for $MAC ($DIP): All WAN, LAN & Wi-Fi blocks cleared."
}
unblock_wl_radios() {
    MAC="$1"
    ALL_CMD='for i in $(nvram get wl_ifnames) $(nvram get wl0_vifnames) $(nvram get wl1_vifnames) $(nvram get wl2_vifnames); do [ -z "$i" ] && continue; wl -i "$i" mac del "'"$MAC"'" >/dev/null 2>&1; REM=$(wl -i "$i" mac 2>/dev/null | awk "{print \$2}"); [ -z "$REM" ] && wl -i "$i" macmode 0 >/dev/null 2>&1; done'
    sh -c "$ALL_CMD" >/dev/null 2>&1
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
}
lookup_dev_meta() {
    TARGET_MAC=$(echo "$1" | tr 'a-z' 'A-Z')
    [ -f /www/user/command_center_data.json ] && sed -n 's/.*"mac":"'"$TARGET_MAC"'","name":"\([^"]*\)".*/\1/p' /www/user/command_center_data.json | head -n 1
}

run_diag() {
    PRI_RTR=$(nvram get odmpid 2>/dev/null)
    [ -z "$PRI_RTR" ] && PRI_RTR=$(nvram get productid 2>/dev/null)
    PRI_RTR=$(echo "${PRI_RTR:-Primary Router}" | tr '_' ' ')

    RAW="$1"
  case "$RAW" in
    devexport) export_code; return 0 ;;
    devtar) export_tar; return 0 ;;
    clearbnd) rm -f /www/user/cc_dev_bundle.js; return 0 ;;
    cleartar) rm -f /www/user/cc_dev_tar.js; return 0 ;;
  esac
    ACT=$(echo "$RAW" | cut -d'_' -f1)
    RTR=$(echo "$RAW" | cut -d'_' -f2)
    [ "$RTR" = "0" ] && RTR="$PRI_RTR"
    SEC_RTR=$(sed -n 's/.*"secondary_router":"([^"]*)".*//p' /www/user/command_center_data.json 2>/dev/null); [ "$RTR" = "1" ] && RTR="${SEC_RTR:-Satellite}"
    IFC=$(echo "$RAW" | cut -d'_' -f3)
    CMAC=$(echo "$RAW" | cut -d'_' -f4)
    DIP=$(echo "$RAW" | cut -d'_' -f5)
    ACT=$(echo "$ACT" | tr -cd 'a-z0-9_')
    IFC=$(echo "$IFC" | tr -cd 'A-Za-z0-9._-')
    DIP=$(echo "$DIP" | tr -cd '0-9a-fA-F.:')
    REQID=$(echo "$RAW" | cut -d'_' -f6)

    MAC=$(echo "$CMAC" | sed 's/../&:/g; s/:$//' | tr 'a-z' 'A-Z')
    [ -z "$REQID" ] && REQID=$(date +%s)

    {
        echo "[REQ:${REQID}] ${ACT} | ${RTR} ${IFC} | ${DIP} (${MAC}) @ $(date '+%I:%M:%S %p')"
        echo "------------------------------------------------------------------------"
        case "$ACT" in
            kick)
                echo "SUMMARY:"
                echo "A soft Wi-Fi disconnect (deauthenticate) was sent to this device."
                echo "It is NOT blocked—it should reconnect automatically within 5-15s."
                echo "------------------------------------------------------------------------"
        TARGET_SIP=$(echo "$SAT_IPS" | awk '{print $1}')
        if [ "$RTR" != "$PRI_RTR" ] && [ -n "$TARGET_SIP" ] && [ -f "$SAT_KEY" ]; then
                    HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TARGET_SIP}" "wl -i '$IFC' deauthenticate '$MAC'" >/dev/null 2>&1
                else
                    wl -i "$IFC" deauthenticate "$MAC" 2>&1
                fi
                echo "Deauthenticate signal sent cleanly."
                ;;
            block|blockwan|blocklan|blockwifi)
                BMODE="LAN & WAN"
                [ "$ACT" = "blockwan" ] && BMODE="WAN"
                [ "$ACT" = "blocklan" ] && BMODE="LAN"
                [ "$ACT" = "blockwifi" ] && BMODE="WIFI"
                touch "$BLOCK_DB"
                REAL_NAME=$(lookup_dev_meta "$MAC")
                [ -z "$REAL_NAME" ] && REAL_NAME="Device"
                REAL_SSID="Ethernet LAN"
                REAL_BAND="Wired"
                if [ "$IFC" != "br0" ] && [ "$IFC" != "br52" ]; then
                    REAL_SSID=$(wl -i "$IFC" ssid 2>/dev/null | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
                    [ -z "$REAL_SSID" ] && [ "$RTR" != "$PRI_RTR" ] && REAL_SSID=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}$(echo "$SAT_IPS" | awk '{print $1}')" "wl -i '$IFC' ssid 2>/dev/null" | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
                    [ -z "$REAL_SSID" ] && REAL_SSID="Wi-Fi"
                    REAL_BAND="Wi-Fi"
                    if [ "$RTR" != "$PRI_RTR" ]; then
                        [ "$IFC" = "eth5" ] && REAL_BAND="2.4 GHz"
                        [ "$IFC" = "eth6" ] && REAL_BAND="5GHz"
                        [ "$IFC" = "eth7" ] && REAL_BAND="6E"
                    else
                        [ "$IFC" = "eth6" ] && REAL_BAND="2.4 GHz"
                        [ "$IFC" = "eth7" ] && REAL_BAND="5GHz-1"
                        [ "$IFC" = "eth8" ] && REAL_BAND="5GHz-2"
                        [ "$IFC" = "eth9" ] || [ "$IFC" = "eth10" ] && REAL_BAND="6E"
                    fi
                fi
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$BLOCK_DB" > "${BLOCK_DB}.tmp"
                echo "${MAC}|${REAL_NAME}|${DIP}|${RTR}|${IFC}|${REAL_SSID}|${REAL_BAND}|${BMODE}" >> "${BLOCK_DB}.tmp"
                mv -f "${BLOCK_DB}.tmp" "$BLOCK_DB"
                echo "SUMMARY:"
                echo "${REAL_NAME} (${MAC}) now has ${BMODE} access blocked."
                echo "Select it under Blocked (N) and tap Restore to undo."
                echo "------------------------------------------------------------------------"
                block_mac_wl "$RTR" "$IFC" "$MAC" "$DIP" "$BMODE"
                ;;
            unblock)
                touch "$BLOCK_DB"
                SAVED_ROW=$(awk -F'|' -v m="$MAC" 'toupper($1)==toupper(m){line=$0} END{print line}' "$BLOCK_DB")
                REAL_NAME=$(echo "$SAVED_ROW" | cut -d'|' -f2)
                [ -z "$REAL_NAME" ] && REAL_NAME=$(lookup_dev_meta "$MAC")
                [ -z "$REAL_NAME" ] && REAL_NAME="Device"
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$BLOCK_DB" > "${BLOCK_DB}.tmp"
                mv -f "${BLOCK_DB}.tmp" "$BLOCK_DB"
                echo "SUMMARY:"
                echo "${REAL_NAME} (${MAC}) access has been restored."
                echo "------------------------------------------------------------------------"
                unblock_mac_wl "$RTR" "$IFC" "$MAC" "$DIP"
                ;;
        settag)
            NEW_TAG=$(echo "$RTR" | tr "~" " " | tr -cd 'A-Za-z0-9 &/_-')
        case "$NEW_TAG" in SPD_*)
          LDB="/jffs/addons/command-center/link_overrides.db"; touch "$LDB"
          SVAL="${NEW_TAG#SPD_}"
          grep -vi "^${CMAC}|" "$LDB" > "${LDB}.tmp" || true
          [ "$SVAL" != "AUTO" ] && echo "${CMAC}|${SVAL}" >> "${LDB}.tmp"
          mv -f "${LDB}.tmp" "$LDB"
          collect_all; [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & exit 0 ;;
        esac
if [ "$CMAC" = "DEL" ]; then touch "$CUSTOM_TAG_DB"; grep -Fxv "$NEW_TAG" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp" || true; mv -f "${CUSTOM_TAG_DB}.tmp" "$CUSTOM_TAG_DB"; _NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"); sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":\[$_NL\]/" "$DATA_OUT"; collect_all; [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & return 0; fi
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            echo "Updated device type label for ${MAC}."
            ;;
            setcat)
                NEW_CAT="$RTR"
                touch "$OVERRIDE_DB"
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$OVERRIDE_DB" > "${OVERRIDE_DB}.tmp"
                echo "${MAC}|${NEW_CAT}" >> "${OVERRIDE_DB}.tmp"
                mv -f "${OVERRIDE_DB}.tmp" "$OVERRIDE_DB"
                echo "Relabeled ${MAC} as ${NEW_CAT}."
                ;;
            rf)
                RF_CMD="echo '--- Device Link (${MAC}) ---'; wl -i '$IFC' sta_info '$MAC' 2>/dev/null; echo '--- Radio Status & Noise (${IFC}) ---'; echo \"Noise floor: \$(wl -i '$IFC' noise 2>/dev/null) dBm\"; wl -i '$IFC' status 2>/dev/null; echo '--- Channel Interference (${IFC}) ---'; wl -i '$IFC' chanim_stats 2>/dev/null"
                TMP_RF="/tmp/cc_rf_$$.txt"
        TARGET_SIP=$(echo "$SAT_IPS" | awk '{print $1}')
        if [ "$RTR" != "$PRI_RTR" ] && [ -n "$TARGET_SIP" ] && [ -f "$SAT_KEY" ]; then
                    HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TARGET_SIP}" "$RF_CMD" > "$TMP_RF" 2>&1
                else
                    sh -c "$RF_CMD" > "$TMP_RF" 2>&1
                fi
                D_RSSI=$(awk '/smoothed rssi:/{print $3; exit}' "$TMP_RF")
                [ -z "$D_RSSI" ] && D_RSSI=$(awk '/rssi of last rx pkt:/{print $6; exit}' "$TMP_RF")
                D_NOISE=$(awk '/Noise floor:/{print $3; exit}' "$TMP_RF")
                D_TX=$(awk '/rate of last tx pkt:/{print $6; exit}' "$TMP_RF")
                D_RX=$(awk '/rate of last rx pkt:/{print $6; exit}' "$TMP_RF")
                ANT_RSSI=$(awk -F': ' '/per antenna average rssi of rx data frames:/{print $2; exit}' "$TMP_RF")
                D_SNR=0
                [ -n "$D_RSSI" ] && [ -n "$D_NOISE" ] && D_SNR=$((D_RSSI - D_NOISE))
                CH_LINE=$(awk '/^chanspec tx inbss/{getline; line=$0} END{print line}' "$TMP_RF")
                TX_PCT=$(echo "$CH_LINE" | awk '{print $2+0}')
                INBSS_PCT=$(echo "$CH_LINE" | awk '{print $3+0}')
                OBSS_PCT=$(echo "$CH_LINE" | awk '{print $4+0}')
                NOCAT_PCT=$(echo "$CH_LINE" | awk '{print $5+0}')
                NOPKT_PCT=$(echo "$CH_LINE" | awk '{print $6+0}')
                GLITCH_CNT=$(echo "$CH_LINE" | awk '{print $10+0}')
                BUSY_PCT=$(echo "$CH_LINE" | awk '{print $16+0}')
                NONWIFI_PCT=$((NOCAT_PCT + NOPKT_PCT))
                echo "SUMMARY:"
                echo "1. Uplink Signal (Device -> ${RTR}): ${D_RSSI:-?} dBm | Noise: ${D_NOISE:-?} dBm | SNR: ${D_SNR} dB"
                [ -n "$ANT_RSSI" ] && echo "   Per-Antenna Avg RSSI (${RTR}): ${ANT_RSSI} dBm"
                echo "2. Speed To Device (${RTR} -> Device): $(( ${D_TX:-0} / 1000 )) Mbps"
                echo "3. Speed From Device (Device -> ${RTR}): $(( ${D_RX:-0} / 1000 )) Mbps"
                echo "4. Channel Airtime Breakdown (Total Busy: ${BUSY_PCT}%):"
                echo "   - Your Network Traffic: $((TX_PCT + INBSS_PCT))% (TX ${TX_PCT}% + In-BSS ${INBSS_PCT}%)"
                echo "   - Neighbor Wi-Fi Interference (OBSS): ${OBSS_PCT}%"
                echo "   - Non-Wi-Fi RF Noise (Microwaves/Radar/Other): ${NONWIFI_PCT}% (Glitches: ${GLITCH_CNT})"
                if [ "$OBSS_PCT" -ge 25 ]; then
                    echo "   -> High Neighbor Wi-Fi congestion (${OBSS_PCT}%) on this channel."
                elif [ "$NONWIFI_PCT" -ge 15 ]; then
                    echo "   -> Elevated Non-Wi-Fi RF noise (${NONWIFI_PCT}%) on this channel."
                else
                    echo "   -> Clean airwaves (low neighbor & non-Wi-Fi interference)."
                fi
                echo "------------------------------------------------------------------------"
                cat "$TMP_RF"
                rm -f "$TMP_RF"
                ;;
        diversion)
            echo "--- Diversion Ad-Blocker Hits ($DIP) ---"
            DIV_HITS=""
            for dlog in /opt/var/log/dnsmasq.log /opt/var/log/dnsmasq.log1; do
                [ -f "$dlog" ] && DIV_HITS="${DIV_HITS}$(grep -E " ${DIP} |/${DIP}" "$dlog" | grep -E "0\.0\.0\.0|NXDOMAIN|blocked" | tail -n 15)
"
            done
            DIV_CLEAN=$(printf '%s' "$DIV_HITS" | grep -v '^$')
            if [ -n "$DIV_CLEAN" ]; then
                printf '%s\n' "$DIV_CLEAN"
                echo "--- Diagnostic Summary ---"
                echo "-> Listed domains were blocked by Diversion (returned 0.0.0.0 or NXDOMAIN) for $DIP."
            else
                echo "No blocked DNS queries found for $DIP in recent dnsmasq logs."
                echo "--- Diagnostic Summary ---"
                echo "-> 0 hits means $DIP has not requested any ad/tracker domains on your Diversion blocklist recently (or dnsmasq query logging is off)."
            fi
            ;;
        skynet)
            echo "--- Skynet Firewall Blocks ($DIP) ---"
            SKY_HITS=""
            for slog in /tmp/mnt/*/skynet/skynet.log /opt/var/log/skynet-0.log /tmp/syslog.log; do
                [ -f "$slog" ] && SKY_HITS="${SKY_HITS}$(grep -i "BLOCKED" "$slog" | grep -F "$DIP" | tail -n 15)
"
            done
            SKY_CLEAN=$(printf '%s' "$SKY_HITS" | grep -v '^$')
            if [ -n "$SKY_CLEAN" ]; then
                printf '%s\n' "$SKY_CLEAN"
                echo "--- Diagnostic Summary ---"
                echo "-> INBOUND: External IP blocked trying to reach $DIP."
                echo "-> OUTBOUND: $DIP blocked from reaching a known malicious/banned IP (DST= / DPT=)."
            else
                echo "No Skynet firewall blocks found for $DIP."
                echo "--- Diagnostic Summary ---"
                echo "-> Clean status: $DIP has no blocked inbound attacks or outbound connections to banned IPs."
            fi
            ;;
        unbound)
            echo "--- Unbound Cache & Stats ---"
            UB_RAW=$(unbound-control stats_noreset 2>/dev/null)
            if [ -n "$UB_RAW" ]; then
                printf '%s\n' "$UB_RAW" | grep -E "total\.num\.queries|total\.num\.cachehits|total\.num\.expired|total\.requestlist\.avg"
                UB_Q=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.num\.queries=/{print $2}')
                UB_H=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.num\.cachehits=/{print $2}')
                UB_AVG=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.requestlist\.avg=/{print $2}')
                echo "--- Diagnostic Summary ---"
                if [ "${UB_Q:-0}" -gt 0 ] 2>/dev/null; then
                    HIT_PCT=$((UB_H * 100 / UB_Q))
                    echo "-> Cache Hit Rate: ${HIT_PCT}% (${UB_H}/${UB_Q} served instantly from local RAM; >40% is strong)."
                fi
                echo "-> Avg Queue Depth: ${UB_AVG:-0} (<2.0 means zero DNS congestion; expired = prefetched/refreshed records)."
            else
                echo "Unbound stats unavailable"
            fi
            echo "--- Active Conntrack Flows ($DIP) ---"
            FLOWS=$(grep -F "src=${DIP} " /proc/net/nf_conntrack 2>/dev/null | head -n 15)
            if [ -n "$FLOWS" ]; then
                printf '%s\n' "$FLOWS"
                FCNT=$(grep -c -F "src=${DIP} " /proc/net/nf_conntrack 2>/dev/null)
                echo "-> Showing up to 15 of ${FCNT} active sessions (ESTABLISHED = live stream/socket; TIME_WAIT = recently closed)."
            else
                echo "No active outbound conntrack sessions for $DIP."
            fi
            ;;
        ping)
            POUT=$(ping -c 4 -W 1 "$DIP" 2>&1)
            printf '%s\n' "$POUT"
            echo "--- Diagnostic Summary ---"
            LOSS=$(printf '%s\n' "$POUT" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p')
            AVG_MS=$(printf '%s\n' "$POUT" | awk -F'/' '/round-trip|rtt/{print $5}')
            if [ "${LOSS:-100}" -eq 100 ] 2>/dev/null; then
                echo "-> Unreachable (100% loss): Device is asleep, powered off, or blocking ICMP ping (common on Windows/iOS)."
            elif [ "${LOSS:-0}" -gt 0 ] 2>/dev/null; then
                echo "-> Intermittent (${LOSS}% loss, avg ${AVG_MS}): Wi-Fi retries or weak signal causing dropped packets."
            else
                echo "-> Healthy (0% loss, avg ${AVG_MS}): <10 ms = ideal LAN/Wi-Fi; >50 ms = Wi-Fi power-save sleep or congestion."
            fi
            ;;
            *)
                echo "Unknown diagnostic action: $ACT"
                ;;
        esac
    } > "${DIAG_OUT}.tmp" && mv -f "${DIAG_OUT}.tmp" "$DIAG_OUT"

    case "$ACT" in
        settag)
            NEW_TAG=$(echo "$RTR" | tr "~" " " | tr -cd 'A-Za-z0-9 &/_-')
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            echo "Updated device type label for ${MAC}."
            ;;
        block|blockwan|blocklan|blockwifi|setcat|settag) collect_all ;;
        unblock) unblock_wl_radios "$MAC"; collect_all ;;
      clear_cache|clear_hist) : > "/jffs/addons/command-center/cc_known_devs.db"; : > "/jffs/addons/command-center/cc_known_names.db"; echo "Cleared historic device cache" ;;
      debug) generate_debug ;;
      devexport) export_code ;;
      devtar) export_tar ;;
      devustar) export_userscripts ;;
      cfgbak) export_cfg_bak ;;
      clearcfgbak) rm -f /www/user/cc_cfg_bak.js ;;
      clearustar) rm -f /www/user/cc_dev_ustar.js ;;
      cleartar) rm -f /www/user/cc_dev_tar.js ;;
      cleardbg) rm -f /www/user/cc_debug_report.js ;;
      clearbnd) rm -f /www/user/cc_dev_bundle.js ;;
      chkupdate)
        _REQ="${2:-cli}"
        _t1="/tmp/cc_rv_$$" ; _t2="/tmp/cc_rs_$$"
        curl -fsSL --max-time 6 "${GITHUB_RAW}/command-center.sh?t=$(date +%s)" 2>/dev/null | sed -n 's/^VERSION="\([^"]*\)".*/\1/p' | head -n 1 > "$_t1" &
        curl -fsSL --max-time 6 "${GITHUB_RAW}/SHA256SUMS?t=$(date +%s)" 2>/dev/null > "$_t2" &
        wait
        RVER=$(cat "$_t1" 2>/dev/null); _RSUMS=$(cat "$_t2" 2>/dev/null); rm -f "$_t1" "$_t2"
        AVAIL="false"; HOTFIX="false"; CHG=0
        if [ -n "$RVER" ]; then
          AVAIL=$(awk -v c="$VERSION" -v r="$RVER" 'BEGIN{split(c,a,".");split(r,b,".");for(i=1;i<=3;i++){if(b[i]+0>a[i]+0){print "true";exit}if(b[i]+0<a[i]+0){print "false";exit}}print "false"}')
          if [ "$AVAIL" = "false" ] && [ "$RVER" = "$VERSION" ] && [ -n "$_RSUMS" ]; then
            CHG=$(printf '%s\n' "$_RSUMS" | while read -r _rh _rf; do
              [ -z "$_rh" ] || [ -z "$_rf" ] && continue
              case "$_rf" in install.sh|README.md|SHA256SUMS) continue ;; esac
              [ -f "${ADDON_DIR}/${_rf}" ] || { echo 1; continue; }
              if command -v sha256sum >/dev/null 2>&1; then _lh=$(sha256sum "${ADDON_DIR}/${_rf}" | awk '{print $1}'); else _lh=$(/usr/sbin/openssl dgst -sha256 "${ADDON_DIR}/${_rf}" 2>/dev/null | awk '{print $NF}'); fi
              [ -n "$_lh" ] && [ "$_lh" != "$_rh" ] && echo 1
            done | wc -l | tr -d ' ')
            [ "${CHG:-0}" -gt 0 ] && HOTFIX="true"
          fi
        fi
        printf '{"req":"%s","cur":"%s","remote":"%s","avail":%s,"hotfix":%s,"changed":%s}\n' "$_REQ" "$VERSION" "${RVER:-$VERSION}" "$AVAIL" "$HOTFIX" "${CHG:-0}" > /www/user/cc_update_chk.json.tmp.$$ && mv -f /www/user/cc_update_chk.json.tmp.$$ /www/user/cc_update_chk.json
        ;;
    esac
}

case "$1" in
    mount) mount_webui; [ -x "$ADDON_DIR/cc-health.sh" ] && "$ADDON_DIR/cc-health.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" mon_check >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1 & if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi ;;
    debug) generate_debug ;;
      devexport) export_code ;;
      devtar) export_tar ;;
      devustar) export_userscripts ;;
      cfgbak) export_cfg_bak ;;
      clearcfgbak) rm -f /www/user/cc_cfg_bak.js ;;
      clearustar) rm -f /www/user/cc_dev_ustar.js ;;
      cleartar) rm -f /www/user/cc_dev_tar.js ;;
      cleardbg) rm -f /www/user/cc_debug_report.js ;;
      clearbnd) rm -f /www/user/cc_dev_bundle.js ;;
      chkupdate)
        _REQ="${2:-cli}"
        _t1="/tmp/cc_rv_$$" ; _t2="/tmp/cc_rs_$$"
        curl -fsSL --max-time 6 "${GITHUB_RAW}/command-center.sh?t=$(date +%s)" 2>/dev/null | sed -n 's/^VERSION="\([^"]*\)".*/\1/p' | head -n 1 > "$_t1" &
        curl -fsSL --max-time 6 "${GITHUB_RAW}/SHA256SUMS?t=$(date +%s)" 2>/dev/null > "$_t2" &
        wait
        RVER=$(cat "$_t1" 2>/dev/null); _RSUMS=$(cat "$_t2" 2>/dev/null); rm -f "$_t1" "$_t2"
        AVAIL="false"; HOTFIX="false"; CHG=0
        if [ -n "$RVER" ]; then
          AVAIL=$(awk -v c="$VERSION" -v r="$RVER" 'BEGIN{split(c,a,".");split(r,b,".");for(i=1;i<=3;i++){if(b[i]+0>a[i]+0){print "true";exit}if(b[i]+0<a[i]+0){print "false";exit}}print "false"}')
          if [ "$AVAIL" = "false" ] && [ "$RVER" = "$VERSION" ] && [ -n "$_RSUMS" ]; then
            CHG=$(printf '%s\n' "$_RSUMS" | while read -r _rh _rf; do
              [ -z "$_rh" ] || [ -z "$_rf" ] && continue
              case "$_rf" in install.sh|README.md|SHA256SUMS) continue ;; esac
              [ -f "${ADDON_DIR}/${_rf}" ] || { echo 1; continue; }
              if command -v sha256sum >/dev/null 2>&1; then _lh=$(sha256sum "${ADDON_DIR}/${_rf}" | awk '{print $1}'); else _lh=$(/usr/sbin/openssl dgst -sha256 "${ADDON_DIR}/${_rf}" 2>/dev/null | awk '{print $NF}'); fi
              [ -n "$_lh" ] && [ "$_lh" != "$_rh" ] && echo 1
            done | wc -l | tr -d ' ')
            [ "${CHG:-0}" -gt 0 ] && HOTFIX="true"
          fi
        fi
        printf '{"req":"%s","cur":"%s","remote":"%s","avail":%s,"hotfix":%s,"changed":%s}\n' "$_REQ" "$VERSION" "${RVER:-$VERSION}" "$AVAIL" "$HOTFIX" "${CHG:-0}" > /www/user/cc_update_chk.json.tmp.$$ && mv -f /www/user/cc_update_chk.json.tmp.$$ /www/user/cc_update_chk.json
        ;;
    reapply_blocks)
      [ -s "$BLOCK_DB" ] && while IFS="|" read -r m n ip r i s b md; do [ -n "$m" ] && block_mac_wl "$r" "$i" "$m" "$ip" "${md:-LAN & WAN}" >/dev/null 2>&1; done < "$BLOCK_DB"
      [ -x "$ADDON_DIR/cc-admin_lock.sh" ] && "$ADDON_DIR/cc-admin_lock.sh" apply >/dev/null 2>&1
      [ "${MOD_NTP:-0}" = "1" ] && [ -x "$ADDON_DIR/cc-ntp.sh" ] && "$ADDON_DIR/cc-ntp.sh" start >/dev/null 2>&1
      [ "${MOD_IPV6_DNS:-0}" = "1" ] && [ -x "$ADDON_DIR/cc-ipv6_dns.sh" ] && "$ADDON_DIR/cc-ipv6_dns.sh" >/dev/null 2>&1
      [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1
      [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1 ;;
    cron_refresh)
      [ -f "$CC_CONF" ] && . "$CC_CONF"
      [ "${MOD_DEVICES_TAB:-1}" = "1" ] && collect_all
      [ "${MOD_DEVICES_TAB:-1}" = "1" ] && [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 &
      [ "${MOD_WOL_TAB:-0}" = "1" ] && [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 &
      [ "${MOD_PUSHOVER:-0}" = "1" ] && [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" mon_check >/dev/null 2>&1 &
      { [ "${PORTAL_ENABLED:-0}" = "1" ] || [ "${MOD_PORTAL_TAB:-0}" = "1" ]; } && [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1 &
      ;;
    refresh) collect_all; [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" mon_check >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1 & if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi ;;
    diag) run_diag "$2" ;;
    version) echo "$VERSION" ;;
    amtmupdate)
        FMODE="${2:-}"; USTAT="/www/user/cc_upd_status.json"
        w_ustat() { printf '{"stage":"%s","pct":%s,"msg":"%s","done":%s,"ok":%s}\n' "$1" "$2" "$3" "$4" "$5" > "${USTAT}.tmp" && mv -f "${USTAT}.tmp" "$USTAT"; }
        w_ustat "check" 5 "Verifying remote version on GitHub..." false true
        RVER=$(curl -fsSL --max-time 6 "${GITHUB_RAW}/command-center.sh?t=$(date +%s)" 2>/dev/null | sed -n 's/^VERSION="\([^"]*\)".*/\1/p' | head -n 1)
        if [ -z "$RVER" ]; then w_ustat "error" 100 "Could not reach GitHub." true false; echo "✖ Could not reach GitHub."; exit 1; fi
        VCMP=$(awk -v c="$VERSION" -v r="$RVER" 'BEGIN{split(c,a,".");split(r,b,".");for(i=1;i<=3;i++){if(b[i]+0>a[i]+0){print "newer";exit}if(b[i]+0<a[i]+0){print "older";exit}}print "same"}')
        if [ "$FMODE" != "force" ] && [ "$VCMP" != "newer" ]; then
          w_ustat "error" 100 "No newer version on GitHub (installed: v${VERSION}, GitHub: v${RVER})." true false
          echo "✖ No newer version on GitHub (installed: v${VERSION}, GitHub: v${RVER})."; exit 1
        fi
        TMP_U="/tmp/cc_update_$$"; TMP_BAK="/tmp/cc_upd_bak_$$"
        mkdir -p "$TMP_U" "$TMP_BAK"
        cp -pf "$ADDON_DIR"/*.sh "$ADDON_DIR"/*.js "$ADDON_DIR"/*.asp "$TMP_BAK/" 2>/dev/null
        OK=1; TOT=$(echo $CC_FILES | wc -w); CUR=0
        for f in $CC_FILES; do
            CUR=$((CUR+1)); PCT=$((10 + (CUR * 55 / TOT)))
            w_ustat "download" "$PCT" "Downloading files from GitHub (${CUR}/${TOT}): ${f}..." false true
            printf "\r  [%2d/%2d] Downloading %-28s" "$CUR" "$TOT" "$f"
            if ! curl -fsSL --retry 2 "${GITHUB_RAW}/${f}" -o "${TMP_U}/${f}" || [ ! -s "${TMP_U}/${f}" ]; then
                w_ustat "error" 100 "Failed downloading ${f} from GitHub." true false; printf " ✖\n"; OK=0; break
            fi
            printf " ✔"
        done; echo ""
        if [ "$OK" -eq 1 ]; then
            w_ustat "sha256" 75 "Verifying SHA256SUMS checksums..." false true
            if curl -fsSL "${GITHUB_RAW}/SHA256SUMS?t=$(date +%s)" -o "${TMP_U}/SHA256SUMS" 2>/dev/null && [ -s "${TMP_U}/SHA256SUMS" ]; then
                while read -r _exp _fn; do
                    [ -z "$_exp" ] || [ -z "$_fn" ] && continue
                    if which sha256sum >/dev/null 2>&1; then _got=$(sha256sum "${TMP_U}/${_fn}" 2>/dev/null | awk '{print $1}'); else _got=$(openssl dgst -sha256 "${TMP_U}/${_fn}" 2>/dev/null | awk '{print $NF}'); fi
                    [ "$_got" = "$_exp" ] || { w_ustat "error" 100 "SHA-256 checksum mismatch on ${_fn}." true false; OK=0; break; }
                done < "${TMP_U}/SHA256SUMS"
            else
                w_ustat "error" 100 "Missing or invalid SHA256SUMS on GitHub." true false; OK=0
            fi
        fi
        if [ "$OK" -eq 1 ]; then
            w_ustat "syntax" 88 "Validating shell script syntax (sh -n)..." false true
            for s in "${TMP_U}/"*.sh; do sh -n "$s" || { w_ustat "error" 100 "Syntax check failed on $(basename "$s")." true false; OK=0; break; }; done
        fi
        if [ "$OK" -eq 1 ]; then
            w_ustat "apply" 96 "Installing verified files & re-mounting WebUI..." false true
            if cp -f "${TMP_U}/"* "$ADDON_DIR/"; then
                chmod +x "$ADDON_DIR/"*.sh
                if [ -d /opt/bin ]; then ln -sf "$ADDON_DIR/command-center.sh" /opt/bin/rcc; ln -sf "$ADDON_DIR/command-center.sh" /opt/bin/ccmerlin; [ -L /opt/bin/cc ] && readlink /opt/bin/cc 2>/dev/null | grep -q "command-center.sh" && rm -f /opt/bin/cc; fi; touch /jffs/configs/profile.add; sed -i "/command-center\.sh/d" /jffs/configs/profile.add; printf "alias ccmerlin='/jffs/addons/command-center/command-center.sh'\nalias rcc='/jffs/addons/command-center/command-center.sh'\n" >> /jffs/configs/profile.add
                mount_webui
                rm -rf "$TMP_U" "$TMP_BAK"
                rm -f /www/user/cc_update_chk.js; "$0" chkupdate >/dev/null 2>&1 &
                w_ustat "done" 100 "ccMerlin v${RVER} verified & installed! Reloading..." true true
                echo "✔ ccMerlin ${RVER} amtmupdate complete"; exit 0
            else
                cp -f "${TMP_BAK}/"* "$ADDON_DIR/" 2>/dev/null; chmod +x "$ADDON_DIR/"*.sh
            fi
        fi
        rm -rf "$TMP_U" "$TMP_BAK"
        echo "✖ ccMerlin amtmupdate failed (previous version preserved)"; exit 1 ;;
    uninstall)
        printf "\n  [ 15%%] Stopping background daemons & listeners...\r"
        cru d ccMerlin_email 2>/dev/null; cru d ccMerlin_alertchk 2>/dev/null
        resolve_webui_page
        umount /www/ParentalControl.asp /www/Main_WOL_Content.asp 2>/dev/null
        rm -f /tmp/cc_ParentalControl.asp /tmp/cc_Main_WOL_Content.asp /tmp/cc_timesched_state.db /tmp/cc_ts_state_new.* /tmp/cc_logcut_* /tmp/cc_*.fd /tmp/cc_cfg_* 2>/dev/null
        rm -rf /tmp/cc_vpn_wol_debounce.d /tmp/cc_portal_sess /tmp/cc_portal_fail /tmp/cc_ts_req_cd /tmp/cc_ts_byp_cd /tmp/cc_email_cd /tmp/cc_wol_p_* /tmp/cc_pre_* /tmp/cc_portal.pid 2>/dev/null
        rmdir /tmp/cc_timesched.lock /tmp/cc_wol_start.lock /tmp/cc_save_tag.lock /tmp/cc_hist_purge.lock 2>/dev/null
        [ -L /opt/bin/cc ] && readlink /opt/bin/cc 2>/dev/null | grep -q "command-center.sh" && rm -f /opt/bin/cc
        kill $(ps w | awk '/[c]c_wol_paused|[c]c_wol_loop|cc-vpn_wol|cc-timesched|cc-ntp|cc-portal|socat.*RECVFROM:9|socat.*:123,|socat.*:8099,/ {print $1}') 2>/dev/null
        if [ -s "$ADDON_DIR/cc_timesched_grants.db" ]; then
          while IFS='|' read -r _gm _rest; do
            [ -n "$_gm" ] && { while iptables -D PControls -m mac --mac-source "$_gm" -j ACCEPT 2>/dev/null; do :; done; while ip6tables -D PControls -m mac --mac-source "$_gm" -j ACCEPT 2>/dev/null; do :; done; }
          done < "$ADDON_DIR/cc_timesched_grants.db"
        fi
        sed -i "/command-center\.sh/d" /jffs/configs/profile.add 2>/dev/null; grep -q "tabDevices" "/www/user/$WEBUI_PAGE" 2>/dev/null && rm -f "/www/user/$WEBUI_PAGE" "/www/user/${WEBUI_PAGE%.asp}.title"; rm -f /www/user/command_center_* /www/user/cc_* /tmp/cc_* /opt/bin/rcc /opt/bin/ccmerlin /opt/bin/rccmerlin
        if [ -f /tmp/menuTree.js ]; then umount /www/require/modules/menuTree.js 2>/dev/null; sed -i '/tabName: *"ccMerlin/d' /tmp/menuTree.js; mount -o bind /tmp/menuTree.js /www/require/modules/menuTree.js 2>/dev/null; rmdir /tmp/cc_mt.lk 2>/dev/null; fi
        printf "  [ 35%%] Unmounting WebUI & removing cron jobs...  \r"
        for CJ in ccMerlin ccMerlin_telemetry ccMerlin_health ccMerlin_timesched ccMerlin_ntp ccMerlin_email ccMerlin_alertchk ccMerlin_wol; do cru d "$CJ" 2>/dev/null; done
        printf "  [ 55%%] Cleaning Asuswrt-Merlin event hooks...   \r"
        for HK in /jffs/scripts/service-event /jffs/scripts/service-event-end /jffs/scripts/services-start /jffs/scripts/firewall-start /jffs/scripts/post-mount /jffs/scripts/dnsmasq.postconf /jffs/scripts/unbound.postconf; do
            [ -f "$HK" ] && awk '/^# \[ccMerlin\] /||/^case "\$2" in # ccMerlin/{s=1;next} s&&(/\[\/ccMerlin\]/||/# ccMerlin - End/){s=0;next} s{next} /^# \[ccMerlin\] /{h=$0;if(getline n>0){if(n~/\/jffs\/addons\/command-center/)next;print h;print n;next}} /\/jffs\/addons\/command-center/{next} {print}' "$HK" > /tmp/cc_hk_cln && cat /tmp/cc_hk_cln > "$HK"
        done; rm -f /tmp/cc_hk_cln /jffs/scripts/*.bak.cc
        if [ -f /jffs/scripts/service-event ]; then awk '/^case "\$2" in[[:space:]]*$/{buf=$0; getline; if($0 ~ /^esac[[:space:]]*$/) next; print buf; print $0; next} {print}' /jffs/scripts/service-event > /tmp/cc_se_cln.$$ && [ -s /tmp/cc_se_cln.$$ ] && cat /tmp/cc_se_cln.$$ > /jffs/scripts/service-event; rm -f /tmp/cc_se_cln.$$; fi
        printf "  [ 75%%] Clearing firewall rules & SSH keys...    \r"
        if [ -s "$BLOCK_DB" ]; then while IFS='|' read -r _bm _bn _bip _br _bi _rest; do [ -n "$_bm" ] && { unblock_mac_wl "$_br" "$_bi" "$_bm" "$_bip" >/dev/null 2>&1; unblock_wl_radios "$_bm" >/dev/null 2>&1; }; done < "$BLOCK_DB"; fi
        [ -x "$ADDON_DIR/cc-admin_lock.sh" ] && "$ADDON_DIR/cc-admin_lock.sh" clear >/dev/null 2>&1
        iptables -D INPUT -p tcp --dport "${PORTAL_PORT:-8099}" -j CC_PORTAL 2>/dev/null
        for TBL in CC_BLOCK CC_NTP CC_PORTAL; do iptables -D FORWARD -j "$TBL" 2>/dev/null; iptables -t nat -D PREROUTING -j "$TBL" 2>/dev/null; iptables -F "$TBL" 2>/dev/null; iptables -X "$TBL" 2>/dev/null; iptables -t nat -F "$TBL" 2>/dev/null; iptables -t nat -X "$TBL" 2>/dev/null; ip6tables -D FORWARD -j "$TBL" 2>/dev/null; ip6tables -t nat -D PREROUTING -j "$TBL" 2>/dev/null; ip6tables -F "$TBL" 2>/dev/null; ip6tables -X "$TBL" 2>/dev/null; done
        [ -x "$ADDON_DIR/cc-ipv6_dns.sh" ] && "$ADDON_DIR/cc-ipv6_dns.sh" toggle 0 >/dev/null 2>&1
        iptables -t nat -D PREROUTING -i br+ -p udp --dport 123 -j REDIRECT --to-ports 123 2>/dev/null; rm -f /www/user/cc_* /www/user/cc-* /tmp/cc_edit_* /tmp/cc_mail_*
        if [ -n "$SAT_IPS" ] && [ -f "/jffs/configs/id_dropbear_cc" ]; then
            for _sip in $SAT_IPS; do
              HOME=/tmp/home/root DROPBEAR_PASSWORD="" dbclient -i "/jffs/configs/id_dropbear_cc" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" 'sh -s' >/dev/null 2>&1 << 'REM_UNINST'
for C in INPUT FORWARD; do while ebtables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while iptables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while ip6tables -D "$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; done
while ebtables -t broute -D BROUTING -j CC_ADMIN_LOCK_BR 2>/dev/null; do :; done
for EC in CC_ADMIN_LOCK CC_AL_PORTS; do ebtables -F "$EC" 2>/dev/null; ebtables -X "$EC" 2>/dev/null; done
ebtables -t broute -F CC_ADMIN_LOCK_BR 2>/dev/null; ebtables -t broute -X CC_ADMIN_LOCK_BR 2>/dev/null
iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null; ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null
for _f in /jffs/scripts/services-start /jffs/scripts/service-event-end; do
  [ -f "$_f" ] && awk '/^# \[ccMerlin\] /{h=$0;if(getline n>0){if(n~/\/jffs\/addons\/command-center\//)next;print h;print n;next}} /\/jffs\/addons\/command-center\//{next} {print}' "$_f" > /tmp/cc_ap_hk && cat /tmp/cc_ap_hk > "$_f"
done; rm -f /tmp/cc_ap_hk
[ -f /jffs/addons/command-center/.orig_hw_accel ] && { . /jffs/addons/command-center/.orig_hw_accel; [ "$ORIG_FC" = "1" ] && fc enable 2>/dev/null; [ "$ORIG_RN" = "1" ] && runner enable 2>/dev/null; }
rm -rf /jffs/addons/command-center 2>/dev/null
c=$(nvram get sshd_authkeys | sed 's/>/\n/g' | grep -v ' ccMerlin$'); nvram set sshd_authkeys="$c" && nvram commit
printf '%s\n' "$c" | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; (sleep 1; service restart_sshd) >/dev/null 2>&1 &
REM_UNINST
            done
        fi
        if nvram get sshd_authkeys 2>/dev/null | grep -q " ccMerlin$"; then CLEAN_KEYS=$(nvram get sshd_authkeys | sed 's/>/\n/g' | grep -v " ccMerlin$"); nvram set sshd_authkeys="$CLEAN_KEYS" && nvram commit; printf '%s\n' "$CLEAN_KEYS" | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys 2>/dev/null; fi
        printf "  [ 90%%] Removing addon directory & files...      \r"
        rm -f /jffs/configs/id_dropbear_cc; rm -rf "$ADDON_DIR"
        printf "  [100%%] Uninstall complete!                        \n\n"
        (sleep 1; service restart_httpd) >/dev/null 2>&1 &
        echo "✔ ccMerlin completely removed (zero files, hooks, bind mounts, cron jobs, firewall rules, SSH keys, or background processes left behind)."
        exit 0 ;;
    nodes) /jffs/addons/command-center/node-manager.sh ;;
  ""|menu)
    while true; do
      printf '\033[2J\033[H'; resolve_webui_page
      PRI_M=$(nvram get odmpid 2>/dev/null); [ -z "$PRI_M" ] && PRI_M=$(nvram get productid 2>/dev/null)
      PRI_I=$(nvram get lan_ipaddr 2>/dev/null)
      [ -f /jffs/addons/command-center/cc.conf ] && . /jffs/addons/command-center/cc.conf
      printf '\033[1;36m====================================================================\033[0m\n'
      printf '  \033[1;37mccMerlin - Router Command Center (%s)\033[0m\n' "$VERSION"
      printf '\033[1;36m====================================================================\033[0m\n'
      printf '  Primary   : \033[1;32m%s (%s)\033[0m\n' "${PRI_M:-Router}" "${PRI_I:-192.168.50.1}"
      printf '  Nodes/APs : \033[1;32m%s\033[0m\n' "${SAT_IPS:-Single-Router Mode}"
      printf '  WebUI     : \033[1;34mhttp://%s/%s\033[0m\n' "${PRI_I:-192.168.50.1}" "$WEBUI_PAGE"
      printf '\033[0;36m--------------------------------------------------------------------\033[0m\n'
      printf '  \033[1;32m1)\033[0m Manage Nodes & Access Points (SSH Keys)\n'
      printf '  \033[1;32m2)\033[0m Refresh Client Telemetry & Health Now\n'
      printf '  \033[1;32m3)\033[0m Mount / Re-Bind WebUI Tab\n'
      printf '  \033[1;32m4)\033[0m Manage Modules (Lockdown, NTP, IPv6 DNS, Notifications, Tabs)\n'
      printf '\033[0;36m--------------------------------------------------------------------\033[0m\n'
      printf '  \033[1;33mu)\033[0m Check for GitHub Update\n'
      printf '  \033[1;33mf)\033[0m Force Reinstall from GitHub\n'
      printf '  \033[1;31mz)\033[0m Uninstall ccMerlin\n'
      printf '  \033[1;36me)\033[0m Exit\n'
      printf '\033[1;36m====================================================================\033[0m\n'
      echo ""
      printf 'Select [1-4, u, f, z, e]: '; read -r MC
      case "$MC" in
        1) /jffs/addons/command-center/node-manager.sh ;;
        2) echo ""; echo "Refreshing telemetry & health..."; collect_all && /jffs/addons/command-center/cc-health.sh refresh && echo "[OK] Refreshed."; printf "\nPress Enter..."; read -r _ ;;
        3) echo ""; mount_webui && echo "[OK] WebUI mounted at http://${PRI_I:-192.168.50.1}/${WEBUI_PAGE}"; printf "\nPress Enter..."; read -r _ ;;
        4) /jffs/addons/command-center/cc-cli_mods.sh ;;
        u|U)
          echo ""; echo "Checking GitHub for updates..."
          "$0" chkupdate
          AV=$(grep -o '"avail":true' /www/user/cc_update_chk.js 2>/dev/null)
          HF=$(grep -o '"hotfix":true' /www/user/cc_update_chk.js 2>/dev/null)
          CH=$(sed -n 's/.*"changed":\([0-9]*\).*/\1/p' /www/user/cc_update_chk.js 2>/dev/null)
          RV=$(sed -n 's/.*"remote":"\([^"]*\)".*/\1/p' /www/user/cc_update_chk.js 2>/dev/null)
          if [ -n "$AV" ]; then
            printf "New version v%s available (current: v%s). Install now? [y/N]: " "$RV" "$VERSION"
            read -r UY; case "$UY" in y|Y) "$0" amtmupdate ;; *) echo "Cancelled." ;; esac
          elif [ -n "$HF" ]; then
            printf "You are running v%s, and a same-version hotfix (%s file(s) updated) is available on GitHub.\nApply hotfix now? [y/N]: " "$VERSION" "${CH:-1}"
            read -r UY; case "$UY" in y|Y) "$0" amtmupdate force ;; *) echo "Cancelled." ;; esac
          else
            echo "You are running the latest version (v${VERSION})."
          fi
          printf "\nPress Enter..."; read -r _ ;;
        f|F)
          echo ""; echo "Checking GitHub version before reinstall..."
          "$0" chkupdate
          RV=$(sed -n 's/.*"remote":"\([^"]*\)".*/\1/p' /www/user/cc_update_chk.js 2>/dev/null)
          HF=$(grep -o '"hotfix":true' /www/user/cc_update_chk.js 2>/dev/null)
          CH=$(sed -n 's/.*"changed":\([0-9]*\).*/\1/p' /www/user/cc_update_chk.js 2>/dev/null)
          if [ -z "$RV" ]; then
            echo "[ERR] Could not reach GitHub."
          else
            IS_OLD=$(awk -v c="$VERSION" -v r="$RV" 'BEGIN{split(c,a,".");split(r,b,".");for(i=1;i<=3;i++){if(b[i]+0<a[i]+0){print "1";exit}if(b[i]+0>a[i]+0){print "0";exit}}print "0"}')
            if [ "$IS_OLD" = "1" ]; then
              printf "\033[1;33mWARNING: GitHub has an OLDER version (v%s) than installed (v%s)!\033[0m\nDowngrade to v%s anyway? [y/N]: " "$RV" "$VERSION" "$RV"
            elif [ -n "$HF" ]; then
              printf "Same-version hotfix detected on GitHub (%s file(s) updated under v%s).\nForce reinstall v%s now (preserves all settings & keys)? [y/N]: " "${CH:-1}" "$RV" "$RV"
            else
              printf "Force reinstall v%s from GitHub (preserves all settings & keys)? [y/N]: " "$RV"
            fi
            read -r UY; case "$UY" in y|Y) "$0" amtmupdate force ;; *) echo "Cancelled." ;; esac
          fi
          printf "\nPress Enter..."; read -r _ ;;
        z|Z) echo ""; printf "Completely uninstall ccMerlin? [y/N]: "; read -r UC; if [ "$UC" = "y" ] || [ "$UC" = "Y" ]; then "$0" uninstall; break; fi ;;
        e|E) printf '\033[2J\033[H'; break ;;
      esac
    done
    ;;
    service_event|event)
        RAW_EV="$3"; [ -z "$RAW_EV" ] && RAW_EV="$2"
        EV=$(echo "$RAW_EV" | sed 's/^start_//')
        case "$EV" in
            command_center_refresh) collect_all; [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-vpn_wol.sh" ] && "$ADDON_DIR/cc-vpn_wol.sh" mon_check >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-portal.sh" ] && "$ADDON_DIR/cc-portal.sh" watchdog >/dev/null 2>&1 & if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi ;;
            command_center_uninstall) "$0" uninstall ;;
            command_center_diag_*) run_diag "${EV#command_center_diag_}" ;;
        cc_t0_*) echo "${EV#cc_t0_}" > /tmp/cc_tag_mac; : > /tmp/cc_tag_hex ;;
        cc_t1_*) printf "%s" "${EV#cc_t1_}" >> /tmp/cc_tag_hex ;;
        cc_t2_*) /jffs/addons/command-center/save_tag.sh ;;
        cc_n0_*) : > /tmp/cc_node_hex ;;
        cc_n1_*) printf "%s" "${EV#cc_n1_}" >> /tmp/cc_node_hex ;;
        cc_n2_*) /jffs/addons/command-center/run_node_cmd.sh ;;
        cc_d_chkupdate_*) ("$0" chkupdate "${EV#cc_d_chkupdate_}" >/dev/null 2>&1 &) ;;
        cc_d_chkupdate) ("$0" chkupdate "cli" >/dev/null 2>&1 &) ;;
        cc_d_dev*|cc_d_clear*) ("$0" "${EV#cc_d_}" >/dev/null 2>&1 &) ;;
        cc_d_forceupdate) ("$0" amtmupdate force >/dev/null 2>&1 &) ;;
        cc_d_emcheck) (rm -f /tmp/cc_email_cd/.last_chk; /jffs/addons/command-center/cc-email.sh check >/dev/null 2>&1 &) ;;
        cc_d_v6sync) (/jffs/addons/command-center/cc-ipv6_dns.sh >/dev/null 2>&1 &) ;;
cc_d_ctag_*) H="${EV#cc_d_ctag_}"; T=$(echo "$H"|sed 's/../\x&/g'|xargs -0 printf "%b" 2>/dev/null|tr -cd 'A-Za-z0-9 &/_-'); touch "$CUSTOM_TAG_DB"; [ -n "$T" ] && ! grep -Fxq "$T" "$CUSTOM_TAG_DB" && echo "$T" >> "$CUSTOM_TAG_DB"; collect_all ;;
cc_d_deltag_*) H="${EV#cc_d_deltag_}"; T=$(echo "$H"|sed 's/../\x&/g'|xargs -0 printf "%b" 2>/dev/null|tr -cd 'A-Za-z0-9 &/_-'); touch "$CUSTOM_TAG_DB"; grep -Fxv "$T" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp" || true && mv -f "${CUSTOM_TAG_DB}.tmp" "$CUSTOM_TAG_DB"; collect_all ;;
        cc_d_tag_*)
            REST="${EV#cc_d_tag_}"
            CMAC=$(echo "$REST" | cut -d'_' -f1)
            HEX=$(echo "$REST" | cut -d'_' -f2)
            MAC=$(echo "$CMAC" | sed 's/../&:/g; s/:$//' | tr 'a-z' 'A-Z')
            NEW_TAG=$(echo "$HEX" | sed 's/../\\x&/g' | xargs -0 printf "%b" 2>/dev/null | tr -cd 'A-Za-z0-9 &/_-')
            if [ "$CMAC" = "DEL" ]; then touch "$CUSTOM_TAG_DB"; grep -Fxv "$NEW_TAG" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp.$$" || true; mv -f "${CUSTOM_TAG_DB}.tmp.$$" "$CUSTOM_TAG_DB"; _NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"); sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":[$_NL]/" "$DATA_OUT"; collect_all; [ -x "$ADDON_DIR/cc-stability.sh" ] && "$ADDON_DIR/cc-stability.sh" >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & exit 0; fi
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            collect_all
            ;;
      cc_h_*) [ -x "$ADDON_DIR/cc-health.sh" ] && "$ADDON_DIR/cc-health.sh" service_event start "cc_h_${EV#cc_h_}" ;;
      cc_ntp_*) [ -x "$ADDON_DIR/cc-ntp.sh" ] && "$ADDON_DIR/cc-ntp.sh" service_event start "$EV" ;;
      cc_ts_sync) [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" sync ;;
      cc_ts_clear) [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" clear_log ;;
      cc_ts_tog_*) [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" toggle "${EV#cc_ts_tog_}" ;;
      cc_ts_kick_*)
        KMAC=$(echo "${EV#cc_ts_kick_}" | sed "s/_/:/g" | tr "a-z" "A-Z")
        [ -x "$ADDON_DIR/cc-timesched.sh" ] && "$ADDON_DIR/cc-timesched.sh" kick "$KMAC"
        ;;
        cc_d_chkupdate_*) ("$0" chkupdate "${EV#cc_d_chkupdate_}" >/dev/null 2>&1 &) ;;
        cc_d_chkupdate) ("$0" chkupdate "cli" >/dev/null 2>&1 &) ;;
        cc_d_dev*|cc_d_clear*) ("$0" "${EV#cc_d_}" >/dev/null 2>&1 &) ;;
        cc_d_*) run_diag "${EV#cc_d_}" ;;
        esac
        ;;
    *) mount_webui; [ -x "$ADDON_DIR/cc-health.sh" ] && "$ADDON_DIR/cc-health.sh" refresh >/dev/null 2>&1 & [ -x "$ADDON_DIR/cc-historic_devices.sh" ] && "$ADDON_DIR/cc-historic_devices.sh" refresh >/dev/null 2>&1 & collect_all ;;
esac
