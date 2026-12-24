#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
. "$ADDON_DIR/cc-lib.sh"
CONF="$ADDON_DIR/cc.conf"
PO_DB="$ADDON_DIR/cc_pushover_profiles.db"
AUTH_DB="$ADDON_DIR/cc_portal_auth.db"
DEV_DB="$ADDON_DIR/cc_vpn_wol_devices.db"
PID_F="/tmp/cc_portal.pid"
SESS_DIR="/tmp/cc_portal_sess"
FAIL_DIR="/tmp/cc_portal_fail"
MOD_PUSHOVER="0"; MOD_PORTAL_TAB="0"; PORTAL_ENABLED="0"; PORTAL_PORT="8099"; PORTAL_GUEST_WIFI="0"
[ -f "$CONF" ] && . "$CONF"
case "$PORTAL_PORT" in ''|*[!0-9]*) PORTAL_PORT="8099" ;; esac
[ -f "$AUTH_DB" ] || { : > "$AUTH_DB"; chmod 600 "$AUTH_DB"; }

set_cfg() {
  touch "$CONF"; sed -i "/^$1=/d" "$CONF"
  printf '%s="%s"\n' "$1" "$2" >> "$CONF"
}
make_pw_hash() {
  _s=$(head -c 16 /dev/urandom | sha256sum | cut -c1-32)
  _h=$(awk -v s="$_s" -v p="$1" 'BEGIN{cmd="sha256sum"; h=s":"p; for(i=0;i<1000;i++){printf "%s",h |& cmd; close(cmd,"to"); cmd |& getline out; close(cmd); h=substr(out,1,64)} print h}' 2>/dev/null)
  [ -z "$_h" ] && _h=$(printf '%s:%s' "$_s" "$1" | sha256sum | awk '{print $1}')
  printf 'sha256iter$1000$%s$%s' "$_s" "$_h"
}
verify_pw_hash() {
  _st="$1"; _in="$2"
  case "$_st" in
    sha256iter\$*|pbkdf2\$*)
      _it=$(printf '%s' "$_st" | cut -d'$' -f2); _s=$(printf '%s' "$_st" | cut -d'$' -f3); _h=$(printf '%s' "$_st" | cut -d'$' -f4)
      _g=$(awk -v s="$_s" -v p="$_in" -v n="$_it" 'BEGIN{cmd="sha256sum"; h=s":"p; for(i=0;i<n;i++){printf "%s",h |& cmd; close(cmd,"to"); cmd |& getline out; close(cmd); h=substr(out,1,64)} print h}' 2>/dev/null)
      [ -n "$_g" ] && [ "$_g" = "$_h" ] ;;
    *\$*) _s="${_st%%\$*}"; _h="${_st#*\$}"; [ "$(printf '%s:%s' "$_s" "$_in" | sha256sum | awk '{print $1}')" = "$_h" ] ;;
    *) [ -n "$_st" ] && [ "$_in" = "$_st" ] ;;
  esac
}
urldecode() { cc_urldecode "$1"; }
get_field() {
  printf '%s' "$1" | tr '&' '\n' | awk -F= -v k="$2" '$1==k{sub(/^[^=]*=/,""); print; exit}'
}
html_esc() { cc_html_esc "$1"; }
admin_id() { awk -F'|' 'NF>=2{print $1; exit}' "$PO_DB" 2>/dev/null; }

