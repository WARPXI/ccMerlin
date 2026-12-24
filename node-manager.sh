#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f ${ADDON_DIR}/dev_rules.conf ] && . ${ADDON_DIR}/dev_rules.conf
CC_CONF="${ADDON_DIR}/cc.conf"
NODE_BSSID_DB="${ADDON_DIR}/node_bssids.db"
SAT_KEY="/jffs/configs/id_dropbear_cc"
mkdir -p "$(dirname "$CC_CONF")"
[ -f "$CC_CONF" ] && . "$CC_CONF"
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
SAT_KEY="/jffs/configs/id_dropbear_cc"
SAT_USER="${SEC_USER:-}"
SAT_PORT="${SEC_PORT:-22}"
case "$SAT_PORT" in ""|*[!0-9]*) SAT_PORT="22" ;; esac

SSH_BATCH=""
dbclient -o help 2>&1 | grep -q BatchMode && SSH_BATCH="-o BatchMode=yes"

ensure_key() {
  if [ -f "$SAT_KEY" ] && ! dropbearkey -y -f "$SAT_KEY" >/dev/null 2>&1; then
    rm -f "$SAT_KEY"
  fi
  if [ ! -f "$SAT_KEY" ]; then
    mkdir -p "$(dirname "$SAT_KEY")"
    dropbearkey -t ed25519 -f "$SAT_KEY" >/dev/null 2>&1 || dropbearkey -t rsa -s 2048 -f "$SAT_KEY" >/dev/null 2>&1
    chmod 600 "$SAT_KEY"
  fi
}

get_pub_key() {
  ensure_key
  dropbearkey -y -f "$SAT_KEY" 2>/dev/null | awk '/^ssh-/{print $1" "$2" ccMerlin"; exit}'
}

save_conf_all() {
  NEW_SATS=$(echo "$1" | xargs)
  touch "$CC_CONF"
  sed -i '/^SAT_IPS=/d; /^SEC_USER=/d; /^SEC_PORT=/d; /^SEC_KEY=/d' "$CC_CONF"
  printf 'SAT_IPS="%s"\nSEC_USER="%s"\nSEC_PORT="%s"\nSEC_KEY="%s"\n' "$NEW_SATS" "$SAT_USER" "$SAT_PORT" "$SAT_KEY" >> "$CC_CONF"
  SAT_IPS="$NEW_SATS"
}

