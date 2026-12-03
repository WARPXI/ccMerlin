#!/bin/sh

VERSION="1.0.0"
GITHUB_RAW="https://raw.githubusercontent.com/WARPXI/ccMerlin/main"
ADDON_DIR="/jffs/addons/command-center"
ASP_SRC="$ADDON_DIR/command-center.asp"
DATA_OUT="/www/user/command_center_data.json"
DIAG_OUT="/www/user/command_center_diag.json"
BLOCK_DB="$ADDON_DIR/blocked_devices.db"
OVERRIDE_DB="$ADDON_DIR/device_overrides.db"
CUSTOM_TAG_DB="$ADDON_DIR/custom_labels.db"
CC_CONF="/jffs/addons/command-center/cc.conf"
[ -f "$CC_CONF" ] && . "$CC_CONF"
[ -z "$SAT_IPS" ] && [ -n "$SEC_IP" ] && SAT_IPS="$SEC_IP"
SAT_KEY="${SEC_KEY:-/jffs/configs/id_dropbear_cc}"
SAT_USER="${SEC_USER:-$(nvram get http_username 2>/dev/null)}"
SAT_PORT="${SEC_PORT:-22}"
resolve_webui_page() {
    if [ -f /tmp/menuTree.js ]; then
        CUR_P=$(grep -o 'url: *"user[0-9]*\.asp", *tabName: *"ccMerlin"' /tmp/menuTree.js 2>/dev/null | head -n 1 | grep -o 'user[0-9]*\.asp')
        if [ -n "$CUR_P" ]; then WEBUI_PAGE="$CUR_P"; return; fi
        if [ -z "$WEBUI_PAGE" ] || grep -q "url: *\"$WEBUI_PAGE\"" /tmp/menuTree.js 2>/dev/null; then
            for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
                if ! grep -q "url: *\"user${i}\.asp\"" /tmp/menuTree.js 2>/dev/null; then WEBUI_PAGE="user${i}.asp"; break; fi
            done
        fi
    fi
    [ -z "$WEBUI_PAGE" ] && WEBUI_PAGE="user1.asp"
}
get_iface_chan() {
    CH=$(wl -i "$1" chanspec 2>/dev/null | awk '{print $1}' | sed 's/[^0-9].*//')
    [ -z "$CH" ] && CH=$(wl -i "$1" status 2>/dev/null | awk '/Primary channel:/{print $3; exit}')
    echo "$CH"
}
TAG_DB="$ADDON_DIR/device_tags.db"
detect_dtype() {
    TMAC=$(echo "$1" | tr 'a-z' 'A-Z')
    TNAME=$(echo "$2" | tr 'A-Z' 'a-z')
    TCAT="$3"
    [ -f "$TAG_DB" ] && TOVR=$(awk -F'|' -v m="$TMAC" 'toupper($1)==m && $2!="" {print $2; exit}' "$TAG_DB")
    [ "$TOVR" = "NONE" ] && { echo ""; return; }; [ "$TOVR" = "NONE" ] && { echo ""; return; }; [ -n "$TOVR" ] && { echo "$TOVR"; return; }
    case "$TNAME" in
        *roku*|*apple*tv*|*appletv*|*fire*tv*|*firestick*|*chromecast*|*shield*|*samsung*tv*|*lg*tv*|*vizio*|*tcl*|*hisense*|*bravia*|*sony*tv*|*sonos*|*receiver*|*soundbar*|*avr*) echo "TV & Streaming" ;;
        *xbox*|*playstation*|*ps4*|*ps5*|*nintendo*|*switch*|*steam*deck*|*rog*ally*|*legion*go*) echo "Game Console" ;;
        *laptop*|*macbook*|*thinkpad*|*zephyrus*|*strix*|*alienware*|*surface*|*xps*|*inspiron*|*pavilion*|*chromebook*) echo "Laptop" ;;
        *desktop*|*workstation*|*tower*|*imac*|*mac*mini*|*mac*studio*|*optiplex*|*nuc*|*minipc*|*-pc*) echo "PC / Workstation" ;;
        *iphone*|*ipad*|*galaxy*|*pixel*|*android*|*oneplus*|*motorola*|*kindle*|*tablet*|*phone*) echo "Phone / Tablet" ;;
        *ring*|*camera*|*cam*|*doorbell*|*spotlight*|*floodlight*|*blink*|*wyze*|*arlo*|*reolink*) echo "Smart Camera" ;;
        *nest*|*lutron*|*kasa*|*cync*|*sunco*|*hue*|*switchbot*|*ecobee*|*honeywell*|*thermostat*|*smoke*|*protect*|*myq*|*garage*|*echo*|*alexa*|*homepod*|*plug*|*bulb*) echo "Smart Home" ;;
        *nas*|*synology*|*qnap*|*mybook*|*truenas*|*unraid*|*proxmox*|*raspberry*|*homeassistant*|*server*) echo "NAS / Server" ;;
        *printer*|*brother*|*epson*|*canon*|*laserjet*|*officejet*|*scanner*) echo "Printer / Scanner" ;;
        *router*|*zenwifi*|*aimesh*|*unifi*|*switch*|*access*point*|*bridge*|*hub*) echo "Network Gear" ;;
        *) [ "$TCAT" = "IoT" ] && echo "IoT Device" || echo "General Device" ;;
    esac
}
TAB_TITLE="ccMerlin"

mount_webui() {
    mkdir -p /www/user
    resolve_webui_page
    sed "s/__CC_WEBUI_PAGE__/$WEBUI_PAGE/g" "$ASP_SRC" > "/www/user/$WEBUI_PAGE"
    echo "$TAB_TITLE" > "/www/user/${WEBUI_PAGE%.asp}.title"
    if [ ! -f /tmp/menuTree.js ] && [ -f /www/require/modules/menuTree.js ]; then cp -f /www/require/modules/menuTree.js /tmp/menuTree.js; fi
    if [ -f /tmp/menuTree.js ]; then
        umount /www/require/modules/menuTree.js 2>/dev/null
        sed -i '/tabName: *"ccMerlin"/d' /tmp/menuTree.js
        awk -v pg="$WEBUI_PAGE" '/index: "menu_Addons"/{in_a=1} in_a && /Help & Support|Sitemap/{if(!done){print "\t\t{url: \"" pg "\", tabName: \"ccMerlin\"},"; done=1}} in_a && /tab: \[/{print; if(!done){print "\t\t{url: \"" pg "\", tabName: \"ccMerlin\"},"; done=1}; in_a=0; next} {print}' /tmp/menuTree.js > /tmp/menuTree.js.tmp && mv -f /tmp/menuTree.js.tmp /tmp/menuTree.js
        mount -o bind /tmp/menuTree.js /www/require/modules/menuTree.js 2>/dev/null
    fi
    cru a ccMerlin_telemetry "*/2 * * * * /jffs/addons/command-center/command-center.sh refresh"
    cru a ccMerlin_health "*/5 * * * * /jffs/addons/command-center/cc-health.sh"
    grep -q "ccMerlin_boot_chk" /proc/$$/cmdline 2>/dev/null || (sleep 15; grep -q 'tabName: "ccMerlin"' /tmp/menuTree.js 2>/dev/null || /jffs/addons/command-center/command-center.sh mount) >/dev/null 2>&1 &
    [ ! -f /www/user/command_center_data.json ] && (/jffs/addons/command-center/command-center.sh refresh >/dev/null 2>&1 &)
    [ ! -f /www/user/cc_health_data.json ] && (/jffs/addons/command-center/cc-health.sh >/dev/null 2>&1 &)
}

