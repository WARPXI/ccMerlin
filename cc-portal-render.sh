#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
. "$ADDON_DIR/cc-lib.sh"
PO_DB="$ADDON_DIR/cc_pushover_profiles.db"
AUTH_PID="$1"; FLASH="$2"; SET_CK="$3"; CSRF_TOK="$4"; L="<"; G=">"; PDOM="pushover"".""net"
esc() { cc_html_esc "$1"; }
VER=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "$ADDON_DIR/command-center.sh" 2>/dev/null); [ -z "$VER" ] && VER="1.2.0"
RTR=$(nvram get odmpid 2>/dev/null); [ -z "$RTR" ] && RTR=$(nvram get productid 2>/dev/null)
printf 'HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\n'
[ -n "$SET_CK" ] && printf '%s\n' "$SET_CK"
printf 'Connection: close\r\n\r\n'
{
  echo '<!DOCTYPE html><html><head><meta charset="utf-8">'
  echo '<meta name="viewport" content="width=device-width,initial-scale=1">'
  echo '<title>ccMerlin User Portal</title><style>'
  echo 'body{margin:0;padding:22px 14px;background:#161b22;color:#e6edf3;'
  echo 'font-family:system-ui,-apple-system,sans-serif;display:flex;justify-content:center;}'
  echo '.card{width:100%;max-width:500px;background:#22282d;border:1px solid #48545a;'
  echo 'border-top:3px solid #38bdf8;border-radius:12px;padding:20px;box-sizing:border-box;}'
  echo 'h2{margin:0;font-size:18px;color:#fff;}h3{margin:16px 0 6px;font-size:14.5px;color:#79c0ff;}'
  echo '.sub{font-size:14px;color:#cbd5e1;margin:6px 0 14px;line-height:1.45;}'
  echo 'label{display:block;font-size:12.5px;font-weight:700;margin:10px 0 4px;color:#cbd5e1;}'
  echo 'label.chk{display:flex;align-items:center;gap:8px;font-weight:500;cursor:pointer;}'
  echo 'input[type=text],input[type=password]{width:100%;box-sizing:border-box;background:#161b22;'
  echo 'color:#f0f6fc;border:1px solid #48545a;border-radius:7px;padding:9px 11px;font-size:14px;}'
  echo '.btns{display:flex;gap:10px;row-gap:10px;flex-wrap:wrap;margin-top:12px;align-items:center;}'
  echo '.secbox{margin-top:14px;padding-top:12px;border-top:1px solid rgba(255,255,255,0.09);}'
  echo 'button{background:#1f6feb;color:#fff;border:1px solid #388bfd;border-radius:999px;'
  echo 'padding:7px 16px;font-size:13px;font-weight:600;cursor:pointer;}'
  echo 'button:disabled{opacity:0.42;cursor:not-allowed;}'
  echo 'button.sec{background:#2d333b;border-color:#566368;}'
  echo 'button.out{background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;}'
  echo '@keyframes ccPillIn{from{opacity:0;transform:translateY(3px) scale(0.96);}to{opacity:1;transform:translateY(0) scale(1);}}'
  echo '.pill-msg{display:inline-flex;align-items:center;gap:5px;padding:5px 11px;border-radius:999px;background:rgba(63,185,80,0.16);border:1px solid #3fb950;color:#56d364;font-size:12px;font-weight:700;animation:ccPillIn .22s ease;transition:opacity .45s;}'
  echo '.pill-err{background:rgba(248,81,73,0.16);border-color:#f85149;color:#ff7b72;}'
  echo '.note{padding:8px 10px;border-radius:6px;background:rgba(227,179,65,0.11);'
  echo 'border:1px solid rgba(227,179,65,0.38);color:#e3b341;font-size:12px;margin:6px 0 10px;}'
  echo '.pc{margin-top:8px;padding:9px 12px;border-radius:8px;background:rgba(0,0,0,0.24);'
  echo 'border:1px solid #3b434b;display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:13px;}'
  echo '</style>'
} | sed 's|<|'"$L"'|g'
printf '%sscript%sfunction togK(b){var i=document.getElementById("ukInp");if(!i)return;' "$L" "$G"
printf 'i.type=(i.type==="password"?"text":"password");'
printf 'b.innerText=(i.type==="password"?"Show Key":"Hide Key");}%s/script%s' "$L" "$G"
CARD_ST=""; [ -n "$AUTH_PID" ] && CARD_ST=" style=\"visibility:hidden;\""
printf '%sdiv class="card"%s%s' "$L" "$CARD_ST" "$G"
FL_ACT=""; FL_TXT=""; case "$FLASH" in *|*) FL_ACT="${FLASH%%|*}"; FL_TXT="${FLASH#*|}" ;; *) FL_TXT="$FLASH" ;; esac
if [ -n "$FL_TXT" ] && { [ -z "$AUTH_PID" ] || [ "$FL_ACT" = "login" ] || [ "$FL_ACT" = "logout" ]; }; then
  MCL="pill-msg"; MTXT="$FL_TXT"; case "$FL_TXT" in ERR:*) MCL="pill-msg pill-err"; MTXT="${FL_TXT#ERR:}" ;; esac
  printf '%sdiv style="margin-bottom:10px;"%s%sspan id="flMsg" class="%s"%s%s%s/span%s%s/div%s' "$L" "$G" "$L" "$MCL" "$G" "$(esc "$MTXT")" "$L" "$G" "$L" "$G"
