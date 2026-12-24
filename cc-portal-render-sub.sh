#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"; DEV_DB="$ADDON_DIR/cc_vpn_wol_devices.db"
. "$ADDON_DIR/cc-lib.sh"
AUTH_PID="$1"; PPR="$2"; PMC="$3"; PUT="$4"; PUK="$5"; PEM="$6"; PCH="${7:-po}"; PTSM="$8"; FL_ACT="$9"; FL_TXT="${10}"; CSRF_TOK="${11}"
pill_for() { [ "$FL_ACT" = "$1" ] && [ -n "$FL_TXT" ] || return 0; _c="pill-msg"; _t="$FL_TXT"; case "$_t" in ERR:*) _c="pill-msg pill-err"; _t="${_t#ERR:}" ;; esac; tag "[span class=\"${_c} fl-pill\"]$(esc "$_t")[/span]"; }
PORTAL_GUEST_WIFI="0"; PORTAL_GWIFI_ID=""; [ -f "$ADDON_DIR/cc.conf" ] && . "$ADDON_DIR/cc.conf"
DIS_K=""; [ -z "$PUK" ] && DIS_K=" disabled"
DIS_E=""; [ -z "$PEM" ] && DIS_E=" disabled"
esc() { cc_html_esc "$1"; }
tag() { printf '%s\n' "$1" | sed 's/\[/</g; s/\]/>/g'; }
find_pc_meta() { _r=$(cc_lookup_dev "$1"); _n="${_r%%|*}"; _t="${_r#*|}"; _ip="${_t%%|*}"; _on="${_t##*|}"; printf '%s|%s|%s' "${_n:-Assigned Device}" "${_ip:-Offline}" "$_on"; }
tag "[div class=\"btns\" style=\"margin-top:10px;\"]"
tag "[form method=\"POST\" style=\"margin:0\"][input type=\"hidden\" name=\"act\" value=\"test\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][button type=\"submit\" class=\"sec\"${DIS_K}]Send Test Push[/button][/form]"
tag "[form method=\"POST\" style=\"margin:0\"][input type=\"hidden\" name=\"act\" value=\"test_email\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][button type=\"submit\" class=\"sec\"${DIS_E}]Send Test Email[/button][/form]"
tag "[form method=\"POST\" style=\"margin:0\"][input type=\"hidden\" name=\"act\" value=\"clrkey\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][button type=\"submit\" class=\"out\"${DIS_K}]Clear Saved Key[/button][/form]"
pill_for test; pill_for test_email; pill_for clrkey; tag "[/div]"
HAS_W=0; HAS_M=0; HAS_EW=0; HAS_EM=0; HAS_S=0; HAS_K=0; HAS_P=0; HAS_R=0; HAS_T=0
case ",$PPR," in *,wol,*) HAS_W=1 ;; esac; case ",$PPR," in *,mon,*) HAS_M=1 ;; esac
case ",$PPR," in *,em_wol,*) HAS_EW=1 ;; esac; case ",$PPR," in *,em_mon,*) HAS_EM=1 ;; esac
case ",$PPR," in *,sys,*) HAS_S=1 ;; esac; case ",$PPR," in *,wake,*) HAS_K=1 ;; esac
case ",$PPR," in *,chpw,*) HAS_P=1 ;; esac; case ",$PPR," in *,req,*) HAS_R=1 ;; esac; case ",$PPR," in *,ts,*) HAS_T=1 ;; esac
if [ "$HAS_W" = "1" ] || [ "$HAS_M" = "1" ] || [ "$HAS_EW" = "1" ] || [ "$HAS_EM" = "1" ] || [ "$HAS_S" = "1" ]; then
  S_PO=""; S_EM=""; S_BT=""; case "$PCH" in email) S_EM=" selected" ;; both) S_BT=" selected" ;; *) S_PO=" selected" ;; esac
  tag "[div class=\"secbox\"][h3]My Notification Preferences[/h3][form method=\"POST\"][input type=\"hidden\" name=\"act\" value=\"utog\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"]"
  tag "[label]Delivery Channel[/label][select name=\"chan\" style=\"width:100%;background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:7px;padding:8px 10px;font-size:13.5px;margin-bottom:8px;\"]"
  tag "[option value=\"po\"${S_PO}]Pushover Only[/option][option value=\"email\"${S_EM}]Email Only[/option][option value=\"both\"${S_BT}]Both Pushover &amp; Email[/option][/select]"
  if [ "$HAS_W" = "1" ]; then CW=""; case ",$PUT," in *,wol,*) CW=" checked" ;; esac; tag "[label class=\"chk\"][input type=\"checkbox\" name=\"twol\" value=\"1\"${CW}]Pushover: Wake-on-LAN Result Alerts (SUCCESS / FAILED)[/label]"; fi
  if [ "$HAS_M" = "1" ]; then CM=""; case ",$PUT," in *,mon,*) CM=" checked" ;; esac; tag "[label class=\"chk\"][input type=\"checkbox\" name=\"tmon\" value=\"1\"${CM}]Manual PC Power-On Monitor Alerts[/label]"; fi
  if [ "$HAS_EW" = "1" ]; then CEW=""; case ",$PUT," in *,em_wol,*) CEW=" checked" ;; esac; tag "[label class=\"chk\"][input type=\"checkbox\" name=\"ewol\" value=\"1\"${CEW}]Email: Wake-on-LAN Result Alerts (SUCCESS / FAILED)[/label]"; fi
  if [ "$HAS_EM" = "1" ]; then CEM=""; case ",$PUT," in *,em_mon,*) CEM=" checked" ;; esac; tag "[label class=\"chk\"][input type=\"checkbox\" name=\"emon\" value=\"1\"${CEM}]Email: Manual PC Power-On Monitor Alerts[/label]"; fi
  if [ "$HAS_S" = "1" ]; then CS=""; case ",$PUT," in *,sys,*) CS=" checked" ;; esac; tag "[label class=\"chk\"][input type=\"checkbox\" name=\"tsys\" value=\"1\"${CS}]Critical Health &amp; Node/SSH Alerts[/label]"; fi
  tag "[div class=\"btns\"][button type=\"submit\" class=\"sec\"]Save Notification Preferences[/button]"; pill_for utog; tag "[/div][/form][/div]"
