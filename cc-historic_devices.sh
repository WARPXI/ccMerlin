#!/bin/sh
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
DEV_DB="${ADDON_DIR}/cc_vpn_wol_devices.db"
SEEN_DB="${ADDON_DIR}/device_seen.db"
PURGE_DB="${ADDON_DIR}/purged_macs.db"
HIDE_DB="${ADDON_DIR}/hidden_macs.db"
OVR_DB="${ADDON_DIR}/device_overrides.db"
OUT_JSON="/www/user/cc_historic_devices.json"
mkdir -p "$ADDON_DIR" /www/user
[ -f "$DEV_DB" ] || touch "$DEV_DB"
[ -f "$SEEN_DB" ] || touch "$SEEN_DB"
[ -f "$PURGE_DB" ] || touch "$PURGE_DB"
[ -f "$HIDE_DB" ] || touch "$HIDE_DB"

scrub_asus_macs() {
  return 0
  [ -s "$PURGE_DB" ] || return 0
  for SRC in NVRAM FILE; do
    RAW=""; [ "$SRC" = "NVRAM" ] && RAW=$(nvram get custom_clientlist 2>/dev/null) || { [ -s /jffs/nvram/custom_clientlist ] && RAW=$(cat /jffs/nvram/custom_clientlist 2>/dev/null); }
    [ -n "$RAW" ] || continue
    OLD_CNT=$(printf "%s" "$RAW" | tr "<" "\n" | grep -c ">")
    NEW_CCL=$(printf "%s" "$RAW" | tr "<" "\n" | awk -F">" 'NR==FNR{pg[toupper($1)]=1;next} NF>=2 && $2 ~ /:/ {m=toupper($2);gsub(/^[ \t]+|[ \t]+$/,"",m); if(pg[m])next; out=(out?out"<":"")$0} END{printf "%s",out}' "$PURGE_DB" -)
    NEW_CNT=$(printf "%s" "$NEW_CCL" | tr "<" "\n" | grep -c ">")
    if [ "$NEW_CNT" -lt "$OLD_CNT" ]; then
      if [ "$SRC" = "NVRAM" ]; then nvram set custom_clientlist="$NEW_CCL"; nvram commit; else printf "%s" "$NEW_CCL" > /jffs/nvram/custom_clientlist; fi
    fi
  done
  if [ -s /jffs/nmp_cl_json.js ]; then
    sed 's/^{//; s/}$//; s/},"/}\n"/g' /jffs/nmp_cl_json.js | awk 'NR==FNR{pg[toupper($1)]=1;next} {line=$0;drop=0;for(m in pg)if(index(toupper(line),"\""m"\"")>0){drop=1;break} if(!drop&&length(line)>5)out=(out?out",":"")line} END{if(out!="")print "{"out"}"}' "$PURGE_DB" - > /tmp/cc_nmp_clean.$$
    [ -s /tmp/cc_nmp_clean.$$ ] && grep -q '^{.*}$' /tmp/cc_nmp_clean.$$ && mv -f /tmp/cc_nmp_clean.$$ /jffs/nmp_cl_json.js || rm -f /tmp/cc_nmp_clean.$$
  fi
  [ -s "$OVR_DB" ] && awk -F"|" 'NR==FNR{pg[toupper($1)]=1;next} !pg[toupper($1)]' "$PURGE_DB" "$OVR_DB" > "${OVR_DB}.tmp.$$" && mv -f "${OVR_DB}.tmp.$$" "$OVR_DB"
}
collect_historic() {
  UPD=$(date "+%b %d, %Y %I:%M:%S %p")
  KNOWN_TMP="/tmp/cc_hist_known.$$"; : > "$KNOWN_TMP"
  nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=3 && $1 ~ /:/ && $3!="" {print toupper($1)"|"$2"|"$3}' >> "$KNOWN_TMP"
  nvram get custom_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=2 && $2 ~ /:/ {print toupper($2)"||"$1}' >> "$KNOWN_TMP"
  [ -s /jffs/nvram/custom_clientlist ] && tr '<' '\n' < /jffs/nvram/custom_clientlist | awk -F'>' 'NF>=2 && $2 ~ /:/ {print toupper($2)"||"$1}' >> "$KNOWN_TMP"
  [ -s /jffs/nmp_cl_json.js ] && grep -oE '"([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}"[^}]*' /jffs/nmp_cl_json.js | awk -F'"' '{nm=""; for(i=4;i<=NF;i++) if($i=="name"||$i=="nickName"){nm=$(i+2);break} print toupper($2)"||"nm}' >> "$KNOWN_TMP"
  awk '$3 ~ /^[0-9]+\./ {print toupper($2)"|"$3"|"$4}' /var/lib/misc/dnsmasq.leases 2>/dev/null >> "$KNOWN_TMP"
  [ -s "$OVR_DB" ] && awk -F'|' '{print toupper($1)"||"$2}' "$OVR_DB" >> "$KNOWN_TMP"
  [ -f "${ADDON_DIR}/custom_labels.db" ] && awk -F'|' '{print toupper($1)"||"$2}' "${ADDON_DIR}/custom_labels.db" >> "$KNOWN_TMP"

  {
    [ -s /www/user/command_center_data.json ] && grep -oiE '"mac"[[:space:]]*:[[:space:]]*"([0-9a-f]{2}:){5}[0-9a-f]{2}"' /www/user/command_center_data.json | awk -F'"' '{print toupper($4)"||CONNECTED"}'
    awk -v now="$(date +%s)" '$1 ~ /^[0-9]+$/ && $1 > now && $2 ~ /:/ {print toupper($2)"|"$3"|CONNECTED"}' /var/lib/misc/dnsmasq.leases 2>/dev/null
    ip neigh show 2>/dev/null | awk '$5 ~ /:/ && $1 ~ /^[0-9]+\./ && $NF == "REACHABLE" {print toupper($5)"|"$1"|CONNECTED"}'
  } | awk -F'|' '!seen[$1]++' > /tmp/cc_hist_neigh.$$
  awk '$3 ~ /^[0-9]+\./ {print toupper($2)"|"$3"|"$4}' /var/lib/misc/dnsmasq.leases 2>/dev/null > /tmp/cc_hist_dhcp.$$

  {
    LTIME=$(nvram get dhcp_lease 2>/dev/null); [ -z "$LTIME" ] && LTIME=86400
    awk -v lt="$LTIME" '$1 ~ /^[0-9]+$/ && $2 ~ /:/ {ts=$1-lt; if(ts>0) print toupper($2)"|"ts}' /var/lib/misc/dnsmasq.leases 2>/dev/null | while IFS='|' read -r DM DTS; do
      FDT=$(date -d "@$DTS" "+%b %d, %Y %I:%M %p" 2>/dev/null)
      [ -n "$FDT" ] && echo "LS|$DM|$FDT"
    done
    for SL in /tmp/syslog.log-1 /tmp/syslog.log; do
      [ -s "$SL" ] && grep -oiE '^[A-Z][a-z]{2}[[:space:]]+[0-9]+[[:space:]]+[0-9:]+.*([0-9a-f]{2}:){5}[0-9a-f]{2}' "$SL" | awk '{m=""; for(i=4;i<=NF;i++) if($i ~ /^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/){m=toupper($i);break} if(m!="") split($3,t,":"); h=t[1]+0; ap=(h>=12?"PM":"AM"); h12=h%12; if(h12==0)h12=12; seen[m]=sprintf("%s %02d, %s %02d:%s %s",$1,$2,strftime("%Y"),h12,t[2],ap)} END{for(k in seen) print "LS|"k"|"seen[k]}'
    done
    [ -s /www/user/command_center_data.json ] && grep -oE '"mac":"[^"]+","name":"[^"]+"' /www/user/command_center_data.json | awk -F'"' '{print "ON|"toupper($4)"|"$8}'
    [ -s "$SEEN_DB" ] && awk -F'|' '{print "LS|"toupper($1)"|"$2}' "$SEEN_DB"
    [ -s "$OVR_DB" ] && awk -F'|' '{print "CL|"toupper($1)"|"$2}' "$OVR_DB"
    nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=3 && $1 ~ /:/ && $3!="" {print "CL|"toupper($1)"|"$3}'
    nvram get custom_clientlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=2 && $2 ~ /:/ && $1!="" {print "CL|"toupper($2)"|"$1}'
    [ -s /jffs/nvram/custom_clientlist ] && tr '<' '\n' < /jffs/nvram/custom_clientlist | awk -F'>' 'NF>=2 && $2 ~ /:/ && $1!="" {print "CL|"toupper($2)"|"$1}'
    [ -s "$PURGE_DB" ] && awk '{print "PG|"toupper($1)}' "$PURGE_DB"
    [ -s "$HIDE_DB" ] && awk '{print "HD|"toupper($1)}' "$HIDE_DB"
    [ -s "${ADDON_DIR}/wifi_known.db" ] && awk '''{print "WF|"toupper($1)}''' "${ADDON_DIR}/wifi_known.db"
    for SL in /tmp/syslog.log-1 /tmp/syslog.log; do [ -s "$SL" ] && grep -iE "wlceventd|deauthenticated|disassociated|associated" "$SL" | grep -oiE "([0-9a-f]{2}:){5}[0-9a-f]{2}" | awk '{print "WF|"toupper($1)}'; done
    [ -s /jffs/nmp_cl_json.js ] && sed 's/},"/}\n"/g' /jffs/nmp_cl_json.js | awk -F'"' '/"(wireless|isWL|is_wl)"[[:space:]]*:[[:space:]]*"?[1-9]/ {for(i=1;i<=NF;i++) if($i ~ /^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/){print "WF|"toupper($i); break}}'
    [ -s /www/user/command_center_data.json ] && grep -oE '"mac":"[^"]+"[^}]*"name":"[^"]+"' /www/user/command_center_data.json | awk -F'"' '{print "CL|"toupper($4)"|"$8}'
    [ -s "$DEV_DB" ] && awk -F'|' '{print "SV|"toupper($1)"|"$3}' "$DEV_DB"
    [ -s /tmp/cc_hist_dhcp.$$ ] && awk -F'|' '{print "DH|"$0}' /tmp/cc_hist_dhcp.$$
    [ -s /tmp/cc_hist_neigh.$$ ] && awk -F'|' '{print "NB|"$0}' /tmp/cc_hist_neigh.$$
    [ -s /www/user/command_center_data.json ] && grep -oi '"m"[[:space:]]*:[[:space:]]*"[^"]*"' /www/user/command_center_data.json | awk -F'"' '{print "CC|"toupper($4)}'
    arp -an 2>/dev/null | grep -vi 'incomplete' | awk '{for(i=1;i<=NF;i++) if($i ~ /^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/) print "CC|"toupper($i)}'
    [ -s "$KNOWN_TMP" ] && awk -F'|' '{print "KN|"$0}' "$KNOWN_TMP"
  } > /tmp/cc_hist_all.$$

  KNOWN_JSON=$(awk -F'|' '
    $1=="PG" { if($2!="") pg[$2]=1; next }
    $1=="HD" { if($2!="") hd[$2]=1; next }
    $1=="WF" { if($2!="") wf[$2]=1; next }
    $1=="LS" { if($2!="" && $3!="") ls[$2]=$3; next }
    $1=="ON" { if($2!="" && $3!="") { cl[$2]=$3; st[$2]="CONNECTED"; on_nm[tolower($3)]=1 } next }
    $1=="CL" { if($2!="" && $3!="") cl[$2]=$3; next }
    $1=="SV" { if($2!=""){ sv[$2]=1; if($3!="") sl[$2]=$3 } next }
    $1=="DH" { if($2!=""){ if($3!="") dip[$2]=$3; if($4!="*" && $4!="") dnm[$2]=$4 } next }
    $1=="NB" { if($2!=""){ if($3!="") nip[$2]=$3; if($4=="CONNECTED") st[$2]="CONNECTED" } next }
    $1=="CC" { if($2!="") st[$2]="CONNECTED"; next }
    $1=="KN" {
      m=toupper($2); gsub(/^[ \t]+|[ \t]+$/,"",m)
      if(m=="" || m=="00:00:00:00:00:00" || pg[m] || sv[m] || seen[m]++) next
      ip=$3; if(ip=="") ip=dip[m]; if(ip=="") ip=nip[m]
      nm=$4; if(nm=="*") nm=""
      if(cl[m]!="") nm=cl[m]
      if(sl[m]!="") nm=sl[m]
      if(nm=="") nm=dnm[m]
      if(nm=="" && ip=="") next
      is_unnamed = (nm=="")
      if(nm=="") nm="Unnamed (" ip ")"
      s=(st[m]=="CONNECTED"?"CONNECTED":"OFFLINE")
      if(s=="CONNECTED") on_nm[tolower(nm)]=1
      rec_m[++n]=m; rec_ip[n]=ip; rec_nm[n]=nm; rec_st[n]=s; rec_un[n]=is_unnamed
      if(!is_unnamed) nm_cnt[tolower(nm)]++
    }
    END {
      for(i=1; i<=n; i++) {
        m=rec_m[i]; ip=rec_ip[i]; nm=rec_nm[i]; s=rec_st[i]; is_unnamed=rec_un[i]
        lnm=tolower(nm)
        lseen=(s=="CONNECTED"?"Active Now":(ls[m]!=""?ls[m]:"Unknown (Old Cache)"))
        c2=substr(m,2,1)
        is_rand=(c2=="2" || c2=="6" || c2=="A" || c2=="E")
        is_dup=(!is_unnamed && (on_nm[lnm] || nm_cnt[lnm] > 1))
        dup_why=(on_nm[lnm] ? "Name matches online device" : (nm_cnt[lnm] > 1 ? "Name shared by " nm_cnt[lnm] " cached MACs" : ""))
        is_auto=(!is_dup && (is_rand || is_unnamed || lseen=="Unknown (Old Cache)"))?"true":"false"
        is_hid=(hd[m])?"true":"false"
        gsub(/[\\"]/, "", nm)
        gsub(/\\/,"\\\\",lseen); gsub(/"/,"\\\"",lseen)
        printf "%s{\"mac\":\"%s\",\"ip\":\"%s\",\"name\":\"%s\",\"status\":\"%s\",\"last_seen\":\"%s\",\"auto_hide\":%s,\"hidden\":%s,\"dup\":%s,\"dup_why\":\"%s\",\"rand\":%s,\"wifi\":%s}",(cnt++?",":""),m,ip,nm,s,lseen,is_auto,is_hid,(is_dup?"true":"false"),dup_why,(is_rand?"true":"false"),(wf[m]?"true":"false")
      }
    }
  ' /tmp/cc_hist_all.$$ 2>/dev/null)
  rm -f "$KNOWN_TMP" /tmp/cc_hist_neigh.$$ /tmp/cc_hist_dhcp.$$ /tmp/cc_hist_all.$$

  printf '{"updated":"%s","known":[%s]}\n' "$UPD" "$KNOWN_JSON" > "${OUT_JSON}.tmp.$$"
  mv -f "${OUT_JSON}.tmp.$$" "$OUT_JSON"
}

purge_all_offline() {
  ACTIVE_M=$(grep -oiE '"(mac|m)"[[:space:]]*:[[:space:]]*"([0-9a-f]{2}:){5}[0-9a-f]{2}"' /www/user/command_center_data.json 2>/dev/null | awk -F'"' '{print toupper($4)}' | sort -u)
  SAVED_M=$(awk -F'|' '{print toupper($1)}' "$DEV_DB" 2>/dev/null)
  KEEP_M=$(printf "%s\n%s\n" "$ACTIVE_M" "$SAVED_M" | grep -E '([0-9A-F]{2}:){5}[0-9A-F]{2}' | sort -u)
  printf '%s\n' "$KEEP_M" > /tmp/cc_hist_keep.$$
  [ -s "$OUT_JSON" ] && grep -oiE '"mac":"([0-9a-f]{2}:){5}[0-9a-f]{2}"[^}]*"status":"OFFLINE"' "$OUT_JSON" 2>/dev/null | awk -F'"' '{print toupper($4)}' | awk 'NR==FNR{k[$1]=1;next} !($1 in k)' /tmp/cc_hist_keep.$$ - >> "$PURGE_DB"
  sort -u "$PURGE_DB" -o "$PURGE_DB"
  [ -s "$SEEN_DB" ] && awk -F'|' 'NR==FNR{k[$1]=1;next} (toupper($1) in k)' /tmp/cc_hist_keep.$$ "$SEEN_DB" > "${SEEN_DB}.tmp.$$" && mv -f "${SEEN_DB}.tmp.$$" "$SEEN_DB"
  rm -f /tmp/cc_hist_keep.$$
  scrub_asus_macs
  collect_historic
}

purge_macs() {
  exec 9>/tmp/cc_hist_purge.fd
  _w=0; while ! flock -n 9; do [ $_w -ge 15 ] && return 0; sleep 1; _w=$((_w+1)); done
  MLIST=$(echo "$1" | tr 'a-f' 'A-F')
  for PM in $(echo "$MLIST" | tr ',' ' '); do
    [ -z "$PM" ] && continue
    echo "$PM" >> "$PURGE_DB"
    awk -F'|' -v m="$PM" 'toupper($1)!=m' "$SEEN_DB" > "${SEEN_DB}.tmp.$$" 2>/dev/null && mv -f "${SEEN_DB}.tmp.$$" "$SEEN_DB"
    awk -v m="$PM" 'toupper($1)!=m' "$HIDE_DB" > "${HIDE_DB}.tmp.$$" 2>/dev/null && mv -f "${HIDE_DB}.tmp.$$" "$HIDE_DB"
  done
  sort -u "$PURGE_DB" -o "$PURGE_DB"
  scrub_asus_macs
  collect_historic
}

set_hide_mac() {
  HM=$(echo "$1" | tr 'a-f' 'A-F'); MODE="$2"
  [ -z "$HM" ] && return
  awk -v m="$HM" 'toupper($1)!=m' "$HIDE_DB" > "${HIDE_DB}.tmp.$$" 2>/dev/null
  [ "$MODE" = "1" ] && echo "$HM" >> "${HIDE_DB}.tmp.$$"
  mv -f "${HIDE_DB}.tmp.$$" "$HIDE_DB"
  collect_historic
}

case "$1" in
  purge_all_offline) purge_all_offline ;;
  purge_macs) purge_macs "$2" ;;
  refresh|"") collect_historic ;;
  service_event|event)
    RAW_EV="$3"; [ -z "$RAW_EV" ] && RAW_EV="$2"
    ACT=$(echo "$RAW_EV" | sed 's/^start_//')
    case "$ACT" in
      cc_hist_refresh) collect_historic ;;
      cc_hist_purge_all) purge_all_offline ;;
      cc_hist_hide_*) set_hide_mac "$(echo "${ACT#cc_hist_hide_}" | sed 's/\(..\)/&:/g; s/:$//')" "1" ;;
      cc_hist_unhide_*) set_hide_mac "$(echo "${ACT#cc_hist_unhide_}" | sed 's/\(..\)/&:/g; s/:$//')" "0" ;;
      cc_hist_purge_*) HEX_P=$(printf '%s' "${ACT#cc_hist_purge_}" | tr -cd '0-9A-Fa-f'); MACS=$(echo "$HEX_P" | sed 's/\(..\)/\\x\1/g' | xargs -0 printf '%b'); purge_macs "$MACS" ;;
    esac
    ;;
esac