fi
printf '%sdiv style="display:flex;justify-content:center;align-items:center;gap:9px;padding-bottom:12px;margin-bottom:12px;border-bottom:1px solid rgba(255,255,255,0.09);"%s%sstrong style="font-size:21px;color:#ffffff;letter-spacing:0.3px;"%sccMerlin%s/strong%s%sspan style="padding:5px 14px;border-radius:999px;font-size:15px;font-weight:700;background:rgba(88,166,255,0.15);border:1px solid rgba(88,166,255,0.45);color:#ffffff;"%sv%s%s/span%s%s/div%s\n' "$L" "$G" "$L" "$G" "$L" "$G" "$L" "$G" "$(esc "$VER")" "$L" "$G" "$L" "$G"
if [ -z "$AUTH_PID" ]; then
  printf '%sh2%sUser Portal%s/h2%s\n' "$L" "$G" "$L" "$G"
  printf '%sdiv class="sub"%sSign in on LAN or VPN to manage your notifications, assigned devices, and allowed self-service controls on %s.%s/div%s' "$L" "$G" "$(esc "$RTR")" "$L" "$G"
  printf '%sdiv class="note"%sNotice: Pushover User Keys and portal accounts are stored on the router and manageable by the Admin (portal passwords are stored as salted hashes; User Keys are delivery-only identifiers revocable anytime on %s).%s/div%s' "$L" "$G" "$PDOM" "$L" "$G"
  printf '%sform method="POST"%s%sinput type="hidden" name="act" value="login"%s' "$L" "$G" "$L" "$G"
  printf '%slabel%sUsername%s/label%s%sinput type="text" name="usr" autocomplete="off" required%s' "$L" "$G" "$L" "$G" "$L" "$G"
  printf '%slabel%sPassword / PIN%s/label%s%sinput type="password" name="pwd" required%s' "$L" "$G" "$L" "$G" "$L" "$G"
  printf '%sdiv class="btns"%s%sbutton type="submit"%sSign In%s/button%s%s/div%s%s/form%s' "$L" "$G" "$L" "$G" "$L" "$G" "$L" "$G" "$L" "$G"