collect_local_wl() {
    ROUTER_TAG="$1"
    for p in /sys/class/net/eth* /sys/class/net/wl*; do
        [ -e "$p" ] || continue
        iface="${p##*/}"
        SSID=$(wl -i "$iface" ssid 2>/dev/null | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
        [ -z "$SSID" ] && continue
        NOISE=$(wl -i "$iface" noise 2>/dev/null | awk '{print $1}')
        CHAN=$(wl -i "$iface" chanspec 2>/dev/null | awk '{print $1}' | sed 's/[^0-9].*//')
        [ -z "$NOISE" ] && NOISE="-92"
        MACS=$(wl -i "$iface" assoclist 2>/dev/null | awk '{print toupper($2)}')
        for mac in $MACS; do
            INFO=$(wl -i "$iface" sta_info "$mac" 2>/dev/null)
            [ -z "$INFO" ] && continue
            RSSI=$(echo "$INFO" | awk '/smoothed rssi:/{print $3; exit}')
            [ -z "$RSSI" ] && RSSI=$(echo "$INFO" | awk '/rssi of last rx pkt:/{print $6; exit}')
            TX_KBPS=$(echo "$INFO" | awk '/rate of last tx pkt:/{print $6; exit}')
            RX_KBPS=$(echo "$INFO" | awk '/rate of last rx pkt:/{print $6; exit}')
            TX_FAIL=$(echo "$INFO" | awk '/tx failures:/{print $3; exit}')
            TX_TOT=$(echo "$INFO" | awk '/tx total pkts:/{print $4; exit}')
            UPTIME=$(echo "$INFO" | awk '/in network/{print $3; exit}')
            FLAGS=$(echo "$INFO" | awk '/flags:/{print $2; exit}')
            echo "${ROUTER_TAG}|${iface}|${SSID}|${mac}|${RSSI:-0}|${TX_KBPS:-0}|${RX_KBPS:-0}|${TX_FAIL:-0}|${TX_TOT:-0}|${UPTIME:-0}|${FLAGS:-0x0}|${NOISE}|${CHAN}|local"
        done
    done
}

collect_all() {
    PRI_NAME=$(nvram get odmpid 2>/dev/null)
    [ -z "$PRI_NAME" ] && PRI_NAME=$(nvram get productid 2>/dev/null)
    PRI_NAME=$(echo "${PRI_NAME:-Primary Router}" | tr '_' ' ')
    SEC_NAME=""
    TMP_RAW="/tmp/cc_raw_$$.txt"
    TMP_NAMES="/tmp/cc_names_$$.txt"
    : > "$TMP_RAW"
    : > "$TMP_NAMES"
    touch "$BLOCK_DB" "$OVERRIDE_DB"

    awk '{print toupper($2)"|"$4"|"$3}' /var/lib/misc/dnsmasq*.leases 2>/dev/null >> "$TMP_NAMES"
    ip neigh show 2>/dev/null | awk '$5 ~ /:/ && $1 ~ /^[0-9]+\./ {print toupper($5)"||"$1}' >> "$TMP_NAMES"
    nvram get dhcp_staticlist 2>/dev/null | tr '<' '\n' | awk -F'>' 'NF>=2 && $1!=""{print toupper($1)"|"$3"|"$2}' >> "$TMP_NAMES"
    awk 'NR>1 && $4!="00:00:00:00:00:00"{print toupper($4)"||"$1}' /proc/net/arp 2>/dev/null >> "$TMP_NAMES"
    nvram get custom_clientlist | tr '<' '\n' | awk -F'>' 'NF>=2 && $2!=""{print toupper($2)"|"$1"|"}' >> "$TMP_NAMES"

    collect_local_wl "$PRI_NAME" >> "$TMP_RAW"
    SAT_JSON=""
    SEC_NAME=""
    if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then
        for sat_ip in $SAT_IPS; do
            SNAME=$(dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" "nvram get odmpid; nvram get productid" 2>/dev/null | awk 'NF>0{print; exit}' | tr '_' '-')
            [ -z "$SNAME" ] && SNAME="Satellite-${sat_ip##*.}"
            [ -z "$SEC_NAME" ] && SEC_NAME="$SNAME"
            [ -n "$SAT_JSON" ] && SAT_JSON="${SAT_JSON},"
            SAT_JSON="${SAT_JSON}{\"name\":\"${SNAME}\",\"ip\":\"${sat_ip}\"}"
            dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${sat_ip}" '
                for p in /sys/class/net/eth* /sys/class/net/wl*; do
                    [ -e "$p" ] || continue
                    iface="${p##*/}"
                    SSID=$(wl -i "$iface" ssid 2>/dev/null | sed -n "s/^Current SSID: \"\(.*\)\"$/\1/p")
                    [ -z "$SSID" ] && continue
                    NOISE=$(wl -i "$iface" noise 2>/dev/null | awk "{print \$1}")
                    [ -z "$NOISE" ] && NOISE="-92"
                    CHAN=$(wl -i "$iface" chanspec 2>/dev/null | awk "{print \$1}" | sed "s/[^0-9].*//")
                    for mac in $(wl -i "$iface" assoclist 2>/dev/null | awk "{print toupper(\$2)}"); do
                        INFO=$(wl -i "$iface" sta_info "$mac" 2>/dev/null)
                        [ -z "$INFO" ] && continue
                        RSSI=$(echo "$INFO" | awk "/smoothed rssi:/{print \$3; exit}")
                        [ -z "$RSSI" ] && RSSI=$(echo "$INFO" | awk "/rssi of last rx pkt:/{print \$6; exit}")
                        TX_KBPS=$(echo "$INFO" | awk "/rate of last tx pkt:/{print \$6; exit}")
                        RX_KBPS=$(echo "$INFO" | awk "/rate of last rx pkt:/{print \$6; exit}")
                        TX_FAIL=$(echo "$INFO" | awk "/tx failures:/{print \$3; exit}")
                        TX_TOT=$(echo "$INFO" | awk "/tx total pkts:/{print \$4; exit}")
                        UPTIME=$(echo "$INFO" | awk "/in network/{print \$3; exit}")
                        FLAGS=$(echo "$INFO" | awk "/flags:/{print \$2; exit}")
                        echo "'"$SNAME"'|${iface}|${SSID}|${mac}|${RSSI:-0}|${TX_KBPS:-0}|${RX_KBPS:-0}|${TX_FAIL:-0}|${TX_TOT:-0}|${UPTIME:-0}|${FLAGS:-0x0}|${NOISE}|${CHAN}|'"$sat_ip"'"
                    done
                done
            ' 2>/dev/null >> "$TMP_RAW"
        done
    fi

    NOW_TS=$(date "+%b %d, %Y %I:%M:%S %p")
    {
    printf '{"version":"%s","updated":"%s","primary_router":"%s","secondary_router":"%s","satellites":[%s],"clients":[' "${VERSION:-1.0.0}" "$NOW_TS" "$PRI_NAME" "$SEC_NAME" "$SAT_JSON"
        FIRST=1
        TMP_SEEN="/tmp/cc_seen_$$.txt"; : > "$TMP_SEEN"

    while IFS='|' read -r r iface ssid mac rssi tx rx fail tot up flg noise chan nip; do
            [ -z "$mac" ] && continue
            echo "$mac" >> "$TMP_SEEN"
            cname=$(awk -F'|' -v m="$mac" '$1==m && $2!="" && $2!="*"{n=$2} END{print n}' "$TMP_NAMES")
            [ -z "$cname" ] && cname="Unknown Device"
            cip=$(awk -F'|' -v m="$mac" '$1==m && $3!=""{i=$3} END{print i}' "$TMP_NAMES")
            [ -z "$cip" ] && cip="N/A"

            cat="Regular"
        for _is in $IOT_SSIDS; do case "$ssid" in *"$_is"*) cat="IoT" ;; esac; done
        for _in in $IOT_SUBNETS; do case "$cip" in $_in) cat="IoT" ;; esac; done
            case "$mac" in 24:2B:D6*) cat="IoT" ;; esac
            lcname=$(echo "$cname" | tr 'A-Z' 'a-z')
            case "$lcname" in *ring*|*camera*|*nest*|*roku*|*plug*|*lutron*|*smoke*|*bulb*|*cync*|*kasa*|*vizio*|*tcl*) cat="IoT" ;; esac

            ovr=$(awk -F'|' -v m="$mac" 'toupper($1)==m && $2!=""{c=$2} END{print c}' "$OVERRIDE_DB")
            [ -n "$ovr" ] && cat="$ovr"

        if [ -z "$chan" ]; then chan=$(get_iface_chan "$iface"); fi
        CHSPEC=""
        [ "${nip:-local}" = "local" ] && CHSPEC=$(wl -i "$iface" chanspec 2>/dev/null | awk '{print $1}')
        case "$CHSPEC" in
            6g*) band="6E" ;;
            *)
                if [ "${chan:-0}" -ge 1 ] 2>/dev/null && [ "${chan:-0}" -le 14 ] 2>/dev/null; then
                    band="2.4 GHz"
                elif [ "${chan:-0}" -ge 100 ] 2>/dev/null; then
                    [ "$r" = "$PRI_NAME" ] && band="5GHz-2" || band="5GHz"
                elif [ "${chan:-0}" -ge 32 ] 2>/dev/null; then
                    [ "$r" = "$PRI_NAME" ] && band="5GHz-1" || band="5GHz"
                else
                    band="5GHz"
                fi
                ;;
        esac
            is_blk="false"
            if grep -iq "^${mac}|" "$BLOCK_DB"; then
                is_blk="true"
                bmode=$(awk -F'|' -v m="$mac" 'toupper($1)==toupper(m){v=$8} END{print v}' "$BLOCK_DB")
                if [ "$bmode" = "WAN" ]; then flg="BLOCKED: WAN Only"; elif [ "$bmode" = "LAN" ]; then flg="BLOCKED: LAN Only"; elif [ "$bmode" = "WIFI" ]; then flg="BLOCKED: Wi-Fi Only"; else flg="BLOCKED: All Access"; fi
            fi

            snr=0
            if [ "${rssi:-0}" -ne 0 ] && [ "${noise:-0}" -ne 0 ]; then
                snr=$((rssi - noise))
            fi

            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
            ssid_esc=$(echo "$ssid" | sed 's/"/\\"/g')
            [ "$FIRST" -eq 0 ] && printf ','
            FIRST=0
            printf '{"router":"%s","iface":"%s","ssid":"%s","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"%s","chan":"%s","node_ip":"%s","rssi":%s,"noise":%s,"snr":%s,"tx_kbps":%s,"rx_kbps":%s,"tx_fail":%s,"tx_tot":%s,"uptime":%s,"flags":"%s","blocked":%s}' \
                "$r" "$iface" "$ssid_esc" "$mac" "$cname_esc" "$cip" "$cat" "$(detect_dtype "$mac" "$cname" "$cat")" "$band" "$chan" "${nip:-local}" "${rssi:-0}" "${noise:--92}" "$snr" "${tx:-0}" "${rx:-0}" "${fail:-0}" "${tot:-0}" "${up:-0}" "$flg" "$is_blk"
        done < "$TMP_RAW"

        WIFI_KNOWN="/jffs/addons/command-center/wifi_known.db"; touch "$WIFI_KNOWN"
        awk 'NF>0{print toupper($1)}' "$TMP_SEEN" "$WIFI_KNOWN" 2>/dev/null | sort -u > "${WIFI_KNOWN}.tmp" && mv -f "${WIFI_KNOWN}.tmp" "$WIFI_KNOWN"
        BR0_FDB=$(brctl showmacs br0 2>/dev/null | awk '$3=="no"{print toupper($2)}')
        ip neigh show 2>/dev/null | awk '($3 ~ /^br/) && $5!="" && ($NF ~ /^(REACHABLE|STALE|DELAY)$/) {print toupper($5)"|"$1"|"$3}' | awk -F'|' '!seen[$1]++' | while IFS='|' read -r lmac lip lbr; do
            echo "$BR0_FDB" | grep -iq "^${lmac}$" || continue
            [ -z "$lmac" ] && continue
        for _sip in $SAT_IPS; do [ "$lip" = "$_sip" ] && continue 2; done
            grep -iq "^${lmac}$" "$TMP_SEEN" && continue
            grep -iq "^${lmac}$" "$WIFI_KNOWN" && continue
            grep -iq "^${lmac}|" "$BLOCK_DB" && continue
            SEEN_MACS="${SEEN_MACS}${lmac} "

            cname=$(awk -F'|' -v m="$lmac" '$1==m && $2!="" && $2!="*"{n=$2} END{print n}' "$TMP_NAMES")
            [ -z "$cname" ] && cname="Wired Device"

            cat="Regular"
        for _in in $IOT_SUBNETS; do case "$lip" in $_in) cat="IoT" ;; esac; done
            lcname=$(echo "$cname" | tr 'A-Z' 'a-z')
            case "$lcname" in *ring*|*camera*|*nest*|*roku*|*plug*|*lutron*|*smoke*|*bulb*|*cync*|*kasa*|*vizio*|*tcl*|*hub*|*bridge*) cat="IoT" ;; esac
            ovr=$(awk -F'|' -v m="$lmac" 'toupper($1)==m && $2!=""{c=$2} END{print c}' "$OVERRIDE_DB")
            [ -n "$ovr" ] && cat="$ovr"

            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
            [ "$FIRST" -eq 0 ] && printf ','
            FIRST=0
        printf '{"router":"%s","iface":"%s","ssid":"Ethernet LAN","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"Wired","rssi":0,"noise":-92,"snr":0,"tx_kbps":1000000,"rx_kbps":1000000,"tx_fail":0,"tx_tot":0,"uptime":0,"flags":"0x0","blocked":false}' \
            "$PRI_NAME" "$lbr" "$lmac" "$cname_esc" "$lip" "$cat" "$(detect_dtype "$lmac" "$cname_esc" "$cat")"
        done
        while IFS='|' read -r bmac bname bip brtr bifc bssid bband bmode; do
            bmac_up=$(echo "$bmac" | tr 'a-z' 'A-Z')
            [ -z "$bmac_up" ] && continue
            grep -iq "^${bmac_up}$" "$TMP_SEEN" && continue
            cname=$(awk -F'|' -v m="$bmac_up" '$1==m && $2!="" && $2!="*"{n=$2} END{print n}' "$TMP_NAMES")
            [ -z "$cname" ] && cname="${bname:-Blocked Device}"
            cip=$(awk -F'|' -v m="$bmac_up" '$1==m && $3!=""{i=$3} END{print i}' "$TMP_NAMES")
            [ -z "$cip" ] && cip="${bip:-N/A}"
            bcat="IoT"
            ovr=$(awk -F'|' -v m="$bmac_up" 'toupper($1)==m && $2!=""{c=$2} END{print c}' "$OVERRIDE_DB")
            [ -n "$ovr" ] && bcat="$ovr"
            bdisp="BLOCKED: All Access"
            [ "$bmode" = "WAN" ] && bdisp="BLOCKED: WAN Only"
            [ "$bmode" = "LAN" ] && bdisp="BLOCKED: LAN Only"
            [ "$bmode" = "WIFI" ] && bdisp="BLOCKED: Wi-Fi Only"
            cname_esc=$(echo "$cname" | sed 's/"/\\"/g')
            [ "$FIRST" -eq 0 ] && printf ','
            FIRST=0
            printf '{"router":"%s","iface":"%s","ssid":"%s","mac":"%s","name":"%s","ip":"%s","cat":"%s","dtype":"%s","band":"%s","chan":"%s","node_ip":"%s","rssi":0,"noise":-92,"snr":0,"tx_kbps":0,"rx_kbps":0,"tx_fail":0,"tx_tot":0,"uptime":0,"flags":"%s","blocked":true}' \
                "${brtr:-$PRI_NAME}" "${bifc:-wl}" "${bssid:-Blocked}" "$bmac_up" "$cname_esc" "$cip" "$bcat" "$(detect_dtype "$bmac_up" "$cname" "$bcat")" "${bband:-Blocked}" "$bdisp"
        done < "$BLOCK_DB"

        printf '],"custom_labels":['; if [ -f "$CUSTOM_TAG_DB" ]; then awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"; fi; printf ']}\n'
    } > "${DATA_OUT}.tmp" && mv -f "${DATA_OUT}.tmp" "$DATA_OUT"

        rm -f "$TMP_RAW" "$TMP_NAMES" "$TMP_SEEN"
}
block_mac_wl() {
    RTR="$1"; IFC="$2"; MAC="$3"; DIP="$4"; MODE="$5"
    BR_MAC=$(cat /sys/class/net/br0/address 2>/dev/null)
    ALL_CMD='for i in $(nvram get wl_ifnames) $(nvram get wl0_vifnames) $(nvram get wl1_vifnames) $(nvram get wl2_vifnames); do [ -z "$i" ] && continue; wl -i "$i" macmode 1 2>/dev/null; CUR=$(wl -i "$i" mac 2>/dev/null | awk "{print \$2}" | tr "\n" " "); echo "$CUR" | grep -iq "'"$MAC"'" || wl -i "$i" mac $CUR "'"$MAC"'" 2>/dev/null; wl -i "$i" deauthenticate "'"$MAC"'" 2>/dev/null; done'
    if [ "$MODE" = "WIFI" ]; then
        sh -c "$ALL_CMD" 2>/dev/null
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
        echo "Blocked $MAC ($DIP) [Wi-Fi Only]: Kicked & denied across all all Primary AXE/ET8 Satellite radios."
        return 0
    fi
    if [ "$MODE" = "LAN" ]; then
        ebtables -D FORWARD -s "$MAC" -j DROP 2>/dev/null
        [ -n "$BR_MAC" ] && ebtables -D FORWARD -s "$MAC" -d "$BR_MAC" -j ACCEPT 2>/dev/null
        ebtables -I FORWARD 1 -s "$MAC" -j DROP 2>/dev/null
        [ -n "$BR_MAC" ] && ebtables -I FORWARD 1 -s "$MAC" -d "$BR_MAC" -j ACCEPT 2>/dev/null
        echo "Blocked $MAC ($DIP) [LAN Only]: Local LAN isolated; Internet (WAN) active."
        return 0
    fi
    iptables -N CC_BLOCK 2>/dev/null
    iptables -C FORWARD -j CC_BLOCK 2>/dev/null || iptables -I FORWARD 1 -j CC_BLOCK
    iptables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP 2>/dev/null
    iptables -I CC_BLOCK 1 -m mac --mac-source "$MAC" -j DROP
    ip6tables -N CC_BLOCK 2>/dev/null
    ip6tables -C FORWARD -j CC_BLOCK 2>/dev/null || ip6tables -I FORWARD 1 -j CC_BLOCK
    ip6tables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP 2>/dev/null
    ip6tables -I CC_BLOCK 1 -m mac --mac-source "$MAC" -j DROP
    [ -n "$DIP" ] && [ "$DIP" != "N/A" ] && conntrack -D -s "$DIP" 2>/dev/null
    fcctl flush 2>/dev/null; echo 1 > /proc/fcache/flush 2>/dev/null
    if [ "$MODE" != "WAN" ]; then
        ebtables -D FORWARD -s "$MAC" -j DROP 2>/dev/null
        ebtables -D INPUT -s "$MAC" -j DROP 2>/dev/null
        ebtables -I FORWARD 1 -s "$MAC" -j DROP 2>/dev/null
        ebtables -I INPUT 1 -s "$MAC" -j DROP 2>/dev/null
        sh -c "$ALL_CMD" 2>/dev/null
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
        echo "Blocked $MAC ($DIP) [All Access]: Full LAN, WAN & Wi-Fi isolation enforced."
    else
        echo "Blocked $MAC ($DIP) [WAN Only]: Internet blocked & hardware flow cache flushed."
    fi
}