fi
if [ -n "$PMC" ]; then
  tag "[div class=\"secbox\"][h3]Assigned Wake-on-LAN PCs[/h3]"
  for M in $(printf '%s' "$PMC" | tr ',' ' '); do
    [ -z "$M" ] && continue; INF=$(find_pc_meta "$M"); DN=$(esc "${INF%%|*}"); R1="${INF#*|}"; DIP=$(esc "${R1%%|*}"); DON="${R1##*|}"
    BD="[span style=\"padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid #64748b;\"]OFFLINE[/span]"
    [ "$DON" = "1" ] && BD="[span style=\"padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(63,185,80,0.16);color:#3fb950;border:1px solid #3fb950;\"]ONLINE[/span]"
    tag "[div class=\"pc\"][div][strong]${DN}[/strong] ${BD}[div style=\"font-size:11.5px;color:#94a3b8;margin-top:3px;font-family:monospace;\"]${DIP} &bull; $(esc "$M")[/div][/div]"
    [ "$HAS_K" = "1" ] && { tag "[div style=\"display:flex;flex-direction:column;align-items:flex-end;gap:5px;flex-shrink:0;\"][form method=\"POST\" style=\"margin:0\"][input type=\"hidden\" name=\"act\" value=\"wake\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][input type=\"hidden\" name=\"mac\" value=\"$(esc "$M")\"][button type=\"submit\" class=\"sec\"]Wake PC[/button][/form]"; pill_for wake; tag "[/div]"; }
    tag "[/div]"
  done
  tag "[/div]"
