#!/bin/sh
ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
CONF_FILE="$ADDON_DIR/cc.conf"
STATUS_JSON="/www/user/cc_ipv6_dns.json"
POSTCONF="/jffs/scripts/dnsmasq.postconf"
UNBOUND_CONF="/opt/var/lib/unbound/unbound.conf"
UNBOUND_POST="/jffs/addons/unbound/unbound.postconf"
[ -f "$CONF_FILE" ] && . "$CONF_FILE"
MOD_IPV6_DNS="${MOD_IPV6_DNS:-0}"

json_esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

ensure_hook() {
  if [ "$MOD_IPV6_DNS" = "1" ]; then
    [ -f "$POSTCONF" ] || printf '#!/bin/sh\n' > "$POSTCONF"
    chmod 755 "$POSTCONF"
    if ! grep -q "cc-ipv6_dns.sh" "$POSTCONF"; then
      [ -s "$POSTCONF" ] && [ -n "$(tail -c 1 "$POSTCONF")" ] && printf '\n' >> "$POSTCONF"
      printf '# [ccMerlin] Sync IPv6 DNS settings with WAN IPv6 state\n%s postconf "$1"\n' "$ADDON_DIR/cc-ipv6_dns.sh" >> "$POSTCONF"
    fi
  elif [ -f "$POSTCONF" ] && grep -q "cc-ipv6_dns.sh" "$POSTCONF"; then
    awk '/^# \[ccMerlin\] /{h=$0;if(getline n>0){if(n~/cc-ipv6_dns\.sh/)next;print h;print n;next}} /cc-ipv6_dns\.sh/{next} {print}' "$POSTCONF" > "${POSTCONF}.tmp" && cat "${POSTCONF}.tmp" > "$POSTCONF" && rm -f "${POSTCONF}.tmp"
  fi
}