unblock_mac_wl() {
    RTR="$1"; IFC="$2"; MAC="$3"; DIP="$4"
    BR_MAC=$(cat /sys/class/net/br0/address 2>/dev/null)
    iptables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP >/dev/null 2>&1
    ip6tables -D CC_BLOCK -m mac --mac-source "$MAC" -j DROP >/dev/null 2>&1
    [ -n "$BR_MAC" ] && ebtables -D FORWARD -s "$MAC" -d "$BR_MAC" -j ACCEPT >/dev/null 2>&1
    ebtables -D FORWARD -s "$MAC" -j DROP >/dev/null 2>&1
    ebtables -D INPUT -s "$MAC" -j DROP >/dev/null 2>&1
    echo "Restored access for $MAC ($DIP): All WAN, LAN & Wi-Fi blocks cleared."
}
unblock_wl_radios() {
    MAC="$1"
    ALL_CMD='for i in $(nvram get wl_ifnames) $(nvram get wl0_vifnames) $(nvram get wl1_vifnames) $(nvram get wl2_vifnames); do [ -z "$i" ] && continue; wl -i "$i" mac del "'"$MAC"'" >/dev/null 2>&1; REM=$(wl -i "$i" mac 2>/dev/null | awk "{print \$2}"); [ -z "$REM" ] && wl -i "$i" macmode 0 >/dev/null 2>&1; done'
    sh -c "$ALL_CMD" >/dev/null 2>&1
        if [ -n "$SAT_IPS" ] && [ -f "$SAT_KEY" ]; then for _sip in $SAT_IPS; do dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" "$ALL_CMD" >/dev/null 2>&1; done; fi
}
lookup_dev_meta() {
    TARGET_MAC=$(echo "$1" | tr 'a-z' 'A-Z')
    [ -f /www/user/command_center_data.json ] && sed -n 's/.*"mac":"'"$TARGET_MAC"'","name":"\([^"]*\)".*/\1/p' /www/user/command_center_data.json | head -n 1
}