fw_clear() {
  iptables -D INPUT -p tcp --dport "$PORTAL_PORT" -j CC_PORTAL 2>/dev/null
  while iptables -S INPUT 2>/dev/null | grep -q " -j CC_PORTAL"; do
    R=$(iptables -S INPUT | grep -m1 " -j CC_PORTAL" | sed 's/^-A /-D /')
    iptables $R 2>/dev/null || break
  done
  iptables -F CC_PORTAL 2>/dev/null; iptables -X CC_PORTAL 2>/dev/null
}
fw_apply() {
  fw_clear
  [ "$PORTAL_ENABLED" = "1" ] || [ "$MOD_PORTAL_TAB" = "1" ] || return 0
  iptables -N CC_PORTAL 2>/dev/null; iptables -F CC_PORTAL 2>/dev/null
  iptables -A CC_PORTAL -i br0 -j ACCEPT
  iptables -A CC_PORTAL -i wgs+ -j ACCEPT
  iptables -A CC_PORTAL -i tun+ -j ACCEPT
  iptables -A CC_PORTAL -i ipsec+ -j ACCEPT
  iptables -A CC_PORTAL -j DROP
  iptables -I INPUT 1 -p tcp --dport "$PORTAL_PORT" -j CC_PORTAL || return 1
  iptables -C INPUT -p tcp --dport "$PORTAL_PORT" -j CC_PORTAL 2>/dev/null || return 1
  iptables -S CC_PORTAL 2>/dev/null | grep -q -- "-j DROP" || return 1
}
stop_daemon() {
  [ -f "$PID_F" ] && kill "$(cat "$PID_F" 2>/dev/null)" 2>/dev/null
  rm -f "$PID_F"
  ps w | awk '/[s]ocat.*cc-portal\.sh/{print $1}' | while read -r p; do kill "$p" 2>/dev/null; done
  fw_clear
}
start_daemon() {
  exec 9>/tmp/cc_portal.fd; flock 9
  rm -f "$ADDON_DIR/cc_portal_paused"; stop_daemon
  [ "$PORTAL_ENABLED" = "1" ] || [ "$MOD_PORTAL_TAB" = "1" ] || { "$ADDON_DIR/cc-notify.sh" >/dev/null 2>&1; return 0; }
  SOCAT_BIN=""; for b in /usr/sbin/socat /opt/bin/socat $(command -v socat 2>/dev/null); do [ -x "$b" ] && { SOCAT_BIN="$b"; break; }; done
  [ -z "$SOCAT_BIN" ] && return 1
  mkdir -p "$SESS_DIR" "$FAIL_DIR"; chmod 700 "$SESS_DIR" "$FAIL_DIR"
  fw_apply || { logger -p user.err -t ccMerlin_portal "ERROR: CC_PORTAL firewall verification failed; refusing to start portal listener."; return 1; }
  "$SOCAT_BIN" -T 10 "TCP4-LISTEN:${PORTAL_PORT},reuseaddr,fork,max-children=16" "EXEC:$ADDON_DIR/cc-portal.sh serve" </dev/null >/dev/null 2>&1 9>&- &
  echo $! > "$PID_F"
  "$ADDON_DIR/cc-notify.sh" >/dev/null 2>&1
}
set_auth() {
  umask 077
  PID=$(printf '%s' "$1" | cut -d'|' -f1 | tr -cd 'a-z0-9_')
  USR=$(printf '%s' "$1" | cut -d'|' -f2 | tr -cd 'A-Za-z0-9._-')
  PAS=$(printf '%s' "$1" | cut -d'|' -f3 | tr -d '\r\n|"\\')
  [ -z "$PID" ] || [ "$PID" = "$(admin_id)" ] && return 1
  if [ "$USR" = "CLEAR" ] || [ -z "$USR" ]; then
    awk -F'|' -v id="$PID" '$1!=id && NF>0' "$AUTH_DB" > "${AUTH_DB}.tmp.$$" && mv -f "${AUTH_DB}.tmp.$$" "$AUTH_DB"
    chmod 600 "$AUTH_DB"; "$ADDON_DIR/cc-notify.sh" "Cleared portal login"; return 0
  fi
  OLD=$(awk -F'|' -v id="$PID" '$1==id{print $0;exit}' "$AUTH_DB")
  PEN=$(printf '%s' "$OLD" | cut -d'|' -f4); [ -z "$PEN" ] && PEN="1"
  if [ -n "$PAS" ]; then HPW=$(make_pw_hash "$PAS"); else HPW=$(printf '%s' "$OLD" | cut -d'|' -f3); fi
  [ -z "$HPW" ] && { "$ADDON_DIR/cc-notify.sh" "Password/PIN required"; return 1; }
  awk -F'|' -v OFS='|' -v id="$PID" -v u="$USR" -v p="$HPW" -v pe="$PEN" '$1==id{print id,u,p,pe;f=1;next} tolower($2)==tolower(u){next} NF>0{print} END{if(!f)print id,u,p,pe}' "$AUTH_DB" > "${AUTH_DB}.tmp.$$" && mv -f "${AUTH_DB}.tmp.$$" "$AUTH_DB" && chmod 600 "$AUTH_DB"
  "$ADDON_DIR/cc-notify.sh" "Saved portal login (${USR})"
}
serve_http() {
  mkdir -p "$SESS_DIR" "$FAIL_DIR"
  PEER="${SOCAT_PEERADDR:-local}"; F_FILE="$FAIL_DIR/$(printf '%s' "$PEER" | tr -cd '0-9.')"
  IFS="$(printf ' \t\r\n')" read -r METH URI PROTO || exit 0
  CLEN=0; COOK=""
  while IFS= read -r HLINE; do
    HLINE=$(printf '%s' "$HLINE" | tr -d '\r\n')
    [ -z "$HLINE" ] && break
    case "$(printf '%s' "$HLINE" | tr 'A-Z' 'a-z')" in
      content-length:*) CLEN=$(printf '%s' "${HLINE#*:}" | tr -cd '0-9') ;;
      cookie:*) COOK="${HLINE#*:}" ;;
    esac
  done
  BODY=""
  [ "${CLEN:-0}" -gt 0 ] && [ "${CLEN:-0}" -le 2048 ] && BODY=$(dd bs=1 count="$CLEN" 2>/dev/null)
  SID=$(printf '%s' "$COOK" | tr ';' '\n' | awk -F= '/cc_psess/{gsub(/[^a-f0-9]/,"",$2);print $2;exit}')
  NOW=$(date +%s); AUTH_PID=""; FLASH=""
  if [ -n "$SID" ] && [ -f "$SESS_DIR/$SID" ]; then
    ST=$(awk -F'|' '{print $2}' "$SESS_DIR/$SID"); SP=$(awk -F'|' '{print $1}' "$SESS_DIR/$SID"); CSRF_TOK=$(awk -F'|' '{print $3}' "$SESS_DIR/$SID")
    if [ $((NOW - ${ST:-0})) -lt 900 ] && [ "$SP" != "$(admin_id)" ] && grep -q "^${SP}|" "$PO_DB" 2>/dev/null && awk -F'|' -v id="$SP" '$1==id && $4!="0"{f=1} END{exit !f}' "$AUTH_DB" 2>/dev/null; then
      AUTH_PID="$SP"
    else
      rm -f "$SESS_DIR/$SID"; SET_CK="Set-Cookie: cc_psess=; Path=/; Max-Age=0$(printf '\r')"
    fi
  fi
  if [ "$METH" = "GET" ] && { [ "$URI" = "/js/jquery.js" ] || [ "$URI" = "/js/qrcode/jquery.qrcode.min.js" ]; } && [ -f "/www${URI}" ]; then
    printf 'HTTP/1.1 200 OK\r\nContent-Type: application/javascript; charset=utf-8\r\nCache-Control: max-age=86400\r\nConnection: close\r\n\r\n'; cat "/www${URI}"; exit 0
  fi
  ACT=$(urldecode "$(get_field "$BODY" "act")"); SET_CK=""
  if [ "$METH" = "POST" ] && [ "$ACT" = "login" ]; then
    FLK="${F_FILE}.lk"; _w=0; _got_lk=0
    while [ $_w -lt 10 ]; do mkdir "$FLK" 2>/dev/null && { _got_lk=1; break; }; sleep 1; _w=$((_w+1)); done
    if [ "$_got_lk" != "1" ]; then
      FLASH="ERR:Login service busy — please try again in a moment."
    else
    FC=0; FT=0; [ -f "$F_FILE" ] && { FC=$(cut -d'|' -f1 "$F_FILE"); FT=$(cut -d'|' -f2 "$F_FILE"); }
    if [ "${FC:-0}" -ge 5 ] && [ $((NOW - ${FT:-0})) -lt 600 ]; then
      FLASH="Too many failed attempts. Locked for 10 minutes."
    else
      LU=$(urldecode "$(get_field "$BODY" "usr")" | tr -cd 'A-Za-z0-9._-')
      LP=$(urldecode "$(get_field "$BODY" "pwd")" | tr -d '\r\n|')
      ROW=$(awk -F'|' -v u="$(printf '%s' "$LU"|tr 'A-Z' 'a-z')" 'tolower($2)==u{print $0;exit}' "$AUTH_DB")
      RPID=$(printf '%s' "$ROW"|cut -d'|' -f1); RPW=$(printf '%s' "$ROW"|cut -d'|' -f3); RPEN=$(printf '%s' "$ROW"|cut -d'|' -f4)
      if [ -n "$RPID" ] && [ "$RPID" != "$(admin_id)" ] && [ -n "$RPW" ] && verify_pw_hash "$RPW" "$LP" && [ "$RPEN" = "0" ]; then
        FLASH="Your portal login profile is temporarily disabled."
      elif [ -n "$RPID" ] && [ "$RPID" != "$(admin_id)" ] && [ -n "$RPW" ] && verify_pw_hash "$RPW" "$LP"; then
        case "$RPW" in sha256iter\$*|pbkdf2\$*) ;; *) set_auth "${RPID}|${LU}|${LP}" >/dev/null 2>&1 ;; esac
        rm -f "$F_FILE"; NS=$(head -c 16 /dev/urandom | sha256sum | cut -c1-32); CSRF_TOK=$(head -c 16 /dev/urandom | sha256sum | cut -c1-32)
        printf '%s|%s|%s\n' "$RPID" "$NOW" "$CSRF_TOK" > "$SESS_DIR/$NS"; AUTH_PID="$RPID"
        SET_CK="Set-Cookie: cc_psess=${NS}; Path=/; HttpOnly; SameSite=Strict$(printf '\r')"
      else
        NFC=$(( ${FC:-0} + 1 )); printf '%s|%s\n' "$NFC" "$NOW" > "$F_FILE"; FLASH="Invalid username or PIN/password."
        [ "$NFC" -eq 5 ] && [ -x "$ADDON_DIR/cc-notify.sh" ] && "$ADDON_DIR/cc-notify.sh" sys "[ccMerlin] Portal Login Lockout" "5 failed login attempts from ${PEER} (user: ${LU:-blank}) on TCP:${PORTAL_PORT} - locked out for 10 minutes." "1" >/dev/null 2>&1 &
      fi
    fi
      rmdir "$FLK" 2>/dev/null
    fi
  elif [ "$METH" = "POST" ] && [ "$ACT" = "logout" ]; then
    [ -n "$SID" ] && rm -f "$SESS_DIR/$SID"; AUTH_PID=""
    SET_CK="Set-Cookie: cc_psess=; Path=/; Max-Age=0$(printf '\r')"
  elif [ "$METH" = "POST" ] && [ -n "$AUTH_PID" ]; then
    IN_CSRF=$(get_field "$BODY" "csrf" | tr -cd 'a-f0-9')
    if [ -n "$CSRF_TOK" ] && [ "$IN_CSRF" != "$CSRF_TOK" ]; then
      FLASH="ERR:Session security token expired — please retry."
    elif [ "$ACT" = "save" ]; then
      NN=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $2;exit}' "$PO_DB")
      NU=$(urldecode "$(get_field "$BODY" "puk")" | tr -cd 'A-Za-z0-9_-')
      [ -z "$NU" ] && NU=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $3;exit}' "$PO_DB")
      NEM=$(urldecode "$(get_field "$BODY" "pem")" | tr -cd 'A-Za-z0-9@._+-'); [ -z "$NEM" ] && NEM="CLEAR"
      "$ADDON_DIR/cc-notify.sh" save_prof "${AUTH_PID}|${NN}|${NU}||||${NEM}" >/dev/null 2>&1
      FLASH="Notification contact settings saved!"
    elif [ "$ACT" = "clrkey" ]; then
      CN=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $2;exit}' "$PO_DB")
      "$ADDON_DIR/cc-notify.sh" save_prof "${AUTH_PID}|${CN}|CLEAR|" >/dev/null 2>&1
      FLASH="Cleared saved Pushover User Key."
    elif [ "$ACT" = "test_email" ]; then
      EM_CHK=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $8;exit}' "$PO_DB")
      if [ -z "$EM_CHK" ]; then FLASH="ERR:No Email address saved yet."
      elif [ ! -f /jffs/addons/amtm/mail/email.conf ]; then FLASH="ERR:Router amtm Mail is not configured by Admin yet."
      elif "$ADDON_DIR/cc-notify.sh" test_email "$AUTH_PID" >/dev/null 2>&1; then FLASH="Test email sent to ${EM_CHK}!"
      else FLASH="ERR:Failed to send test email."; fi
    elif [ "$ACT" = "test" ]; then
      UK_CHK=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $3;exit}' "$PO_DB")
      if [ -z "$UK_CHK" ]; then FLASH="ERR:No Pushover User Key saved yet."
      elif "$ADDON_DIR/cc-notify.sh" test "$AUTH_PID" >/dev/null 2>&1; then FLASH="Test notification delivered to Pushover!"
      else FLASH="ERR:Pushover rejected test (verify User Key & Admin App Token)."; fi
    elif [ "$ACT" = "chpw" ]; then
      OP=$(urldecode "$(get_field "$BODY" "cpwd")" | tr -d '\r\n|"\\')
      NP=$(urldecode "$(get_field "$BODY" "npwd")" | tr -d '\r\n|"\\')
      CP=$(urldecode "$(get_field "$BODY" "npwd2")" | tr -d '\r\n|"\\')
      AROW=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $0;exit}' "$AUTH_DB")
      CU=$(printf '%s' "$AROW"|cut -d'|' -f2); CURP=$(printf '%s' "$AROW"|cut -d'|' -f3)
      if ! verify_pw_hash "$CURP" "$OP"; then FLASH="Current password/PIN is incorrect."
      elif [ -z "$NP" ]; then FLASH="Enter a valid new password/PIN."
      elif [ "$NP" != "$CP" ]; then FLASH="New passwords do not match."
      elif [ -n "$CU" ]; then set_auth "${AUTH_PID}|${CU}|${NP}" >/dev/null 2>&1; FLASH="Portal password updated!"
      fi
    elif [ "$ACT" = "utog" ]; then
      TW=$(get_field "$BODY" "twol"); TM=$(get_field "$BODY" "tmon")
      EW=$(get_field "$BODY" "ewol"); EM=$(get_field "$BODY" "emon")
      TS=$(get_field "$BODY" "tsys"); NCH=$(get_field "$BODY" "chan" | tr -cd 'a-z'); NTG=""
      [ "$TW" = "1" ] && NTG="wol"; [ "$TM" = "1" ] && NTG="${NTG:+$NTG,}mon"
      [ "$EW" = "1" ] && NTG="${NTG:+$NTG,}em_wol"; [ "$EM" = "1" ] && NTG="${NTG:+$NTG,}em_mon"
      [ "$TS" = "1" ] && NTG="${NTG:+$NTG,}sys"
      "$ADDON_DIR/cc-notify.sh" set_utog "${AUTH_PID}|${NTG:-none}|${NCH:-po}" >/dev/null 2>&1; FLASH="Notification preferences updated!"
    elif [ "$ACT" = "req_time" ]; then
      PPR=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $5;exit}' "$PO_DB"); PTSM=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $10;exit}' "$PO_DB")
      RM=$(urldecode "$(get_field "$BODY" "mac")" | tr -cd '0-9A-Fa-f:' | tr 'a-f' 'A-F')
      RMINS=$(get_field "$BODY" "mins" | tr -cd '0-9'); case "$RMINS" in 15|30|60|120) ;; *) RMINS="15" ;; esac
      case ",$PPR," in *,req,*) case ",${PTSM:-$PPR}," in *,ts,*|*,"$RM",*|*,"$RM",*)
        mkdir -p /tmp/cc_ts_req_cd; RF="/tmp/cc_ts_req_cd/$(printf '%s' "$RM"|tr -d :)"; LREQ=$(cat "$RF" 2>/dev/null || echo 0)
        if [ $((NOW - LREQ)) -lt 600 ]; then FLASH="ERR:Request already sent recently — please wait 10 minutes."
        else
          echo "$NOW" > "$RF"; P_WHO=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $2;exit}' "$PO_DB")
          D_INF=$(cc_lookup_dev "$RM"); D_NM="${D_INF%%|*}" ; RTR_R=$(cc_router_name)
          "$ADDON_DIR/cc-notify.sh" req_time "[${RTR_R}] ⏰ Time Request (+${RMINS}m)" "$(printf '• Requested By: %s\n• Device: %s (%s)\n• Requested Duration: +%s minutes\n• Approve in ccMerlin -> Time Scheduling -> Grant Time' "${P_WHO:-Portal User}" "${D_NM:-$RM}" "$RM" "$RMINS")" >/dev/null 2>&1 &
          FLASH="Time extension request (+${RMINS} min) sent to Admin!"
        fi ;; *) FLASH="ERR:Unauthorized device." ;; esac ;; *) FLASH="ERR:Time requests not enabled by Admin." ;; esac
    elif [ "$ACT" = "wake" ]; then
      PPR=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $5;exit}' "$PO_DB"); PMC=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $6;exit}' "$PO_DB")
      WM=$(urldecode "$(get_field "$BODY" "mac")" | tr -cd '0-9A-Fa-f:' | tr 'a-f' 'A-F')
      case ",$PPR," in *,wake,*) case ",$PMC," in *,"$WM",*) P_WHO=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $2;exit}' "$PO_DB"); "$ADDON_DIR/cc-vpn_wol.sh" portal_wake "$WM" "${P_WHO:-Portal User}" >/dev/null 2>&1 & FLASH="Magic packet sent to ${WM}!";; *) FLASH="Unauthorized MAC.";; esac ;; *) FLASH="Wake action not enabled by Admin.";; esac
    fi
  fi
  if [ "$METH" = "POST" ] && [ -n "$AUTH_PID" ] && [ "$ACT" != "logout" ]; then
    [ -n "$FLASH" ] && printf '%s|%s' "$ACT" "$FLASH" > "$SESS_DIR/${SID:-$NS}.fl"
    printf 'HTTP/1.1 303 See Other\r\nLocation: /\r\n'
    [ -n "$SET_CK" ] && printf '%s\n' "$SET_CK"
    printf 'Connection: close\r\n\r\n'; exit 0
  fi
  if [ -n "$SID" ] && [ -f "$SESS_DIR/${SID}.fl" ]; then
    FLASH=$(cat "$SESS_DIR/${SID}.fl" 2>/dev/null); rm -f "$SESS_DIR/${SID}.fl"
  fi
  "$ADDON_DIR/cc-portal-render.sh" "$AUTH_PID" "$FLASH" "$SET_CK" "$CSRF_TOK"
}
case "$1" in
  start) start_daemon ;;
  stop) stop_daemon ;;
  pause) touch "$ADDON_DIR/cc_portal_paused"; stop_daemon; "$ADDON_DIR/cc-notify.sh" "Portal watchdog paused" >/dev/null 2>&1 ;;
  watchdog) [ -f "$ADDON_DIR/cc_portal_paused" ] && exit 0; { [ "$PORTAL_ENABLED" = "1" ] || [ "$MOD_PORTAL_TAB" = "1" ]; } && { { ps w | grep -q "[s]ocat.*:${PORTAL_PORT}," && fw_apply || start_daemon; }; } || stop_daemon ;;
  toggle)
    EN=$(printf '%s' "$2"|cut -d'|' -f1); PT=$(printf '%s' "$2"|cut -d'|' -f2|tr -cd '0-9')
    [ "$EN" = "1" ] && PORTAL_ENABLED="1" || PORTAL_ENABLED="0"
    [ -n "$PT" ] && [ "$PT" -ge 1024 ] && [ "$PT" -le 65535 ] && PORTAL_PORT="$PT"
    set_cfg PORTAL_ENABLED "$PORTAL_ENABLED"; set_cfg PORTAL_PORT "$PORTAL_PORT"
    start_daemon ;;
  set_auth) set_auth "$2" ;;
  set_gwifi)
    GW=$(printf '%s' "$2" | cut -d'|' -f1 | tr -cd '01'); [ "$GW" = "1" ] || GW="0"
    GID=$(printf '%s' "$2" | cut -d'|' -f2 | tr -cd 'A-Za-z0-9._,-')
    set_cfg PORTAL_GUEST_WIFI "$GW"
    set_cfg PORTAL_GWIFI_ID "$GID"
    "$ADDON_DIR/cc-notify.sh" "Portal Guest Wi-Fi updated" >/dev/null 2>&1 ;;
  set_ptl_en)
    PID=$(printf '%s' "$2" | cut -d'|' -f1 | tr -cd 'a-z0-9_')
    PEN=$(printf '%s' "$2" | cut -d'|' -f2 | tr -cd '01'); [ "$PEN" = "0" ] || PEN="1"
    [ -f "$AUTH_DB" ] && awk -F'|' -v OFS='|' -v id="$PID" -v pe="$PEN" '$1==id{print $1,$2,$3,pe;next} NF>0{print}' "$AUTH_DB" > "${AUTH_DB}.tmp.$$" && mv -f "${AUTH_DB}.tmp.$$" "$AUTH_DB" && chmod 600 "$AUTH_DB"
    [ "$PEN" = "0" ] && grep -l "^${PID}|" "$SESS_DIR"/* 2>/dev/null | xargs -r rm -f
    "$ADDON_DIR/cc-notify.sh" "Portal access updated" >/dev/null 2>&1 ;;
  serve) serve_http ;;
esac
