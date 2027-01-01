# ccMerlin — Single/Multi-Node Command Center — Telemetry, Health, Security & Scripts (`v1.3.1`)

> **Disclaimer & Backup Notice:** ccMerlin is an independent community addon provided **"AS IS"** without warranty of any kind. It is not affiliated with or endorsed by ASUS or Eric Sauvageau (RMerl). Use at your own risk, and always save a current **JFFS & NVRAM backup** (*Administration -> Restore/Save/Upload Setting* or **BACKUPMON**) before installing or updating third-party router scripts.
>
> **Development Disclosure:** In the interest of full transparency, this addon was developed entirely using an LLM (AI), with all features designed, iteratively tested, and verified on my own live hardware (ASUS GT-AXE16000 + ZenWiFi ET8 on Asuswrt-Merlin 3006.102.10). I actively use this daily, I am committed to supporting it and fixing any bugs or conflicts that come up.

Unified WebUI (*Addons -> ccMerlin*) and SSH CLI (`ccmerlin` / `rcc`) dashboard for **Asuswrt-Merlin** (`388.x` & `3006.102+`) delivering live multi-node Wi-Fi/LAN client telemetry, granular per-device access blocking, VPN-to-LAN Wake-on-LAN relay, multi-profile Pushover & HTML Email health alerting, Self-Service LAN/VPN User Portal, Guest/IoT Admin & SSH lockdown, dual-stack NTP relay, IPv6 DNS sync, dynamic Time Scheduling session flushing, and zero-PII diagnostics.

---

## Addon Isolation & Third-Party Compatibility

* **Isolated Namespace & Clean Hooks:** `ccMerlin` resides entirely in `/jffs/addons/command-center`, wraps its lines in `/jffs/scripts/*` with `# [ccMerlin]` markers, and never overwrites, disables, or interferes with other installed addons.
* **Read-Only Status & Opt-In Integrations:** The Health dashboard only inspects version and process status for existing addons (`Diversion`, `Skynet`, `Unbound`, `spdMerlin`, `connmon`, `vnStat`, `BACKUPMON`, `uiScribe`). Integrations such as `amtm` Mail digests, one-time Pushover key import, and IPv6 DNS Sync (`dnsmasq.postconf`) remain completely disabled unless explicitly enabled by the user.

## Acknowledgments

* Thanks to **Eric Sauvageau (RMerl)** for Asuswrt-Merlin, **thelonelycoder** for `amtm`, and **aterias** (Arteria / WiFiInsight) for inspiration around the native `sshd_authkeys` Dropbear node key-authorization workflow.

## Requirements

* ASUS router running **Asuswrt-Merlin** (`388.x` or `3006.102+`) with **JFFS custom scripts and configs** enabled (*Administration -> System*).
* **Entware** (`socat` recommended for VPN Wake-on-LAN, NTP Relay & User Portal: `opkg install socat`).

---

## Installation & Documentation

Run in an SSH terminal on your primary router:

```sh
curl -fsSL https://raw.githubusercontent.com/WARPXI/ccMerlin/main/install.sh -o /tmp/install_cc.sh && sh /tmp/install_cc.sh && rm -f /tmp/install_cc.sh
```

* **Open WebUI:** Refresh your router WebUI and open **Addons -> ccMerlin**.
* **Complete Control & Module Guide:** Browse the **[ccMerlin Wiki]([https://github.com](https://github.com/WARPXI/ccMerlin/wiki
))** for a section-by-section breakdown of every tab, button, checkbox, and toggle.

---

## CLI Menu, Updates & Uninstall

Open the SSH CLI menu anytime by running:

```sh
ccmerlin
# or:
rcc
```
*(or `/jffs/addons/command-center/command-center.sh`)*

* **Update from GitHub:** Run `ccmerlin` -> **u** (or click **Settings -> Check for Update** in the WebUI).
* **Uninstall (Zero-Trace):** Run `ccmerlin` -> **z**, or click **Settings -> Uninstall ccMerlin** in the WebUI.

---

## What's New in `v1.3.1`

* **Fixed Scripts/Configs Viewer & Editor Cache on BusyBox Builds (`cc-health.sh`):** Replaced standalone `base64` calls in `build_scripts_cache()` with `cc_b64_encode` (using native `/usr/sbin/openssl` Base64 encoding when standalone `base64` is absent) so file contents always populate, and updated `/www/user/cc_scripts_cache.json` permissions to `0644` so `httpd` does not return `HTTP 403 Forbidden` to the authenticated WebUI.
* **Fixed Legacy `v1.2.x` `service-event` Migration & Added `sh -n` Hook Validation (`command-center.sh`, `install.sh`):** Automatically strips orphaned unclosed `case "$2" in` pattern headers left behind when upgrading from legacy `command-center` `v1.2.x` installations while preserving third-party hooks, and validates `/jffs/scripts/service-event` with `sh -n` before writing.
* **Prevented Script Editor Drawer Flashing During Rescans (`cc-ui_plugins.js`):** Deferred table re-renders while the inline script/config/log drawer is open during a rescan and refreshed row metadata cleanly upon closing.

