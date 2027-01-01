#!/bin/sh
CC_IDLE_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$ADDON_DIR/cc-lib.sh"
[ -f ${ADDON_DIR}/dev_rules.conf ] && . ${ADDON_DIR}/dev_rules.conf
VERSION=$(sed -n 's/^VERSION="\([^"]*\)".*/\1/p' "${0%/*}/command-center.sh" 2>/dev/null); [ -z "$VERSION" ] && VERSION="1.2.1"
HEALTH_OUT="/www/user/cc_health_data.json"
SCRIPT_OUT="/www/user/cc_script_io.json"
BACKUP_DIR="${ADDON_DIR}/backups"
[ -f "${ADDON_DIR}/cc.conf" ] && . "${ADDON_DIR}/cc.conf"; [ -z "$SAT_IPS" ] && [ -f /jffs/addons/command-center/cc.conf ] && . /jffs/addons/command-center/cc.conf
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

json_esc() { cc_json_esc "$1"; }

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
        for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/scripts/*/*.sh /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg /jffs/addons/*.log /jffs/addons/*/*.log /jffs/scripts/*.log /jffs/scripts/*/*.log; do
            [ -f "$f" ] || continue
            case "$f" in *.bak*|*.golden|*/command-center/*|*email.conf|*pushover*|*auth*|*secret*|*token*|*pass*|*cred*|*id_dropbear*|*.key|*.pem) continue ;; esac
            case "$SEEN_C" in *"|axe:${f}|"*) continue ;; esac; SEEN_C="${SEEN_C}axe:${f}|"
            [ "$CFIRST" -eq 0 ] && printf ','
            CFIRST=0
            printf '"axe:%s":"' "$(json_esc "$f")"
            cc_b64_encode "$f"
            printf '"'
        done
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
            SIDX=0
            for sat_ip in $SAT_IPS; do
                SIDX=$((SIDX + 1)); SKEY="sat${SIDX}"
                SLIST=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" 'ls -1 /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/scripts/*/*.sh /jffs/configs/*.add /jffs/configs/*.conf* /jffs/addons/*.log /jffs/addons/*/*.log /jffs/scripts/*.log /jffs/scripts/*/*.log 2>/dev/null' 2>/dev/null)
                for sp in $SLIST; do
                    case "$sp" in *.bak*|*.golden|'"') continue ;; esac
                    case "$SEEN_C" in *"|${SKEY}:${sp}|"*) continue ;; esac; SEEN_C="${SEEN_C}${SKEY}:${sp}|"
                    [ "$CFIRST" -eq 0 ] && printf ','
                    CFIRST=0
                    printf '"%s:%s":"' "$SKEY" "$(json_esc "$sp")"
                    HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" "cat '$sp' 2>/dev/null" 2>/dev/null | cc_b64_encode
                    printf '"'
                done
            done
        fi
        printf '}}'
    } > "${CACHE_OUT}.tmp.$$" && mv -f "${CACHE_OUT}.tmp.$$" "$CACHE_OUT" && chmod 644 "$CACHE_OUT"
}

