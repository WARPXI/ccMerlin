#!/bin/sh
ADDON_DIR="/jffs/addons/command-center"
DB="$ADDON_DIR/cc_flap.db"
CUR_JSON="/www/user/command_center_data.json"
OUT_JSON="/www/user/cc_stability.json"
[ -s "$CUR_JSON" ] || exit 0
touch "$DB"
NOW=$(date +%s); NOW_S=$(date '+%b %d, %Y %I:%M %p')
TMP_ON="/tmp/cc_stab_on_$$"
tr '{' '\n' < "$CUR_JSON" | awk -F'"' '/"mac":/ && !/"blocked":true/ {
  m=""; for(i=1;i<=NF;i++) if($i=="mac") m=toupper($(i+2));
  if(m!="") print m
}' | sort -u > "$TMP_ON"
awk -F'|' -v now="$NOW" '
  NR==FNR { on[$1]=1; next }
  NF>=5 {
    m=toupper($1); st=$2; lc=$3+0; fl=$4+0; ws=$5+0; seen[m]=1;
    if (ws==0 || (now - ws) >= 86400) { fl=0; ws=now; }
    if (on[m]) { if (st=="OFFLINE") { fl++; lc=now; } st="ONLINE"; }
    else { if (st=="ONLINE") { fl++; lc=now; } st="OFFLINE"; }
    print m "|" st "|" lc "|" fl "|" ws
  }
  END { for (m in on) if (!seen[m]) print m "|ONLINE|" now "|0|" now }
' "$TMP_ON" "$DB" > "${DB}.tmp.$$" && mv -f "${DB}.tmp.$$" "$DB"
rm -f "$TMP_ON"
LOG_F="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && LOG_F="/opt/var/log/messages"
TMP_LOG="/tmp/cc_stab_log_$$"; : > "$TMP_LOG"
if [ -f "$LOG_F" ]; then
  grep -iE 'deauthenticated|disassociated' "$LOG_F" 2>/dev/null | awk -v cut="$((NOW - 86400))" '
    BEGIN { split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", mn, " "); for(i=1;i<=12;i++) m2n[mn[i]]=i; yr=strftime("%Y"); curm=strftime("%m")+0; }
    {
      mo=m2n[$1]; dy=$2+0; split($3, tm, ":");
      if (mo > 0 && dy > 0 && length(tm[1]) > 0) {
        ey = (mo > curm) ? (yr - 1) : yr;
        ts = mktime(sprintf("%04d %02d %02d %02d %02d %02d", ey, mo, dy, tm[1]+0, tm[2]+0, tm[3]+0));
        if (ts > 0 && ts < cut) next;
      }
      if (match($0, /([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/)) {
        mac=toupper(substr($0, RSTART, RLENGTH));
        if (mac!="FF:FF:FF:FF:FF:FF" && mac!="00:00:00:00:00:00") cnt[mac]++;
      }
    }
    END { for (m in cnt) print m "|" cnt[m] }
  ' > "$TMP_LOG"
fi
awk -F'|' '
  NR==FNR { lcnt[$1]=$2+0; next }
  NF>=5 {
    tot = ($4+0) + (lcnt[$1]+0);
    if (c++) printf ","
    printf "\"%s\":%d", $1, tot
  }
  END {
    for (m in lcnt) if (!seen[m]) {
      if (c++) printf ","
      printf "\"%s\":%d", m, lcnt[m]
    }
  }
  { seen[$1]=1 }
' "$TMP_LOG" "$DB" | awk -v upd="$NOW_S" '{printf "{\"updated\":\"%s\",\"flaps\":{%s}}\n", upd, $0}' > "${OUT_JSON}.tmp.$$"
mv -f "${OUT_JSON}.tmp.$$" "$OUT_JSON" && chmod 644 "$OUT_JSON" && rm -f "$TMP_LOG"
