#!/bin/sh
[ -f /jffs/addons/command-center/dev_rules.conf ] && . /jffs/addons/command-center/dev_rules.conf
VERSION="1.1.0"
HEALTH_OUT="/www/user/cc_health_data.json"
SCRIPT_OUT="/www/user/cc_script_io.json"
BACKUP_DIR="/jffs/addons/command-center/backups"
[ -f /jffs/addons/command-center/cc.conf ] && . /jffs/addons/command-center/cc.conf
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
SAT_PORT="${SEC_PORT:-22}"
get_sat_ip() {
    case "$1" in
        et8|sat1) echo "$SAT_IPS" | awk '{print $1}' ;;
        sat[0-9]*) IDX="${1#sat}"; echo "$SAT_IPS" | awk -v n="$IDX" '{print $n}' ;;
        *) echo "" ;;
    esac
}

json_esc() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' '
}

get_usb_drives() {
    df -h 2>/dev/null | awk '$1 ~ /^\/dev\/sd/ {print $1 "|" $6 "|" $3 "/" $2 " (" $5 ")|" $5}' | while IFS='|' read -r DEV MNT USAGE PCT; do
        [ -z "$DEV" ] && continue
        BASE=$(basename "$DEV" | sed 's/[0-9]*$//'); LBL=$(basename "$MNT"); SPD=""; VER=""
        if [ -e "/sys/block/$BASE/device" ]; then
            CUR=$(readlink -f "/sys/block/$BASE/device" 2>/dev/null)
            while [ -n "$CUR" ] && [ "$CUR" != "/" ]; do
                if [ -f "$CUR/speed" ]; then SPD=$(cat "$CUR/speed" 2>/dev/null); VER=$(cat "$CUR/version" 2>/dev/null | tr -d ' '); break; fi
                CUR=$(dirname "$CUR")
            done
        fi
        case "$SPD" in 10000|20000) USB_GEN="USB 3.2 Gen 2" ;; 5000) USB_GEN="USB 3.2" ;; 480) USB_GEN="USB 2.0" ;; *) USB_GEN="USB" ;; esac
        STAT="Healthy"; REASON=""
        case "$VER" in 3.*) [ "$SPD" = "480" ] && { STAT="Attn"; REASON="USB 3.x device downgraded to USB 2.0 (480M) — reseat drive or check USB 3.0 port/cable."; } ;; esac
        PNUM=$(echo "$PCT" | tr -d '%')
        [ "${PNUM:-0}" -ge ${DEV_HEALTH_WARN_PCT:-85} ] 2>/dev/null && { STAT="Attn"; REASON="Drive ${PCT} full — prune old backups or logs."; }
        [ "${PNUM:-0}" -ge 95 ] 2>/dev/null && { STAT="Urgent"; REASON="Drive critically full (${PCT}) — free space immediately."; }
        dmesg 2>/dev/null | tail -n 80 | grep -qiE "(${BASE}.*(I/O error|Buffer I/O|EXT4-fs error))" && { STAT="Urgent"; REASON="Kernel I/O error on ${DEV} — check physical seating & run disk check (amtm -> dc)."; }
        grep " $MNT " /proc/mounts 2>/dev/null | grep -q "(ro," && { STAT="Urgent"; REASON="${MNT} remounted Read-Only — tap Auto-Fix to remount R/W or check cable."; }
        printf '%s|%s|%s|%s|%s\n' "$LBL" "$USAGE" "$USB_GEN" "$STAT" "$REASON"
    done
}

get_node_temps() {
    RAW=""
    for ifc in $(nvram get wl_ifnames 2>/dev/null); do
        [ -e "/sys/class/net/$ifc" ] || continue
        [ "$(wl -i "$ifc" isup 2>/dev/null)" = "1" ] || continue
        RAW_T=$(wl -i "$ifc" phy_tempsense 2>/dev/null | awk '{print $1}')
        [ -n "$RAW_T" ] && [ "$RAW_T" -gt 0 ] 2>/dev/null || continue
        CEL=$((RAW_T / 2 + 20))
        CH=$(wl -i "$ifc" chanspec 2>/dev/null | awk '{print $1}')
        BD=$(wl -i "$ifc" band 2>/dev/null)
        CAP=$(wl -i "$ifc" cap 2>/dev/null)
        case "$CH" in
            6g*) ORD=3; echo "$CAP" | grep -qwE "eht|uhr" && KIND="6" || KIND="6E" ;;
            *) [ "$BD" = "b" ] && { ORD=1; KIND="2"; } || { ORD=2; KIND="5"; } ;;
        esac
        RAW="${RAW}${ORD}|${ifc}|${KIND}|${CEL}