run_diag() {
    PRI_RTR=$(nvram get odmpid 2>/dev/null)
    [ -z "$PRI_RTR" ] && PRI_RTR=$(nvram get productid 2>/dev/null)
    PRI_RTR=$(echo "${PRI_RTR:-Primary Router}" | tr '_' ' ')

    RAW="$1"
    ACT=$(echo "$RAW" | cut -d'_' -f1)
    RTR=$(echo "$RAW" | cut -d'_' -f2)
    [ "$RTR" = "0" ] && RTR="$PRI_RTR"
    SEC_RTR=$(sed -n 's/.*"secondary_router":"([^"]*)".*//p' /www/user/command_center_data.json 2>/dev/null); [ "$RTR" = "1" ] && RTR="${SEC_RTR:-Satellite}"
    IFC=$(echo "$RAW" | cut -d'_' -f3)
    CMAC=$(echo "$RAW" | cut -d'_' -f4)
    DIP=$(echo "$RAW" | cut -d'_' -f5)
    REQID=$(echo "$RAW" | cut -d'_' -f6)

    MAC=$(echo "$CMAC" | sed 's/../&:/g; s/:$//' | tr 'a-z' 'A-Z')
    [ -z "$REQID" ] && REQID=$(date +%s)

    {
        echo "[REQ:${REQID}] ${ACT} | ${RTR} ${IFC} | ${DIP} (${MAC}) @ $(date '+%I:%M:%S %p')"
        echo "------------------------------------------------------------"
        case "$ACT" in
            kick)
                echo "WHAT THIS MEANS:"
                echo "A soft Wi-Fi disconnect (deauthenticate) was sent to this device."
                echo "It is NOT blocked—it should reconnect automatically within 5-15s."
                echo "------------------------------------------------------------"
        TARGET_SIP=$(echo "$SAT_IPS" | awk '{print $1}')
        if [ "$RTR" != "$PRI_RTR" ] && [ -n "$TARGET_SIP" ] && [ -f "$SAT_KEY" ]; then
                    HOME=/tmp/home/root dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TARGET_SIP}" "wl -i '$IFC' deauthenticate '$MAC'" >/dev/null 2>&1
                else
                    wl -i "$IFC" deauthenticate "$MAC" 2>&1
                fi
                echo "Deauthenticate signal sent cleanly."
                ;;
            block|blockwan|blocklan|blockwifi)
                BMODE="LAN & WAN"
                [ "$ACT" = "blockwan" ] && BMODE="WAN"
                [ "$ACT" = "blocklan" ] && BMODE="LAN"
                [ "$ACT" = "blockwifi" ] && BMODE="WIFI"
                touch "$BLOCK_DB"
                REAL_NAME=$(lookup_dev_meta "$MAC")
                [ -z "$REAL_NAME" ] && REAL_NAME="Device"
                REAL_SSID="Ethernet LAN"
                REAL_BAND="Wired"
                if [ "$IFC" != "br0" ] && [ "$IFC" != "br52" ]; then
                    REAL_SSID=$(wl -i "$IFC" ssid 2>/dev/null | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
                    [ -z "$REAL_SSID" ] && [ "$RTR" != "$PRI_RTR" ] && REAL_SSID=$(dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}$(echo "$SAT_IPS" | awk '{print $1}')" "wl -i '$IFC' ssid 2>/dev/null" | sed -n 's/^Current SSID: "\(.*\)"$/\1/p')
                    [ -z "$REAL_SSID" ] && REAL_SSID="Wi-Fi"
                    REAL_BAND="Wi-Fi"
                    if [ "$RTR" != "$PRI_RTR" ]; then
                        [ "$IFC" = "eth5" ] && REAL_BAND="2.4 GHz"
                        [ "$IFC" = "eth6" ] && REAL_BAND="5GHz"
                        [ "$IFC" = "eth7" ] && REAL_BAND="6E"
                    else
                        [ "$IFC" = "eth6" ] && REAL_BAND="2.4 GHz"
                        [ "$IFC" = "eth7" ] && REAL_BAND="5GHz-1"
                        [ "$IFC" = "eth8" ] && REAL_BAND="5GHz-2"
                        [ "$IFC" = "eth9" ] || [ "$IFC" = "eth10" ] && REAL_BAND="6E"
                    fi
                fi
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$BLOCK_DB" > "${BLOCK_DB}.tmp"
                echo "${MAC}|${REAL_NAME}|${DIP}|${RTR}|${IFC}|${REAL_SSID}|${REAL_BAND}|${BMODE}" >> "${BLOCK_DB}.tmp"
                mv -f "${BLOCK_DB}.tmp" "$BLOCK_DB"
                echo "WHAT THIS MEANS:"
                echo "${REAL_NAME} (${MAC}) now has ${BMODE} access blocked."
                echo "Select it under Blocked (N) and tap Restore to undo."
                echo "------------------------------------------------------------"
                block_mac_wl "$RTR" "$IFC" "$MAC" "$DIP" "$BMODE"
                ;;
            unblock)
                touch "$BLOCK_DB"
                SAVED_ROW=$(awk -F'|' -v m="$MAC" 'toupper($1)==toupper(m){line=$0} END{print line}' "$BLOCK_DB")
                REAL_NAME=$(echo "$SAVED_ROW" | cut -d'|' -f2)
                [ -z "$REAL_NAME" ] && REAL_NAME=$(lookup_dev_meta "$MAC")
                [ -z "$REAL_NAME" ] && REAL_NAME="Device"
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$BLOCK_DB" > "${BLOCK_DB}.tmp"
                mv -f "${BLOCK_DB}.tmp" "$BLOCK_DB"
                echo "WHAT THIS MEANS:"
                echo "${REAL_NAME} (${MAC}) access has been restored."
                echo "------------------------------------------------------------"
                unblock_mac_wl "$RTR" "$IFC" "$MAC" "$DIP"
                ;;
        settag)
            NEW_TAG=$(echo "$RTR" | tr "~" " " | tr -cd 'A-Za-z0-9 &/_-')