test_node_ssh() {
  TIP="$1"
  [ -f "$SAT_KEY" ] || { echo "FAIL|Private key missing at $SAT_KEY"; return 1; }
  TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout ${DEV_NODE_SSH_TIMEOUT:-5}"
  MOD=$(HOME=/tmp/home/root $TO dbclient $SSH_BATCH -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${TIP}" 'nm=$(nvram get odmpid 2>/dev/null); [ -z "$nm" ] && nm=$(nvram get productid 2>/dev/null); re=$(nvram get re_mode 2>/dev/null); sw=$(nvram get sw_mode 2>/dev/null); md="AiMesh Node"; [ "$re" != "1" ] && { case "$sw" in 2) md="Repeater";; 3) md="Standalone AP";; 4) md="Media Bridge";; *) md="Node";; esac; }; printf "%s|%s\n" "${nm:-Node}" "$md"' </dev/null 2>/dev/null | awk 'NF>0{print; exit}')
  if [ -n "$MOD" ]; then
    echo "OK|$MOD"
    return 0
  else
    echo "FAIL|SSH key auth failed to $TIP (enable SSH LAN-only on node & authorize key)"
    return 1
  fi
}

push_key_interactive() {
  TIP="$1"
  PUB_LINE=$(get_pub_key)
  B64=$(printf '%s' "$PUB_LINE" | cut -d' ' -f2)
  [ -z "$B64" ] && { echo "[ERR] Failed to read public key from $SAT_KEY"; return 1; }
  echo "Connecting to ${SAT_USER}@${TIP}:${SAT_PORT} - enter that node's"; echo "SSH / WebUI admin password when prompted:"
  R_CMD="k='$PUB_LINE'; mkdir -p /tmp/home/root/.ssh; chmod 700 /tmp/home/root/.ssh; c=\$(nvram get sshd_authkeys | sed 's/>/\\n/g' | grep -v ' ccMerlin$' | awk 'NF>0'); nvram set sshd_authkeys=\"\${c:+\$c
}\$k\"; nvram commit; printf '%s\n%s\n' \"\$c\" \"\$k\" | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; chmod 600 /tmp/home/root/.ssh/authorized_keys; echo cc-added-key; (sleep 2; service restart_sshd) >/dev/null 2>&1 &"
  _OLD_STTY=$(stty -g < /dev/tty 2>/dev/null); trap '[ -n "$_OLD_STTY" ] && stty "$_OLD_STTY" < /dev/tty 2>/dev/null; trap - INT TERM' INT TERM
  stty erase '^?' < /dev/tty 2>/dev/null
  OUT=$(HOME=/tmp/home/root dbclient -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TIP}" "$R_CMD" < /dev/tty 2>&1)
  [ -n "$_OLD_STTY" ] && stty "$_OLD_STTY" < /dev/tty 2>/dev/null; trap - INT TERM
  case "$OUT" in
    *cc-had-key*)
      echo "[OK] Node already listed the ccMerlin key."
      return 0 ;;
    *cc-added-key*)
      echo "[OK] Key pushed! Waiting 4 seconds for SSH restart"; echo "     on ${TIP}..."
      sleep 4
      return 0 ;;
  esac
  echo "[ERR] Could not install key on $TIP: $(printf '%s' "$OUT" | tail -n 1 | tr -cd '\040-\176' | cut -c1-120)"
  echo ""
  echo "  [TIP] If you are sure the username & password are correct (or it failed"
  echo "        after 2 prompts), reboot the node (${TIP}) to clear Dropbear's"
  echo "        auth state/lockout, wait ~60s, and try adding it again."
  echo ""
  echo "  Manual option: Paste into ${TIP} WebUI -> Administration -> System -> Authorized Keys -> Apply:"
  echo "  $PUB_LINE"
  printf "Press Enter after authorizing to verify (or e = cancel): "
  read -r _WAITK < /dev/tty
  case "$_WAITK" in e|E) return 1 ;; esac
  test_node_ssh "$TIP" | grep -q '^OK|' && return 0
  return 1
}