else
  ROW=$(awk -F'|' -v id="$AUTH_PID" '$1==id{print $0;exit}' "$PO_DB")
  PNM=$(printf '%s' "$ROW"|cut -d'|' -f2); PUK=$(printf '%s' "$ROW"|cut -d'|' -f3)
  PPR=$(printf '%s' "$ROW"|cut -d'|' -f5); PMC=$(printf '%s' "$ROW"|cut -d'|' -f6); PUT=$(printf '%s' "$ROW"|cut -d'|' -f7)
  PEM=$(printf '%s' "$ROW"|cut -d'|' -f8); PCH=$(printf '%s' "$ROW"|cut -d'|' -f9); PTSM=$(printf '%s' "$ROW"|cut -d'|' -f10); [ -z "$PCH" ] && PCH="po"
  [ -z "$PPR" ] && PPR="wol,mon"; [ -z "$PUT" ] && PUT="wol,mon"
  ST_TXT="Needs User Key"; ST_COL="#f59e0b"; ST_BG="rgba(245,158,11,0.14)"; ST_BD="rgba(245,158,11,0.45)"
  [ -n "$PUK" ] && { ST_TXT="Key Installed"; ST_COL="#3fb950"; ST_BG="rgba(63,185,80,0.16)"; ST_BD="rgba(63,185,80,0.5)"; }
  printf '%sdiv style="display:flex;justify-content:space-between;align-items:center;gap:10px;"%s' "$L" "$G"
  printf '%sh2%sProfile: %s%s/h2%s' "$L" "$G" "$(esc "$PNM")" "$L" "$G"
  printf '%sform method="POST" style="margin:0"%s%sinput type="hidden" name="act" value="logout"%s%sinput type="hidden" name="csrf" value="%s"%s' "$L" "$G" "$L" "$G" "$L" "$(esc "$CSRF_TOK")" "$G"
  printf '%sbutton type="submit" class="out" style="padding:5px 13px;font-size:12px;white-space:nowrap;"%sSign Out%s/button%s%s/form%s%s/div%s' "$L" "$G" "$L" "$G" "$L" "$G" "$L" "$G"
  printf '%sdiv style="margin:8px 0 4px;"%s%sspan style="display:inline-flex;align-items:center;gap:6px;padding:3px 11px;border-radius:999px;font-size:12px;font-weight:700;letter-spacing:0.2px;background:%s;color:%s;border:1px solid %s;"%s&#9679; %s%s/span%s%s/div%s' "$L" "$G" "$L" "$ST_BG" "$ST_COL" "$ST_BD" "$G" "$ST_TXT" "$L" "$G" "$L" "$G"
  printf '%sdiv class="sub"%sPushover User Keys are delivery-only identifiers (minimal security risk; revocable anytime on %s).%s/div%s' "$L" "$G" "$PDOM" "$L" "$G"
  printf '%sform method="POST"%s%sinput type="hidden" name="act" value="save"%s%sinput type="hidden" name="csrf" value="%s"%s' "$L" "$G" "$L" "$G" "$L" "$(esc "$CSRF_TOK")" "$G"
  printf '%sdiv style="display:flex;justify-content:space-between;align-items:center;margin-top:10px;"%s' "$L" "$G"
  printf '%slabel style="margin:0"%sPushover User Key%s/label%s' "$L" "$G" "$L" "$G"
  printf '%sbutton type="button" class="sec" style="padding:2px 10px;font-size:11.5px;" onclick="togK(this)"%sShow Key%s/button%s%s/div%s' "$L" "$G" "$L" "$G" "$L" "$G"
  printf '%sinput type="password" id="ukInp" name="puk" value="%s" placeholder="Paste 30-char Pushover User Key" style="margin-top:4px;"%s' "$L" "$(esc "$PUK")" "$G"
  printf '%slabel%sEmail Address (Optional, for Email Alerts)%s/label%s%sinput type="text" name="pem" value="%s" placeholder="name@example.com"%s' "$L" "$G" "$L" "$G" "$L" "$(esc "$PEM")" "$G"
  printf '%sdiv class="btns"%s%sbutton type="submit"%sSave Contact Settings%s/button%s' "$L" "$G" "$L" "$G" "$L" "$G"
  [ "$FL_ACT" = "save" ] && { MCL="pill-msg"; MTXT="$FL_TXT"; case "$FL_TXT" in ERR:*) MCL="pill-msg pill-err"; MTXT="${FL_TXT#ERR:}" ;; esac; printf '%sspan class="%s fl-pill"%s%s%s/span%s' "$L" "$MCL" "$G" "$(esc "$MTXT")" "$L" "$G"; }
  printf '%s/div%s%s/form%s' "$L" "$G" "$L" "$G"
  "$ADDON_DIR/cc-portal-render-sub.sh" "$AUTH_PID" "$PPR" "$PMC" "$PUT" "$PUK" "$PEM" "$PCH" "$PTSM" "$FL_ACT" "$FL_TXT" "$CSRF_TOK"
fi
printf '%sscript src="/js/jquery.js"%s%s/script%s\n' "$L" "$G" "$L" "$G"
printf '%sscript src="/js/qrcode/jquery.qrcode.min.js"%s%s/script%s\n' "$L" "$G" "$L" "$G"
printf '%sscript%s(function(){var jq=window.jQuery||window.$;if(!jq)return;jq(".cc-wqr").each(function(){jq(this).empty().qrcode({render:"canvas",width:136,height:136,text:this.getAttribute("data-qr")||""});});})();%s/script%s\n' "$L" "$G" "$L" "$G"
printf '%sscript%swindow._ccPtlTok="%s";window._ccJustLoggedIn=%s;%s/script%s\n' "$L" "$G" "$(esc "$AUTH_PID")" "$([ -n "$SET_CK" ] && echo true || echo false)" "$L" "$G"
printf '%sscript%s' "$L" "$G"; cat "$ADDON_DIR/cc-portal-ui.js"; printf '%s/script%s\n' "$L" "$G"
printf '%s/div%s%s/body%s%s/html%s\n' "$L" "$G" "$L" "$G" "$L" "$G"
