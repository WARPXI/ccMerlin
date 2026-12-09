# ccMerlin — Router Command Center for Asuswrt-Merlin (`v1.1.1`)

> **Disclaimer & Backup Notice:** `ccMerlin` is an independent community addon provided **"AS IS"** without warranty of any kind. It is not affiliated with or endorsed by ASUS or Eric Sauvageau (RMerl). Use at your own risk, and always save a current **JFFS & NVRAM backup** (*Administration -> Restore/Save/Upload Setting* or **BACKUPMON**) before installing or updating third-party router scripts.
>
> Development Disclosure: In the interest of full transparency, this addon was developed with heavy assistance from an LLM (AI), with all features designed, iteratively tested, and verified on my own live hardware (ASUS GT-AXE16000 + ZenWiFi ET8 on Asuswrt-Merlin 3006.102.9). I actively use this daily, I am committed to supporting it and fixing any bugs or conflicts that come up.

Unified WebUI (`Addons -> ccMerlin`) and SSH CLI (`ccmerlin` / `rcc`) dashboard for **Asuswrt-Merlin** (`388.x` & `3006.102+`) delivering live multi-node Wi-Fi/LAN client telemetry, granular per-device access blocking, VPN-to-LAN Wake-on-LAN relay, historical device cache cleanup, inline script/config editing with syntax protection, and zero-PII diagnostics.

---

## What's New in `v1.1.1` (Hotfix)

### Fixes & Reliability
* **Public WebUI Mount (`DEVONLY` Block Stripping):** Fixed `mount_webui()` and HTML `<div>` depth alignment so non-`.devmode` installs cleanly strip both the `Dev` navigation button and `tabDev` panel without hiding `Wi-Fi & LAN Devices`, `Scripts & Health`, `VPN Wake on LAN`, or `Settings`.
* **Cold-Boot WebUI Tab Ordering:** Added a dynamic 15-second cold-boot delay (`uptime < 75s`) on `command-center.sh mount` so USB/`post-mount` addons finish mounting ahead of `ccMerlin` on router reboot while keeping manual `ccmerlin mount` and updates instantaneous.
* **WoL Watchdog Atomic Start Lock:** Added an atomic `mkdir /tmp/cc_wol_start.lock` guard around `watchdog_start` in `cc-vpn_wol.sh` so simultaneous `mount` and `refresh` calls never double-spawn duplicate `UDP:9` `socat` listeners.
* **Wake History & Back-to-Back Save Reliability:** Renamed the wake history duration column to **Status / Duration** with multi-line wrapping, enabled detached background wake verification for unassigned-IP (`Auto on wake`) targets, and added optimistic merge locking in `command-center.asp` for rapid back-to-back Wake-on-LAN saves.

---

## What's New in `v1.1.0`

### New Features
* **VPN-to-LAN Wake-on-LAN Relay & Watchdog (`cc-vpn_wol.sh`):**
  * Multi-interface `socat` UDP:9 listeners across `br0` and active **WireGuard** / **OpenVPN** tunnel interfaces so remote magic packets wake LAN PCs reliably across Layer-3 VPN tunnels.
  * Configurable background watchdog (`5s`–`120s`) with instant WebUI start/stop controls to automatically recover listeners after VPN, WAN, or firewall restarts.
  * Whitelist-only wake protection, custom two-line **Pick PC / Laptop** selector (with MAC/IP preview and **Hide Known Wi-Fi Devices** toggle), drag-and-drop ordering, **Wake All**, configurable live **Device Status Polling Rate** (`3s`–`30s` or manual on-tab-open with router-aware CPU estimates), persistent **Last Woken** status, and live wake history log.
* **Offline & Historical Device Cleanup (`cc-historic_devices.sh`):**
  * **Duplicate & Replaced Device Detection:** Flags offline MACs sharing a name with an active online device or another cached MAC so retired hardware is easy to spot.
  * **Randomized MAC & Ghost Detection:** Automatically flags locally administered randomized MACs (`2/6/A/E` second hex digit) and unnamed old-cache ghosts with **View** filters (*Standard*, *Duplicates & Replaced Only*, *All Offline Grouped*, *Randomized MACs Only*, *Hidden Only*).
  * **Hide / Unhide vs. Remove:** Non-destructive **Hide / Unhide** plus single or bulk **Remove** that scrubs target MACs from ASUS NVRAM nicknames (`custom_clientlist`), Network Map cache (`/jffs/nmp_cl_json.js`), and `ccMerlin` history while protecting saved Wake-on-LAN targets.