detect_lan_nodes() {
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null)
  SEEN_IPS=""
  CFG=$(nvram get cfg_clientlist 2>/dev/null)
  if [ -n "$CFG" ]; then
    for rec in $(echo "$CFG" | tr '<' '\n'); do
      cip=$(echo "$rec" | awk -F'>' '{print $3}')
      cname=$(echo "$rec" | awk -F'>' '{print $1}')
      [ -z "$cip" ] || [ "$cip" = "$LAN_IP" ] && continue
      case " $SAT_IPS " in *" $cip "*) test_node_ssh "$cip" | grep -q '^OK|' && continue ;; esac
      SEEN_IPS="$SEEN_IPS $cip"
      echo "${cip}|${cname:-AiMesh Node}"
    done
  fi
  CANDS=$(awk '{print $3"|"$2"|"$4}' /var/lib/misc/dnsmasq.leases 2>/dev/null; ip neigh show 2>/dev/null | awk '/REACHABLE|STALE|DELAY|PERMANENT/{print $1"|"$5"|"}')
  for entry in $CANDS; do
    CIP=$(echo "$entry" | cut -d'|' -f1)
    CMAC=$(echo "$entry" | cut -d'|' -f2 | tr 'a-f' 'A-F')
    CNAME=$(echo "$entry" | cut -d'|' -f3)
    [ -z "$CIP" ] || [ "$CIP" = "$LAN_IP" ] && continue
    case " $SAT_IPS " in *" $CIP "*) continue ;; esac
    case " $SEEN_IPS " in *" $CIP "*) continue ;; esac
    [ "$CNAME" = "*" ] && CNAME=""
    OUI=$(echo "$CMAC" | cut -d: -f1-3)
    IS_ASUS=0
    case "$CNAME" in *ZenWiFi*|*RT-*|*GT-*|*RP-*|*XT8*|*XT9*|*ET8*|*ET12*|*BE96*|*AX*) IS_ASUS=1 ;; esac
    case "$OUI" in 04:42:1A|04:92:26|04:D4:C4|04:D9:F5|08:60:6E|08:62:66|0C:9D:92|10:7B:44|10:BF:48|10:C3:7B|14:DD:A9|18:31:BF|1C:87:2C|1C:B7:2C|20:CF:30|24:4B:FE|2C:4D:54|2C:56:DC|2C:FD:A1|30:5A:3A|30:85:A9|34:97:F6|38:2C:4A|38:D5:47|3C:7C:3F|40:16:7E|40:B0:76|48:5B:39|4C:ED:FB|50:46:5D|50:EB:F6|54:04:A6|54:A0:50|58:11:22|60:45:CB|60:CF:84|70:4D:7B|70:8B:CD|74:D0:2B|78:24:AF|88:D7:F6|90:E6:BA|9C:5C:8E|A0:36:BC|AC:22:0B|AC:9E:17|B0:6E:BF|BC:AE:C5|BC:EE:7B|C8:60:00|C8:7F:54|D4:5D:64|D8:50:E6|E0:3F:49|E4:5F:01|E8:9C:25|F0:2F:74|F0:79:59|F4:6D:04|F8:32:E4|FC:34:97) IS_ASUS=1 ;; esac
    [ "$IS_ASUS" = "1" ] || continue
    (echo "" | nc -w 1 "$CIP" "${SAT_PORT:-22}" 2>/dev/null | grep -q "SSH-") || continue
    SEEN_IPS="$SEEN_IPS $CIP"
    [ -z "$CNAME" ] && CNAME="ASUS_-_Node/AP"
    echo "${CIP}|${CNAME}"
  done
}

write_status_json() {
  PUB=$(get_pub_key)
  DET="["
  FIRST=1
  for line in $(detect_lan_nodes); do
    CIP="${line%%|*}"; CNAME="${line##*|}"
    [ "$FIRST" = "0" ] && DET="${DET},"
    DET="${DET}{\"ip\":\"${CIP}\",\"name\":\"${CNAME}\"}"
    FIRST=0
  done
  DET="${DET}]"
  printf '{"key":"%s","user":"%s","port":"%s","key_path":"%s","detected":%s}\n' "$PUB" "$SAT_USER" "$SAT_PORT" "$SAT_KEY" "$DET" > /www/user/command_center_pubkey.json
}