---

## What's New in `v1.3.0`

### New Features, Redesigns & Hardening
* **Modular Core Feature Tabs (`MOD_HEALTH_TAB`, `MOD_DEVICES_TAB`):** Extended the Modules Manager so **Health & Hardware Telemetry** and **Wi-Fi & LAN Devices** can be toggled on or off independently from the WebUI (**Modules**) or SSH CLI (`ccmerlin -> 4`), pausing background polling when disabled while preserving saved settings, paired with detailed two-row module cards, live status pills, and unified **Open Tab ->** buttons.
* **Redesigned Zero-Interface Admin Lock (`cc-admin_lock.sh`):** Replaced manual bridge and AP interface selection with automatic multi-network protection across the Primary Router and all Managed Nodes, dynamically discovering custom non-stock WebUI (`http_lanport`, `https_lanport`) and SSH (`sshd_port`) ports across LAN, Wi-Fi, Guest, and VLAN interfaces, combining a Layer-2/Layer-3 **Trusted Admin MAC Whitelist** with an independent **VPN Tunnel Peer Blacklist**, smart local-vs-VPN lockout prevention, and `flock 9` rule serialization.
* **Separated Wake-on-LAN Routing & Passive Power-On Baseline (`cc-vpn_wol.sh`):** Added independent **Pushover** and **Email** dropdowns per device for both Wake-on-LAN results and manual PC power-on monitoring, a 180-second boot grace window so already-online PCs don't trigger false alerts on router reboot, and single-instance `cc_wol_loop` watchdog lifecycle gating.
* **Hardened User Portal & Unified Health Delivery (`cc-portal.sh`, `cc-email.sh`):** Upgraded portal password hashing to 1,000-round salted iterative SHA-256 (`sha256iter$1000$`) with automatic legacy migration, `HttpOnly; SameSite=Strict` cookies, per-session CSRF checks, atomic IP lockout counters, `flock 9` startup serialization, and consolidated Email & Pushover health summary/alert scheduling.
* **Transactional Installer, Smart Updates & Force Reinstall (`install.sh`, `command-center.sh`):** Added staging-verified transactional installation, strict 1-to-1 `SHA256SUMS` manifest verification (with `/usr/sbin/openssl` fallback for routers without Entware), semantic version downgrade protection on standard updates, live-progress **Force Reinstall**, and two-stage settings backup/restore with pre-apply dependency warnings.
* **Self-Healing Multi-Node CLI & WebUI Polish (`node-manager.sh`, `cc-modules.js`):** Added **Option 5 (`Repair / Refresh Node SSH Key`)** and automatic failed-node repair prompts stripping duplicate keys on nodes, cross-terminal backspace & `stty` password prompt handling, non-blocking in-place `menuTree.js` mounting alongside `amtm` addons, clean `DEVONLY` block stripping when Dev Mode is off, and standardized 2-second live save/apply progress modals.

---

## What's New in `v1.2.1`

* **Cold-Boot WebUI Tab Persistence:** Added a `/jffs/scripts/post-mount` hook and fixed the cold-boot settle check in `command-center.sh` so `ccMerlin` always re-binds cleanly in *Addons -> ccMerlin* after USB addons finish mounting on reboot.
* **HTML Email RFC Base64 MIME Encoding:** Added `cc_b64_mime()` using native `/usr/sbin/openssl enc -base64` line wrapping in `cc-lib.sh` and clean `\n` MIME headers in `cc-email.sh` so SMTP servers never drop long HTML report payloads.
* **Cold-Boot Alert Grace Window:** Added a 120-second boot grace window to scheduled alert checks (`cc-email.sh check`) so router reboots don't fire false startup alerts while services are still initializing, plus newline formatting before `• Cause:` in Pushover alerts.
* **User Portal `iptables` Compatibility:** Removed the unsupported `-w` lock flag from `cc-portal.sh` for Asuswrt-Merlin `iptables v1.4.15`.

---

## What's New in `v1.2.0`