sync_dns() {
  CFG="$1"; MODE="${2:-apply}"
  V6=$(nvram get ipv6_service 2>/dev/null); [ -z "$V6" ] && V6="disabled"
  DM_OK=$([ -f /etc/dnsmasq.conf ] && echo "Detected (Idle)" || echo "Missing")
  UB_OK=$([ -f "$UNBOUND_CONF" ] && echo "Installed (Idle)" || echo "Not Installed")
  HK_STR="Not Hooked"; ERR_MSG=""; HEALED=0
  if [ "$MODE" = "apply" ] && [ "$MOD_IPV6_DNS" = "1" ]; then
    if [ "$V6" = "disabled" ] && [ -n "$CFG" ] && [ -f "$CFG" ]; then
      grep -q "^filter-AAAA$" "$CFG" || echo "filter-AAAA" >> "$CFG"
      grep -q "^local=/ip6.arpa/$" "$CFG" || echo "local=/ip6.arpa/" >> "$CFG"
    fi
    if [ ! -x "$POSTCONF" ] || ! grep -q "cc-ipv6_dns.sh" "$POSTCONF"; then
      HK_STR="Missing / Not Executable"; ERR_MSG="dnsmasq.postconf hook missing"
    elif [ -f "$UNBOUND_CONF" ] && ! grep -q "unbound.postconf" "$POSTCONF"; then
      HK_STR="Partial (unbound.postconf missing)"; ERR_MSG="unbound.postconf missing from dnsmasq.postconf"
    else
      HK_STR=$([ -f "$UNBOUND_CONF" ] && echo "dnsmasq.postconf + unbound.postconf OK" || echo "dnsmasq.postconf OK")
    fi
    if [ -f /etc/dnsmasq.conf ]; then
      if [ "$V6" = "disabled" ]; then
        if grep -q "^filter-AAAA$" /etc/dnsmasq.conf && grep -q "^local=/ip6.arpa/$" /etc/dnsmasq.conf; then DM_OK="In Sync (filter-AAAA + ip6.arpa)"; else DM_OK="Out of Sync"; [ -z "$ERR_MSG" ] && ERR_MSG="dnsmasq missing filter-AAAA"; fi
      else
        if ! grep -q "^filter-AAAA$" /etc/dnsmasq.conf; then DM_OK="In Sync (IPv6 Allowed)"; else DM_OK="Out of Sync"; [ -z "$ERR_MSG" ] && ERR_MSG="filter-AAAA still active"; fi
      fi
    fi
    if [ -f "$UNBOUND_CONF" ]; then
      CHG=0
      if [ "$V6" = "disabled" ]; then
        grep -q "^do-ip6: yes" "$UNBOUND_CONF" && sed -i 's/^do-ip6: yes/do-ip6: no/' "$UNBOUND_CONF" && CHG=1
        grep -q "^#private-address: ::/0" "$UNBOUND_CONF" && sed -i 's/^#private-address: ::\/0/private-address: ::\/0/' "$UNBOUND_CONF" && CHG=1
      else
        grep -q "^do-ip6: no" "$UNBOUND_CONF" && sed -i 's/^do-ip6: no/do-ip6: yes/' "$UNBOUND_CONF" && CHG=1
        grep -q "^private-address: ::/0" "$UNBOUND_CONF" && sed -i 's/^private-address: ::\/0/#private-address: ::\/0/' "$UNBOUND_CONF" && CHG=1
      fi
      if ! unbound-checkconf "$UNBOUND_CONF" >/dev/null 2>&1; then
        UB_OK="Error (unbound-checkconf failed)"; ERR_MSG="unbound-checkconf syntax error"
        logger -t "ccMerlin_ipv6_dns" "ERROR: unbound-checkconf failed; reload aborted."
      elif [ "$CHG" -eq 1 ]; then
        unbound-control reload >/dev/null 2>&1; HEALED=1; UB_OK="Auto-Healed & Reloaded"
        logger -t "ccMerlin_ipv6_dns" "Synced Unbound for ipv6_service=$V6 and reloaded."
      else
        UB_OK="In Sync (do-ip6: $([ "$V6" = "disabled" ] && echo no || echo yes))"
      fi
    fi
  elif [ "$MODE" = "disable" ] && [ -f "$UNBOUND_CONF" ]; then
    CHG=0
    grep -q "^do-ip6: no" "$UNBOUND_CONF" && sed -i 's/^do-ip6: no/do-ip6: yes/' "$UNBOUND_CONF" && CHG=1
    grep -q "^private-address: ::/0" "$UNBOUND_CONF" && sed -i 's/^private-address: ::\/0/#private-address: ::\/0/' "$UNBOUND_CONF" && CHG=1
    [ "$CHG" -eq 1 ] && unbound-checkconf "$UNBOUND_CONF" >/dev/null 2>&1 && unbound-control reload >/dev/null 2>&1
  fi
  HLTH="Disabled"
  if [ "$MOD_IPV6_DNS" = "1" ]; then
    if [ -n "$ERR_MSG" ]; then HLTH="Error ($ERR_MSG)"
    elif [ "$HEALED" -eq 1 ]; then HLTH="Healthy (Auto-Healed Drift)"
    else HLTH="Healthy (All Hooks & Configs In Sync)"; fi
  fi
  UPD=$(date '+%b %d, %Y %I:%M:%S %p')
  printf '{"enabled":%s,"ipv6_service":"%s","hooks":"%s","dnsmasq":"%s","unbound":"%s","health":"%s","updated":"%s"}\n' \
    "$([ "$MOD_IPV6_DNS" = "1" ] && echo true || echo false)" "$(json_esc "$V6")" \
    "$(json_esc "$HK_STR")" "$(json_esc "$DM_OK")" \
    "$(json_esc "$UB_OK")" "$(json_esc "$HLTH")" "$(json_esc "$UPD")" > "${STATUS_JSON}.tmp.$$"
  mv -f "${STATUS_JSON}.tmp.$$" "$STATUS_JSON" && chmod 644 "$STATUS_JSON"
}

case "$1" in
  postconf) [ "$MOD_IPV6_DNS" = "1" ] && sync_dns "$2" "apply" ;;
  toggle)
    NXT="$2"; [ "$NXT" != "1" ] && NXT="0"
    touch "$CONF_FILE"; sed -i '/^MOD_IPV6_DNS=/d' "$CONF_FILE"; printf 'MOD_IPV6_DNS="%s"\n' "$NXT" >> "$CONF_FILE"
    MOD_IPV6_DNS="$NXT"; ensure_hook
    if [ "$NXT" = "1" ]; then service restart_dnsmasq >/dev/null 2>&1; sleep 1; sync_dns "" "apply"
    else sync_dns "" "disable"; service restart_dnsmasq >/dev/null 2>&1; fi ;;
  *)
    ensure_hook
    if [ "$MOD_IPV6_DNS" = "1" ] && [ -f /etc/dnsmasq.conf ]; then
      _V6=$(nvram get ipv6_service 2>/dev/null); [ -z "$_V6" ] && _V6="disabled"
      if { [ "$_V6" = "disabled" ] && ! grep -q "^filter-AAAA$" /etc/dnsmasq.conf; } || { [ "$_V6" != "disabled" ] && grep -q "^filter-AAAA$" /etc/dnsmasq.conf; }; then
        service restart_dnsmasq >/dev/null 2>&1; sleep 1
      fi
    fi
    sync_dns "" "apply" ;;
esac