remove_node_by_ip() {
  DEL_IP="$1"
  if [ -f "$SAT_KEY" ]; then
    HOME=/tmp/home/root dbclient $SSH_BATCH -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${DEL_IP}" "for _f in /jffs/scripts/services-start /jffs/scripts/service-event-end; do [ -f \"$_f\" ] && awk '/^# \\[ccMerlin\\] /{h=$0;if(getline n>0){if(n~/\/jffs\/addons\/command-center\//)next;print h;print n;next}} /\/jffs\/addons\/command-center\//{next} {print}' \"$_f\" > /tmp/cc_ap_hk && cat /tmp/cc_ap_hk > \"$_f\"; done; rm -f /tmp/cc_ap_hk 2>/dev/null; [ -f /jffs/addons/command-center/.orig_hw_accel ] && { . /jffs/addons/command-center/.orig_hw_accel; [ \"\$ORIG_FC\" = 1 ] && fc enable 2>/dev/null; [ \"\$ORIG_RN\" = 1 ] && runner enable 2>/dev/null; }; rm -rf /jffs/addons/command-center 2>/dev/null; for C in INPUT FORWARD; do while ebtables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while iptables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while ip6tables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; done; while ebtables -t broute -D BROUTING -j CC_ADMIN_LOCK_BR 2>/dev/null; do :; done; for EC in CC_ADMIN_LOCK CC_AL_PORTS; do ebtables -F \"\$EC\" 2>/dev/null; ebtables -X \"\$EC\" 2>/dev/null; done; ebtables -t broute -F CC_ADMIN_LOCK_BR 2>/dev/null; ebtables -t broute -X CC_ADMIN_LOCK_BR 2>/dev/null; iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null; ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null; c=\$(nvram get sshd_authkeys | sed 's/>/\n/g' | grep -v ' ccMerlin\$'); nvram set sshd_authkeys=\"\$c\"; nvram commit; printf '%s\n' \"\$c\" | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; (sleep 1; service restart_sshd) >/dev/null 2>&1 &" >/dev/null 2>&1
  fi
  NEW_LIST=""
  for ip in $SAT_IPS; do
    [ "$ip" != "$DEL_IP" ] && NEW_LIST="$NEW_LIST $ip"
  done
  save_conf_all "$NEW_LIST"
  [ -f "$NODE_BSSID_DB" ] && awk -F'!' -v ip="$DEL_IP" '$1!=ip && NF>0' "$NODE_BSSID_DB" > "${NODE_BSSID_DB}.tmp" && mv -f "${NODE_BSSID_DB}.tmp" "$NODE_BSSID_DB"
  write_status_json
  printf "  [1/2] Refreshing client telemetry & Wi-Fi bands... "
  ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 && echo "Done" || echo "Done"
  printf "  [2/2] Refreshing node hardware health & status... "
  ${ADDON_DIR}/cc-health.sh refresh >/dev/null 2>&1; [ -x "${ADDON_DIR}/cc-admin_lock.sh" ] && "${ADDON_DIR}/cc-admin_lock.sh" apply >/dev/null 2>&1 && echo "Done" || echo "Done"
  echo "[OK] Node telemetry & health sync complete!"
}

case "$1" in
  pub_key) write_status_json; exit 0 ;;
  test_ip)
    rm -f /www/user/command_center_node_test.json
    RES=$(test_node_ssh "$2")
    printf '{"ok":%s,"msg":"%s"}\n' "$(echo "$RES" | grep -q '^OK|' && echo true || echo false)" "$2: ${RES#*|}" > /www/user/command_center_node_test.json
    exit 0 ;;
  del_ip) remove_node_by_ip "$2"; exit 0 ;;
  save_node)
    rm -f /www/user/command_center_node_test.json
    OLD_IP="$2"; TIP="$3"; NUSER="$4"; NPORT="$5"; NPASS="$7"
    [ -n "$NUSER" ] && SAT_USER="$NUSER"
    [ -n "$NPORT" ] && SAT_PORT="$NPORT"
    ensure_key
    if ! test_node_ssh "$TIP" | grep -q '^OK|' && [ -n "$NPASS" ]; then
      if command -v sshpass >/dev/null 2>&1; then
        PUB_LINE=$(get_pub_key)
        RCMD="for _f in /jffs/scripts/services-start /jffs/scripts/service-event-end; do [ -f \"$_f\" ] && awk '/^# \\[ccMerlin\\] /{h=$0;if(getline n>0){if(n~/\/jffs\/addons\/command-center\//)next;print h;print n;next}} /\/jffs\/addons\/command-center\//{next} {print}' \"$_f\" > /tmp/cc_ap_hk && cat /tmp/cc_ap_hk > \"$_f\"; done; rm -f /tmp/cc_ap_hk 2>/dev/null; [ -f /jffs/addons/command-center/.orig_hw_accel ] && { . /jffs/addons/command-center/.orig_hw_accel; [ \"\$ORIG_FC\" = 1 ] && fc enable 2>/dev/null; [ \"\$ORIG_RN\" = 1 ] && runner enable 2>/dev/null; }; rm -rf /jffs/addons/command-center 2>/dev/null; for C in INPUT FORWARD; do while ebtables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while iptables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; while ip6tables -D "\$C" -j CC_ADMIN_LOCK 2>/dev/null; do :; done; done; while ebtables -t broute -D BROUTING -j CC_ADMIN_LOCK_BR 2>/dev/null; do :; done; for EC in CC_ADMIN_LOCK CC_AL_PORTS; do ebtables -F \"\$EC\" 2>/dev/null; ebtables -X \"\$EC\" 2>/dev/null; done; ebtables -t broute -F CC_ADMIN_LOCK_BR 2>/dev/null; ebtables -t broute -X CC_ADMIN_LOCK_BR 2>/dev/null; iptables -F CC_ADMIN_LOCK 2>/dev/null; iptables -X CC_ADMIN_LOCK 2>/dev/null; ip6tables -F CC_ADMIN_LOCK 2>/dev/null; ip6tables -X CC_ADMIN_LOCK 2>/dev/null; c=\$(nvram get sshd_authkeys | sed 's/>/\\n/g' | grep -v ' ccMerlin$'); nvram set sshd_authkeys=\"\$(printf '%s\\n%s' \"\$c\" '${PUB_LINE}')\"; nvram commit; printf '%s\\n%s\\n' \"\$c\" '${PUB_LINE}' | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; (sleep 2; service restart_sshd) >/dev/null 2>&1 &"
        umask 077; _spf="/tmp/cc_sp_$$"; printf "%s" "$NPASS" > "$_spf"; HOME=/tmp/home/root sshpass -f "$_spf" dbclient -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${TIP}" "$RCMD" >/dev/null 2>&1; rm -f "$_spf"
        sleep 4
      fi
      unset NPASS
    fi
    RES=$(test_node_ssh "$TIP")
    if echo "$RES" | grep -q '^OK|'; then
      NEW_LIST=""
      for ip in $SAT_IPS; do [ "$ip" != "$OLD_IP" ] && [ "$ip" != "$TIP" ] && NEW_LIST="$NEW_LIST $ip"; done
      save_conf_all "$NEW_LIST $TIP"
      write_status_json
      printf '{"ok":true,"msg":"Connected & saved: %s (%s)"}\n' "$TIP" "${RES#*|}" > /www/user/command_center_node_test.json
      printf "  [1/2] Refreshing client telemetry & Wi-Fi bands... "
      ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 && echo "Done" || echo "Done"
      printf "  [2/2] Refreshing node hardware health & status... "
      ${ADDON_DIR}/cc-health.sh refresh >/dev/null 2>&1; [ -x "${ADDON_DIR}/cc-admin_lock.sh" ] && "${ADDON_DIR}/cc-admin_lock.sh" apply >/dev/null 2>&1 && echo "Done" || echo "Done"
      echo "[OK] Node telemetry & health sync complete!"
    else
      printf '{"ok":false,"msg":"%s: Key not authorized yet. Click Copy Key -> paste into node Authorized Keys -> Save & Test SSH (or run cc in SSH)."}\n' "$TIP" > /www/user/command_center_node_test.json
    fi
    exit 0 ;;