fi
M_NVRAM=$(nvram get MULTIFILTER_ALL 2>/dev/null); [ -z "$M_NVRAM" ] && M_NVRAM="0"
if { [ "$HAS_T" = "1" ] || [ -n "$PTSM" ]; } && [ "$M_NVRAM" = "1" ] && [ -s /www/user/cc_timesched_data.json ]; then
  grep -q '"master_enabled": 1' /www/user/cc_timesched_data.json || "$ADDON_DIR/cc-timesched.sh" sync >/dev/null 2>&1
  TS_H=""
  TS_LIST="$PTSM"; [ "$HAS_T" = "1" ] && [ -z "$PTSM" ] && TS_LIST=$(tr '{' '\n' < /www/user/cc_timesched_data.json | sed -n 's/.*"mac":"\([^"]*\)".*/\1/p' | tr '\n' ',')
  for M in $(printf '%s' "$TS_LIST" | tr ',' ' '); do
    [ -z "$M" ] && continue; TROW=$(tr '{' '\n' < /www/user/cc_timesched_data.json | grep -i "\"mac\":\"$M\"" | head -n1)
    [ -n "$TROW" ] || continue
    TST=$(printf '%s' "$TROW"|sed -n 's/.*"status":"\([^"]*\)".*/\1/p')
    [ "$TST" = "DISABLED" ] && continue
    TNM=$(esc "$(printf '%s' "$TROW"|sed -n 's/.*"name":"\([^"]*\)".*/\1/p')"); TSC=$(esc "$(printf '%s' "$TROW"|sed -n 's/.*"schedule":"\([^"]*\)".*/\1/p')"); TGR=$(esc "$(printf '%s' "$TROW"|sed -n 's/.*"grant_rem":"\([^"]*\)".*/\1/p')")
    TCOL="#3fb950"; TBG="rgba(63,185,80,0.16)"; TLBL="ALLOWED"
    [ "$TST" = "BLOCKED" ] && { TCOL="#ff7b72"; TBG="rgba(248,81,73,0.18)"; TLBL="BLOCKED"; }
    [ "$TST" = "GRANTED" ] && { TCOL="#79c0ff"; TBG="rgba(56,189,248,0.16)"; TLBL="TEMP UNLOCKED (${TGR})"; }
    REQ_H=""
    if [ "$TST" = "BLOCKED" ] && [ "$HAS_R" = "1" ]; then
      REQ_H="[form method=\"POST\" style=\"margin-top:8px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);display:flex;gap:8px;align-items:center;flex-wrap:wrap;width:100%;\"][input type=\"hidden\" name=\"act\" value=\"req_time\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][input type=\"hidden\" name=\"mac\" value=\"$(esc "$M")\"][select name=\"mins\" style=\"background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:6px;padding:5px 9px;font-size:12.5px;\"][option value=\"15\" selected]+15 Min[/option][option value=\"30\"]+30 Min[/option][option value=\"60\"]+1 Hour[/option][option value=\"120\"]+2 Hours[/option][/select][button type=\"submit\" class=\"sec\" style=\"padding:5px 12px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;\"]Request More Time[/button]$(pill_for req_time)[/form]"
    fi
    TS_H="${TS_H}[div class=\"pc\" style=\"flex-wrap:wrap;\"][div style=\"flex:1;min-width:180px;\"][strong]${TNM}[/strong][div style=\"font-size:12.5px;color:#cbd5e1;margin-top:3px;\"]Blocked Window: ${TSC}[/div][/div][span style=\"padding:3px 10px;border-radius:999px;font-weight:700;font-size:11.5px;background:${TBG};color:${TCOL};border:1px solid ${TCOL};\"]${TLBL}[/span]${REQ_H}[/div]"
  done
  [ -n "$TS_H" ] && { tag "[div class=\"secbox\"][h3]Time Scheduling Status[/h3]"; printf '%s\n' "$TS_H" | sed 's/\[/</g; s/\]/>/g'; tag "[/div]"; }
fi
if [ "$PORTAL_GUEST_WIFI" = "1" ] && [ -n "$PORTAL_GWIFI_ID" ]; then
  GW_ROWS=""
  [ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
  SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"; SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"; SAT_PORT="${SEC_PORT:-22}"
  for _gid in $(printf '%s' "$PORTAL_GWIFI_ID" | tr ',' ' '); do
    GNODE=""; GRAW="$_gid"; case "$_gid" in *:*) GNODE="${_gid%%:*}"; GRAW="${_gid#*:}" ;; esac
    if [ -n "$GNODE" ] && [ -f "$SAT_KEY" ]; then
      _OUT=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout 3 dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${GNODE}" "printf '%s|%s|%s\n' \"$(nvram get odmpid 2>/dev/null || nvram get productid 2>/dev/null)\" \"$(nvram get ${GRAW}_ssid 2>/dev/null)\" \"$(nvram get ${GRAW}_wpa_psk 2>/dev/null)\"" </dev/null 2>/dev/null | head -n1)
      NNM=$(printf '%s' "$_OUT"|cut -d'|' -f1); GSSID=$(printf '%s' "$_OUT"|cut -d'|' -f2); GPSK=$(printf '%s' "$_OUT"|cut -d'|' -f3)
    else
      NNM=""; GSSID=$(nvram get "${GRAW}_ssid" 2>/dev/null); GPSK=$(nvram get "${GRAW}_wpa_psk" 2>/dev/null)
      if [ -z "$GPSK" ] && [ -n "$GSSID" ]; then for _w in wl0.1 wl0.2 wl0.3 wl1.1 wl1.2 wl1.3 wl2.1 wl2.2 wl2.3; do [ "$(nvram get "${_w}_ssid" 2>/dev/null)" = "$GSSID" ] && GPSK=$(nvram get "${_w}_wpa_psk" 2>/dev/null) && [ -n "$GPSK" ] && break; done; fi
    fi
    [ -z "$GSSID" ] && continue
    QSTR="WIFI:T:$([ -n "$GPSK" ] && echo WPA || echo nopass);S:${GSSID};P:${GPSK};;"
    GTAG=""; case "$GRAW" in apg*|*.*) GTAG=" [span style=\"margin-left:6px;padding:1px 7px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(45,212,191,0.15);color:#5eead4;border:1px solid #2dd4bf;\"]Guest[/span]" ;; esac
    NTAG=""; [ -n "$NNM" ] && NTAG=" [span style=\"margin-left:6px;padding:1px 7px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(163,113,247,0.16);color:#d2a8ff;border:1px solid #a371f7;\"]$(esc "$NNM")[/span]"
    GW_ROWS="${GW_ROWS}[div class=\"pc\" style=\"align-items:center;gap:14px;padding:12px 14px;\"][div style=\"flex:1;min-width:0;line-height:1.6;\"][div style=\"font-size:15px;color:#e6edf3;\"][strong style=\"color:#cbd5e1;\"]SSID:[/strong] $(esc "$GSSID")${GTAG}${NTAG}[/div][div style=\"font-size:15px;color:#e6edf3;margin-top:4px;\"][strong style=\"color:#cbd5e1;\"]Password:[/strong] [span style=\"color:#7dd3fc;font-size:15.5px;font-weight:400;letter-spacing:0.2px;\"]$(esc "${GPSK:-Open (No Password)}")[/span][/div][/div][div class=\"cc-wqr\" data-qr=\"$(esc "$QSTR")\" style=\"width:136px;height:136px;border-radius:8px;background:#fff;padding:8px;box-sizing:content-box;flex-shrink:0;\"][/div][/div]"
  done
  [ -n "$GW_ROWS" ] && { tag "[div class=\"secbox\"][h3]Wi-Fi Access[/h3]"; printf '%s\n' "$GW_ROWS" | sed 's/\[/</g; s/\]/>/g'; tag "[/div]"; }
fi
if [ "$HAS_P" = "1" ]; then
  tag "[div class=\"secbox\"][h3]Change Portal Password / PIN[/h3][div class=\"note\"]Note: The router administrator cannot view your saved password, but can reset your portal login credentials anytime in the ccMerlin Admin panel.[/div]"
  tag "[form method=\"POST\"][input type=\"hidden\" name=\"act\" value=\"chpw\"][input type=\"hidden\" name=\"csrf\" value=\"$(esc "$CSRF_TOK")\"][label]Current Password / PIN[/label][input type=\"password\" name=\"cpwd\" required][label]New Password / PIN[/label][input type=\"password\" name=\"npwd\" required][label]Confirm New Password / PIN[/label][input type=\"password\" name=\"npwd2\" required][div class=\"btns\"][button type=\"submit\" class=\"sec\"]Update Password[/button]"; pill_for chpw; tag "[/div][/form][/div]"
fi