* **Privacy-Sanitized Diagnostic Debug Report:**
  * One-click zero-PII report in **Settings** scrubbing all IPs, MACs, IPv6 addresses, router hostnames, VPN peer names, and device names while summarizing primary + Managed Node/AP health, `amtm` & addon versions, active Merlin hooks, Wi-Fi RSSI distribution, `dnsmasq`/`httpd` responsiveness, and dynamic `socat`/process health.
* **Scripts & Health Upgrades (`cc-health.sh`):**
  * Dedicated **Config Files** table & inline editor with plain-English descriptions for `/jffs/configs/*`, Unbound, Diversion, and addon configs.
  * Instantaneous **Delete Backup** button alongside **Restore Backup** in the inline editor, plus single-file **Download** and **Download All (.txt)** script/config backup bundles.
  * Expanded addon detection (`vnStat`, `BACKUPMON`, `uiScribe`, `wicens`) and dynamic Wi-Fi 6 / 6E radio temperature & band labeling.
* **Wired Link Speed Filters & Permanent Manual Overrides:**
  * Added **Wired Link Speeds** filter pills (`10 Mbps`–`10 Gbps`) and per-device manual link-rate overrides (`Link Speed...` in the device drawer) that persist in `/jffs` and permanently override auto-detection (ideal for devices behind unmanaged switches) until switched back to `Auto-Detect`.

### Fixes & Hardening Since `v1.0.0`
* **Wired LAN Uptime & Port Speed Detection:** Fixed wired Ethernet devices showing `0s` uptime in `v1.0.0` by adding persistent active-session tracking (`cc_wired_seen.db`), paired with physical bridge port link-speed detection (`100 Mbps`–`10 Gbps`) and unmanaged switch detection.
* **CLI Command Migration (`ccmerlin` / `rcc`):** Migrated CLI shortcuts from `cc` to `ccmerlin` and `rcc` to prevent conflicts with Entware/compiler `cc` binaries.
* **Node SSH Timeout Guard:** Added strict SSH connection timeouts and non-interactive `stdin` guards so offline or unreachable Managed Nodes/APs never stall background refreshes.
* **Input & Path Traversal Hardening:** Hardened script editor path validation against `..` traversal and enforced strict hex/character sanitization across all `service-event` handlers.
* **Zero-Trace Uninstall (WebUI & CLI):** Unified WebUI and CLI uninstallation to cleanly stop `ccMerlin` listeners, clear active `ccMerlin` MAC/firewall blocks, remove `ccMerlin` SSH keys from primary and Managed Nodes, clean all hooks/cron/WebUI mounts without disrupting other addons, and remove all addon files.

---

## Core Tabs Overview
* **Wi-Fi & LAN Devices:** Live RSSI, SNR, noise floor, Tx/Rx PHY rates, Tx failure %, wired link speed & session uptime, custom device labels, inline RF airtime/interference diagnostics, Diversion/Skynet/Unbound/Ping tools, and 4-mode blocking (*All Access*, *WAN Only*, *LAN Only*, *Wi-Fi Only*).
* **Scripts & Health:** Primary + Managed Node/AP CPU & radio temperatures, RAM, `/jffs`, USB speed/health checks (with R/W auto-fix), quick service restarts, cron viewer, and inline script/config editor with auto-backup, restore/delete, and `sh -n` syntax protection.
* **VPN Wake on LAN:** Supervised `socat` UDP:9 VPN-to-LAN relay, whitelisted PC wake cards, live polling, and wake verification history.
* **Settings:** Zero-PII Debug Report, Managed Node/AP SSH key manager, Saved Custom Labels, 8 built-in dark theme presets + 18-point live color customizer, Offline & Historical Device Cleanup, and one-click Uninstall.

---

## Requirements
* ASUS router running **Asuswrt-Merlin** (`388.x` or `3006.102+`) with **JFFS custom scripts and configs** enabled (*Administration -> System*).
* **Entware** (`socat` recommended for VPN Wake-on-LAN relay: `opkg install socat`).

---

## Installation

Run in an SSH terminal on your primary router:

```sh
curl -fsSL https://raw.githubusercontent.com/WARPXI/ccMerlin/main/install.sh -o /tmp/install_cc.sh && sh /tmp/install_cc.sh && rm -f /tmp/install_cc.sh
```

Then refresh your router WebUI and open **Addons -> ccMerlin**.

---

## CLI Menu, Updates & Uninstall

Open the SSH CLI menu anytime by running:

```sh
ccmerlin
```
*(or `rcc`, or `/jffs/addons/command-center/command-center.sh`)*

* **Update from GitHub (`v1.0.0` / `v1.1.0` -> `v1.1.1`):** Run `ccmerlin` -> **`u`** (or re-run the install command above; no reboot required).
* **Uninstall (Zero-Trace):** Run `ccmerlin` -> **`z`**, or click **Settings -> Uninstall ccMerlin** in the WebUI.