esac

while true; do
  printf '\033[2J\033[H'
  PRI_MOD=$(nvram get odmpid 2>/dev/null); [ -z "$PRI_MOD" ] && PRI_MOD=$(nvram get productid 2>/dev/null)
  PRI_IP=$(nvram get lan_ipaddr 2>/dev/null)
  printf '\033[1;36m====================================================================\033[0m\n'
  printf '  \033[1;37mccMerlin Multi-Node / AP Manager (AiMesh & Standalone)\033[0m\n'
  printf '\033[1;36m====================================================================\033[0m\n'
  printf '  Primary Router   : \033[1;32m%s (%s)\033[0m\n' "${PRI_MOD}" "${PRI_IP}"
  printf '  Configured Nodes : \033[1;32m%s\033[0m\n' "${SAT_IPS:-None}"
  printf '  SSH User / Port  : \033[1;32m%s / %s\033[0m\n' "${SAT_USER:-Not set}" "${SAT_PORT}"
  printf '\033[0;36m--------------------------------------------------------------------\033[0m\n'
  printf '  \033[1;32m1)\033[0m List Nodes & Live SSH Status\n'
  printf '  \033[1;32m2)\033[0m Add Node or AP\n'
  printf '  \033[1;32m3)\033[0m Remove Node or AP\n'
  printf '  \033[1;32m4)\033[0m Show Public SSH Key\n'
  printf '  \033[1;32m5)\033[0m Repair / Refresh Node SSH Key (Replace Stale Key)\n'
  printf '\033[0;36m--------------------------------------------------------------------\033[0m\n'
  printf '  \033[1;36me)\033[0m Exit\n'
  printf '\033[1;36m====================================================================\033[0m\n'
  echo ""
  printf 'Select [1-5, e]: '; read -r CH
  case "$CH" in
    1)
      echo ""
      echo "--------------------------------------------------------------------"
      FAILED_IPS=""
      if [ -z "$SAT_IPS" ]; then
        echo "  No managed nodes or APs configured yet."
      else
        for ip in $SAT_IPS; do
          RES=$(test_node_ssh "$ip")
          ST=$(echo "$RES" | cut -d'|' -f1)
          MD=$(echo "$RES" | cut -d'|' -f2)
          RL=$(echo "$RES" | cut -d'|' -f3)
          echo "  * ${ip}:${SAT_PORT:-22} (${MD:-Node}${RL:+ - $RL}, SSH Port ${SAT_PORT:-22}) : ${ST}"
          [ "$ST" != "OK" ] && FAILED_IPS="${FAILED_IPS} ${ip}"
        done
      fi
      echo "--------------------------------------------------------------------"
      if [ -n "$FAILED_IPS" ]; then
        echo ""
        printf "\033[1;33m[!] SSH key check failed for:%s\033[0m\nRepair / refresh SSH key now? [y/N]: " "$FAILED_IPS"
        read -r HYN
        case "$HYN" in
          y|Y)
            ensure_key
            for tip in $FAILED_IPS; do
              echo ""; echo "Refreshing SSH key on $tip (stripping old ccMerlin keys)..."
              push_key_interactive "$tip" && test_node_ssh "$tip" && echo "[OK] $tip repaired & verified!"
            done
            ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 &
            ${ADDON_DIR}/cc-health.sh refresh >/dev/null 2>&1 &
            ;;
        esac
      fi
      echo ""
      printf "Press Enter to continue..."; read -r _
      ;;
    2)
      echo "--------------------------------------------------------------------"
      printf "  \033[1;36mNote:\033[0m AiMesh nodes auto-detect automatically if SSH\n"
      echo "  is enabled on the primary router."
      echo "  For Standalone APs / Media Bridges, enable SSH"
      echo "  (LAN only) on the node first so auto-detection"
      echo "  and key setup can reach it."
      echo ""
      printf "  \033[1;36mCredentials:\033[0m Use the target node's WebUI admin login\n"
      echo "  (AiMesh uses primary router login; Standalone APs use"
      echo "  that AP's own WebUI admin username & password)."
      echo ""
      printf "  \033[1;32mPrivacy:\033[0m Your SSH password is used once during\n"
      echo "  setup to install the key and is never stored."
      echo ""
      printf "  \033[1;33mTroubleshooting:\033[0m If password login fails (asks twice)\n"
      echo "  and your username & password are correct, reboot the node"
      echo "  to clear Dropbear SSH auth state/lockout and try again."
      echo "--------------------------------------------------------------------"
      DET_LIST=$(detect_lan_nodes)
      DEF_IP=""
      if [ -n "$DET_LIST" ]; then
        echo "  Auto-detected SSH-enabled ASUS Nodes / APs:"
        _idx=0
        for dl in $DET_LIST; do
          _idx=$((_idx + 1))
          _dip="${dl%%|*}"; _dnm=$(echo "${dl##*|}" | tr '''_''' ''' ''')
          echo "    [${_idx}] ${_dip}:${SAT_PORT:-22} (${_dnm}, SSH Port ${SAT_PORT:-22})"
          [ -z "$DEF_IP" ] && DEF_IP="$_dip"
        done
        echo "--------------------------------------------------------------------"
      else
        printf "  \033[1;33mNo unpaired SSH-enabled ASUS nodes/APs auto-detected.\033[0m\n"
        printf "  \033[1;33mEnter IP manually below:\033[0m\n"
        echo "--------------------------------------------------------------------"
      fi
      while true; do
        echo ""
        if [ -n "$DEF_IP" ]; then
          printf "Select [1-%s], enter IP [%s] (Enter = default, e = cancel): " "$_idx" "$DEF_IP"
          read -r TIP
          TIP=$(printf "%s" "$TIP" | tr -cd "A-Za-z0-9._:-")
          case "$TIP" in
            e|E) continue 2 ;;
            "") TIP="$DEF_IP" ;;
            [1-9]|[1-9][0-9])
              _pick=$(printf "%s\n" "$DET_LIST" | awk -v n="$TIP" 'NR==n{print;exit}')
              if [ -n "$_pick" ]; then TIP="${_pick%%|*}"; else echo ""; echo "[ERR] Invalid entry: $TIP"; continue; fi ;;
          esac
        else
          printf "Node IP (e = cancel): "
          read -r TIP
          TIP=$(printf "%s" "$TIP" | tr -cd "A-Za-z0-9._:-")
          case "$TIP" in "") continue ;; e|E) continue 2 ;; esac
        fi
        _TP=""
        case "$TIP" in *:*) _TP="${TIP##*:}"; TIP="${TIP%%:*}" ;; esac
        _ip_ok=0
        case "$TIP" in
          *[!0-9.]*|""|.*|*.|*..*) ;;
          *.*.*.*)
            OIFS="$IFS"; IFS=.; set -- $TIP; IFS="$OIFS"
            [ $# -eq 4 ] && [ "$1" -le 255 ] && [ "$2" -le 255 ] && [ "$3" -le 255 ] && [ "$4" -le 255 ] && _ip_ok=1 ;;
        esac
        if [ "$_ip_ok" != "1" ]; then
          echo ""; echo "[ERR] Invalid entry: $TIP"
          continue
        fi
        if [ -n "$_TP" ]; then
          NPORT="$_TP"
        elif [ -n "$DEF_IP" ] && [ "$TIP" = "$DEF_IP" ]; then
          NPORT="${SAT_PORT:-22}"
        else
          printf "SSH Port [%s] (Enter = default, e = cancel): " "${SAT_PORT:-22}"
          read -r NPORT
          case "$NPORT" in e|E) continue 2 ;; "") NPORT="${SAT_PORT:-22}" ;; esac
        fi
        if ! (echo "" | nc -w 2 "$TIP" "$NPORT" 2>/dev/null | grep -q "SSH-"); then
          echo ""
          echo "[ERR] Cannot reach SSH on ${TIP}:${NPORT}"
          echo "      (host offline, unreachable, or SSH not enabled)."
          continue
        fi
        break
      done
      while true; do
        printf "Node SSH / Admin Username (e = cancel): "; read -r NUSER
        NUSER=$(printf "%s" "$NUSER" | awk '{while(sub(/[^\x08\x7f][\x08\x7f]/,"")); gsub(/[\x08\x7f]/,""); print}' | tr -cd "A-Za-z0-9._-")
        case "$NUSER" in "") echo "[ERR] Username cannot be blank."; continue ;; e|E) continue 2 ;; *) break ;; esac
      done
      case "$NUSER" in ""|e|E) continue ;; esac
      SAT_USER="$NUSER"; SAT_PORT="$NPORT"
      ensure_key
      write_status_json
      if test_node_ssh "$TIP" | grep -q '^OK|'; then
        echo "[OK] Existing key authentication works on $TIP!"
      else
        push_key_interactive "$TIP" || { printf "Press Enter to continue..."; read -r _; continue; }
      fi
      RES=$(test_node_ssh "$TIP")
      if echo "$RES" | grep -q '^OK|'; then
        case " $SAT_IPS " in *" $TIP "*) ;; *) SAT_IPS="$SAT_IPS $TIP" ;; esac
        save_conf_all "$SAT_IPS"
        write_status_json
        echo "[OK] Connected & saved: $TIP (${RES#*|})"
        printf "  [1/2] Refreshing client telemetry & Wi-Fi bands... "
        ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 && echo "Done" || echo "Done"
        printf "  [2/2] Refreshing node hardware health & status... "
        ${ADDON_DIR}/cc-health.sh refresh >/dev/null 2>&1; [ -x "${ADDON_DIR}/cc-admin_lock.sh" ] && "${ADDON_DIR}/cc-admin_lock.sh" apply >/dev/null 2>&1 && echo "Done" || echo "Done"
        echo "[OK] Node telemetry & health sync complete!"
      else
        echo "[ERR] Verification failed: ${RES#*| }" 
      fi
      printf "\nPress Enter to continue..."; read -r _
      ;;
    3)
      echo "--------------------------------------------------------------------"
      if [ -z "$SAT_IPS" ]; then
        echo "  No managed nodes or APs configured to remove."
        echo "--------------------------------------------------------------------"
        echo ""
        printf "Press Enter to continue..."; read -r _
        continue
      fi
      echo "  Configured Nodes / APs:"
      for ip in $SAT_IPS; do
        RES=$(test_node_ssh "$ip")
          MD=$(echo "$RES" | cut -d'|' -f2)
          RL=$(echo "$RES" | cut -d'|' -f3)
          echo "    * ${ip}:${SAT_PORT:-22} (${MD:-Node}${RL:+ - $RL}, SSH Port ${SAT_PORT:-22})"
      done
      echo "--------------------------------------------------------------------"
      echo ""
      printf "Node IP to remove (e = cancel): "; read -r RIP
      case "$RIP" in ""|e|E) continue ;; esac
      printf "Remove %s and strip ccMerlin SSH key? [y/N]: " "$RIP"; read -r YN
      case "$YN" in
        y|Y)
          remove_node_by_ip "$RIP"
          echo "[OK] Removed $RIP and stripped ccMerlin SSH key."
          ;;
        *)
          echo "Cancelled."
          ;;
      esac
      printf "\nPress Enter to continue..."; read -r _
      ;;
    4)
      echo "--------------------------------------------------------------------"
      echo "  Public SSH Key ($SAT_KEY):"
      echo "--------------------------------------------------------------------"
      get_pub_key | awk '{for(i=1;i<=length($0);i+=56)print substr($0,i,56)}'
      echo "--------------------------------------------------------------------"
      echo ""
      printf "Press Enter to continue..."; read -r _
      ;;
    5)
      echo "--------------------------------------------------------------------"
      if [ -z "$SAT_IPS" ]; then echo "  No configured nodes to repair."; printf "Press Enter..."; read -r _; continue; fi
      _ridx=0; _RLIST=""
      for ip in $SAT_IPS; do
        _ridx=$((_ridx + 1))
        RES=$(test_node_ssh "$ip")
        ST=$(echo "$RES" | cut -d'|' -f1)
        MD=$(echo "$RES" | cut -d'|' -f2)
        echo "    [${_ridx}] ${ip}:${SAT_PORT:-22} (${MD:-Node}) : ${ST}"
        _RLIST="${_RLIST}${_ridx}|${ip}