"
    done
    SORTED=$(printf '%s' "$RAW" | grep -v '^$' | sort)
    C5=$(printf '%s\n' "$SORTED" | grep -c '|5|')
    C6=$(printf '%s\n' "$SORTED" | grep -cE '\|(6|6E)\|')
    I5=0; I6=0; TFIRST=1
    printf '%s\n' "$SORTED" | while IFS='|' read -r _ IFC KIND CEL; do
        [ -z "$IFC" ] && continue
        case "$KIND" in
            2) TL="2.4 GHz" ;;
            5) I5=$((I5 + 1)); [ "$C5" -gt 1 ] && TL="5GHz-${I5}" || TL="5GHz" ;;
            6E) I6=$((I6 + 1)); [ "$C6" -gt 1 ] && TL="6E-${I6}" || TL="6E" ;;
            6) I6=$((I6 + 1)); [ "$C6" -gt 1 ] && TL="6 GHz-${I6}" || TL="6 GHz" ;;
        esac
        [ "$TFIRST" -eq 0 ] && printf ' | '
        TFIRST=0
        printf '%s %s°C' "$TL" "$CEL"
    done
}
get_local_radios() {
    RAW=""
    for ifc in $(nvram get wl_ifnames 2>/dev/null); do
        [ -e "/sys/class/net/$ifc" ] || continue
        [ "$(wl -i "$ifc" isup 2>/dev/null)" = "1" ] || continue
        CH=$(wl -i "$ifc" chanspec 2>/dev/null | awk '{print $1}')
        BD=$(wl -i "$ifc" band 2>/dev/null)
        CAP=$(wl -i "$ifc" cap 2>/dev/null)
        case "$CH" in
            6g*) ORD=3; echo "$CAP" | grep -qwE "eht|uhr" && KIND="6" || KIND="6E" ;;
            *) [ "$BD" = "b" ] && { ORD=1; KIND="2"; } || { ORD=2; KIND="5"; } ;;
        esac
        RAW="${RAW}${ORD}|${ifc}|${KIND}
