#!/bin/sh
# ccMerlin Master Shared Helper Library
CC_DIR="/jffs/addons/command-center"
CC_CONF="$CC_DIR/cc.conf"

cc_json_esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\t\r\n' '   '; }
cc_json_esc_ml() { printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g' | awk '{printf "%s%s", (NR>1?"\\n":""), $0}'; }
cc_html_esc() { printf '%s' "$1" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/\"/\&quot;/g; s/'/\&#39;/g"; }
cc_clean_macs() {
  printf '%s' "$1" | tr 'a-f; ' 'A-F,,' | tr ',' '\n' | \
    awk '/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/ && !s[$0]++{o=(o?o",":"")$0} END{printf "%s",o}'
}
cc_urldecode() {
  printf '%b' "$(printf '%s' "$1" | sed 's/+/ /g; s/%\([0-9A-Fa-f][0-9A-Fa-f]\)/\\x\1/g')" 2>/dev/null
}
cc_router_name() {
  _rn=$(nvram get odmpid 2>/dev/null); [ -z "$_rn" ] && _rn=$(nvram get productid 2>/dev/null)
  printf '%s' "${_rn:-AsusRouter}"
}
cc_discover_ip_by_mac() {
  _dm=$(printf '%s' "$1" | tr 'a-f' 'A-F'); [ -z "$_dm" ] && return
  _dip=$(awk -v m="$_dm" 'toupper($2)==m && $3 ~ /^[0-9]+\./ {print $3; exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
  [ -z "$_dip" ] && _dip=$(ip neigh show 2>/dev/null | awk -v m="$_dm" '$5 ~ /:/ && toupper($5)==m && $1 ~ /^[0-9]+\./ {print $1; exit}')
  [ -z "$_dip" ] && _dip=$(nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' -v m="$_dm" 'toupper($1)==m && $2 ~ /^[0-9]+\./ {print $2; exit}')
  printf '%s' "$_dip"
}
cc_lookup_dev() {
  _m=$(printf '%s' "$1" | tr 'a-f' 'A-F'); _n=""; _ip=""; _on="0"
  if [ -s /www/user/command_center_data.json ]; then
    _r=$(tr '{' '\n' < /www/user/command_center_data.json | grep -i "\"mac\":\"$_m\"" | head -n1)
    [ -n "$_r" ] && { _on="1"; _n=$(printf '%s' "$_r"|sed -n 's/.*"name":"\([^"]*\)".*/\1/p'); _ip=$(printf '%s' "$_r"|sed -n 's/.*"ip":"\([^"]*\)".*/\1/p'); }
  fi
  [ -z "$_n" ] && [ -s "$CC_DIR/cc_vpn_wol_devices.db" ] && _n=$(awk -F'|' -v m="$_m" 'toupper($1)==m && $3!=""{print $3;exit}' "$CC_DIR/cc_vpn_wol_devices.db")
  [ -z "$_ip" ] && [ -s "$CC_DIR/cc_vpn_wol_devices.db" ] && _ip=$(awk -F'|' -v m="$_m" 'toupper($1)==m && $2!=""{print $2;exit}' "$CC_DIR/cc_vpn_wol_devices.db")
  [ -z "$_n" ] && [ -s "$CC_DIR/device_overrides.db" ] && _n=$(awk -F'|' -v m="$_m" 'toupper($1)==m && $2!=""{print $2;exit}' "$CC_DIR/device_overrides.db")
  [ -z "$_ip" ] && _ip=$(cc_discover_ip_by_mac "$_m")
  [ -n "$_ip" ] && cc_is_ip_online "$_ip" && _on="1"
  printf '%s|%s|%s' "${_n:-Unknown Device}" "$_ip" "$_on"
}
cc_discover_wifi_ssids() {
  _seen="|"; _f=1
  for _k in wl0 wl1 wl2 wl3; do
    _s=$(nvram get "${_k}_ssid" 2>/dev/null); [ -n "$_s" ] || continue
    [ "$(nvram get "${_k}_bss_enabled" 2>/dev/null)" = "0" ] && continue
    case "$_seen" in *"|${_s}|"*) continue ;; esac; _seen="${_seen}${_s}|"
    [ "$_f" -eq 0 ] && printf ','; _f=0
    printf '{"id":"%s","ssid":"%s","guest":false}' "$_k" "$(cc_json_esc "$_s")"
  done
  _gk="apg1 apg2 apg3 apg4 apg5 apg6 apg7 apg8"; [ -z "$(nvram get apg1_ssid 2>/dev/null)" ] && _gk="wl0.1 wl0.2 wl0.3 wl1.1 wl1.2 wl1.3 wl2.1 wl2.2 wl2.3"
  for _k in $_gk; do
    _s=$(nvram get "${_k}_ssid" 2>/dev/null); _e=$(nvram get "${_k}_bss_enabled" 2>/dev/null); [ -z "$_e" ] && _e=$(nvram get "${_k}_enable" 2>/dev/null)
    [ -n "$_s" ] && [ "$_e" = "1" ] || continue
    case "$_seen" in *"|${_s}|"*) continue ;; esac; _seen="${_seen}${_s}|"
    [ "$_f" -eq 0 ] && printf ','; _f=0
    printf '{"id":"%s","ssid":"%s","guest":true}' "$_k" "$(cc_json_esc "$_s")"
  done
  [ -f "$CC_CONF" ] && . "$CC_CONF"; [ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
  _sk="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"; _su="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"; _sp="${SEC_PORT:-22}"
  if [ -n "$SAT_IPS" ] && [ -f "$_sk" ]; then
    for _sip in $SAT_IPS; do
      _apw=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout 3 dbclient -i "$_sk" -y -p "$_sp" "${_su:+$_su@}${_sip}" '[ "$(nvram get re_mode 2>/dev/null)" = "1" ] && exit 0; SWM=$(nvram get sw_mode 2>/dev/null); [ "$SWM" = "2" ] || [ "$SWM" = "3" ] || exit 0; NM=$(nvram get odmpid 2>/dev/null); [ -z "$NM" ] && NM=$(nvram get productid 2>/dev/null); for k in wl0 wl1 wl2 wl3 wl0.1 wl0.2 wl1.1 wl1.2 wl2.1 wl2.2; do s=$(nvram get "${k}_ssid" 2>/dev/null); [ -n "$s" ] || continue; [ "$(nvram get "${k}_bss_enabled" 2>/dev/null)" = "0" ] && continue; printf "%s|%s|%s\n" "${NM:-AP}" "$k" "$s"; done' </dev/null 2>/dev/null)
      _oi="$IFS"; IFS='
'; for _al in $_apw; do
        [ -z "$_al" ] && continue; _an=$(printf '%s' "$_al"|cut -d'|' -f1); _ak=$(printf '%s' "$_al"|cut -d'|' -f2); _as=$(printf '%s' "$_al"|cut -d'|' -f3)
        case "$_seen" in *"|${_as}|"*) continue ;; esac; _seen="${_seen}${_as}|"; _ig=false; case "$_ak" in *.*) _ig=true ;; esac
        [ "$_f" -eq 0 ] && printf ','; _f=0
        printf '{"id":"%s:%s","ssid":"%s","guest":%s,"node":"%s"}' "$_sip" "$_ak" "$(cc_json_esc "$_as")" "$_ig" "$(cc_json_esc "$_an")"
      done; IFS="$_oi"
    done
  fi
}
cc_send_email_plain() {
  _eto="$1"; _esub="$2"; _ebod="$3"; _ecf="/jffs/addons/amtm/mail/email.conf"
  [ -n "$_eto" ] && [ -f "$_ecf" ] || return 1
  ( . "$_ecf"; [ -n "$SMTP" ] && [ -n "$FROM_ADDRESS" ] || exit 1
    [ -z "$PASS" ] && [ -f /jffs/addons/amtm/mail/emailpw.enc ] && PASS=$(/usr/sbin/openssl aes-256-cbc $emailPwEnc -d -in /jffs/addons/amtm/mail/emailpw.enc -pass pass:ditbabot,isoi 2>/dev/null)
    _tm="/tmp/cc_pum_$$.eml"; _sb=$(printf '%s' "$_esub" | base64 | tr -d '\r\n')
    printf 'From: "ccMerlin" <%s>\r\nTo: <%s>\r\nSubject: =?UTF-8?B?%s?=\r\nContent-Type: text/plain; charset="UTF-8"\r\n\r\n%s\r\n' "$FROM_ADDRESS" "$_eto" "$_sb" "$_ebod" > "$_tm"
    /usr/sbin/curl -fsS --connect-timeout 10 --max-time 20 --url "$PROTOCOL://$SMTP:$PORT" --mail-from "$FROM_ADDRESS" --mail-rcpt "$_eto" --upload-file "$_tm" --ssl-reqd --crlf --user "$USERNAME:$PASS" $SSL_FLAG >/dev/null 2>&1; rm -f "$_tm" ) &
}
cc_lock_fd() {
  exec 9>"/tmp/cc_${1}.fd"
  flock -n 9
}
cc_atomic_write() {
  _dst="$1"; _mode="${2:-644}"; _tmp="${_dst}.tmp.$$"
  cat > "$_tmp" && mv -f "$_tmp" "$_dst" && chmod "$_mode" "$_dst"
}
cc_is_ip_online() {
  _tip="$1"; [ -n "$_tip" ] || return 1
  ping -c 1 -W 1 "$_tip" >/dev/null 2>&1 && return 0
  ip neigh show "$_tip" 2>/dev/null | grep -qE 'REACHABLE|DELAY|PROBE' && return 0
  return 1
}
cc_ssh_node() {
  _nip="$1"; _nto="${2:-5}"; _ncmd="$3"
  [ -f "$CC_CONF" ] && . "$CC_CONF"
  _sk="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
  _su="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
  _sp="${SEC_PORT:-22}"
  [ -n "$_nip" ] && [ -f "$_sk" ] || return 1
  HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout "$_nto" dbclient -i "$_sk" -y -p "$_sp" "${_su:+$_su@}${_nip}" "$_ncmd" </dev/null 2>/dev/null
}
cc_b64_encode() {
  if [ -x /usr/sbin/openssl ]; then
    if [ -n "$1" ]; then /usr/sbin/openssl enc -base64 -A -in "$1" 2>/dev/null | tr -d '\r\n '; else /usr/sbin/openssl enc -base64 -A 2>/dev/null | tr -d '\r\n '; fi
  elif command -v base64 >/dev/null 2>&1; then
    if [ -n "$1" ]; then base64 "$1" 2>/dev/null | tr -d '\r\n '; else base64 2>/dev/null | tr -d '\r\n '; fi
  elif command -v jq >/dev/null 2>&1; then
    if [ -n "$1" ]; then jq -Rsr '@base64' < "$1" 2>/dev/null; else jq -Rsr '@base64' 2>/dev/null; fi
  else return 1; fi
}
cc_b64_mime() {
  if [ -x /usr/sbin/openssl ]; then /usr/sbin/openssl enc -base64 -in "$1" 2>/dev/null
  elif command -v base64 >/dev/null 2>&1; then base64 "$1" 2>/dev/null
  else cc_b64_encode "$1"; fi
}