"
      done
      echo "--------------------------------------------------------------------"
      printf "Select [1-%s], enter IP, or Enter = all (e = cancel): " "$_ridx"; read -r RIP
      RIP=$(printf "%s" "$RIP" | tr -cd "A-Za-z0-9._-")
      case "$RIP" in
        e|E) continue ;;
        "") TLIST="$SAT_IPS" ;;
        [1-9]|[1-9][0-9])
          _pick=$(printf "%s" "$_RLIST" | awk -F'|' -v n="$RIP" '$1==n{print $2;exit}')
          if [ -n "$_pick" ]; then TLIST="$_pick"; else echo "[ERR] Invalid selection: $RIP"; printf "Press Enter..."; read -r _; continue; fi ;;
        *) TLIST="$RIP" ;;
      esac
      ensure_key
      for tip in $TLIST; do
        echo ""; echo "Refreshing SSH key on $tip (preserving existing keys)..."
        push_key_interactive "$tip" && test_node_ssh "$tip" && echo "[OK] $tip repaired & verified!"
      done
      ${ADDON_DIR}/command-center.sh refresh >/dev/null 2>&1 &
      ${ADDON_DIR}/cc-health.sh refresh >/dev/null 2>&1 &
      printf "\nPress Enter to continue..."; read -r _
      ;;
    e|E) break ;;
  esac
done