if [ "$CMAC" = "DEL" ]; then touch "$CUSTOM_TAG_DB"; grep -Fxv "$NEW_TAG" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp" || true; mv -f "${CUSTOM_TAG_DB}.tmp" "$CUSTOM_TAG_DB"; _NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"); sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":\[$_NL\]/" "$DATA_OUT"; collect_all; break 2>/dev/null || exit 0; fi
if [ "$CMAC" = "DEL" ]; then touch "$CUSTOM_TAG_DB"; grep -Fxv "$NEW_TAG" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp" || true; mv -f "${CUSTOM_TAG_DB}.tmp" "$CUSTOM_TAG_DB"; _NL=$(awk 'NF>0{if(c++)printf ",";printf "%c%s%c",34,$0,34}' "$CUSTOM_TAG_DB"); sed -i "s/\"custom_labels\":\[[^]]*\]/\"custom_labels\":\[$_NL\]/" "$DATA_OUT"; collect_all; exit 0; fi
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            echo "Updated device type label for ${MAC}."
            ;;
            setcat)
                NEW_CAT="$RTR"
                touch "$OVERRIDE_DB"
                awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$OVERRIDE_DB" > "${OVERRIDE_DB}.tmp"
                echo "${MAC}|${NEW_CAT}" >> "${OVERRIDE_DB}.tmp"
                mv -f "${OVERRIDE_DB}.tmp" "$OVERRIDE_DB"
                echo "Relabeled ${MAC} as ${NEW_CAT}."
                ;;
            rf)
                RF_CMD="echo '--- Device Link (${MAC}) ---'; wl -i '$IFC' sta_info '$MAC' 2>/dev/null; echo '--- Radio Status & Noise (${IFC}) ---'; echo \"Noise floor: \$(wl -i '$IFC' noise 2>/dev/null) dBm\"; wl -i '$IFC' status 2>/dev/null; echo '--- Channel Interference (${IFC}) ---'; wl -i '$IFC' chanim_stats 2>/dev/null"
                TMP_RF="/tmp/cc_rf_$$.txt"
        TARGET_SIP=$(echo "$SAT_IPS" | awk '{print $1}')
        if [ "$RTR" != "$PRI_RTR" ] && [ -n "$TARGET_SIP" ] && [ -f "$SAT_KEY" ]; then
                    dbclient -i "$SAT_KEY" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${TARGET_SIP}" "$RF_CMD" > "$TMP_RF" 2>&1
                else
                    sh -c "$RF_CMD" > "$TMP_RF" 2>&1
                fi
                D_RSSI=$(awk '/smoothed rssi:/{print $3; exit}' "$TMP_RF")
                [ -z "$D_RSSI" ] && D_RSSI=$(awk '/rssi of last rx pkt:/{print $6; exit}' "$TMP_RF")
                D_NOISE=$(awk '/Noise floor:/{print $3; exit}' "$TMP_RF")
                D_TX=$(awk '/rate of last tx pkt:/{print $6; exit}' "$TMP_RF")
                D_RX=$(awk '/rate of last rx pkt:/{print $6; exit}' "$TMP_RF")
                ANT_RSSI=$(awk -F': ' '/per antenna average rssi of rx data frames:/{print $2; exit}' "$TMP_RF")
                D_SNR=0
                [ -n "$D_RSSI" ] && [ -n "$D_NOISE" ] && D_SNR=$((D_RSSI - D_NOISE))
                CH_LINE=$(awk '/^chanspec tx inbss/{getline; line=$0} END{print line}' "$TMP_RF")
                TX_PCT=$(echo "$CH_LINE" | awk '{print $2+0}')
                INBSS_PCT=$(echo "$CH_LINE" | awk '{print $3+0}')
                OBSS_PCT=$(echo "$CH_LINE" | awk '{print $4+0}')
                NOCAT_PCT=$(echo "$CH_LINE" | awk '{print $5+0}')
                NOPKT_PCT=$(echo "$CH_LINE" | awk '{print $6+0}')
                GLITCH_CNT=$(echo "$CH_LINE" | awk '{print $10+0}')
                BUSY_PCT=$(echo "$CH_LINE" | awk '{print $16+0}')
                NONWIFI_PCT=$((NOCAT_PCT + NOPKT_PCT))
                echo "WHAT THIS MEANS:"
                echo "1. Uplink Signal (Device -> ${RTR}): ${D_RSSI:-?} dBm | Noise: ${D_NOISE:-?} dBm | SNR: ${D_SNR} dB"
                [ -n "$ANT_RSSI" ] && echo "   Per-Antenna Avg RSSI (${RTR}): ${ANT_RSSI} dBm"
                echo "2. Speed To Device (${RTR} -> Device): $(( ${D_TX:-0} / 1000 )) Mbps"
                echo "3. Speed From Device (Device -> ${RTR}): $(( ${D_RX:-0} / 1000 )) Mbps"
                echo "4. Channel Airtime Breakdown (Total Busy: ${BUSY_PCT}%):"
                echo "   - Your Network Traffic: $((TX_PCT + INBSS_PCT))% (TX ${TX_PCT}% + In-BSS ${INBSS_PCT}%)"
                echo "   - Neighbor Wi-Fi Interference (OBSS): ${OBSS_PCT}%"
                echo "   - Non-Wi-Fi RF Noise (Microwaves/Radar/Other): ${NONWIFI_PCT}% (Glitches: ${GLITCH_CNT})"
                if [ "$OBSS_PCT" -ge 25 ]; then
                    echo "   -> High Neighbor Wi-Fi congestion (${OBSS_PCT}%) on this channel."
                elif [ "$NONWIFI_PCT" -ge 15 ]; then
                    echo "   -> Elevated Non-Wi-Fi RF noise (${NONWIFI_PCT}%) on this channel."
                else
                    echo "   -> Clean airwaves (low neighbor & non-Wi-Fi interference)."
                fi
                echo "------------------------------------------------------------"
                cat "$TMP_RF"
                rm -f "$TMP_RF"
                ;;
        diversion)
            echo "--- Diversion Ad-Blocker Hits ($DIP) ---"
            DIV_HITS=""
            for dlog in /opt/var/log/dnsmasq.log /opt/var/log/dnsmasq.log1; do
                [ -f "$dlog" ] && DIV_HITS="${DIV_HITS}$(grep -E " ${DIP} |/${DIP}" "$dlog" | grep -E "0\.0\.0\.0|NXDOMAIN|blocked" | tail -n 15)
