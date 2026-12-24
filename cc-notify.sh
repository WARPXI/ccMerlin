#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
. "$ADDON_DIR/cc-lib.sh"
PO_CONF="$ADDON_DIR/cc_pushover.conf"; PO_DB="$ADDON_DIR/cc_pushover_profiles.db"
AUTH_DB="$ADDON_DIR/cc_portal_auth.db"; OUT_JSON="/www/user/cc_notify.json"
[ -f "$PO_CONF" ] && . "$PO_CONF"
PO_SYS_ALERTS="${PO_SYS_ALERTS:-1}"; PO_TS_BYPASS="${PO_TS_BYPASS:-1}"; PO_REQ_TIME="${PO_REQ_TIME:-1}"
[ -f "$PO_DB" ] || { : > "$PO_DB"; chmod 600 "$PO_DB"; }

json_esc() { cc_json_esc "$1"; }
get_def_tok() { T=$(awk -F'|' '$4!=""{print $4;exit}' "$PO_DB" 2>/dev/null); printf '%s' "${T:-$PO_APP_TOKEN}"; }
clean_macs() { cc_clean_macs "$1"; }
send_email_one() { cc_send_email_plain "$1" "$2" "$3"; }
send_one() {
  [ -n "$1" ] && [ -n "$2" ] || return 1
  EP="https://api.""pushover.net""/1/messages.json"
  /usr/sbin/curl -fsS --connect-timeout 6 --max-time 12 --form-string "token=$1" \
    --form-string "user=$2" --form-string "title=$3" --form-string "message=$4" \
    --form-string "priority=${5:-0}" "$EP" >/dev/null 2>&1
}
write_json() {
  MOD_PUSHOVER="0"; MOD_PORTAL_TAB="0"; PORTAL_ENABLED="0"; PORTAL_PORT="8099"; PORTAL_GUEST_WIFI="0"; PORTAL_GWIFI_ID=""
  [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"
  FW_OK="false"; iptables -S CC_PORTAL 2>/dev/null | grep -q ACCEPT && FW_OK="true"
  LG_CNT=$(awk -F'|' 'NF>=3{c++} END{print c+0}' "$AUTH_DB" 2>/dev/null)
  MSG="${1:-Ready}"; DEF_TK=$(get_def_tok); PJ=""; F=1
  while IFS='|' read -r PID PNM PUK PTK PPR PMC PUT PEM PCH PTSM; do
    [ -z "$PID" ] && continue
    RDY="false"; [ -n "$PUK" ] && [ -n "${PTK:-$DEF_TK}" ] && RDY="true"
    AROW=$(awk -F'|' -v id="$PID" '$1==id{print $0;exit}' "$AUTH_DB" 2>/dev/null)
    PU=$(printf '%s' "$AROW"|cut -d'|' -f2); PP=$(printf '%s' "$AROW"|cut -d'|' -f3); PE=$(printf '%s' "$AROW"|cut -d'|' -f4)
    [ "$F" -eq 0 ] && PJ="${PJ},"; F=0; [ -z "$PCH" ] && PCH="po"
    PJ="${PJ}{\"id\":\"$(json_esc "$PID")\",\"name\":\"$(json_esc "$PNM")\",\"ready\":${RDY},\"has_ukey\":$([ -n "$PUK" ] && echo true || echo false),\"has_atok\":$([ -n "${PTK:-$DEF_TK}" ] && echo true || echo false),\"email\":\"$(json_esc "$PEM")\",\"chan\":\"$(json_esc "$PCH")\",\"puser\":\"$(json_esc "$PU")\",\"has_pass\":$([ -n "$PP" ] && echo true || echo false),\"pen\":$([ "$PE" = "0" ] && echo false || echo true),\"perms\":\"$(json_esc "$PPR")\",\"macs\":\"$(json_esc "$PMC")\",\"tsmacs\":\"$(json_esc "$PTSM")\",\"utog\":\"$(json_esc "$PUT")\"}"
  done < "$PO_DB"
  PTL_PAUSED="false"; [ -f "$ADDON_DIR/cc_portal_paused" ] && PTL_PAUSED="true"
  PTL_RUN="false"; ps w | grep -q "[s]ocat.*:${PORTAL_PORT:-8099}," && PTL_RUN="true"
  LAN_IP=$(nvram get lan_ipaddr 2>/dev/null); CM_AV="false"
  for _cf in /jffs/addons/connmon.d/config /jffs/scripts/wicens.cfg; do [ -f "$_cf" ] && CM_AV="true"; done
  GWL=$(cc_discover_wifi_ssids)
  PO_RDY="false"; _A1=$(awk -F"|" 'NR==1{print $3}' "$PO_DB" 2>/dev/null); [ "$MOD_PUSHOVER" = "1" ] && [ -n "$_A1" ] && [ -n "$DEF_TK" ] && PO_RDY="true"
  printf '{"mod_po":%s,"po_ready":%s,"ptl_fw":%s,"ptl_logins":%s,"profiles":[%s],"portal_en":%s,"portal_paused":%s,"portal_gwifi":%s,"portal_gwifi_id":"%s","gwifi_list":[%s],"portal_run":%s,"portal_port":%s,"lan_ip":"%s","sys_alerts":%s,"ts_bypass":%s,"req_time":%s,"cm_avail":%s,"msg":"%s","updated":"%s"}\n' \
    "$([ "$MOD_PUSHOVER" = "1" ] && echo true || echo false)" "$PO_RDY" "$FW_OK" "${LG_CNT:-0}" "$PJ" "$([ "$PORTAL_ENABLED" = "1" ] && echo true || echo false)" "$PTL_PAUSED" "$([ "$PORTAL_GUEST_WIFI" = "1" ] && echo true || echo false)" "$(json_esc "$PORTAL_GWIFI_ID")" "$GWL" "$([ "$PTL_RUN" = "true" ] && echo true || echo false)" "${PORTAL_PORT:-8099}" "$(json_esc "${LAN_IP:-192.168.50.1}")" \
    "$([ "$PO_SYS_ALERTS" = "1" ] && echo true || echo false)" "$([ "$PO_TS_BYPASS" = "1" ] && echo true || echo false)" "$([ "$PO_REQ_TIME" = "1" ] && echo true || echo false)" "$CM_AV" "$(json_esc "$MSG")" "$(date '+%b %d, %Y %I:%M:%S %p')" > "${OUT_JSON}.tmp.$$"
  mv -f "${OUT_JSON}.tmp.$$" "$OUT_JSON" && chmod 644 "$OUT_JSON"
}
dispatch_event() {
  MOD_PUSHOVER="0"; MOD_PORTAL_TAB="0"; MOD_EMAIL_TAB="0"
  [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"
  KIND="$1"; EMAC=$(printf '%s' "$2"|tr 'a-f' 'A-F'); EX_TGTS="$3"
  TIT="$4"; MSG="$5"; PRIO="${6:-0}"; FORCE_CH="${7:-}"
  if [ "$FORCE_CH" = "em" ] && { [ "$MOD_EMAIL_TAB" = "1" ] || [ -f /jffs/addons/amtm/mail/email.conf ]; }; then
    case ",$EX_TGTS," in *,admin,*|*,all,*|*,ALL,*) [ -f /jffs/addons/amtm/mail/email.conf ] && { . /jffs/addons/amtm/mail/email.conf; [ -n "$TO_ADDRESS" ] && send_email_one "$TO_ADDRESS" "$TIT" "$MSG"; } ;; esac
  fi
  [ "$MOD_PUSHOVER" = "1" ] || [ "$MOD_PORTAL_TAB" = "1" ] || [ "$FORCE_CH" = "em" ] || return 0
  DEF_TK=$(get_def_tok); SENT_U="|"; SENT_E="|"; FIRST_ID=$(awk -F'|' 'NF>=2{print $1;exit}' "$PO_DB")
  while IFS='|' read -r PID PNM PUK PTK PPR PMC PUT PEM PCH PTSM; do
    [ -z "$PID" ] && continue
    [ -z "$PPR" ] && PPR="wol,mon"; [ -z "$PUT" ] && PUT="wol,mon,em_wol,em_mon"
    MATCH=0; IS_ADM=0
    { [ "$PID" = "$FIRST_ID" ] || case ",$PPR," in *,admin,*) true ;; *) false ;; esac; } && IS_ADM=1
    case ",$EX_TGTS," in *,all,*|*,ALL,*) MATCH=1 ;; *,admin,*) [ "$IS_ADM" = "1" ] && MATCH=1 ;; *,"$PID",*) MATCH=1 ;; esac
    [ -n "$EMAC" ] && case ",$PMC," in *,"$EMAC",*) MATCH=1 ;; esac
    [ "$MATCH" = "1" ] || continue
    if [ "$IS_ADM" != "1" ] && [ "$KIND" != "raw" ]; then
      case ",$PPR," in *,"$KIND",*) ;; *) continue ;; esac
      case ",$PUT," in *,"$KIND",*) ;; *) continue ;; esac
    fi
    [ -z "$PCH" ] && PCH="po"
    DO_PO=0; DO_EM=0
    if [ "$FORCE_CH" = "po" ]; then DO_PO=1
    elif [ "$FORCE_CH" = "em" ]; then DO_EM=1
    else
      { [ "$PCH" = "po" ] || [ "$PCH" = "both" ] || [ "$IS_ADM" = "1" ]; } && DO_PO=1
      { [ "$PCH" = "email" ] || [ "$PCH" = "both" ]; } && DO_EM=1
    fi
    if [ "$DO_PO" = "1" ] && [ "$MOD_PUSHOVER" = "1" ] && [ -n "$PUK" ]; then
      case "$SENT_U" in *"|${PUK}|"*) ;; *) SENT_U="${SENT_U}${PUK}|"; ETK="${PTK:-$DEF_TK}"; [ -n "$ETK" ] && send_one "$ETK" "$PUK" "$TIT" "$MSG" "$PRIO" & ;; esac
    fi
    if [ "$DO_EM" = "1" ] && [ -n "$PEM" ]; then
      case "$SENT_E" in *"|${PEM}|"*) ;; *) SENT_E="${SENT_E}${PEM}|"; send_email_one "$PEM" "$TIT" "$MSG" ;; esac
    fi
  done < "$PO_DB"
}
save_conf() { printf 'PO_SYS_ALERTS="%s"\nPO_TS_BYPASS="%s"\nPO_REQ_TIME="%s"\nPO_APP_TOKEN="%s"\n' "$PO_SYS_ALERTS" "$PO_TS_BYPASS" "$PO_REQ_TIME" "$PO_APP_TOKEN" > "$PO_CONF"; chmod 600 "$PO_CONF"; }
case "$1" in
  push) dispatch_event "raw" "" "$2" "$3" "$4" "$5" ;;
  event) dispatch_event "$2" "$3" "$4" "$5" "$6" "$7" "" ;;
  event_po) dispatch_event "$2" "$3" "$4" "$5" "$6" "$7" "po" ;;
  event_em) dispatch_event "$2" "$3" "$4" "$5" "$6" "$7" "em" ;;
  sys) [ "$PO_SYS_ALERTS" = "1" ] && dispatch_event "raw" "" "admin" "$2" "$3" "${4:-1}" || dispatch_event "sys" "" "all" "$2" "$3" "${4:-1}" ;;
  ts_bypass) dispatch_event "raw" "$2" "${3:-admin}" "$4" "$5" "1" ;;
  req_time) [ "$PO_REQ_TIME" = "1" ] && dispatch_event "raw" "" "admin" "$2" "$3" "1" ;;
  set_flags)
    SA=$(printf '%s' "$2"|cut -d'|' -f1); RT=$(printf '%s' "$2"|cut -d'|' -f2)
    [ "$SA" = "0" ] && PO_SYS_ALERTS="0" || PO_SYS_ALERTS="1"; [ "$RT" = "0" ] && PO_REQ_TIME="0" || PO_REQ_TIME="1"
    save_conf; write_json "Preferences saved" ;;
  save_prof)
    PID=$(printf '%s' "$2"|cut -d'|' -f1|tr -cd 'a-z0-9_'); [ -z "$PID" ] && PID="p$(date +%s)"
    PNM=$(printf '%s' "$2"|cut -d'|' -f2|tr -cd "A-Za-z0-9 ._'()-"); [ -z "$PNM" ] && PNM="Phone"
    PUK=$(printf '%s' "$2"|cut -d'|' -f3|tr -cd 'A-Za-z0-9_-'); PTK=$(printf '%s' "$2"|cut -d'|' -f4|tr -cd 'A-Za-z0-9_-')
    PPR=$(printf '%s' "$2"|cut -d'|' -f5|tr -cd 'a-z,_'); PMC=$(clean_macs "$(printf '%s' "$2"|cut -d'|' -f6)")
    PEM=$(printf '%s' "$2"|cut -d'|' -f7|tr -cd 'A-Za-z0-9@._+-')
    PTSM=$(clean_macs "$(printf '%s' "$2"|cut -d'|' -f8)")
    OLD=$(awk -F'|' -v id="$PID" '$1==id{print $0;exit}' "$PO_DB")
    [ -z "$PUK" ] && PUK=$(printf '%s' "$OLD"|cut -d'|' -f3); [ -z "$PTK" ] && PTK=$(printf '%s' "$OLD"|cut -d'|' -f4)
    [ "$PUK" = "CLEAR" ] && PUK=""
    [ -z "$PPR" ] && PPR=$(printf '%s' "$OLD"|cut -d'|' -f5); [ -z "$PPR" ] && PPR="wol,mon"; [ "$PPR" = "none" ] && PPR=""
    [ "$(printf '%s' "$2"|awk -F'|' '{print NF}')" -lt 6 ] && PMC=$(printf '%s' "$OLD"|cut -d'|' -f6)
    PUT=$(printf '%s' "$OLD"|cut -d'|' -f7); [ -z "$PUT" ] && PUT="wol,mon"
    [ -z "$PEM" ] && [ "$(printf '%s' "$2"|awk -F'|' '{print NF}')" -lt 7 ] && PEM=$(printf '%s' "$OLD"|cut -d'|' -f8)
    [ "$PEM" = "CLEAR" ] && PEM=""
    PCH=$(printf '%s' "$OLD"|cut -d'|' -f9); [ -z "$PCH" ] && PCH="po"
    [ "$(printf '%s' "$2"|awk -F'|' '{print NF}')" -lt 8 ] && PTSM=$(printf '%s' "$OLD"|cut -d'|' -f10)
    [ "$PTSM" = "CLEAR" ] && PTSM=""
    [ -n "$PTK" ] && [ -z "$PO_APP_TOKEN" ] && { PO_APP_TOKEN="$PTK"; save_conf; }
    awk -F'|' -v OFS='|' -v id="$PID" -v nm="$PNM" -v uk="$PUK" -v tk="$PTK" -v pr="$PPR" -v mc="$PMC" -v ut="$PUT" -v em="$PEM" -v ch="$PCH" -v tm="$PTSM" '$1==id{print id,nm,uk,tk,pr,mc,ut,em,ch,tm;f=1;next} NF>0{print} END{if(!f)print id,nm,uk,tk,pr,mc,ut,em,ch,tm}' "$PO_DB" > "${PO_DB}.tmp.$$" && mv -f "${PO_DB}.tmp.$$" "$PO_DB" && chmod 600 "$PO_DB"
    write_json "Saved profile: ${PNM}" ;;
  set_tsmac)
    DM=$(printf '%s' "$2"|cut -d'|' -f1|tr 'a-f' 'A-F'); TG=$(printf '%s' "$2"|cut -d'|' -f2|tr -cd 'a-z0-9_')
    awk -F'|' -v OFS='|' -v m="$DM" -v tg="$TG" 'NR==1{print;next} NF>0{n=split($10,a,",");out="";for(i=1;i<=n;i++)if(a[i]!=""&&toupper(a[i])!=m)out=(out?out",":"")a[i];if(tg=="all"||$1==tg)out=(out?out",":"")m;$10=out;print}' "$PO_DB" > "${PO_DB}.tmp.$$" && mv -f "${PO_DB}.tmp.$$" "$PO_DB" && chmod 600 "$PO_DB"
    write_json "Updated Time Scheduling portal assignment" ;;
  set_utog)
    PID=$(printf '%s' "$2"|cut -d'|' -f1|tr -cd 'a-z0-9_'); NUT=$(printf '%s' "$2"|cut -d'|' -f2|tr -cd 'a-z,_'); [ -z "$NUT" ] && NUT="none"
    NCH=$(printf '%s' "$2"|cut -d'|' -f3|tr -cd 'a-z'); [ -z "$NCH" ] && NCH="po"
    awk -F'|' -v OFS='|' -v id="$PID" -v ut="$NUT" -v ch="$NCH" '$1==id{$7=ut;$9=ch} NF>0{print}' "$PO_DB" > "${PO_DB}.tmp.$$" && mv -f "${PO_DB}.tmp.$$" "$PO_DB" && chmod 600 "$PO_DB" ;;
  del_prof)
    DID=$(printf '%s' "$2"|tr -cd 'a-z0-9_'); awk -F'|' -v id="$DID" '$1!=id && NF>0' "$PO_DB" > "${PO_DB}.tmp.$$" && mv -f "${PO_DB}.tmp.$$" "$PO_DB"; chmod 600 "$PO_DB"
    [ -f "$AUTH_DB" ] && { awk -F'|' -v id="$DID" '$1!=id && NF>0' "$AUTH_DB" > "/tmp/pa.$$" && mv -f "/tmp/pa.$$" "$AUTH_DB"; chmod 600 "$AUTH_DB"; }
    grep -l "^${DID}|" /tmp/cc_portal_sess/* 2>/dev/null | xargs -r rm -f
    [ ! -s "$PO_DB" ] && { PO_APP_TOKEN=""; save_conf; }; write_json "Removed profile" ;;
  test_email)
    TID=$(printf '%s' "$2"|tr -cd 'a-z0-9_'); ROW=$(awk -F'|' -v id="$TID" '$1==id{print $0;exit}' "$PO_DB")
    PNM=$(printf '%s' "$ROW"|cut -d'|' -f2); PEM=$(printf '%s' "$ROW"|cut -d'|' -f8)
    RTR=$(nvram get odmpid 2>/dev/null); [ -z "$RTR" ] && RTR=$(nvram get productid 2>/dev/null)
    [ -n "$PEM" ] && [ -f /jffs/addons/amtm/mail/email.conf ] || exit 1
    send_email_one "$PEM" "[${RTR:-ccMerlin}] Email Test (${PNM})" "Profile '${PNM}' email alerts are connected to ccMerlin!"
    exit 0 ;;
  test)
    TID=$(printf '%s' "$2"|tr -cd 'a-z0-9_'); DEF_TK=$(get_def_tok); ROW=$(awk -F'|' -v id="$TID" '$1==id{print $0;exit}' "$PO_DB")
    PNM=$(printf '%s' "$ROW"|cut -d'|' -f2); PUK=$(printf '%s' "$ROW"|cut -d'|' -f3); PTK=$(printf '%s' "$ROW"|cut -d'|' -f4)
    RTR=$(nvram get odmpid 2>/dev/null); [ -z "$RTR" ] && RTR=$(nvram get productid 2>/dev/null)
    if send_one "${PTK:-$DEF_TK}" "$PUK" "[${RTR:-ccMerlin}] Test (${PNM})" "Pushover profile '${PNM}' is connected to ccMerlin!" "0"; then
      write_json "Test push sent to ${PNM}!"; exit 0
    else
      write_json "Test failed for ${PNM} - check User Key & App Token"; exit 1
    fi ;;
  import_cm)
    TK=""; UK=""; for _cf in /jffs/addons/connmon.d/config /jffs/scripts/wicens.cfg; do [ -f "$_cf" ] || continue; [ -z "$TK" ] && TK=$(awk -F= 'toupper($1)~/TOKEN|API/{gsub(/["'\'' \r]/,"",$2);if(length($2)>=20)print $2}' "$_cf"|head -n1); [ -z "$UK" ] && UK=$(awk -F= 'toupper($1)~/USER/{gsub(/["'\'' \r]/,"",$2);if(length($2)>=20)print $2}' "$_cf"|head -n1); done
    if [ -n "$TK" ] || [ -n "$UK" ]; then PO_APP_TOKEN="$TK"; save_conf; "$0" save_prof "p1|Imported Profile|${UK}|${TK}|wol,mon|" >/dev/null 2>&1; write_json "Imported keys"; else write_json "No keys found"; fi ;;
  *) write_json "$1" ;;
esac