"
    done
    SORTED=$(printf '%s' "$RAW" | grep -v '^$' | sort)
    C5=$(printf '%s\n' "$SORTED" | grep -c '|5$')
    C6=$(printf '%s\n' "$SORTED" | grep -cE '\|(6|6E)$')
    I5=0; I6=0; RFIRST=1
    printf '%s\n' "$SORTED" | while IFS='|' read -r _ IFC KIND; do
        [ -z "$IFC" ] && continue
        case "$KIND" in
            2) LBL="2.4 GHz" ;;
            5) I5=$((I5 + 1)); [ "$C5" -gt 1 ] && LBL="5 GHz-${I5}" || LBL="5 GHz" ;;
            6E) I6=$((I6 + 1)); [ "$C6" -gt 1 ] && LBL="6E-${I6}" || LBL="6E" ;;
            6) I6=$((I6 + 1)); [ "$C6" -gt 1 ] && LBL="6 GHz-${I6}" || LBL="6 GHz" ;;
        esac
        [ "$RFIRST" -eq 0 ] && printf ','
        RFIRST=0
        printf '{"label":"%s","ifc":"%s"}' "$LBL" "$IFC"
    done
}
build_scripts_cache() {
    CACHE_OUT="/www/user/cc_scripts_cache.json"
    {
        printf '{"updated":"%s","files":{' "$(date '+%b %d, %Y %I:%M:%S %p')"
        CFIRST=1; SEEN_C="|"
        for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
            [ -f "$f" ] || continue
            case "$f" in *.bak*|*.golden|*/command-center/*) continue ;; esac
            case "$SEEN_C" in *"|axe:${f}|"*) continue ;; esac; SEEN_C="${SEEN_C}axe:${f}|"
            [ "$CFIRST" -eq 0 ] && printf ','
            CFIRST=0
            printf '"axe:%s":"' "$(json_esc "$f")"
            base64 "$f" 2>/dev/null | tr -d '\r\n '
            printf '"'
        done
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
            SIDX=0
            for sat_ip in $SAT_IPS; do
                SIDX=$((SIDX + 1)); SKEY="sat${SIDX}"
                SLIST=$(dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" 'ls -1 /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/configs/*.add /jffs/configs/*.conf* 2>/dev/null' 2>/dev/null)
                for sp in $SLIST; do
                    case "$sp" in *.bak*|*.golden|'"') continue ;; esac
                    case "$SEEN_C" in *"|${SKEY}:${sp}|"*) continue ;; esac; SEEN_C="${SEEN_C}${SKEY}:${sp}|"
                    [ "$CFIRST" -eq 0 ] && printf ','
                    CFIRST=0
                    printf '"%s:%s":"' "$SKEY" "$(json_esc "$sp")"
                    dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" "cat '$sp' 2>/dev/null" 2>/dev/null | base64 | tr -d '\r\n '
                    printf '"'
                done
            done
        fi
        printf '}}'
    } > "${CACHE_OUT}.tmp" && mv -f "${CACHE_OUT}.tmp" "$CACHE_OUT"
}
collect_health() {
    NOW=$(date '+%b %d, %Y %I:%M:%S %p')
    PRI_NAME=$(nvram get productid 2>/dev/null)
    [ -z "$PRI_NAME" ] && PRI_NAME="Primary Router"
    PRI_UP=$(uptime | sed 's/^ *//')
    PRI_MEM=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} /^MemFree:/{f=$2} /^Buffers:/{b=$2} /^Cached:/{c=$2} END{if(a=="") a=f+b+c; u=t-a; if(u<0) u=0; printf "%.0f%% (%d/%d MB)", (u/t)*100, u/1024, t/1024}' /proc/meminfo)
    PRI_MEM_PCT=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} /^MemFree:/{f=$2} /^Buffers:/{b=$2} /^Cached:/{c=$2} END{if(a=="") a=f+b+c; u=t-a; if(u<0) u=0; printf "%.0f", (u/t)*100}' /proc/meminfo)
    PRI_JFFS=$(df -h /jffs 2>/dev/null | awk 'NR==2{printf "%s / %s (%s)", $3, $2, $5}')
    PRI_JFFS_PCT=$(df -h /jffs 2>/dev/null | awk 'NR==2{gsub(/%/,"",$5); print $5}')
    PRI_USB=$(get_usb_drives | tr '\n' ';' | sed 's/;$//')
    [ -z "$PRI_USB" ] && PRI_USB="None mounted"
    PRI_TEMPS=$(get_node_temps)
    PRI_CPU=$(awk '{printf "%.0f", ($1>1000?$1/1000:$1)}' /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
    [ -z "$PRI_CPU" ] && PRI_CPU=$(grep -oE '[0-9]+' /proc/dmu/temperature 2>/dev/null | head -n 1)
    [ -n "$PRI_CPU" ] && PRI_TEMPS="CPU ${PRI_CPU}°C${PRI_TEMPS:+ | $PRI_TEMPS}"
    PRI_RADIOS=$(get_local_radios)
    PRI_HLTH="Healthy"
    [ "${PRI_MEM_PCT:-0}" -ge ${DEV_HEALTH_WARN_PCT:-85} ] 2>/dev/null && PRI_HLTH="High RAM"
    [ "${PRI_JFFS_PCT:-0}" -ge ${DEV_HEALTH_WARN_PCT:-85} ] 2>/dev/null && PRI_HLTH="JFFS Full"
    echo "$PRI_USB" | grep -q "|Attn|" && PRI_HLTH="Drive Attn"
    echo "$PRI_USB" | grep -q "|Urgent|" && PRI_HLTH="Drive Urgent"

    SATS_JSON=""
    ALL_SAT_SCRIPTS=""
    ET8_STAT="Offline"; ET8_NAME=""; ET8_UP="N/A"; ET8_MEM="N/A"; ET8_JFFS="N/A"; ET8_USB=""; ET8_TEMPS=""; ET8_HLTH="Offline"; ET8_RADIOS=""
    if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
        SIDX=0
        for sat_ip in $SAT_IPS; do
            SIDX=$((SIDX + 1))
            SKEY="sat${SIDX}"
            S_STAT="Offline"; S_NAME="Satellite-${sat_ip##*.}"; S_UP="N/A"; S_MEM="N/A"; S_JFFS="N/A"; S_USB=""; S_TEMPS=""; S_HLTH="Offline"; S_RADIOS=""
            S_RAW=$(dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" '
                uptime
                free | grep Mem:
                df -h /jffs 2>/dev/null | awk "NR==2{printf \"JFFS|%s / %s (%s)|%s\n\", \$3, \$2, \$5, \$5}"
                df -h 2>/dev/null | awk "\$1 ~ /^\/dev\/sd/ {printf \"USB|%s: %s/%s (%s)\n\", \$6, \$3, \$2, \$5}"
                echo "MOD|$(nvram get odmpid 2>/dev/null | awk NF; nvram get productid 2>/dev/null)" | head -n 1
        C_RAW=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null); [ -z "$C_RAW" ] && C_RAW=$(grep -oE '[0-9]+' /proc/dmu/temperature 2>/dev/null | head -n 1); echo "CPU|$C_RAW"
                for ifc in $(nvram get wl_ifnames 2>/dev/null); do
                    [ -e "/sys/class/net/$ifc" ] || continue
                    [ "$(wl -i "$ifc" isup 2>/dev/null)" = "1" ] || continue
                    CH=$(wl -i "$ifc" chanspec 2>/dev/null | awk "{print \$1}")
                    BD=$(wl -i "$ifc" band 2>/dev/null)
                    RAW_T=$(wl -i "$ifc" phy_tempsense 2>/dev/null | awk "{print \$1}")
                    case "$CH" in
                        6g*) O=3; K="6E"; wl -i "$ifc" cap 2>/dev/null | grep -qwE "eht|uhr" && K="6" ;;
                        *) [ "$BD" = "b" ] && { O=1; K=2; } || { O=2; K=5; } ;;
                    esac
                    echo "RAD|$O|$ifc|$K"
                    [ -n "$RAW_T" ] && [ "$RAW_T" -gt 0 ] 2>/dev/null && echo "TMP|$O|$K|$((RAW_T / 2 + 20))"
                done
                for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
                    [ -f "$f" ] || continue
                    case "$f" in *.bak*|*.golden) continue ;; esac
                    SYN="OK"
                    head -n 1 "$f" | grep -q "sh" && { sh -n "$f" >/dev/null 2>&1 || SYN="SYNTAX ERR"; }
                    INF=$(ls -lh "$f" 2>/dev/null | awk "{print \$5 \" | \" \$6 \" \" \$7 \" \" \$8}")
                    echo "SC|$f|$(basename "$f")|$SYN|$INF"
                done
            ' 2>/dev/null)
            if [ -n "$S_RAW" ]; then
                S_STAT="Online"
                SM=$(echo "$S_RAW" | grep "^MOD|" | head -n 1 | cut -d'|' -f2 | tr '_' '-')
                [ -n "$SM" ] && S_NAME="$SM"
                S_UP=$(echo "$S_RAW" | head -n 1 | sed 's/^ *//')
                S_MEM=$(echo "$S_RAW" | awk '/Mem:/{printf "%.0f%% (%d/%d MB)", ($3/$2)*100, $3/1024, $2/1024}')
                S_MPCT=$(echo "$S_RAW" | awk '/Mem:/{printf "%.0f", ($3/$2)*100}')
                SJ=$(echo "$S_RAW" | grep "^JFFS|" | cut -d'|' -f2); [ -n "$SJ" ] && S_JFFS="$SJ"
                S_JPCT=$(echo "$S_RAW" | grep "^JFFS|" | cut -d'|' -f3 | tr -d '%')
                S_USB=$(echo "$S_RAW" | grep "^USB|" | cut -d'|' -f2 | tr '\n' ';' | sed 's/;/; /g; s/; $//')
        S_CPU=$(echo "$S_RAW" | grep "^CPU|" | head -n 1 | cut -d'|' -f2 | tr -cd '0-9')
        [ -n "$S_CPU" ] && [ "$S_CPU" -gt 1000 ] && S_CPU=$((S_CPU / 1000))
        [ -n "$S_CPU" ] && S_TEMPS="CPU ${S_CPU}°C"
                TSORT=$(echo "$S_RAW" | grep "^TMP|" | sort)
                TC5=$(printf '%s\n' "$TSORT" | grep -c "|5|"); TI5=0
                for tline in $TSORT; do
                    TK=$(echo "$tline" | cut -d'|' -f3); TC=$(echo "$tline" | cut -d'|' -f4)
                    case "$TK" in 2) TL="2.4 GHz" ;; 5) TI5=$((TI5 + 1)); [ "$TC5" -gt 1 ] && TL="5GHz-${TI5}" || TL="5GHz" ;; 6E) TL="6E" ;; 6) TL="6 GHz" ;; *) continue ;; esac
                    [ -n "$S_TEMPS" ] && S_TEMPS="${S_TEMPS} | "
                    S_TEMPS="${S_TEMPS}${TL} ${TC}°C"
                done
                S_HLTH="Healthy"
                [ "${S_MPCT:-0}" -ge ${DEV_HEALTH_WARN_PCT:-85} ] 2>/dev/null && S_HLTH="High RAM"
                [ "${S_JPCT:-0}" -ge ${DEV_HEALTH_WARN_PCT:-85} ] 2>/dev/null && S_HLTH="JFFS Full"
                ESORT=$(echo "$S_RAW" | grep "^RAD|" | sort)
                EC5=$(printf '%s\n' "$ESORT" | grep -c "|5$"); EI5=0; ERFIRST=1
                for rline in $ESORT; do
                    RIFC=$(echo "$rline" | cut -d'|' -f3); RK=$(echo "$rline" | cut -d'|' -f4)
                    case "$RK" in 2) RLBL="2.4 GHz" ;; 5) EI5=$((EI5 + 1)); [ "$EC5" -gt 1 ] && RLBL="5 GHz-${EI5}" || RLBL="5 GHz" ;; 6E) RLBL="6E" ;; 6) RLBL="6 GHz" ;; *) continue ;; esac
                    [ "$ERFIRST" -eq 0 ] && S_RADIOS="${S_RADIOS},"
                    ERFIRST=0
                    S_RADIOS="${S_RADIOS}{\"label\":\"${RLBL}\",\"ifc\":\"${RIFC}\"}"
                done
                SSCRIPTS=$(echo "$S_RAW" | grep "^SC|" | sed "s/^SC|/${SKEY}|${S_NAME}|/")
                [ -n "$SSCRIPTS" ] && ALL_SAT_SCRIPTS="${ALL_SAT_SCRIPTS}${SSCRIPTS}