"
            done
            DIV_CLEAN=$(printf '%s' "$DIV_HITS" | grep -v '^$')
            if [ -n "$DIV_CLEAN" ]; then
                printf '%s\n' "$DIV_CLEAN"
                echo ""
                echo "--- How to Read This ---"
                echo "-> Listed domains were blocked by Diversion (returned 0.0.0.0 or NXDOMAIN) for $DIP."
            else
                echo "No blocked DNS queries found for $DIP in recent dnsmasq logs."
                echo ""
                echo "--- How to Read This ---"
                echo "-> 0 hits means $DIP has not requested any ad/tracker domains on your Diversion blocklist recently (or dnsmasq query logging is off)."
            fi
            ;;
        skynet)
            echo "--- Skynet Firewall Blocks ($DIP) ---"
            SKY_HITS=""
            for slog in /tmp/mnt/*/skynet/skynet.log /opt/var/log/skynet-0.log /tmp/syslog.log; do
                [ -f "$slog" ] && SKY_HITS="${SKY_HITS}$(grep -i "BLOCKED" "$slog" | grep -F "$DIP" | tail -n 15)
"
            done
            SKY_CLEAN=$(printf '%s' "$SKY_HITS" | grep -v '^$')
            if [ -n "$SKY_CLEAN" ]; then
                printf '%s\n' "$SKY_CLEAN"
                echo ""
                echo "--- How to Read This ---"
                echo "-> INBOUND: External IP blocked trying to reach $DIP."
                echo "-> OUTBOUND: $DIP blocked from reaching a known malicious/banned IP (DST= / DPT=)."
            else
                echo "No Skynet firewall blocks found for $DIP."
                echo ""
                echo "--- How to Read This ---"
                echo "-> Clean status: $DIP has no blocked inbound attacks or outbound connections to banned IPs."
            fi
            ;;
        unbound)
            echo "--- Unbound Cache & Stats ---"
            UB_RAW=$(unbound-control stats_noreset 2>/dev/null)
            if [ -n "$UB_RAW" ]; then
                printf '%s\n' "$UB_RAW" | grep -E "total\.num\.queries|total\.num\.cachehits|total\.num\.expired|total\.requestlist\.avg"
                UB_Q=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.num\.queries=/{print $2}')
                UB_H=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.num\.cachehits=/{print $2}')
                UB_AVG=$(printf '%s\n' "$UB_RAW" | awk -F= '/^total\.requestlist\.avg=/{print $2}')
                echo ""
                echo "--- How to Read This ---"
                if [ "${UB_Q:-0}" -gt 0 ] 2>/dev/null; then
                    HIT_PCT=$((UB_H * 100 / UB_Q))
                    echo "-> Cache Hit Rate: ${HIT_PCT}% (${UB_H}/${UB_Q} served instantly from local RAM; >40% is strong)."
                fi
                echo "-> Avg Queue Depth: ${UB_AVG:-0} (<2.0 means zero DNS congestion; expired = prefetched/refreshed records)."
            else
                echo "Unbound stats unavailable"
            fi
            echo ""
            echo "--- Active Conntrack Flows ($DIP) ---"
            FLOWS=$(grep -F "src=${DIP} " /proc/net/nf_conntrack 2>/dev/null | head -n 15)
            if [ -n "$FLOWS" ]; then
                printf '%s\n' "$FLOWS"
                FCNT=$(grep -c -F "src=${DIP} " /proc/net/nf_conntrack 2>/dev/null)
                echo "-> Showing up to 15 of ${FCNT} active sessions (ESTABLISHED = live stream/socket; TIME_WAIT = recently closed)."
            else
                echo "No active outbound conntrack sessions for $DIP."
            fi
            ;;
        ping)
            POUT=$(ping -c 4 -W 1 "$DIP" 2>&1)
            printf '%s\n' "$POUT"
            echo ""
            echo "--- How to Read This ---"
            LOSS=$(printf '%s\n' "$POUT" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p')
            AVG_MS=$(printf '%s\n' "$POUT" | awk -F'/' '/round-trip|rtt/{print $5}')
            if [ "${LOSS:-100}" -eq 100 ] 2>/dev/null; then
                echo "-> Unreachable (100% loss): Device is asleep, powered off, or blocking ICMP ping (common on Windows/iOS)."
            elif [ "${LOSS:-0}" -gt 0 ] 2>/dev/null; then
                echo "-> Intermittent (${LOSS}% loss, avg ${AVG_MS} ms): Wi-Fi retries or weak signal causing dropped packets."
            else
                echo "-> Healthy (0% loss, avg ${AVG_MS} ms): <10 ms = ideal LAN/Wi-Fi; >50 ms = Wi-Fi power-save sleep or congestion."
            fi
            ;;
            *)
                echo "Unknown diagnostic action: $ACT"
                ;;
        esac
    } > "${DIAG_OUT}.tmp" && mv -f "${DIAG_OUT}.tmp" "$DIAG_OUT"

    case "$ACT" in
        settag)
            NEW_TAG=$(echo "$RTR" | tr "~" " " | tr -cd 'A-Za-z0-9 &/_-')
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            echo "Updated device type label for ${MAC}."
            ;;
        block|blockwan|blocklan|blockwifi|setcat|settag) collect_all ;;
        unblock) unblock_wl_radios "$MAC"; collect_all ;;
    esac
}

case "$1" in
    mount) mount_webui ;;
    reapply_blocks) [ -s "$BLOCK_DB" ] && while IFS="|" read -r m n ip r i s b md; do [ -n "$m" ] && block_mac_wl "$r" "$i" "$m" "$ip" "${md:-LAN & WAN}" >/dev/null 2>&1; done < "$BLOCK_DB" ;;
    refresh) collect_all ;;
    diag) run_diag "$2" ;;
    version) echo "$VERSION" ;;
    amtmupdate)
        TMP_U="/tmp/cc_update_$$"
        mkdir -p "$TMP_U"
        OK=1
        for f in command-center.sh command-center.asp cc-health.sh node-manager.sh save_tag.sh run_node_cmd.sh; do
            if ! curl -fsSL --retry 2 "${GITHUB_RAW}/${f}" -o "${TMP_U}/${f}"; then
                OK=0; break
            fi
        done
        if [ "$OK" -eq 1 ] && sh -n "${TMP_U}/command-center.sh" && sh -n "${TMP_U}/cc-health.sh" && sh -n "${TMP_U}/node-manager.sh"; then
            cp -f "${TMP_U}/"* "$ADDON_DIR/"
            chmod +x "$ADDON_DIR/"*.sh
            mount_webui
            rm -rf "$TMP_U"
            echo "✔ ccMerlin ${VERSION} amtmupdate complete"
            exit 0
        else
            rm -rf "$TMP_U"
            echo "✖ ccMerlin amtmupdate failed"
            exit 1
        fi
        ;;
    uninstall)
        resolve_webui_page
        rm -f "/www/user/$WEBUI_PAGE" "/www/user/${WEBUI_PAGE%.asp}.title" /www/user/command_center_* /www/user/cc_health_data.json /www/user/cc_scripts_cache.json /www/user/cc_script_io.json /tmp/cc_* /opt/bin/cc
        if [ -f /tmp/menuTree.js ]; then
            umount /www/require/modules/menuTree.js 2>/dev/null
            sed -i '/tabName: *"ccMerlin"/d' /tmp/menuTree.js
            mount -o bind /tmp/menuTree.js /www/require/modules/menuTree.js 2>/dev/null
        fi
        cru d ccMerlin 2>/dev/null
        cru d ccMerlin_telemetry 2>/dev/null
        cru d ccMerlin_health 2>/dev/null
        sed -i '/command-center/d' /jffs/scripts/service-event /jffs/scripts/services-start /jffs/scripts/firewall-start 2>/dev/null
        iptables -D FORWARD -j CC_BLOCK 2>/dev/null; iptables -F CC_BLOCK 2>/dev/null; iptables -X CC_BLOCK 2>/dev/null
        ip6tables -D FORWARD -j CC_BLOCK 2>/dev/null; ip6tables -F CC_BLOCK 2>/dev/null; ip6tables -X CC_BLOCK 2>/dev/null
        if [ -n "$SAT_IPS" ] && [ -f "/jffs/configs/id_dropbear_cc" ]; then
            for _sip in $SAT_IPS; do
                HOME=/tmp/home/root dbclient -i "/jffs/configs/id_dropbear_cc" -y -p "$SAT_PORT" "${SAT_USER:+$SAT_USER@}${_sip}" 'c=$(nvram get sshd_authkeys | grep -v " ccMerlin$"); nvram set sshd_authkeys="$c" && nvram commit && service restart_sshd' >/dev/null 2>&1
            done
        fi
        if nvram get sshd_authkeys 2>/dev/null | grep -q " ccMerlin$"; then
            CLEAN_KEYS=$(nvram get sshd_authkeys | grep -v " ccMerlin$")
            nvram set sshd_authkeys="$CLEAN_KEYS" && nvram commit
        fi
        rm -f /jffs/configs/id_dropbear_cc
        rm -rf /jffs/addons/command-center
        echo "✔ ccMerlin completely removed (WebUI, cron jobs, hooks, firewall chains, SSH keys & addon directory)."
        exit 0
        ;;
    nodes) /jffs/addons/command-center/node-manager.sh ;;
  ""|menu)
    while true; do
      printf '\033[2J\033[H'
      resolve_webui_page
      PRI_M=$(nvram get odmpid 2>/dev/null); [ -z "$PRI_M" ] && PRI_M=$(nvram get productid 2>/dev/null)
      PRI_I=$(nvram get lan_ipaddr 2>/dev/null)
      . /jffs/addons/command-center/cc.conf 2>/dev/null
      SAT_LBL="${SAT_IPS:-Single-Router Mode}"
      printf '\033[1;36m========================================================\033[0m\n'
      printf '  \033[1;37mccMerlin - Router Command Center (%s)\033[0m\n' "$VERSION"
      printf '\033[1;36m========================================================\033[0m\n'
      printf '  Primary   : \033[1;32m%s (%s)\033[0m\n' "${PRI_M:-Router}" "${PRI_I:-192.168.50.1}"
      printf '  Nodes/APs : \033[1;32m%s\033[0m\n' "$SAT_LBL"
      printf '  WebUI     : \033[1;34mhttp://%s/%s\033[0m\n' "${PRI_I:-192.168.50.1}" "$WEBUI_PAGE"
      printf '\033[0;36m--------------------------------------------------------\033[0m\n'
      printf '  \033[1;32m1)\033[0m Manage Nodes & Access Points (SSH Keys)\n'
      printf '  \033[1;32m2)\033[0m Refresh Client Telemetry & Health Now\n'
      printf '  \033[1;32m3)\033[0m Mount / Re-Bind WebUI Tab\n'
      printf '\033[0;36m--------------------------------------------------------\033[0m\n'
      printf '  \033[1;33mu)\033[0m Check / Install GitHub Update\n'
      printf '  \033[1;31mz)\033[0m Uninstall ccMerlin\n'
      printf '  \033[1;36me)\033[0m Exit\n'
      printf '\033[1;36m========================================================\033[0m\n'
      printf 'Select [1-3, u, z, e]: '; read -r MC
      case "$MC" in
        1) /jffs/addons/command-center/node-manager.sh ;;
        2) echo ""; echo "Refreshing telemetry & health..."; collect_all && /jffs/addons/command-center/cc-health.sh refresh && echo "[OK] Telemetry & health refreshed."; printf "\nPress Enter to continue..."; read -r _ ;;
        3) echo ""; echo "Re-mounting WebUI tab..."; mount_webui && echo "[OK] WebUI mounted at http://${PRI_I:-192.168.50.1}/${WEBUI_PAGE}"; printf "\nPress Enter to continue..."; read -r _ ;;
        u|U) echo ""; echo "Checking GitHub for ccMerlin updates..."; RES=$("$0" amtmupdate 2>&1); echo "${RES:-[OK] ccMerlin v${VERSION} is up to date.}"; printf "\nPress Enter to continue..."; read -r _ ;;
        z|Z) echo ""; printf "Completely uninstall ccMerlin? [y/N]: "; read -r UC; [ "$UC" = "y" ] || [ "$UC" = "Y" ] && "$0" uninstall ;;
        e|E) printf '\033[2J\033[H'; break ;;
      esac
    done
    ;;
    service_event|event)
        RAW_EV="$3"; [ -z "$RAW_EV" ] && RAW_EV="$2"
        EV=$(echo "$RAW_EV" | sed 's/^start_//')
        case "$EV" in
            command_center_refresh) collect_all ;;
            command_center_uninstall) "$0" uninstall ;;
            command_center_diag_*) run_diag "${EV#command_center_diag_}" ;;
        cc_t0_*) echo "${EV#cc_t0_}" > /tmp/cc_tag_mac; : > /tmp/cc_tag_hex ;;
        cc_t1_*) printf "%s" "${EV#cc_t1_}" >> /tmp/cc_tag_hex ;;
        cc_t2_*) /jffs/addons/command-center/save_tag.sh ;;
        cc_n0_*) : > /tmp/cc_node_hex ;;
        cc_n1_*) printf "%s" "${EV#cc_n1_}" >> /tmp/cc_node_hex ;;
        cc_n2_*) /jffs/addons/command-center/run_node_cmd.sh ;;
cc_d_ctag_*) H="${EV#cc_d_ctag_}"; T=$(echo "$H"|sed 's/../\x&/g'|xargs -0 printf "%b" 2>/dev/null|tr -cd 'A-Za-z0-9 &/_-'); touch "$CUSTOM_TAG_DB"; [ -n "$T" ] && ! grep -Fxq "$T" "$CUSTOM_TAG_DB" && echo "$T" >> "$CUSTOM_TAG_DB"; collect_all ;;
cc_d_deltag_*) H="${EV#cc_d_deltag_}"; T=$(echo "$H"|sed 's/../\x&/g'|xargs -0 printf "%b" 2>/dev/null|tr -cd 'A-Za-z0-9 &/_-'); touch "$CUSTOM_TAG_DB"; grep -Fxv "$T" "$CUSTOM_TAG_DB" > "${CUSTOM_TAG_DB}.tmp" || true && mv -f "${CUSTOM_TAG_DB}.tmp" "$CUSTOM_TAG_DB"; collect_all ;;
        cc_d_tag_*)
            REST="${EV#cc_d_tag_}"
            CMAC=$(echo "$REST" | cut -d'_' -f1)
            HEX=$(echo "$REST" | cut -d'_' -f2)
            MAC=$(echo "$CMAC" | sed 's/../&:/g; s/:$//' | tr 'a-z' 'A-Z')
            NEW_TAG=$(echo "$HEX" | sed 's/../\\x&/g' | xargs -0 printf "%b" 2>/dev/null | tr -cd 'A-Za-z0-9 &/_-')
            touch "$TAG_DB"
            awk -F'|' -v m="$MAC" 'toupper($1)!=toupper(m) && NF>0' "$TAG_DB" > "${TAG_DB}.tmp"
            [ -n "$NEW_TAG" ] && [ "$NEW_TAG" != "AUTO" ] && echo "${MAC}|${NEW_TAG}" >> "${TAG_DB}.tmp"
            mv -f "${TAG_DB}.tmp" "$TAG_DB"
touch "$CUSTOM_TAG_DB"; case "$NEW_TAG" in ""|AUTO|NONE|"TV & Streaming"|"Smart Speaker"|"Smart Display"|"Smart Switch / Plug"|"Smart Bulb"|"Security Camera"|"Robot Vacuum"|"Thermostat"|"Printer"|"Game Console"|"NAS / Server"|"Smart Watch"|"Router / AP"|"Computer / Laptop"|"Phone / Tablet"|"General Device") ;; *) grep -Fxq "$NEW_TAG" "$CUSTOM_TAG_DB" || echo "$NEW_TAG" >> "$CUSTOM_TAG_DB" ;; esac
            collect_all
            ;;
            cc_d_*) run_diag "${EV#cc_d_}" ;;
        esac
        ;;
    *) mount_webui; collect_all ;;
esac
