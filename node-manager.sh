#!/bin/sh
[ -f /jffs/addons/command-center/dev_rules.conf ] && . /jffs/addons/command-center/dev_rules.conf
CC_CONF="/jffs/addons/command-center/cc.conf"
NODE_BSSID_DB="/jffs/addons/command-center/node_bssids.db"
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
  NEW_IPS=$(echo "$1" | xargs)
  cat << CONF > "${CC_CONF}.tmp"
SAT_IPS="${NEW_IPS}"
SEC_USER="$([ -n "$NEW_IPS" ] && echo "$SAT_USER")"
SEC_PORT="${SAT_PORT}"
SEC_KEY="${SAT_KEY}"
CONF
  mv -f "${CC_CONF}.tmp" "$CC_CONF"
  SAT_IPS="$NEW_IPS"
}

test_node_ssh() {
  TIP="$1"
  [ -f "$SAT_KEY" ] || { echo "FAIL|Private key missing at $SAT_KEY"; return 1; }
  TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout ${DEV_NODE_SSH_TIMEOUT:-5}"
  MOD=$(HOME=/tmp/home/root $TO dbclient $SSH_BATCH -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${TIP}" "nvram get odmpid; nvram get productid" </dev/null 2>/dev/null | awk 'NF>0{print; exit}')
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
  B64=$(echo "$PUB_LINE" | awk '{print $2}')
  [ -z "$B64" ] && { echo "[ERR] Failed to read public key from $SAT_KEY"; return 1; }
  echo ""
  echo "Connecting to ${SAT_USER}@${TIP}:${SAT_PORT} - enter the node's SSH password when prompted:"
  REMOTE_CMD="c=\$(nvram get sshd_authkeys | sed 's/>/\n/g' | grep -v ' ccMerlin\$'); nvram set sshd_authkeys=\"\$(printf '%s\n%s' \"\$c\" '${PUB_LINE}')\"; nvram commit; printf '%s\n%s\n' \"\$c\" '${PUB_LINE}' | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; echo cc-key-installed; (sleep 2; service restart_sshd) >/dev/null 2>&1 &"
  HOME=/tmp/home/root dbclient -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${TIP}" "$REMOTE_CMD"
  RC=$?
  if [ "$RC" = "0" ]; then
    echo "[OK] Key pushed! Waiting 4 seconds for SSH restart on $TIP..."
    sleep 4
    return 0
  fi
  echo "[ERR] Could not install key on $TIP (exit $RC)."
  echo "  Manual option: Paste this single-line key into ${TIP} WebUI -> Administration -> System -> Authorized Keys:"
  echo "  $PUB_LINE"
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
      case " $SAT_IPS " in *" $cip "*) continue ;; esac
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
    [ -z "$CNAME" ] && CNAME="ASUS Node/AP"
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
    HOME=/tmp/home/root dbclient $SSH_BATCH -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${DEL_IP}" "c=\$(nvram get sshd_authkeys | sed 's/>/\n/g' | grep -v ' ccMerlin\$'); nvram set sshd_authkeys=\"\$c\"; nvram commit; printf '%s\n' \"\$c\" | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; (sleep 1; service restart_sshd) >/dev/null 2>&1 &" >/dev/null 2>&1
  fi
  NEW_LIST=""
  for ip in $SAT_IPS; do
    [ "$ip" != "$DEL_IP" ] && NEW_LIST="$NEW_LIST $ip"
  done
  save_conf_all "$NEW_LIST"
  awk -F'!' -v ip="$DEL_IP" '$1!=ip && NF>0' "$NODE_BSSID_DB" > "${NODE_BSSID_DB}.tmp" && mv -f "${NODE_BSSID_DB}.tmp" "$NODE_BSSID_DB"
  write_status_json
  echo "Syncing node telemetry & bands..."; /jffs/addons/command-center/command-center.sh refresh >/dev/null 2>&1; /jffs/addons/command-center/cc-health.sh refresh >/dev/null 2>&1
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
        RCMD="c=\$(nvram get sshd_authkeys | sed 's/>/\\n/g' | grep -v ' ccMerlin$'); nvram set sshd_authkeys=\"\$(printf '%s\\n%s' \"\$c\" '${PUB_LINE}')\"; nvram commit; printf '%s\\n%s\\n' \"\$c\" '${PUB_LINE}' | awk 'NF>0' > /tmp/home/root/.ssh/authorized_keys; (sleep 2; service restart_sshd) >/dev/null 2>&1 &"
        HOME=/tmp/home/root sshpass -p "$NPASS" dbclient -y -p "$SAT_PORT" "${SAT_USER:+${SAT_USER}@}${TIP}" "$RCMD" >/dev/null 2>&1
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
      echo "Syncing node telemetry & bands..."; /jffs/addons/command-center/command-center.sh refresh >/dev/null 2>&1; /jffs/addons/command-center/cc-health.sh refresh >/dev/null 2>&1
    else
      printf '{"ok":false,"msg":"%s: Key not authorized yet. Click Copy Key -> paste into node Authorized Keys -> Save & Test SSH (or run cc in SSH)."}\n' "$TIP" > /www/user/command_center_node_test.json
    fi
    exit 0 ;;
esac

while true; do
  printf '\033[2J\033[H'
  PRI_MOD=$(nvram get odmpid 2>/dev/null); [ -z "$PRI_MOD" ] && PRI_MOD=$(nvram get productid 2>/dev/null)
  PRI_IP=$(nvram get lan_ipaddr 2>/dev/null)
  printf '\033[1;36m========================================================\033[0m\n'
  printf '  \033[1;37mccMerlin Multi-Node / AP Manager (AiMesh & Standalone)\033[0m\n'
  printf '\033[1;36m========================================================\033[0m\n'
  printf '  Primary Router   : \033[1;32m%s (%s)\033[0m\n' "${PRI_MOD}" "${PRI_IP}"
  printf '  Configured Nodes : \033[1;32m%s\033[0m\n' "${SAT_IPS:-None}"
  printf '  SSH User / Port  : \033[1;32m%s / %s\033[0m\n' "${SAT_USER:-Not set}" "${SAT_PORT}"
  printf '\033[0;36m--------------------------------------------------------\033[0m\n'
  printf '  \033[1;32m1)\033[0m List Nodes & Live SSH Status\n'
  printf '  \033[1;32m2)\033[0m Add Node or AP\n'
  printf '  \033[1;32m3)\033[0m Remove Node or AP\n'
  printf '  \033[1;32m4)\033[0m Show Public SSH Key\n'
  printf '\033[0;36m--------------------------------------------------------\033[0m\n'
  printf '  \033[1;36me)\033[0m Exit\n'
  printf '\033[1;36m========================================================\033[0m\n'
  printf 'Select [1-4, e]: '; read -r CH
  case "$CH" in
    1)
      echo ""
      echo "--------------------------------------------------------"
      if [ -z "$SAT_IPS" ]; then
        echo "  No satellite nodes or APs configured yet."
      else
        for ip in $SAT_IPS; do
          RES=$(test_node_ssh "$ip")
          ST=$(echo "$RES" | cut -d'|' -f1)
          MD=$(echo "$RES" | cut -d'|' -f2)
          echo "  * ${ip} (${MD}) : ${ST}"
        done
      fi
      echo "--------------------------------------------------------"
      printf "Press Enter to continue..."; read -r _
      ;;
    2)
      echo ""
      echo "--------------------------------------------------------"
      echo "  Note: AiMesh nodes auto-detect automatically."
      echo "  For Standalone APs / Media Bridges, enable SSH"
      echo "  (LAN only) on the node first so auto-detection"
      echo "  and key setup can reach it."
      echo "  Privacy: Your SSH password is used once during"
      echo "  setup to install the key and is never stored."
      echo "--------------------------------------------------------"
      DET_LIST=$(detect_lan_nodes)
      DEF_IP=""
      if [ -n "$DET_LIST" ]; then
        echo "  Auto-detected SSH-enabled ASUS Nodes / APs:"
        for dl in $DET_LIST; do
          echo "    * ${dl%%|*} (${dl##*|})"
          [ -z "$DEF_IP" ] && DEF_IP="${dl%%|*}" 
        done
        echo "--------------------------------------------------------"
      fi
      if [ -n "$DEF_IP" ]; then
        printf "Node IP [%s] (Enter = default, e = cancel): " "$DEF_IP"; read -r TIP
        case "$TIP" in e|E) continue ;; "") TIP="$DEF_IP" ;; esac
      else
        printf "Node IP (e = cancel): "; read -r TIP
        case "$TIP" in ""|e|E) continue ;; esac
      fi
      printf "SSH Username (e = cancel): "; read -r NUSER
      case "$NUSER" in ""|e|E) continue ;; esac
      printf "SSH Port [%s] (Enter = default, e = cancel): " "${SAT_PORT:-22}"; read -r NPORT
      case "$NPORT" in e|E) continue ;; "") NPORT="${SAT_PORT:-22}" ;; esac
      SAT_USER="$NUSER"; SAT_PORT="$NPORT"
      ensure_key
      write_status_json
      if test_node_ssh "$TIP" | grep -q '''^OK|'''; then
        echo "[OK] Existing key authentication works on $TIP!"
      else
        push_key_interactive "$TIP" || { printf "Press Enter to continue..."; read -r _; continue; }
      fi
      RES=$(test_node_ssh "$TIP")
      if echo "$RES" | grep -q '''^OK|'''; then
        case " $SAT_IPS " in *" $TIP "*) ;; *) SAT_IPS="$SAT_IPS $TIP" ;; esac
        save_conf_all "$SAT_IPS"
        write_status_json
        echo "[OK] Connected & saved: $TIP (${RES#*|})"
        echo "Syncing node telemetry & bands..."; /jffs/addons/command-center/command-center.sh refresh >/dev/null 2>&1; /jffs/addons/command-center/cc-health.sh refresh >/dev/null 2>&1
      else
        echo "[ERR] Verification failed: ${RES#*| }" 
      fi
      printf "\nPress Enter to continue..."; read -r _
      ;;
    3)
      echo ""
      echo "--------------------------------------------------------"
      if [ -z "$SAT_IPS" ]; then
        echo "  No satellite nodes or APs configured to remove."
        echo "--------------------------------------------------------"
        printf "Press Enter to continue..."; read -r _
        continue
      fi
      echo "  Configured Nodes / APs:"
      for ip in $SAT_IPS; do
        RES=$(test_node_ssh "$ip")
        MD=$(echo "$RES" | cut -d'|' -f2)
        echo "    * ${ip} (${MD:-Node})"
      done
      echo "--------------------------------------------------------"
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
      echo ""
      echo "--------------------------------------------------------"
      echo "  Public SSH Key ($SAT_KEY):"
      echo "--------------------------------------------------------"
      get_pub_key | awk '{for(i=1;i<=length($0);i+=56)print substr($0,i,56)}'
      echo "--------------------------------------------------------"
      printf "Press Enter to continue..."; read -r _
      ;;
    e|E) break ;;
  esac
done