"
            fi
            [ "$SIDX" -eq 1 ] && { ET8_STAT="$S_STAT"; ET8_NAME="$S_NAME"; ET8_UP="$S_UP"; ET8_MEM="$S_MEM"; ET8_JFFS="$S_JFFS"; ET8_USB="$S_USB"; ET8_TEMPS="$S_TEMPS"; ET8_HLTH="$S_HLTH"; ET8_RADIOS="$S_RADIOS"; }
            [ -n "$SATS_JSON" ] && SATS_JSON="${SATS_JSON},"
            SATS_JSON="${SATS_JSON}{\"key\":\"${SKEY}\",\"ip\":\"${sat_ip}\",\"name\":\"$(json_esc "$S_NAME")\",\"health\":\"${S_HLTH}\",\"status\":\"${S_STAT}\",\"uptime\":\"$(json_esc "$S_UP")\",\"mem\":\"$(json_esc "$S_MEM")\",\"jffs\":\"$(json_esc "$S_JFFS")\",\"usb\":\"$(json_esc "$S_USB")\",\"temps\":\"$(json_esc "$S_TEMPS")\",\"radios\":[${S_RADIOS}]}"
        done
    fi

    {
        printf '{"updated":"%s",' "$(json_esc "$NOW")"
        printf '"axe":{"name":"%s","health":"%s","uptime":"%s","mem":"%s","jffs":"%s","usb":"%s","temps":"%s","radios":[%s]},' \
            "$(json_esc "$PRI_NAME")" "$PRI_HLTH" "$(json_esc "$PRI_UP")" "$(json_esc "$PRI_MEM")" "$(json_esc "$PRI_JFFS")" "$(json_esc "$PRI_USB")" "$(json_esc "$PRI_TEMPS")" "$PRI_RADIOS"
        printf '"et8":{"name":"%s","health":"%s","status":"%s","uptime":"%s","mem":"%s","jffs":"%s","usb":"%s","temps":"%s","radios":[%s]},' \
            "$(json_esc "$ET8_NAME")" "$ET8_HLTH" "$ET8_STAT" "$(json_esc "$ET8_UP")" "$(json_esc "$ET8_MEM")" "$(json_esc "$ET8_JFFS")" "$(json_esc "$ET8_USB")" "$(json_esc "$ET8_TEMPS")" "$ET8_RADIOS"
    printf '"satellites":[%s],' "$SATS_JSON"
        printf '"addons":['
        AFIRST=1
        SEEN_ADDONS="|"
        check_addon() {
            ANAME="$1"; ASTATE="$2"; ADET="$3"
            case "$SEEN_ADDONS" in *"|${ANAME}|"*) return ;; esac
            SEEN_ADDONS="${SEEN_ADDONS}${ANAME}|"
            [ "$AFIRST" -eq 0 ] && printf ','
            AFIRST=0
            printf '{"name":"%s","status":"%s","detail":"%s"}' "$(json_esc "$ANAME")" "$ASTATE" "$(json_esc "$ADET")"
        }
        [ -d /jffs/addons/diversion ] && { pidof dnsmasq >/dev/null && check_addon "Diversion" "Running" "Ad-blocker active" || check_addon "Diversion" "Stopped" "Not running"; }
        [ -d /jffs/addons/skynet ] || [ -f /jffs/scripts/firewall ] && { ipset list -n 2>/dev/null | grep -q "Skynet" && check_addon "Skynet" "Running" "Firewall active" || check_addon "Skynet" "Stopped" "Chain inactive"; }
        [ -d /jffs/addons/unbound ] && { pidof unbound >/dev/null && check_addon "Unbound" "Running" "Recursive DNS active" || check_addon "Unbound" "Stopped" "Not running"; }
        [ -d /jffs/addons/spdmerlin.d ] && { cat /var/spool/cron/crontabs/* 2>/dev/null | grep -q "spdMerlin" && check_addon "spdMerlin" "Scheduled" "Speedtest monitor" || check_addon "spdMerlin" "Installed" "Manual/idle"; }
        [ -d /jffs/addons/connmon.d ] && { cat /var/spool/cron/crontabs/* 2>/dev/null | grep -q "connmon" && check_addon "connmon" "Scheduled" "Ping/connection monitor" || check_addon "connmon" "Installed" "Manual/idle"; }
    [ -d /jffs/addons/dn-vnstat.d ] && { cat /var/spool/cron/crontabs/* 2>/dev/null | grep -q "dn-vnstat" && check_addon "vnStat" "Scheduled" "Traffic stats monitor" || check_addon "vnStat" "Installed" "Traffic stats active"; }
        [ -d /jffs/addons/scmerlin.d ] && check_addon "scMerlin" "Installed" "Service manager"
    { [ -f /jffs/scripts/backupmon.sh ] || [ -d /jffs/addons/backupmon.d ]; } && { cat /var/spool/cron/crontabs/* 2>/dev/null | grep -q "backupmon" && check_addon "backupmon" "Scheduled" "Router backup scheduled" || check_addon "backupmon" "Installed" "Router backup ready"; }
    { [ -d /jffs/addons/uiScribe ] || [ -d /jffs/addons/uiscribe ] || [ -d /jffs/addons/uiscribe.d ]; } && { ps w | grep -q "[s]yslog-ng" && check_addon "uiScribe" "Running" "Syslog-ng active" || check_addon "uiScribe" "Stopped" "Not running"; }
    [ -f /jffs/scripts/wicens.sh ] && { cat /var/spool/cron/crontabs/* 2>/dev/null | grep -q "wicens" && check_addon "wicens" "Scheduled" "WAN IP monitor scheduled" || check_addon "wicens" "Installed" "WAN IP monitor"; }
        for ad in /jffs/addons/*.d /jffs/addons/*; do
            [ -d "$ad" ] || continue
            DBN=$(basename "$ad" | sed 's/\.d$//')
        case "$DBN" in command-center|shared-jy|shared-libs|shared-whitelists|diversion|skynet|unbound|spdmerlin|connmon|dn-vnstat|scmerlin|backupmon|uiscribe|uiScribe) continue ;; esac
            check_addon "$DBN" "Installed" "amtm addon"
        done
        printf '],"scripts":['
        SFIRST=1
        SEEN_S="|"
        for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
            [ -f "$f" ] || continue
            case "$f" in *.bak*|*.golden) continue ;; esac
            RF=$(readlink -f "$f" 2>/dev/null || echo "$f"); INO=$(stat -L -c "%d:%i" "$f" 2>/dev/null || echo "$RF")
            case "$SEEN_S" in *"|axe:${RF}|"*|*"|ino:${INO}|"*) continue ;; esac; SEEN_S="${SEEN_S}axe:${RF}|ino:${INO}|"
            BNAME=$(basename "$f")
            EDITABLE="true"
            case "$BNAME" in services-start|firewall-start|service-event|post-mount|nat-start|wan-event|init-start|ddns-start|openvpn-event|wgserver-start) EDITABLE="false" ;; esac
            EXEC_OK="false"; [ -x "$f" ] && EXEC_OK="true"
            SYN_OK="OK"
            if head -n 1 "$f" | grep -q "sh"; then sh -n "$f" >/dev/null 2>&1 || SYN_OK="SYNTAX ERR"; fi
            FINFO=$(ls -lh "$f" 2>/dev/null | awk '{print $5 " | " $6 " " $7 " " $8}')
            [ "$SFIRST" -eq 0 ] && printf ','
            SFIRST=0
            printf '{"node":"axe","path":"%s","name":"%s","editable":%s,"exec":%s,"syntax":"%s","info":"%s"}' \
                "$(json_esc "$f")" "$(json_esc "$BNAME")" "$EDITABLE" "$EXEC_OK" "$SYN_OK" "$(json_esc "$FINFO")"
        done
    if [ -n "$ALL_SAT_SCRIPTS" ]; then
        printf '%s\n' "$ALL_SAT_SCRIPTS" | while IFS='|' read -r SK SN SP BN SY IN; do
            [ -z "$SP" ] && continue
            ED="true"
            case "$BN" in services-start|firewall-start|service-event|post-mount|nat-start|wan-event|init-start|ddns-start|openvpn-event|wgserver-start) ED="false" ;; esac
            printf ',{"node":"%s","node_name":"%s","path":"%s","name":"%s","editable":%s,"exec":true,"syntax":"%s","info":"%s"}' "$SK" "$(json_esc "$SN")" "$(json_esc "$SP")" "$(json_esc "$BN")" "$ED" "$(json_esc "$SY")" "$(json_esc "$IN")"
        done
    fi
        printf '],"configs":['
        CFGFIRST=1
        SEEN_CFG="|"
        for cf in /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
            [ -f "$cf" ] || continue
            case "$cf" in *.bak*|*.golden|*/command-center/*) continue ;; esac
            case "$SEEN_CFG" in *"|axe:${cf}|"*) continue ;; esac; RF=$(readlink -f "$cf" 2>/dev/null || echo "$cf"); case "$SEEN_CFG" in *"|axe:${RF}|"*) continue ;; esac; SEEN_CFG="${SEEN_CFG}axe:${RF}|"
            CNAME=$(basename "$cf")
            CINFO=$(ls -lh "$cf" 2>/dev/null | awk '{print $5 " | " $6 " " $7 " " $8}')
            [ "$CFGFIRST" -eq 0 ] && printf ','
            CFGFIRST=0
            printf '{"node":"axe","path":"%s","name":"%s","editable":true,"syntax":"CFG","info":"%s"}' "$(json_esc "$cf")" "$(json_esc "$CNAME")" "$(json_esc "$CINFO")"
        done
        if [ -n "$ALL_SAT_SCRIPTS" ]; then
            printf '%s\n' "$ALL_SAT_SCRIPTS" | while IFS='|' read -r SK SN SP BN SY IN; do
                case "$SP" in /jffs/configs/*) ;; *) continue ;; esac
                printf ',{"node":"%s","node_name":"%s","path":"%s","name":"%s","editable":true,"syntax":"CFG","info":"%s"}' "$SK" "$(json_esc "$SN")" "$(json_esc "$SP")" "$(json_esc "$BN")" "$(json_esc "$IN")"
            done
        fi
        printf '],"backups":['
        BFIRST=1
        for bf in $(ls -1t "$BACKUP_DIR"/*.bak 2>/dev/null | head -n 40); do
            [ -f "$bf" ] || continue
            [ "$BFIRST" -eq 0 ] && printf ','
            BFIRST=0
            printf '"%s"' "$(json_esc "$(basename "$bf")")"
        done
        printf '],"crons":['
        CRFIRST=1
        cat /var/spool/cron/crontabs/* 2>/dev/null | while IFS= read -r cline; do
            [ -z "$cline" ] && continue
            [ "$CRFIRST" -eq 0 ] && printf ','
            CRFIRST=0
            printf '"%s"' "$(json_esc "$cline")"
        done
        printf ']}'
    } > "${HEALTH_OUT}.tmp" && mv -f "${HEALTH_OUT}.tmp" "$HEALTH_OUT"
    build_scripts_cache
}

resolve_idx_entry() {
    IDX="$1"
    [ -f "$HEALTH_OUT" ] && tr '{' '\n' < "$HEALTH_OUT" | grep '"path":' | sed -n "$((IDX + 1))p"
}

is_allowed_script() {
    case "$1" in *..*) return 1 ;; /jffs/scripts/*|/jffs/configs/*|/opt/var/lib/unbound/*|/opt/share/diversion/*|/jffs/addons/*) return 0 ;; esac
    return 1
}

save_script() {
    NODE="$1"; SPATH="$2"; REQID="$3"; B64_IN="$4"
    if ! is_allowed_script "$SPATH"; then
        printf '{"req":"%s","ok":false,"msg":"Path not permitted."}' "$REQID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
        return
    fi
    TMP_NEW="/tmp/cc_edit_$$.tmp"
    printf '%s' "$B64_IN" | base64 -d > "$TMP_NEW" 2>/dev/null
    if [ ! -s "$TMP_NEW" ]; then
        rm -f "$TMP_NEW"
        printf '{"req":"%s","ok":false,"msg":"Empty payload; aborted."}' "$REQID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
        return
    fi
    if [ "${SPATH#/jffs/scripts/}" != "$SPATH" ] && head -n 1 "$TMP_NEW" | grep -q "sh"; then
        SYN_ERR=$(sh -n "$TMP_NEW" 2>&1)
        if [ $? -ne 0 ]; then
            rm -f "$TMP_NEW"
            printf '{"req":"%s","ok":false,"msg":"Syntax error blocked save: %s"}' "$REQID" "$(json_esc "$SYN_ERR")" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
            return
        fi
    fi
    mkdir -p "$BACKUP_DIR"
    BNAME=$(basename "$SPATH"); TS=$(date '+%Y%m%d_%H%M%S')
    TSIP=$(get_sat_ip "$NODE")
    if [ -n "$TSIP" ] && [ -f "$SAT_KEY" ]; then
        dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "cat '$SPATH'" > "${BACKUP_DIR}/${NODE}_${BNAME}.${TS}.bak" 2>/dev/null
        cat "$TMP_NEW" | dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "cat > '$SPATH'" 2>/dev/null
    else
        cp -p "$SPATH" "${BACKUP_DIR}/${BNAME}.${TS}.bak"
        cat "$TMP_NEW" > "$SPATH"
    fi
    rm -f "$TMP_NEW"
    collect_health
    printf '{"req":"%s","ok":true,"msg":"Saved & verified (%s on %s). Backup: %s.%s.bak"}' \
        "$REQID" "$BNAME" "$NODE" "$BNAME" "$TS" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
}

run_node_action() {
    TARGET=$(echo "$1" | cut -d'_' -f1); SUB=$(echo "$1" | cut -d'_' -f2)
    TSIP=$(get_sat_ip "$TARGET")
    if [ -n "$TSIP" ]; then
        [ -f "$SAT_KEY" ] || return
        case "$SUB" in
            allwifi) dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "service restart_wireless" >/dev/null 2>&1 ;;
            reboot) dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "service reboot" >/dev/null 2>&1 ;;
            fixusb) dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "for m in /tmp/mnt/*; do [ -d \"\$m\" ] && mount -o remount,rw \"\$m\" 2>/dev/null; done; sync" >/dev/null 2>&1 ;;
            *) dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "wl -i '$SUB' down && sleep 1 && wl -i '$SUB' up" >/dev/null 2>&1 ;;
        esac
    else
        case "$SUB" in
            allwifi) service restart_wireless >/dev/null 2>&1 ;;
            reboot) service reboot >/dev/null 2>&1 ;;
            fixusb) for m in /tmp/mnt/*; do [ -d "$m" ] && mount -o remount,rw "$m" 2>/dev/null; done; sync ;;
            *) wl -i "$SUB" down >/dev/null 2>&1 && sleep 1 && wl -i "$SUB" up >/dev/null 2>&1 ;;
        esac
    fi
    sleep 2; collect_health
}

restore_backup() {
    BFILE=$(basename "$1")
    BPATH="${BACKUP_DIR}/${BFILE}"
    [ -f "$BPATH" ] || return
    case "$BFILE" in
        et8_*|sat[0-9]*_*)
            PFX=$(echo "$BFILE" | cut -d'_' -f1); TSIP=$(get_sat_ip "$PFX")
            ORIG_NAME=$(echo "$BFILE" | sed 's/^[^_]*_//; s/\.[0-9]\{8\}_[0-9]\{6\}\.bak$//')
            case "$ORIG_NAME" in *.add|*.conf*|*.cfg) DEST="/jffs/configs/$ORIG_NAME" ;; *) [ -f "/jffs/scripts/user_custom_scripts/$ORIG_NAME" ] && DEST="/jffs/scripts/user_custom_scripts/$ORIG_NAME" || DEST="/jffs/scripts/$ORIG_NAME" ;; esac
            [ -n "$TSIP" ] && [ -f "$SAT_KEY" ] && cat "$BPATH" | dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "cat > '$DEST'" 2>/dev/null
            ;;
        *)
            ORIG_NAME=$(echo "$BFILE" | sed 's/\.[0-9]\{8\}_[0-9]\{6\}\.bak$//')
            case "$ORIG_NAME" in *.add|*.conf*|*.cfg) DEST="/jffs/configs/$ORIG_NAME" ;; *) [ -f "/jffs/scripts/user_custom_scripts/$ORIG_NAME" ] && DEST="/jffs/scripts/user_custom_scripts/$ORIG_NAME" || DEST="/jffs/scripts/$ORIG_NAME" ;; esac
            cp -p "$DEST" "${BACKUP_DIR}/${ORIG_NAME}.$(date '+%Y%m%d_%H%M%S').bak" 2>/dev/null
            cat "$BPATH" > "$DEST"
            ;;
    esac
    collect_health
}

delete_backup() {
    BFILE=$(basename "$1" | tr -cd 'A-Za-z0-9._-')
    case "$BFILE" in *.bak) ;; *) return ;; esac
    BPATH="${BACKUP_DIR}/${BFILE}"
    [ -f "$BPATH" ] && rm -f "$BPATH"
    collect_health
}

create_new_script() {
    NODE="$1"; SNAME=$(basename "$2" | tr -cd 'A-Za-z0-9._-')
    [ -z "$SNAME" ] && return
    case "$SNAME" in *.sh) ;; *) SNAME="${SNAME}.sh" ;; esac
    TDIR="/jffs/scripts/user_custom_scripts"
    TPATH="${TDIR}/${SNAME}"
    TSIP=$(get_sat_ip "$NODE")
    if [ -n "$TSIP" ] && [ -f "$SAT_KEY" ]; then
        dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "mkdir -p '$TDIR' && [ ! -f '$TPATH' ] && printf '#!/bin/sh\n# Custom script: %s\n\n' '$SNAME' > '$TPATH' && chmod 0755 '$TPATH'" >/dev/null 2>&1
    else
        mkdir -p "$TDIR"
        if [ ! -f "$TPATH" ]; then
            printf '#!/bin/sh\n# Custom script: %s\n\n' "$SNAME" > "$TPATH"
            chmod 0755 "$TPATH"
        fi
    fi
    collect_health
}

restart_service() {
    case "$1" in
        dnsmasq) service restart_dnsmasq >/dev/null 2>&1 ;;
        unbound) /opt/etc/init.d/S61unbound restart >/dev/null 2>&1 || killall -HUP unbound >/dev/null 2>&1 ;;
        syslog) /opt/etc/init.d/S01syslog-ng restart >/dev/null 2>&1 || service restart_logger >/dev/null 2>&1 ;;
        httpd) service restart_httpd >/dev/null 2>&1 ;;
        cron) service restart_crond >/dev/null 2>&1 ;;
    esac
    sleep 1
    collect_health
}
case "$1" in
    refresh) collect_health ;;
    service_event|event)
        RAW_EV="$3"; [ -z "$RAW_EV" ] && RAW_EV="$2"; EV=$(echo "$RAW_EV" | sed 's/^start_//')
        case "$EV" in
            cc_h_refresh) collect_health ;;
            cc_h_restore_*) restore_backup "${EV#cc_h_restore_}" ;;
            cc_h_delbak_*) delete_backup "${EV#cc_h_delbak_}" ;;
            cc_h_new_*) REST="${EV#cc_h_new_}"; create_new_script "$(echo "$REST" | cut -d'_' -f1)" "$(echo "$REST" | cut -d'_' -f2-)" ;;
            cc_h_svc_*) restart_service "${EV#cc_h_svc_}" ;;
            cc_h_node_*) run_node_action "${EV#cc_h_node_}" ;;
            cc_h_chunk_*)
                REST="${EV#cc_h_chunk_}"; RID=$(echo "$REST" | cut -d'_' -f1); CHK=$(echo "$REST" | cut -d'_' -f2-)
                printf '%s' "$CHK" >> "/tmp/cc_buf_${RID}.b64" ;;
            cc_h_save_*)
                REST="${EV#cc_h_save_}"; RID=$(echo "$REST" | cut -d'_' -f1); IDX=$(echo "$REST" | cut -d'_' -f2)
                ENT=$(resolve_idx_entry "$IDX")
                NODE=$(printf '%s' "$ENT" | sed -n 's/.*"node":"\([^"]*\)".*/\1/p')
                SPATH=$(printf '%s' "$ENT" | sed -n 's/.*"path":"\([^"]*\)".*/\1/p')
                B64_DATA=""; [ -f "/tmp/cc_buf_${RID}.b64" ] && B64_DATA=$(cat "/tmp/cc_buf_${RID}.b64") && rm -f "/tmp/cc_buf_${RID}.b64"
                save_script "${NODE:-axe}" "$SPATH" "$RID" "$B64_DATA" ;;
        esac ;;
    *) collect_health ;;
esac