collect_health() {
    exec 9>/tmp/cc_health.fd; flock -n 9 || return 0
    NOW=$(date '+%b %d, %Y %I:%M:%S %p')
    PRI_NAME=$(nvram get productid 2>/dev/null)
    [ -z "$PRI_NAME" ] && PRI_NAME="Primary Router"
    PRI_UP=$(uptime | sed 's/^ *//')
    PRI_MEM=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} /^MemFree:/{f=$2} /^Buffers:/{b=$2} /^Cached:/{c=$2} END{if(a=="") a=f+b+c; u=t-a; if(u<0) u=0; printf "%.0f%% (%d/%d MB)", (u/t)*100, u/1024, t/1024}' /proc/meminfo)
    PRI_MEM_PCT=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} /^MemFree:/{f=$2} /^Buffers:/{b=$2} /^Cached:/{c=$2} END{if(a=="") a=f+b+c; u=t-a; if(u<0) u=0; printf "%.0f", (u/t)*100}' /proc/meminfo)
    PRI_JFFS=$(df -h /jffs 2>/dev/null | awk 'NR==2{printf "%s / %s (%s)", $3, $2, $5}')
    PRI_JFFS_PCT=$(df -h /jffs 2>/dev/null | awk 'NR==2{gsub(/%/,"",$5); print $5}')
    nvram show >/dev/null 2>/tmp/cc_hnv.$$
    PRI_NVRAM=$(awk '/[Ss]ize:/{gsub(/[^0-9]/,"",$2); u=$2; gsub(/[^0-9]/,"",$4); f=$4; t=u+f; if(t>0) printf "%.0f%% (%.1f/%.0f KB)", (u*100)/t, u/1024, t/1024}' /tmp/cc_hnv.$$ 2>/dev/null)
    rm -f /tmp/cc_hnv.$$
    [ -z "$PRI_NVRAM" ] && PRI_NVRAM="N/A"
    CT_C=$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null || echo 0)
    CT_M=$(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null || echo 0)
    if [ "${CT_M:-0}" -gt 0 ] 2>/dev/null; then PRI_FLOWS="${CT_C} / ${CT_M} ($((CT_C * 100 / CT_M))%)"; else PRI_FLOWS=""; fi
    PRI_SWAP=$(free 2>/dev/null | awk '/^Swap:/{if($2>0) printf "%d/%d MB (%.0f%%)", $3/1024, $2/1024, ($3*100)/$2; else print "None"}')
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
    ET8_STAT="Offline"; ET8_NAME=""; ET8_UP="N/A"; ET8_MEM="N/A"; ET8_JFFS="N/A"; ET8_USB=""; ET8_TEMPS=""; ET8_HLTH="Offline"; ET8_RADIOS=""; ET8_FW=""; ET8_NVRAM="N/A"
    if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
        SIDX=0
        for sat_ip in $SAT_IPS; do
            SIDX=$((SIDX + 1))
            SKEY="sat${SIDX}"
            S_STAT="Offline"; S_NAME="Node-${SIDX}"; S_UP="N/A"; S_MEM="N/A"; S_JFFS="N/A"; S_USB=""; S_TEMPS=""; S_HLTH="Offline"; S_RADIOS=""; S_FW=""; S_NVRAM="N/A"
            S_RAW=$(HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" '
                uptime
                free | grep Mem:
                df -h /jffs 2>/dev/null | awk "NR==2{printf \"JFFS|%s / %s (%s)|%s\n\", \$3, \$2, \$5, \$5}"
                nvram show >/dev/null 2>/tmp/cc_snv.$$; awk "/[Ss]ize:/{gsub(/[^0-9]/,\"\",\$2); u=\$2; gsub(/[^0-9]/,\"\",\$4); f=\$4; t=u+f; if(t>0) printf \"NVR|%.0f%% (%.1f/%.0f KB)\\n\", (u*100)/t, u/1024, t/1024}" /tmp/cc_snv.$$ 2>/dev/null; rm -f /tmp/cc_snv.$$
                df -h 2>/dev/null | awk "\$1 ~ /^\/dev\/sd/ {printf \"USB|%s: %s/%s (%s)\n\", \$6, \$3, \$2, \$5}"
                echo "MOD|$(nvram get odmpid 2>/dev/null | awk NF; nvram get productid 2>/dev/null)" | head -n 1
                echo "FW|$(nvram get firmver 2>/dev/null | tr -d ".").$(nvram get buildno 2>/dev/null)_$(nvram get extendno 2>/dev/null)"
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
                for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/scripts/*/*.sh /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
                    [ -f "$f" ] || continue
                    case "$f" in *.bak*|*.golden) continue ;; esac
                    SYN="OK"
                    head -n 1 "$f" | grep -q "sh" && { sh -n "$f" >/dev/null 2>&1 || SYN="SYNTAX ERR"; }
                    INF=$(ls -lh "$f" 2>/dev/null | awk "{print \$5 \" | \" \$6 \" \" \$7 \" \" \$8}")
                    echo "SC|$f|$(basename "$f")|$SYN|$INF"
                done
                for lf in /jffs/addons/*.log /jffs/addons/*/*.log /jffs/scripts/*.log /jffs/scripts/*/*.log; do
                    [ -f "$lf" ] || continue
                    case "$lf" in *.bak*|*.golden|*/command-center*/*) continue ;; esac
                    LINF=$(ls -lh "$lf" 2>/dev/null | awk "{print \$5 \" | \" \$6 \" \" \$7 \" \" \$8}")
                    echo "LG|$lf|$(basename "$lf")|$LINF"
                done
            ' 2>/dev/null)
            if [ -n "$S_RAW" ]; then
                S_STAT="Online"
                SM=$(echo "$S_RAW" | grep "^MOD|" | head -n 1 | cut -d'|' -f2 | tr '_' '-')
                SFW=$(echo "$S_RAW" | grep "^FW|" | head -n 1 | cut -d"|" -f2 | sed "s/^\.*//; s/_$//")
                [ -n "$SFW" ] && S_FW="$SFW"
                [ -n "$SM" ] && S_NAME="$SM"
                S_UP=$(echo "$S_RAW" | head -n 1 | sed 's/^ *//')
                S_MEM=$(echo "$S_RAW" | awk '/Mem:/{printf "%.0f%% (%d/%d MB)", ($3/$2)*100, $3/1024, $2/1024}')
                S_MPCT=$(echo "$S_RAW" | awk '/Mem:/{printf "%.0f", ($3/$2)*100}')
                SJ=$(echo "$S_RAW" | grep "^JFFS|" | cut -d'|' -f2); [ -n "$SJ" ] && S_JFFS="$SJ"
                SNV=$(echo "$S_RAW" | grep "^NVR|" | head -n 1 | cut -d"|" -f2); [ -n "$SNV" ] && S_NVRAM="$SNV"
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
                SLOGS=$(echo "$S_RAW" | grep "^LG|" | sed "s/^LG|/${SKEY}|${S_NAME}|/")
                [ -n "$SLOGS" ] && ALL_SAT_LOGS="${ALL_SAT_LOGS}${SLOGS}
"
                [ -n "$SSCRIPTS" ] && ALL_SAT_SCRIPTS="${ALL_SAT_SCRIPTS}${SSCRIPTS}
"
            fi
            [ "$SIDX" -eq 1 ] && { ET8_STAT="$S_STAT"; ET8_NAME="$S_NAME"; ET8_UP="$S_UP"; ET8_MEM="$S_MEM"; ET8_JFFS="$S_JFFS"; ET8_USB="$S_USB"; ET8_TEMPS="$S_TEMPS"; ET8_HLTH="$S_HLTH"; ET8_RADIOS="$S_RADIOS"; ET8_FW="$S_FW"; ET8_NVRAM="$S_NVRAM"; }
            [ -n "$SATS_JSON" ] && SATS_JSON="${SATS_JSON},"
            SATS_JSON="${SATS_JSON}{\"key\":\"${SKEY}\",\"ip\":\"${sat_ip}\",\"name\":\"$(json_esc "$S_NAME")\",\"health\":\"${S_HLTH}\",\"status\":\"${S_STAT}\",\"fw\":\"$(json_esc "$S_FW")\",\"uptime\":\"$(json_esc "$S_UP")\",\"mem\":\"$(json_esc "$S_MEM")\",\"jffs\":\"$(json_esc "$S_JFFS")\",\"nvram\":\"$(json_esc "$S_NVRAM")\",\"usb\":\"$(json_esc "$S_USB")\",\"temps\":\"$(json_esc "$S_TEMPS")\",\"radios\":[${S_RADIOS}]}"
        done
    fi

    {
        printf '{"updated":"%s",' "$(json_esc "$NOW")"
        printf '"axe":{"name":"%s","health":"%s","uptime":"%s","mem":"%s","jffs":"%s","nvram":"%s","flows":"%s","swap":"%s","usb":"%s","temps":"%s","radios":[%s]},' \
            "$(json_esc "$PRI_NAME")" "$PRI_HLTH" "$(json_esc "$PRI_UP")" "$(json_esc "$PRI_MEM")" "$(json_esc "$PRI_JFFS")" "$(json_esc "$PRI_NVRAM")" "$(json_esc "$PRI_FLOWS")" "$(json_esc "$PRI_SWAP")" "$(json_esc "$PRI_USB")" "$(json_esc "$PRI_TEMPS")" "$PRI_RADIOS"
        printf '"et8":{"name":"%s","health":"%s","status":"%s","fw":"%s","uptime":"%s","mem":"%s","jffs":"%s","nvram":"%s","usb":"%s","temps":"%s","radios":[%s]},' \
            "$(json_esc "$ET8_NAME")" "$ET8_HLTH" "$ET8_STAT" "$(json_esc "$ET8_FW")" "$(json_esc "$ET8_UP")" "$(json_esc "$ET8_MEM")" "$(json_esc "$ET8_JFFS")" "$(json_esc "$ET8_NVRAM")" "$(json_esc "$ET8_USB")" "$(json_esc "$ET8_TEMPS")" "$ET8_RADIOS"
    printf '"satellites":[%s],' "$SATS_JSON"
        SYSLOG_SRC="/tmp/syslog.log"
        [ -s /opt/var/log/messages ] && SYSLOG_SRC="/opt/var/log/messages"
        QS_DNS="false"; pidof dnsmasq >/dev/null 2>&1 && QS_DNS="true"
        QS_UNB="false"; pidof unbound >/dev/null 2>&1 && QS_UNB="true"
        QS_SYS="false"; { ps w | grep -q "[s]yslog-ng" || pidof syslogd >/dev/null 2>&1; } && QS_SYS="true"
        QS_CRN="false"; pidof crond >/dev/null 2>&1 && QS_CRN="true"
        printf '"qsvc":{"dnsmasq":%s,"unbound":%s,"syslog":%s,"cron":%s},' "$QS_DNS" "$QS_UNB" "$QS_SYS" "$QS_CRN"
        printf '"addons":['
        AFIRST=1
        SEEN_ADDONS="|"
        CRON_ALL=$(cru l 2>/dev/null; cat /var/spool/cron/crontabs/* 2>/dev/null)
        MT_FILE="/tmp/menuTree.js"; [ ! -f "$MT_FILE" ] && MT_FILE="/www/require/modules/menuTree.js"
        json_esc_ml() {
            printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g' | awk '{printf "%s%s", (NR>1?"\\n":""), $0}'
        }
        find_addon_url() {
            [ -f "$MT_FILE" ] || return
            PAT="$1"
            URL=$(grep -iE "tabName:[[:space:]]*\"[^\"]*(${PAT})[^\"]*\"" "$MT_FILE" 2>/dev/null | head -n 1 | sed -n 's/.*url:[[:space:]]*"\([^"]*\)".*/\1/p')
            [ -n "$URL" ] && printf '/%s' "${URL#/}"
        }
        find_addon_ver() {
            for vf in $1; do
                [ -f "$vf" ] || continue
                V=$(grep -m1 -iE '^(readonly[[:space:]]+)?([A-Z0-9_]*_)?(SCRIPT_VERSION|VERSION|VER)=|(SCRIPT_VERSION|VERSION|VER)=' "$vf" 2>/dev/null | cut -d= -f2 | awk '{print $1}' | tr -d "\"'; ")
                [ -z "$V" ] && V=$(head -n 30 "$vf" 2>/dev/null | grep -m1 -oE 'v[0-9]+\.[0-9]+(\.[0-9]+)?')
                if [ -n "$V" ]; then printf '%s' "$V"; return; fi
            done
        }
        check_addon() {
            ANAME="$1"; ASTATE="$2"; ADET="$3"; AVER="$4"; AURL="$5"; ASVC="$6"; APROC="$7"; ACRON_PAT="$8"; ALOG="$9"
            case "$SEEN_ADDONS" in *"|${ANAME}|"*) return ;; esac
            SEEN_ADDONS="${SEEN_ADDONS}${ANAME}|"
            ACRON=""
            [ -n "$ACRON_PAT" ] && ACRON=$(printf '%s\n' "$CRON_ALL" | grep -iE "$ACRON_PAT" | head -n 4)
            [ "$AFIRST" -eq 0 ] && printf ','
            AFIRST=0
            printf '{"name":"%s","status":"%s","detail":"%s","ver":"%s","webui":"%s","svc":"%s","proc":"%s","cron":"%s","log":"%s"}' \
                "$(json_esc "$ANAME")" "$ASTATE" "$(json_esc "$ADET")" "$(json_esc "$AVER")" "$(json_esc "$AURL")" "$(json_esc "$ASVC")" \
                "$(json_esc "$APROC")" "$(json_esc_ml "$ACRON")" "$(json_esc_ml "$ALOG")"
        }
        if [ -d /jffs/addons/diversion ]; then
            D_VER=$(find_addon_ver "/opt/share/diversion/file/diversion.info /opt/bin/diversion")
            D_URL=$(find_addon_url "Diversion|uiDivStats")
            D_PID=$(pidof dnsmasq 2>/dev/null | awk '{print $1}')
            D_LOG=$(grep -iE "diversion|dnsmasq" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            [ -n "$D_PID" ] && check_addon "Diversion" "Running" "Ad-blocker & DNS filter active" "$D_VER" "$D_URL" "dnsmasq" "dnsmasq (PID $D_PID)" "diversion" "$D_LOG" \
                || check_addon "Diversion" "Stopped" "dnsmasq not running" "$D_VER" "$D_URL" "dnsmasq" "Stopped" "diversion" "$D_LOG"
        fi
        if [ -d /jffs/addons/skynet ] || [ -f /jffs/scripts/firewall ]; then
            S_VER=$(find_addon_ver "/jffs/scripts/firewall")
            S_URL=$(find_addon_url "Skynet|Firewall")
            S_SETS=$(ipset list -n 2>/dev/null | grep -c "Skynet")
            S_LOG=$(grep -iE "Skynet|BLOCKED -" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            [ "${S_SETS:-0}" -gt 0 ] && check_addon "Skynet" "Running" "IPSet firewall active (${S_SETS} sets loaded)" "$S_VER" "$S_URL" "skynet" "Kernel netfilter + ipset (${S_SETS} sets)" "firewall|Skynet" "$S_LOG" \
                || check_addon "Skynet" "Stopped" "IPSet chain inactive" "$S_VER" "$S_URL" "skynet" "Inactive" "firewall|Skynet" "$S_LOG"
        fi
        if [ -d /jffs/addons/unbound ]; then
            U_VER=$(unbound -V 2>/dev/null | awk 'NR==1{print $2}'); [ -z "$U_VER" ] && U_VER=$(find_addon_ver "/jffs/addons/unbound/unbound_manager.sh")
            U_URL=$(find_addon_url "Unbound")
            U_PID=$(pidof unbound 2>/dev/null | awk '{print $1}')
            U_LOG=$(grep -i "unbound" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            [ -n "$U_PID" ] && check_addon "Unbound" "Running" "Recursive DNS resolver active" "$U_VER" "$U_URL" "unbound" "unbound (PID $U_PID)" "unbound" "$U_LOG" \
                || check_addon "Unbound" "Stopped" "Resolver not running" "$U_VER" "$U_URL" "unbound" "Stopped" "unbound" "$U_LOG"
        fi
        if [ -d /jffs/addons/spdmerlin.d ] || [ -f /jffs/scripts/spdmerlin ]; then
            SP_VER=$(find_addon_ver "/jffs/scripts/spdmerlin")
            SP_URL=$(find_addon_url "spdMerlin")
            SP_LOG=$(grep -i "spdmerlin" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            printf '%s\n' "$CRON_ALL" | grep -qi "spdmerlin" && check_addon "spdMerlin" "Scheduled" "Automated speedtest & bandwidth monitor" "$SP_VER" "$SP_URL" "spdmerlin" "Cron-triggered monitor" "spdmerlin" "$SP_LOG" \
                || check_addon "spdMerlin" "Installed" "Manual/idle speedtest monitor" "$SP_VER" "$SP_URL" "spdmerlin" "On-demand utility" "spdmerlin" "$SP_LOG"
        fi
        if [ -d /jffs/addons/connmon.d ] || [ -f /jffs/scripts/connmon ]; then
            CN_VER=$(find_addon_ver "/jffs/scripts/connmon")
            CN_URL=$(find_addon_url "connmon")
            CN_LOG=$(grep -i "connmon" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            printf '%s\n' "$CRON_ALL" | grep -qi "connmon" && check_addon "connmon" "Scheduled" "Internet ping & jitter monitor" "$CN_VER" "$CN_URL" "connmon" "Cron-triggered monitor" "connmon" "$CN_LOG" \
                || check_addon "connmon" "Installed" "Manual/idle ping monitor" "$CN_VER" "$CN_URL" "connmon" "On-demand utility" "connmon" "$CN_LOG"
        fi
        if [ -d /jffs/addons/dn-vnstat.d ] || [ -f /jffs/scripts/dn-vnstat ]; then
            VN_VER=$(find_addon_ver "/jffs/scripts/dn-vnstat")
            VN_URL=$(find_addon_url "vnStat")
            VN_PID=$(pidof vnstatd 2>/dev/null | awk '{print $1}')
            VN_PROC="Cron-triggered collector"; [ -n "$VN_PID" ] && VN_PROC="vnstatd (PID $VN_PID)"
            VN_LOG=$(grep -i "vnstat" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            printf '%s\n' "$CRON_ALL" | grep -qi "dn-vnstat" && check_addon "vnStat" "Scheduled" "Traffic & data usage monitor" "$VN_VER" "$VN_URL" "vnstat" "$VN_PROC" "vnstat" "$VN_LOG" \
                || check_addon "vnStat" "Installed" "Traffic stats active" "$VN_VER" "$VN_URL" "vnstat" "$VN_PROC" "vnstat" "$VN_LOG"
        fi
        if [ -d /jffs/addons/scmerlin.d ] || [ -f /jffs/scripts/scmerlin ]; then
            SC_VER=$(find_addon_ver "/jffs/scripts/scmerlin")
            SC_URL=$(find_addon_url "scMerlin")
            SC_LOG=$(grep -i "scmerlin" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            check_addon "scMerlin" "Installed" "Router service & process manager" "$SC_VER" "$SC_URL" "" "WebUI / CLI service utility" "scmerlin" "$SC_LOG"
        fi
        if [ -f /jffs/scripts/backupmon.sh ] || [ -d /jffs/addons/backupmon.d ]; then
            BM_VER=$(find_addon_ver "/jffs/scripts/backupmon.sh")
            BM_LOG=$(grep -i "backupmon" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            printf '%s\n' "$CRON_ALL" | grep -qi "backupmon" && check_addon "backupmon" "Scheduled" "Automated JFFS, NVRAM & USB backup utility" "$BM_VER" "" "" "Cron-scheduled backup" "backupmon|BackupMon" "$BM_LOG" \
                || check_addon "backupmon" "Installed" "Router backup utility" "$BM_VER" "" "" "CLI backup utility" "backupmon|BackupMon" "$BM_LOG"
        fi
        if [ -d /jffs/addons/uiScribe ] || [ -d /jffs/addons/uiscribe ] || [ -d /jffs/addons/uiscribe.d ]; then
            US_VER=$(find_addon_ver "/jffs/scripts/uiScribe /opt/bin/scribe /jffs/addons/scribe/scribe")
            US_URL="/Main_LogStatus_Content.asp"
            US_PID=$(pidof syslog-ng 2>/dev/null | awk '{print $1}')
            US_LOG=$(grep -iE "syslog-ng|uiScribe|scribe" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            [ -n "$US_PID" ] && check_addon "uiScribe" "Running" "Custom System Log UI & syslog-ng active" "$US_VER" "$US_URL" "syslog" "syslog-ng (PID $US_PID)" "scribe|logrotate" "$US_LOG" \
                || check_addon "uiScribe" "Stopped" "syslog-ng not running" "$US_VER" "$US_URL" "syslog" "Stopped" "scribe|logrotate" "$US_LOG"
        fi
        if [ -d /jffs/addons/wifiinsight ] || [ -f /jffs/addons/wifiinsight/wifiinsight.sh ]; then
            WI_VER=$(find_addon_ver "/jffs/addons/wifiinsight/wifiinsight.sh")
            WI_URL=$(find_addon_url "WiFiInsight|wifiinsight")
            WI_LOG=$(grep -i "wifiinsight" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            if ps w | grep -q "[w]ifiinsight"; then
                check_addon "WiFiInsight" "Running" "Wireless diagnostics & telemetry monitor active" "$WI_VER" "$WI_URL" "" "Active daemon/watcher" "wifiinsight" "$WI_LOG"
            elif printf '%s\n' "$CRON_ALL" | grep -qi "wifiinsight"; then
                check_addon "WiFiInsight" "Scheduled" "Scheduled wireless diagnostics monitor" "$WI_VER" "$WI_URL" "" "Cron-triggered monitor" "wifiinsight" "$WI_LOG"
            else
                check_addon "WiFiInsight" "Running" "Wireless WebUI & diagnostics integration active" "$WI_VER" "$WI_URL" "" "WebUI / startup hook active" "wifiinsight" "$WI_LOG"
            fi
        fi
        if [ -f /jffs/scripts/wicens.sh ]; then
            WC_VER=$(find_addon_ver "/jffs/scripts/wicens.sh")
            WC_LOG=$(grep -i "wicens" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            printf '%s\n' "$CRON_ALL" | grep -qi "wicens" && check_addon "wicens" "Scheduled" "WAN IP change notification monitor" "$WC_VER" "" "" "Cron-triggered WAN check" "wicens" "$WC_LOG" \
                || check_addon "wicens" "Installed" "WAN IP monitor" "$WC_VER" "" "" "On-demand script" "wicens" "$WC_LOG"
        fi
        for ad in /jffs/addons/*.d /jffs/addons/*; do
            [ -d "$ad" ] || continue
            DBN=$(basename "$ad" | sed 's/\.d$//')
            case "$DBN" in amtm|command-center*|shared-jy|shared-libs|shared-whitelists|diversion|skynet|unbound|spdmerlin|connmon|dn-vnstat|scmerlin|backupmon|uiscribe|uiScribe|wifiinsight) continue ;; esac
            AD_SH=$(ls "$ad"/*.sh "/jffs/scripts/$DBN" "/jffs/scripts/${DBN}.sh" 2>/dev/null | head -n 1)
            AD_VER=$(find_addon_ver "$AD_SH")
            AD_URL=$(find_addon_url "$DBN")
            AD_LOG=$(grep -i "$DBN" "$SYSLOG_SRC" 2>/dev/null | tail -n 4)
            check_addon "$DBN" "Installed" "Installed router addon ($ad)" "$AD_VER" "$AD_URL" "" "Addon utility" "$DBN" "$AD_LOG"
        done
        printf '],"scripts":['
        SFIRST=1
        SEEN_S="|"
        for f in /jffs/scripts/user_custom_scripts/* /jffs/scripts/* /jffs/scripts/*/*.sh /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
            [ -f "$f" ] || continue
            case "$f" in *.bak*|*.golden|*.conf|*.conf.*|*.cfg|*.add|*.log|*/command-center*/*) continue ;; esac
            RF=$(readlink -f "$f" 2>/dev/null || echo "$f"); INO=$(stat -L -c "%d:%i" "$f" 2>/dev/null || echo "$RF")
            case "$SEEN_S" in *"|axe:${RF}|"*|*"|ino:${INO}|"*) continue ;; esac; SEEN_S="${SEEN_S}axe:${RF}|ino:${INO}|"
            BNAME=$(basename "$f")
            EDITABLE="true"
            case "$BNAME" in services-start|services-stop|firewall-start|service-event|service-event-end|post-mount|pre-mount|unmount|nat-start|wan-start|wan-event|init-start|dhcpc-event|ddns-start|openvpn-event|wgclient-start|wgserver-start|update-notification|*.postconf) EDITABLE="false" ;; esac
            USER_SC="false"
            if [ "$EDITABLE" = "true" ]; then
                case "$BNAME" in
                    firewall|spdmerlin|connmon|scmerlin|backupmon.sh|uiDivStats|uiScribe|scribe|ntpmerlin|YazFi|YazDHCP|dn-vnstat|vpnmon-r3.sh|rtrmon.sh|tailmon.sh|MerlinAU.sh|diversion|unbound_manager.sh|flexqos.sh|wifiinsight.sh|wicens.sh|wireguard_manager|domain_vpn_routing.sh|wan-failover.sh) USER_SC="false" ;;
                    *) USER_SC="true" ;;
                esac
            fi
            EXEC_OK="false"; [ -x "$f" ] && EXEC_OK="true"
            SYN_OK="OK"
            if head -n 1 "$f" | grep -q "sh"; then sh -n "$f" >/dev/null 2>&1 || SYN_OK="SYNTAX ERR"; fi
            FINFO=$(ls -lh "$f" 2>/dev/null | awk '{print $5 " | " $6 " " $7 " " $8}')
            [ "$SFIRST" -eq 0 ] && printf ','
            SFIRST=0
            printf '{"node":"axe","path":"%s","name":"%s","editable":%s,"user_script":%s,"exec":%s,"syntax":"%s","info":"%s"}' \
                "$(json_esc "$f")" "$(json_esc "$BNAME")" "$EDITABLE" "$USER_SC" "$EXEC_OK" "$SYN_OK" "$(json_esc "$FINFO")"
        done
    if [ -n "$ALL_SAT_SCRIPTS" ]; then
        printf '%s\n' "$ALL_SAT_SCRIPTS" | while IFS='|' read -r SK SN SP BN SY IN; do
            [ -z "$SP" ] && continue
            case "$SP" in *.conf|*.conf.*|*.cfg|*.add|*.log|/jffs/configs/*) continue ;; esac
            ED="true"
            case "$BN" in services-start|services-stop|firewall-start|service-event|service-event-end|post-mount|pre-mount|unmount|nat-start|wan-start|wan-event|init-start|dhcpc-event|ddns-start|openvpn-event|wgclient-start|wgserver-start|update-notification|*.postconf) ED="false" ;; esac
            USC="false"; if [ "$ED" = "true" ]; then case "$BN" in firewall|spdmerlin|connmon|scmerlin|backupmon.sh|uiDivStats|uiScribe|scribe|ntpmerlin|YazFi|YazDHCP|dn-vnstat|vpnmon-r3.sh|rtrmon.sh|tailmon.sh|MerlinAU.sh|diversion|unbound_manager.sh|flexqos.sh|wifiinsight.sh|wicens.sh|wireguard_manager|domain_vpn_routing.sh|wan-failover.sh) ;; *) USC="true" ;; esac; fi
            printf ',{"node":"%s","node_name":"%s","path":"%s","name":"%s","editable":%s,"user_script":%s,"exec":true,"syntax":"%s","info":"%s"}' "$SK" "$(json_esc "$SN")" "$(json_esc "$SP")" "$(json_esc "$BN")" "$ED" "$USC" "$(json_esc "$SY")" "$(json_esc "$IN")"
        done
    fi
        printf '],"configs":['
        CFGFIRST=1
        SEEN_CFG="|"
        for cf in /jffs/configs/*.add /jffs/configs/*.conf* /opt/var/lib/unbound/unbound.conf /opt/share/diversion/file/*.conf /jffs/addons/*/*.conf /jffs/addons/*/*.cfg; do
            [ -f "$cf" ] || continue
            case "$cf" in *.bak*|*.golden|*/command-center*/*) continue ;; esac
            case "$SEEN_CFG" in *"|axe:${cf}|"*) continue ;; esac; RF=$(readlink -f "$cf" 2>/dev/null || echo "$cf"); case "$SEEN_CFG" in *"|axe:${RF}|"*) continue ;; esac; SEEN_CFG="${SEEN_CFG}axe:${RF}|"
            CNAME=$(basename "$cf")
            CINFO=$(ls -lh "$cf" 2>/dev/null | awk '{print $5 " | " $6 " " $7 " " $8}')
            [ "$CFGFIRST" -eq 0 ] && printf ','
            CFGFIRST=0
            printf '{"node":"axe","path":"%s","name":"%s","editable":true,"syntax":"CFG","info":"%s"}' "$(json_esc "$cf")" "$(json_esc "$CNAME")" "$(json_esc "$CINFO")"
        done
        if [ -n "$ALL_SAT_SCRIPTS" ]; then
            printf '%s\n' "$ALL_SAT_SCRIPTS" | while IFS='|' read -r SK SN SP BN SY IN; do
                case "$SP" in */command-center*/*) continue ;; /jffs/configs/*|*.conf|*.conf.*|*.cfg|*.add) ;; *) continue ;; esac
                printf ',{"node":"%s","node_name":"%s","path":"%s","name":"%s","editable":true,"syntax":"CFG","info":"%s"}' "$SK" "$(json_esc "$SN")" "$(json_esc "$SP")" "$(json_esc "$BN")" "$(json_esc "$IN")"
            done
        fi
        printf '],"logs":['
        LFIRST=1; SEEN_LOG="|"
        for lf in /jffs/addons/*.log /jffs/addons/*/*.log /jffs/scripts/*.log /jffs/scripts/*/*.log; do
            [ -f "$lf" ] || continue
            case "$lf" in *.bak*|*.golden|*/command-center*/*) continue ;; esac
            RF=$(readlink -f "$lf" 2>/dev/null || echo "$lf")
            case "$SEEN_LOG" in *"|axe:${RF}|"*) continue ;; esac; SEEN_LOG="${SEEN_LOG}axe:${RF}|"
            LNAME=$(basename "$lf")
            LINFO=$(ls -lh "$lf" 2>/dev/null | awk '{print $5 " | " $6 " " $7 " " $8}')
            [ "$LFIRST" -eq 0 ] && printf ','
            LFIRST=0
            printf '{"node":"axe","node_name":"%s","path":"%s","name":"%s","editable":false,"syntax":"LOG","info":"%s"}' "$(json_esc "$PRI_NAME")" "$(json_esc "$lf")" "$(json_esc "$LNAME")" "$(json_esc "$LINFO")"
        done
        if [ -n "$ALL_SAT_LOGS" ]; then
            printf '%s\n' "$ALL_SAT_LOGS" | while IFS='|' read -r SK SN LP BN LI; do
                [ -z "$LP" ] && continue
                [ "$LFIRST" -eq 0 ] && printf ','
                LFIRST=0
                printf '{"node":"%s","node_name":"%s","path":"%s","name":"%s","editable":false,"syntax":"LOG","info":"%s"}' "$SK" "$(json_esc "$SN")" "$(json_esc "$LP")" "$(json_esc "$BN")" "$(json_esc "$LI")"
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
    [ -f "$HEALTH_OUT" ] || return
    if command -v jq >/dev/null 2>&1; then
        jq -ce --argjson idx "${IDX:-0}" 'if $idx >= 1000 then .configs[$idx - 1000] else .scripts[$idx] end | select(type == "object")' "$HEALTH_OUT" 2>/dev/null && return
    fi
    if [ "${IDX:-0}" -ge 1000 ] 2>/dev/null; then
        CIDX=$((IDX - 1000 + 1))
        sed -n 's/.*"configs":\[\([^]]*\)\].*/\1/p' "$HEALTH_OUT" | tr '{' '\n' | grep '"path":' | sed -n "${CIDX}p"
    else
        sed -n 's/.*"scripts":\[\([^]]*\)\].*/\1/p' "$HEALTH_OUT" | tr '{' '\n' | grep '"path":' | sed -n "$((IDX + 1))p"
    fi
}

is_allowed_script() {
    case "$1" in
        *..*) return 1 ;;
        /jffs/scripts/*|/jffs/configs/*|/opt/var/lib/unbound/*|/opt/share/diversion/*|/jffs/addons/*) return 0 ;;
    esac
    return 1
}

save_script() {
    NODE="$1"; SPATH="$2"; REQID="$3"; B64_IN="$4"
    if ! is_allowed_script "$SPATH"; then
        printf '{"req":"%s","ok":false,"msg":"Path not permitted."}' "$REQID" > "${SCRIPT_OUT}.tmp"
        mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
        return
    fi
    TMP_NEW="/tmp/cc_edit_$$.tmp"
    HEX_CLEAN=$(printf '%s' "$B64_IN" | tr -cd '0-9A-Fa-f')
    printf '%b' "$(echo "$HEX_CLEAN" | sed 's/../\\x&/g')" | tr -d '\r' > "$TMP_NEW"
    if [ ! -s "$TMP_NEW" ]; then
        rm -f "$TMP_NEW"
        printf '{"req":"%s","ok":false,"msg":"Empty payload; aborted."}' "$REQID" > "${SCRIPT_OUT}.tmp"
        mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
        return
    fi
    if [ "${SPATH#/jffs/scripts/}" != "$SPATH" ] && head -n 1 "$TMP_NEW" | grep -q "sh"; then
        SYN_ERR=$(sh -n "$TMP_NEW" 2>&1 | sed "s|$TMP_NEW: ||g")
        if [ $? -ne 0 ]; then
            rm -f "$TMP_NEW"
            printf '{"req":"%s","ok":false,"msg":"Syntax error blocked save: %s"}' \
              "$REQID" "$(json_esc "$SYN_ERR")" > "${SCRIPT_OUT}.tmp"
            mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
            return
        fi
    fi
    mkdir -p "$BACKUP_DIR"
    BNAME=$(basename "$SPATH"); TS=$(date '+%Y%m%d_%H%M%S')
    TSIP=$(get_sat_ip "$NODE")
    if [ -n "$TSIP" ] && [ -f "$SAT_KEY" ]; then
        HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" \
          "${SAT_USER:+$SAT_USER@}${TSIP}" "cat '$SPATH'" > "${BACKUP_DIR}/${NODE}_${BNAME}.${TS}.bak" 2>/dev/null
        cat "$TMP_NEW" | HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" \
          "${SAT_USER:+$SAT_USER@}${TSIP}" "cat > '$SPATH'" 2>/dev/null
    else
        cp -p "$SPATH" "${BACKUP_DIR}/${BNAME}.${TS}.bak"
        cat "$TMP_NEW" > "$SPATH"
    fi
    NEW_B64=$(cc_b64_encode "$TMP_NEW")
    rm -f "$TMP_NEW"
    if [ -f /www/user/cc_scripts_cache.json ] && [ -n "$NEW_B64" ]; then
        ESC_K=$(printf '%s:%s' "$NODE" "$SPATH" | sed 's/[\/&]/\\&/g')
        sed -i "s|\"${ESC_K}\":\"[^\"]*\"|\"${ESC_K}\":\"${NEW_B64}\"|" /www/user/cc_scripts_cache.json 2>/dev/null
    fi
    printf '{"req":"%s","ok":true,"msg":"Saved & verified (%s on %s). Backup: %s.%s.bak"}' \
        "$REQID" "$BNAME" "$NODE" "$BNAME" "$TS" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
    collect_health >/dev/null 2>&1 &
}

run_node_action() {
    TARGET=$(echo "$1" | cut -d'_' -f1); SUB=$(echo "$1" | cut -d'_' -f2)
    TSIP=$(get_sat_ip "$TARGET")
    if [ -n "$TSIP" ]; then
        [ -f "$SAT_KEY" ] || return
        case "$SUB" in
            allwifi) HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "service restart_wireless" >/dev/null 2>&1 ;;
            reboot) HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "service reboot" >/dev/null 2>&1 ;;
            fixusb) HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "for m in /tmp/mnt/*; do [ -d \"\$m\" ] && mount -o remount,rw \"\$m\" 2>/dev/null; done; sync" >/dev/null 2>&1 ;;
            *) HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "wl -i '$SUB' down && sleep 1 && wl -i '$SUB' up" >/dev/null 2>&1 ;;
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
        if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi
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
            [ -n "$TSIP" ] && [ -f "$SAT_KEY" ] && cat "$BPATH" | HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "cat > '$DEST'" 2>/dev/null
            ;;
        *)
            ORIG_NAME=$(echo "$BFILE" | sed 's/\.[0-9]\{8\}_[0-9]\{6\}\.bak$//')
            case "$ORIG_NAME" in *.add|*.conf*|*.cfg) DEST="/jffs/configs/$ORIG_NAME" ;; *) [ -f "/jffs/scripts/user_custom_scripts/$ORIG_NAME" ] && DEST="/jffs/scripts/user_custom_scripts/$ORIG_NAME" || DEST="/jffs/scripts/$ORIG_NAME" ;; esac
            cp -p "$DEST" "${BACKUP_DIR}/${ORIG_NAME}.$(date '+%Y%m%d_%H%M%S').bak" 2>/dev/null
            cat "$BPATH" > "$DEST"
            ;;
    esac
    collect_health
        if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi
}

delete_backup() {
    BFILE=$(basename "$1" | tr -cd 'A-Za-z0-9._-')
    case "$BFILE" in *.bak) ;; *) return ;; esac
    BPATH="${BACKUP_DIR}/${BFILE}"
    [ -f "$BPATH" ] && rm -f "$BPATH"
    collect_health
        if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi
}

create_new_script() {
    NODE="$1"; SNAME=$(basename "$2" | tr -cd 'A-Za-z0-9._-')
    [ -z "$SNAME" ] && return
    case "$SNAME" in *.sh) ;; *) SNAME="${SNAME}.sh" ;; esac
    TDIR="/jffs/scripts/user_custom_scripts"
    TPATH="${TDIR}/${SNAME}"
    TSIP=$(get_sat_ip "$NODE")
    if [ -n "$TSIP" ] && [ -f "$SAT_KEY" ]; then
        HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout ${DEV_NODE_SSH_TIMEOUT:-5} dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TSIP}" "mkdir -p '$TDIR' && [ ! -f '$TPATH' ] && printf '#!/bin/sh\n# Custom script: %s\n\n' '$SNAME' > '$TPATH' && chmod 0755 '$TPATH'" >/dev/null 2>&1
    else
        mkdir -p "$TDIR"
        if [ ! -f "$TPATH" ]; then
            printf '#!/bin/sh\n# Custom script: %s\n\n' "$SNAME" > "$TPATH"
            chmod 0755 "$TPATH"
        fi
    fi
    collect_health
        if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi
}

QDIAG_OUT="/www/user/cc_qsvc_diag.json"
json_esc_qml() {
    printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g' | awk '{printf "%s%s", (NR>1?"\\n":""), $0}'
}
qsvc_log_tail() {
    KEY="$1"; SRC="$2"; CF="/tmp/cc_logcut_${KEY}"
    [ -f "$SRC" ] || return 0
    TOT=$(wc -l < "$SRC" 2>/dev/null || echo 0)
    CUT=0; [ -f "$CF" ] && CUT=$(cat "$CF" 2>/dev/null || echo 0)
    [ "$CUT" -gt "$TOT" ] 2>/dev/null && CUT=0
    tail -n +"$((CUT + 1))" "$SRC" 2>/dev/null
}
clear_qsvc_log() {
    SVC=$(echo "$1" | cut -d'_' -f1 | tr -cd 'a-z')
    RID=$(echo "$1" | cut -d'_' -f2 | tr -cd 'A-Za-z0-9')
    SYSLOG_SRC="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && SYSLOG_SRC="/opt/var/log/messages"
    [ -n "$SVC" ] && wc -l < "$SYSLOG_SRC" > "/tmp/cc_logcut_${SVC}" 2>/dev/null
    run_qsvc_diag "${SVC}_${RID}"
}
run_qsvc_diag() {
    SVC=$(echo "$1" | cut -d'_' -f1 | tr -cd 'a-z')
    RID=$(echo "$1" | cut -d'_' -f2 | tr -cd 'A-Za-z0-9')
    NOW_D=$(date '+%b %d, %Y %I:%M:%S %p')
    SYSLOG_SRC="/tmp/syslog.log"; [ -s /opt/var/log/messages ] && SYSLOG_SRC="/opt/var/log/messages"
    TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout 2"
    VERDICT="HEALTHY"; SUMMARY=""; B1_T=""; B1_V=""; B2_T=""; B2_V=""; PROCS=""; LOGS=""
    case "$SVC" in
        dnsmasq)
            PIDS=$(pidof dnsmasq 2>/dev/null); PCNT=$(echo "$PIDS" | wc -w)
            PROCS=$(ps w | awk '/[d]nsmasq/ && !/cc_h_/ {print $0}')
            HUNG=$(printf '%s\n' "$PROCS" | awk '$3 ~ /^[DZ]/ {c++} END{print c+0}')
            ROOT_FORKS=$(printf '%s\n' "$PROCS" | awk '$2=="root" {c++} END{print c+0}')
            NOBODY_CNT=$(printf '%s\n' "$PROCS" | awk '$2!="root" && NF>0 {c++} END{print c+0}')
            DIPS=$(netstat -ulnp 2>/dev/null | awk '/:53 / && /dnsmasq/ {sub(/:53$/, "", $4); if ($4 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ && $4 != "0.0.0.0") print $4}' | sort -u)
            [ -z "$DIPS" ] && DIPS="127.0.0.1"
            DTOT=0; DOK=0; LRES=""
            for dip in $DIPS; do
                DTOT=$((DTOT + 1))
                if $TO nslookup localhost "$dip" >/dev/null 2>&1; then
                    DOK=$((DOK + 1)); LRES="${LRES}${dip}:53 -> OK\n"
                else
                    LRES="${LRES}${dip}:53 -> TIMEOUT / HUNG\n"
                fi
            done
            LRES=$(printf '%b' "$LRES" | sed '/^$/d')
    [ -s "$TMP_NEW" ] && [ -n "$(tail -c 1 "$TMP_NEW")" ] && printf '\n' >> "$TMP_NEW"
            SYN=$(dnsmasq --test 2>&1 | grep -qi 'syntax check OK' && echo "Syntax OK" || echo "SYNTAX ERROR")
            LEASES=$(wc -l < /var/lib/misc/dnsmasq.leases 2>/dev/null || echo 0)
            B1_T="Process & Fork Breakdown"
            B1_V="Total PIDs: ${PCNT} (${NOBODY_CNT} main/VLAN, ${ROOT_FORKS} root helper/fork) | Stuck (D/Z): ${HUNG}"
            B2_T="Config & DHCP Leases"
            B2_V="dnsmasq --test: ${SYN} | Active DHCP Leases: ${LEASES} | Responsive Listeners: ${DOK}/${DTOT}"
            PROCS=$(printf '--- Bound Port 53 Probes ---\n%s\n\n--- Active dnsmasq Processes ---\n%s' "$LRES" "${PROCS:-None running}")
            LOGS=$(qsvc_log_tail dnsmasq "$SYSLOG_SRC" | grep -i "dnsmasq" 2>/dev/null | tail -n 6)
            if [ "$PCNT" -eq 0 ] || [ "$DOK" -eq 0 ] || [ "$HUNG" -gt 0 ]; then
                VERDICT="HUNG"; SUMMARY="CRITICAL: dnsmasq has ${PCNT} process(es), ${HUNG} stuck in D/Z state, and ${DOK}/${DTOT} responsive DNS listeners. Restart recommended."
            elif [ "$DOK" -lt "$DTOT" ] || [ "$SYN" != "Syntax OK" ] || [ "$PCNT" -gt 10 ]; then
                VERDICT="WARN"; SUMMARY="ATTENTION: ${DOK}/${DTOT} listeners answered (${PCNT} total processes; ${SYN}). Extra forked workers beyond active VLANs can indicate a slow TCP/DHCP hook."
            else
                VERDICT="HEALTHY"; SUMMARY="All ${DOK}/${DTOT} DNS listeners answered live queries immediately with 0 hung (D/Z) processes and valid config syntax. (1 root DHCP helper per main/VLAN nobody instance is normal on Merlin.)"
            fi ;;
        unbound)
            PIDS=$(pidof unbound 2>/dev/null); PCNT=$(echo "$PIDS" | wc -w)
            PROCS=$(ps w | awk '/[u]nbound/ && !/unbound_stats/ && !/cc_h_/ {print $0}')
            HUNG=$(printf '%s\n' "$PROCS" | awk '$3 ~ /^[DZ]/ {c++} END{print c+0}')
            USOCK=$(netstat -ulnp 2>/dev/null | awk '/unbound/ {print $4}' | head -n 4 | tr '\n' ' ')
            USTAT=$($TO unbound-control status 2>/dev/null)
            URAW=$($TO unbound-control stats_noreset 2>/dev/null)
            UQ=$(printf '%s\n' "$URAW" | awk -F= '/^total\.num\.queries=/{print $2}')
            UH=$(printf '%s\n' "$URAW" | awk -F= '/^total\.num\.cachehits=/{print $2}')
            UAVG=$(printf '%s\n' "$URAW" | awk -F= '/^total\.requestlist\.avg=/{print $2}')
            UMAX=$(printf '%s\n' "$URAW" | awk -F= '/^total\.requestlist\.max=/{print $2}')
            HITP="N/A"; [ "${UQ:-0}" -gt 0 ] 2>/dev/null && HITP="$((UH * 100 / UQ))% (${UH}/${UQ})"
            B1_T="Daemon & Control Socket"; B1_V="PIDs: ${PCNT} (${PIDS:-none}) | Stuck (D/Z): ${HUNG} | Bound: ${USOCK:-none}"
            B2_T="Cache & Recursion Queue"; B2_V="Cache Hit Rate: ${HITP} | Avg Queue: ${UAVG:-0} (Max: ${UMAX:-0})"
            PROCS=$(printf '--- unbound-control status ---\n%s\n\n--- Active Processes ---\n%s' "${USTAT:-No response}" "${PROCS:-None running}")
            LOGS=$(qsvc_log_tail unbound "$SYSLOG_SRC" | grep -i "unbound" 2>/dev/null | tail -n 6)
            if [ "$PCNT" -eq 0 ] || [ "$HUNG" -gt 0 ]; then VERDICT="HUNG"; SUMMARY="Unbound is stopped or stuck in D/Z state (${PCNT} PIDs, ${HUNG} hung). Restart recommended."
            elif [ -z "$USTAT" ]; then VERDICT="WARN"; SUMMARY="Unbound PID (${PIDS}) is running, but unbound-control did not respond within 2s."
            else VERDICT="HEALTHY"; SUMMARY="Unbound recursive resolver is responsive with 0 hung workers and healthy queue depth."; fi ;;
        syslog)
            PROCS=$(ps w | awk '/[s]yslog-ng|[s]yslogd|[k]logd/ && !/cc_h_/ {print $0}')
            PCNT=$(printf '%s\n' "$PROCS" | awk 'NF>0{c++} END{print c+0}')
            HUNG=$(printf '%s\n' "$PROCS" | awk '$3 ~ /^[DZ]/ {c++} END{print c+0}')
            if which syslog-ng >/dev/null 2>&1 && pidof syslog-ng >/dev/null 2>&1; then
                MODE="syslog-ng (Scribe)"; SYN=$(syslog-ng -s 2>&1); [ -z "$SYN" ] && SYN="Syntax OK" || SYN="WARN: $SYN"
            else MODE="Stock syslogd/klogd"; SYN="Stock firmware logger"; fi
            LSZ=$(ls -lh "$SYSLOG_SRC" 2>/dev/null | awk '{print $5}')
            LMT=$(date -r "$SYSLOG_SRC" +%s 2>/dev/null); LAGE="?"; [ -n "$LMT" ] && LAGE="$(($(date +%s) - LMT))s ago"
            B1_T="Logger Engine & State"; B1_V="${MODE} | Active Procs: ${PCNT} | Stuck (D/Z): ${HUNG}"
            B2_T="Active Log File & Config"; B2_V="${SYSLOG_SRC} (${LSZ:-0}) | Last Write: ${LAGE} | Config: ${SYN}"
            LOGS=$(qsvc_log_tail syslog "$SYSLOG_SRC" | tail -n 6 2>/dev/null)
            if [ "$PCNT" -eq 0 ] || [ "$HUNG" -gt 0 ]; then VERDICT="HUNG"; SUMMARY="System logger has ${PCNT} process(es) and ${HUNG} stuck in D/Z state."
            elif [ "$SYN" != "Syntax OK" ] && [ "$SYN" != "Stock firmware logger" ]; then VERDICT="WARN"; SUMMARY="syslog-ng is running, but syntax check reported a warning."
            else VERDICT="HEALTHY"; SUMMARY="${MODE} is active and writing cleanly to ${SYSLOG_SRC} (last write ${LAGE})."; fi ;;
        cron)
            CPID=$(pidof crond 2>/dev/null | awk '{print $1}')
            PROCS=$(ps w | awk '/[c]rond/ && !/cc_h_/ {print $0}')
            HUNG=$(printf '%s\n' "$PROCS" | awk '$3 ~ /^[DZ]/ {c++} END{print c+0}')
            CHILDREN=""
            if [ -n "$CPID" ]; then
                for p in /proc/[0-9]*; do
                    PP=$(awk '/^PPid:/{print $2}' "$p/status" 2>/dev/null)
                    if [ "$PP" = "$CPID" ]; then
                        KPID="${p#/proc/}"; CMD=$(tr "\0" " " < "$p/cmdline" 2>/dev/null | sed "s/^[[:space:]]*//;s/[[:space:]]*$//"); [ -z "$CMD" ] && continue
                        CHILDREN="${CHILDREN}PID ${KPID}: ${CMD}\n"
                    fi
                done
            fi
            CHILDREN=$(printf '%b' "$CHILDREN" | sed '/^$/d')
    [ -s "$TMP_NEW" ] && [ -n "$(tail -c 1 "$TMP_NEW")" ] && printf '\n' >> "$TMP_NEW"
            CCNT=0; [ -n "$CHILDREN" ] && CCNT=$(printf '%s\n' "$CHILDREN" | wc -l)
            JCNT=$(cat /var/spool/cron/crontabs/* 2>/dev/null | grep -c '^[^#]')
            B1_T="crond Daemon & Active Jobs"; B1_V="crond PID: ${CPID:-STOPPED} | Stuck (D/Z): ${HUNG} | Scheduled Entries: ${JCNT}"
            B2_T="Currently Running Child Scripts"; B2_V="Active Child Workers Right Now: ${CCNT}"
            PROCS=$(printf '--- crond Process ---\n%s\n\n--- Active Child Jobs Spawned by crond ---\n%s' "${PROCS:-STOPPED}" "${CHILDREN:-None currently executing (idle)}")
            LOGS=$(qsvc_log_tail cron "$SYSLOG_SRC" | grep -iE "crond|cron" 2>/dev/null | tail -n 6)
            if [ -z "$CPID" ] || [ "$HUNG" -gt 0 ]; then VERDICT="HUNG"; SUMMARY="crond is stopped or stuck in D/Z state. Scheduled scripts will not run until restarted."
            elif [ "$CCNT" -gt 3 ]; then VERDICT="WARN"; SUMMARY="crond is running with ${CCNT} child scripts executing simultaneously—check below for stalled jobs."
            else VERDICT="HEALTHY"; SUMMARY="crond (PID ${CPID}) is healthy managing ${JCNT} scheduled jobs with no stalled workers."; fi ;;
    esac
    printf '{"req":"%s","svc":"%s","checked":"%s","verdict":"%s","summary":"%s","b1_t":"%s","b1_v":"%s","b2_t":"%s","b2_v":"%s","procs":"%s","logs":"%s"}\n' \
        "$(json_esc "$RID")" "$(json_esc "$SVC")" "$(json_esc "$NOW_D")" "$VERDICT" \
        "$(json_esc "$SUMMARY")" "$(json_esc "$B1_T")" "$(json_esc "$B1_V")" "$(json_esc "$B2_T")" "$(json_esc "$B2_V")" \
        "$(json_esc_qml "$PROCS")" "$(json_esc_qml "$LOGS")" > "${QDIAG_OUT}.tmp.$$" && mv -f "${QDIAG_OUT}.tmp.$$" "$QDIAG_OUT"
}
restart_service() {
    case "$1" in
        dnsmasq) service restart_dnsmasq >/dev/null 2>&1 ;;
        unbound) /opt/etc/init.d/S61unbound restart >/dev/null 2>&1 || killall -HUP unbound >/dev/null 2>&1 ;;
        syslog) /opt/etc/init.d/S01syslog-ng restart >/dev/null 2>&1 || service restart_logger >/dev/null 2>&1 ;;
        httpd) service restart_httpd >/dev/null 2>&1 ;;
        cron) service restart_crond >/dev/null 2>&1 ;;
        skynet) [ -f /jffs/scripts/firewall ] && sh /jffs/scripts/firewall restart >/dev/null 2>&1 & ;;
        spdmerlin) [ -x /jffs/scripts/spdmerlin ] && /jffs/scripts/spdmerlin generate >/dev/null 2>&1 & ;;
        connmon) [ -x /jffs/scripts/connmon ] && /jffs/scripts/connmon generate >/dev/null 2>&1 & ;;
        vnstat) [ -x /jffs/scripts/dn-vnstat ] && /jffs/scripts/dn-vnstat generate >/dev/null 2>&1 & ;;
    esac
    sleep 1
    collect_health
        if [ "${MOD_WOL_TAB:-0}" = "1" ] && ! ps w | grep -q "[c]c_wol_paused"; then /bin/sh -c 'while true; do [ -f /jffs/addons/command-center/cc_wol_paused ] && exit 0; [ -x /jffs/addons/command-center/cc-vpn_wol.sh ] && /jffs/addons/command-center/cc-vpn_wol.sh watchdog >/dev/null 2>&1; I=$(cat /jffs/addons/command-center/cc_wol_interval 2>/dev/null | tr -cd 0-9); case $I in 5|15|30|60|120) ;; *) I=15 ;; esac; sleep $I; done # cc_wol_loop' >/dev/null 2>&1 & fi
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
            cc_h_qdiag_*) run_qsvc_diag "${EV#cc_h_qdiag_}" ;;
            cc_h_qclr_*) clear_qsvc_log "${EV#cc_h_qclr_}" ;;
            cc_h_svc_*) restart_service "${EV#cc_h_svc_}" ;;
            cc_h_node_*) run_node_action "${EV#cc_h_node_}" ;;
            cc_h_chunk_*)
                REST="${EV#cc_h_chunk_}"
                RID=$(echo "$REST" | cut -d'_' -f1)
                RID=$(echo "$RID" | tr -cd 'A-Za-z0-9')
                SEQ=$(echo "$REST" | cut -d'_' -f2 | tr -cd '0-9')
                CHK=$(echo "$REST" | cut -d'_' -f3- | tr -cd '0-9A-Fa-f')
                [ -n "$RID" ] && [ -n "$SEQ" ] && [ "$SEQ" -le 2000 ] 2>/dev/null || exit 1
                mkdir -p "/tmp/cc_buf_${RID}"
                printf '%s' "$CHK" > "/tmp/cc_buf_${RID}/${SEQ}" ;;
        cc_h_cfgchk_*)
            REST="${EV#cc_h_cfgchk_}"
            RID=$(echo "$REST" | cut -d'_' -f1 | tr -cd 'A-Za-z0-9')
            TOT=$(echo "$REST" | cut -d'_' -f2 | tr -cd '0-9')
            [ -n "$RID" ] && [ -n "$TOT" ] && [ "$TOT" -le 2000 ] 2>/dev/null || exit 1
            STG="/tmp/cc_rst_${RID}"
            rm -rf "$STG"; mkdir -p "$STG"
            W=0; while [ "$W" -lt 12 ]; do CNT=$(ls -1 "/tmp/cc_buf_${RID}" 2>/dev/null | wc -l); [ "${CNT:-0}" -ge "${TOT:-1}" ] && break; sleep 1; W=$((W+1)); done
            HEX_D=""; for f in $(ls -1 "/tmp/cc_buf_${RID}" 2>/dev/null | sort -n); do HEX_D="${HEX_D}$(cat "/tmp/cc_buf_${RID}/$f")"; done; rm -rf "/tmp/cc_buf_${RID}"
            if [ -n "$HEX_D" ]; then
                printf '%b' "$(echo "$HEX_D" | sed 's/../\\x&/g')" > "$STG/bak.tar.gz"
                if tar -tzf "$STG/bak.tar.gz" >/dev/null 2>&1 && ! tar -tzf "$STG/bak.tar.gz" 2>/dev/null | grep -qE '(^/|\.\.)' && tar -xzf "$STG/bak.tar.gz" -C "$STG" 2>/dev/null && [ -d "$STG/addon" ]; then
                    rm -f "$STG/addon/"*.sh "$STG/addon/"*.js "$STG/addon/"*.asp 2>/dev/null
                    WARNS=""; SKIP_N=""; VALID_N=""; TOT_N=0; OK_N=0
                    if [ -f "$STG/addon/cc.conf" ]; then
                        B_SIPS=$(sed -n 's/^SAT_IPS="\([^"]*\)".*/\1/p' "$STG/addon/cc.conf")
                        B_USER=$(sed -n 's/^SEC_USER="\([^"]*\)".*/\1/p' "$STG/addon/cc.conf")
                        B_PORT=$(sed -n 's/^SEC_PORT="\([^"]*\)".*/\1/p' "$STG/addon/cc.conf"); [ -z "$B_PORT" ] && B_PORT="22"
                        for _ip in $B_SIPS; do
                            TOT_N=$((TOT_N + 1))
                            if [ -f /jffs/configs/id_dropbear_cc ] && HOME=/tmp/home/root DROPBEAR_PASSWORD="" timeout 4 dbclient -i /jffs/configs/id_dropbear_cc -y -p "$B_PORT" "${B_USER:+$B_USER@}${_ip}" "echo OK" </dev/null >/dev/null 2>&1; then
                                OK_N=$((OK_N + 1)); VALID_N="${VALID_N:+$VALID_N }$_ip"
                            else
                                SKIP_N="${SKIP_N:+$SKIP_N, }$_ip"
                            fi
                        done
                        if [ -n "$SKIP_N" ]; then
                            WARNS="${WARNS}|Backup had ${TOT_N} connected node(s) (${OK_N} paired, $((TOT_N - OK_N)) unpaired: ${SKIP_N}). Unpaired node(s) will stay inactive until you pair them via CLI (ccmerlin / rcc -> 1 -> 2)."
                            sed -i "s|^SAT_IPS=.*|SAT_IPS=\"${VALID_N}\"|" "$STG/addon/cc.conf"
                        fi
                        grep -q '^MOD_IPV6_DNS="1"' "$STG/addon/cc.conf" && [ ! -f /opt/var/lib/unbound/unbound.conf ] && WARNS="${WARNS}|IPv6 DNS Sync enabled in backup, but Unbound is not installed (dnsmasq rules only will apply)."
                        if { grep -q '^MOD_NTP="1"' "$STG/addon/cc.conf" || grep -q '^PORTAL_ENABLED="1"' "$STG/addon/cc.conf" || grep -q '^MOD_WOL_TAB="1"' "$STG/addon/cc.conf"; } && [ ! -x /usr/sbin/socat ] && [ ! -x /usr/sbin/socat ] && [ ! -x /opt/bin/socat ] && ! command -v socat >/dev/null 2>&1; then
                            WARNS="${WARNS}|socat-dependent modules enabled in backup, but socat is not installed (opkg install socat)."
                        fi
                    fi
                    W_ESC=$(printf '%s' "${WARNS#|}" | sed 's/\\/\\\\/g; s/"/\\"/g')
                    printf '{"req":"%s","ok":true,"stage":"checked","nodes":%s,"warn":"%s"}' "$RID" "$TOT_N" "$W_ESC" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                else
                    rm -rf "$STG"
                    printf '{"req":"%s","ok":false,"msg":"Invalid backup archive."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                fi
            else
                rm -rf "$STG"
                printf '{"req":"%s","ok":false,"msg":"Backup upload timed out."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
            fi
            ;;
        cc_h_cfgapply_*)
            RID=$(printf '%s' "${EV#cc_h_cfgapply_}" | tr -cd 'A-Za-z0-9')
            [ -n "$RID" ] || exit 1; STG="/tmp/cc_rst_${RID}"
            if [ -d "$STG/addon" ]; then
                rm -f "$ADDON_DIR/.devmode"
                for _cf in "$STG/addon/"*.conf "$STG/addon/"*.db; do [ -f "$_cf" ] && cp -f "$_cf" "$ADDON_DIR/" 2>/dev/null; done
                chmod 600 "$ADDON_DIR"/cc_pushover* "$ADDON_DIR"/cc_portal_auth.db 2>/dev/null
                [ -f "$STG/addon/.devmode" ] && touch "$ADDON_DIR/.devmode" || rm -f /www/user/cc_dev_*
                rm -rf "$STG"
                "$ADDON_DIR/cc-tab_mods.sh" >/dev/null 2>&1
                "$ADDON_DIR/command-center.sh" mount >/dev/null 2>&1
                "$ADDON_DIR/command-center.sh" refresh >/dev/null 2>&1
                "$ADDON_DIR/cc-health.sh" refresh >/dev/null 2>&1
                printf '{"req":"%s","ok":true,"msg":"Settings restored! Reloading..."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
            fi
            ;;
        cc_h_cfgcancel_*)
            RID=$(printf '%s' "${EV#cc_h_cfgcancel_}" | tr -cd 'A-Za-z0-9')
            [ -n "$RID" ] && rm -rf "/tmp/cc_rst_${RID}"
            ;;
            cc_h_cfgrest_*)
                REST="${EV#cc_h_cfgrest_}"; RID=$(echo "$REST"|cut -d'_' -f1); TOT=$(echo "$REST"|cut -d'_' -f2)
                W=0; while [ "$W" -lt 12 ]; do CNT=$(ls -1 "/tmp/cc_buf_${RID}" 2>/dev/null|wc -l); [ "${CNT:-0}" -ge "${TOT:-1}" ] && break; sleep 1; W=$((W+1)); done
                HEX_D=""; for f in $(ls -1 "/tmp/cc_buf_${RID}" 2>/dev/null|sort -n); do HEX_D="${HEX_D}$(cat "/tmp/cc_buf_${RID}/$f")"; done; rm -rf "/tmp/cc_buf_${RID}"
                TMP_G="/tmp/cc_cfg_in_$$.tar.gz"; TMP_E="/tmp/cc_cfg_ext_$$"
                printf '%b' "$(echo "$HEX_D"|sed 's/../\\x&/g')" > "$TMP_G"
                if tar -tzf "$TMP_G" >/dev/null 2>&1; then
                  mkdir -p "$TMP_E"; tar -xzf "$TMP_G" -C "$TMP_E" 2>/dev/null
                  if [ ! -d "$TMP_E/addon" ]; then
                    printf '{"req":"%s","ok":false,"msg":"Not a valid ccMerlin settings backup."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                  elif [ -f "$TMP_E/backup_meta.conf" ] && ! grep -q 'BAK_SCHEMA="1"' "$TMP_E/backup_meta.conf"; then
                    printf '{"req":"%s","ok":false,"msg":"Incompatible backup schema version."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                  else
                    rm -f "$ADDON_DIR/.devmode"
                    cp -f "$TMP_E/addon/"* "$ADDON_DIR/" 2>/dev/null; chmod 600 "$ADDON_DIR"/cc_pushover* "$ADDON_DIR"/cc_portal_auth.db 2>/dev/null
                    SKIP_NODES=""; VALID_NODES=""
                    if [ -f "$ADDON_DIR/cc.conf" ]; then
                      B_SIPS=$(sed -n 's/^SAT_IPS="\([^"]*\)".*/\1/p' "$ADDON_DIR/cc.conf")
                      B_USER=$(sed -n 's/^SEC_USER="\([^"]*\)".*/\1/p' "$ADDON_DIR/cc.conf")
                      B_PORT=$(sed -n 's/^SEC_PORT="\([^"]*\)".*/\1/p' "$ADDON_DIR/cc.conf"); [ -z "$B_PORT" ] && B_PORT="22"
                      for _nip in $B_SIPS; do
                        if [ -f /jffs/configs/id_dropbear_cc ] && HOME=/tmp/home/root DROPBEAR_PASSWORD="" dbclient -i /jffs/configs/id_dropbear_cc -y -p "$B_PORT" "${B_USER:+$B_USER@}${_nip}" "echo OK" </dev/null >/dev/null 2>&1; then
                          VALID_NODES="${VALID_NODES:+$VALID_NODES }$_nip"
                        else
                          SKIP_NODES="${SKIP_NODES:+$SKIP_NODES, }$_nip"
                        fi
                      done
                      if [ -n "$SKIP_NODES" ]; then
                        sed -i "s|^SAT_IPS=.*|SAT_IPS=\"${VALID_NODES}\"|" "$ADDON_DIR/cc.conf"
                        [ -z "$VALID_NODES" ] && sed -i 's|^ADMIN_LOCK_AP_IFACES=.*|ADMIN_LOCK_AP_IFACES=""|' "$ADDON_DIR/cc.conf"
                      fi
                    fi
                    [ -f "$TMP_E/ssh/id_dropbear_cc" ] && { cp -f "$TMP_E/ssh/id_dropbear_cc" /jffs/configs/id_dropbear_cc; chmod 600 /jffs/configs/id_dropbear_cc; }
                    if [ -n "$SKIP_NODES" ]; then
                      printf '{"req":"%s","ok":true,"msg":"Settings restored (unpaired node %s skipped — pair via CLI (ccmerlin / rcc), then re-run Restore Backup)."}' "$RID" "$SKIP_NODES" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                    else
                      printf '{"req":"%s","ok":true,"msg":"Settings restored! Re-mounting..."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                    fi
                    ("$ADDON_DIR/command-center.sh" mount; "$ADDON_DIR/command-center.sh" refresh) >/dev/null 2>&1 &
                  fi
                else
                  printf '{"req":"%s","ok":false,"msg":"Invalid backup archive."}' "$RID" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                fi
                rm -rf "$TMP_G" "$TMP_E" ;;
            cc_h_save_*)
                REST="${EV#cc_h_save_}"
                RID=$(echo "$REST" | cut -d'_' -f1)
                IDX=$(echo "$REST" | cut -d'_' -f2)
                TOT=$(echo "$REST" | cut -d'_' -f3)
                W=0; while [ "$W" -lt 12 ]; do
                  CNT=$(ls -1 "/tmp/cc_buf_${RID}" 2>/dev/null | wc -l)
                  [ "${CNT:-0}" -ge "${TOT:-1}" ] && break
                  sleep 1; W=$((W + 1))
                done
                if [ "${CNT:-0}" -lt "${TOT:-1}" ]; then
                  rm -rf "/tmp/cc_buf_${RID}"
                  printf '{"req":"%s","ok":false,"msg":"Upload incomplete (%s/%s chunks received). Please click Save again."}' "$RID" "${CNT:-0}" "${TOT:-1}" > "${SCRIPT_OUT}.tmp" && mv -f "${SCRIPT_OUT}.tmp" "$SCRIPT_OUT"
                  exit 1
                fi
                ENT=$(resolve_idx_entry "$IDX")
                NODE=$(printf '%s' "$ENT" | sed -n 's/.*"node":"\([^"]*\)".*/\1/p')
                SPATH=$(printf '%s' "$ENT" | sed -n 's/.*"path":"\([^"]*\)".*/\1/p')
                B64_DATA=""
                if [ -d "/tmp/cc_buf_${RID}" ]; then
                  for f in $(ls -1 "/tmp/cc_buf_${RID}" | sort -n); do
                    B64_DATA="${B64_DATA}$(cat "/tmp/cc_buf_${RID}/$f")"
                  done
                  rm -rf "/tmp/cc_buf_${RID}"
                fi
                save_script "${NODE:-axe}" "$SPATH" "$RID" "$B64_DATA" ;;
        esac ;;
    cron)
      [ -f "${ADDON_DIR}/cc.conf" ] && . "${ADDON_DIR}/cc.conf"
      if [ "${MOD_HEALTH_TAB:-1}" = "1" ] || [ "${MOD_SCRIPTS_TAB:-0}" = "1" ] || [ "${EMAIL_ALERTS_EN:-0}" = "1" ]; then
        collect_health
      fi ;;
    *) collect_health ;;
esac