### New Modules & Features
* **Modular Tab & Daemon Architecture (`cc-modules.js`, `cc-tab_mods.sh`, `cc-cli_mods.sh`):** Enable or disable optional tabs and background daemons independently from the WebUI (**Modules**) or SSH CLI (`ccmerlin -> 4`).
* **Multi-Profile Pushover Notifications (`cc-notify.sh`):** Admin & secondary family profiles with per-profile API tokens, Wake-on-LAN result alerts (`SUCCESS` / `FAILED` / `Already On`), manual PC Power-On monitoring, Time Scheduling bypass & time-extension request alerts, and critical router/node health alerts.
* **Self-Service LAN / VPN User Portal (`cc-portal.sh`, `cc-portal-render.sh`, `cc-portal-ui.js`):** Isolated `socat` micro-listener (`CC_PORTAL` firewall restricted to `br0` & VPN tunnels) allowing non-Admin family members to manage their Pushover key, email, notification toggles, assigned Wake-on-LAN PCs, live Time Scheduling status/time requests, and Guest Wi-Fi QR codes.
* **Scheduled Health Summaries & Critical Threshold Alerts (`cc-email.sh`):** Daily/Weekly HTML Email & Pushover health digests plus per-agent critical threshold alerts across primary router & managed nodes (CPU temp, RAM, `/jffs`, USB health/read-only/Ext4/USB3 downgrade, Mesh/AP node offline, crons/hooks, WoL, NTP, Admin Lock, IPv6 DNS, SSHD, and User Portal) with independent delivery toggles and per-agent cooldowns.
* **Guest / IoT Admin GUI & SSH Lockdown (`cc-admin_lock.sh`):** Layer-2 (`ebtables`) & Layer-3 (`iptables`/`ip6tables`) isolation blocking Guest/IoT VLANs, selected `br0` SSIDs, standalone AP SSIDs (with automatic Flow Cache management), and untrusted MACs from Router & Node Admin WebUI/SSH while keeping local LAN cross-talk open.
* **Dynamic Time Scheduling & Active Session Flusher (`cc-timesched.sh`):** Immediately severs established IPv4/IPv6 `conntrack` & hardware-accelerated flows when a Parental Controls block window starts, with live bypass detection, temporary `+15m` to `+2h` time grants, and 12-hour/24-hour display toggle.
* **Guest / IoT Dual-Stack NTP Relay (`cc-ntp.sh`) & IPv6 DNS Sync (`cc-ipv6_dns.sh`):** Local IPv4/IPv6 `UDP:123` `socat` time relays on isolated bridges and automatic `dnsmasq`/Unbound alignment with WAN IPv6 state.
* **Wi-Fi Stability & 24h Flap Tracking (`cc-stability.sh`, `cc-ui_plugins.js`):** Tracks 24-hour connection drops and deauth/disassoc events per device with customizable Green/Amber/Red thresholds, 24 built-in dark WebUI themes, and collapsible sections.
* **Settings Backup & Restore:** One-click `.tar.gz` export & restore for all configs, profiles, device labels, and WoL targets with pre-restore node SSH verification.

### Security Hardening & Bug Fixes in `v1.2.0`
* **Portal & Credential Hardening:** Migrated portal passwords to salted SHA-256 hashes, enforced per-session CSRF tokens and atomic brute-force lockout counters, added `max-children=16` connection caps to `socat` listeners, and scrubbed all API tokens/User Keys/SSH keys from `/www/user/*.json` and downloadable backups.
* **Boot & Hook Reliability:** Eliminated cold-boot recursive mount loops, deduplicated `service-event` / `firewall-start` / `services-start` hooks across installs and updates, and enforced `CC_PORTAL` firewall rules across firewall reloads.
* **Zero-Trace Uninstall & Installer Polish:** Verified complete removal across both primary router and managed nodes via WebUI and CLI (`ccmerlin -> z`) without disturbing other `amtm` scripts, plus added live download/setup progress bars and SHA-256 manifest verification.

---

## What's New in `v1.1.0`

### New Features
* **VPN-to-LAN Wake-on-LAN Relay & Watchdog (`cc-vpn_wol.sh`):** Multi-interface `socat` `UDP:9` listeners across `br0` and active **WireGuard** / **OpenVPN** tunnel interfaces, configurable watchdog (`5s`–`120s`), whitelist-only wake protection, drag-and-drop ordering, **Wake All**, configurable live **Device Status Polling Rate**, persistent **Last Woken** status, and live wake history log.
* **Offline & Historical Device Cleanup (`cc-historic_devices.sh`):** Duplicate & replaced device detection, randomized MAC & ghost detection, non-destructive **Hide / Unhide**, and single/bulk **Remove** scrubbing ASUS NVRAM nicknames (`custom_clientlist`) and Network Map cache (`/jffs/nmp_cl_json.js`).
* **Privacy-Sanitized Diagnostic Debug Report:** One-click zero-PII report in **Settings** scrubbing all IPs, MACs, IPv6 addresses, hostnames, VPN peer names, and device names.
* **Scripts & Health Upgrades (`cc-health.sh`):** Dedicated **Config Files** table & inline editor with plain-English descriptions, instantaneous **Delete Backup** & **Restore Backup**, and dynamic Wi-Fi 6 / 6E radio temperature & band labeling.
* **Wired Link Speed Filters & Permanent Manual Overrides:** Added **Wired Link Speeds** filter pills (`10 Mbps`–`10 Gbps`) and per-device manual link-rate overrides (`Link Speed...`).
