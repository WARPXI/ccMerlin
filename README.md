# ccMerlin — Router Command Center for Asuswrt-Merlin

**ccMerlin** is an all-in-one WebUI and CLI command center for **Asuswrt-Merlin** routers, providing real-time Wi-Fi & LAN client telemetry, multi-node/AP diagnostics, granular device blocking, router & USB drive health monitoring, and syntax-guarded script management.

> *Disclaimer: ccMerlin is an independent, community-developed addon for Asuswrt-Merlin and is not affiliated with or endorsed by ASUS or Eric Sauvageau (RMerl).*
>
> > **Development Disclosure:** This addon was developed with heavy assistance from an LLM (AI), with all features designed, iteratively tested, and verified on live hardware (ASUS GT-AXE16000 + ZenWiFi ET8 on Asuswrt-Merlin 3006.102.9). It is actively maintained and supported.

---

## Features

* **Wi-Fi & LAN Device Telemetry:** Live RSSI, SNR, noise floor, TX/RX link rates, packet failure rates, connection uptime, and multi-column sorting across your primary router, AiMesh nodes, and standalone APs.
* **Per-Device Diagnostics:** One-click RF signal & channel airtime breakdown (`chanim_stats`), Wi-Fi kick/re-authenticate, ICMP ping, active `conntrack` & Unbound stats, and Diversion / Skynet log lookups.
* **Granular Access Control:** Block or restore **All Access**, **Wi-Fi Only**, **WAN Only**, or **LAN Only** per device with automatic persistence across firewall reloads and reboots.
* **Custom Device Labels & Categorization:** Auto-detects device types and supports permanent custom device labels plus IoT / Non-IoT toggling.
* **Multi-Node / Standalone AP Support:** Auto-detects AiMesh nodes and SSH-enabled ASUS standalone APs/bridges, manages dedicated Dropbear SSH keys via CLI (`cc`), and displays node health, radio temperatures, and per-band radio restarts.
* **Scripts & Health Dashboard:** Monitors CPU/RAM, JFFS usage, USB drive link speed/read-only health (with one-click R/W remount), installed `amtm` addons, active cron jobs, quick service restarts (`dnsmasq`, `Unbound`, `Syslog-ng`, `Cron`), and a built-in script editor with automatic backups and `sh -n` syntax validation.
* **Custom WebUI Themes:** Multiple built-in dark themes (Slate, Midnight, Emerald, Cyber Amber, ROG Crimson, Nord Frost, Violet Nebula, Carbon Teal) plus per-element color customization.

---

## Requirements

* ASUS router running **Asuswrt-Merlin** firmware (`388.x` / `3006.102+` series) with **JFFS custom scripts and configs** enabled.
* SSH access enabled (`LAN only` recommended).
* *(Optional)* For AiMesh nodes or Standalone APs / Media Bridges: enable **SSH (`LAN only`)** on each node before running the CLI node manager.

---

## Installation

SSH into your primary router and run:

```sh
U="https://raw"; H="githubusercontent.com"; R="WARPXI/ccMerlin/main"; curl -fsSL "${U}.${H}/${R}/install.sh" -o /tmp/install_cc.sh && sh /tmp/install_cc.sh && rm -f /tmp/install_cc.sh
```

*(Or run `curl -fsSL` directly against `https://githubusercontent.com`.)*

After installation completes, refresh your router's WebUI and open **Addons → ccMerlin**.

---

## CLI Usage (`cc`)

Run `cc` in an SSH terminal on your primary router to open the `amtm`-compatible management menu:

```text
========================================================
  ccMerlin - Router Command Center (1.0.0)
========================================================
  1) Manage Nodes & Access Points (SSH Keys)
  2) Refresh Client Telemetry & Health Now
  3) Mount / Re-Bind WebUI Tab
  ----------------------------------------------------
  u) Check / Install GitHub Update
  z) Uninstall ccMerlin
  e) Exit
========================================================
```

### Adding an AiMesh Node or Standalone AP
1. Enable **SSH (`LAN only`)** on the target node/AP.
2. Run `cc` → **`1` (Manage Nodes & Access Points)** → **`2` (Add Node or AP)**.
3. `ccMerlin` auto-detects ASUS nodes on your LAN, generates a dedicated Dropbear key (`/jffs/configs/id_dropbear_cc`), and installs the public key after a one-time SSH password prompt (passwords are never stored).

---

## Updating & Uninstalling

* **Update:** Run `cc` → **`u`** (or `command-center.sh amtmupdate`).
* **Uninstall:** Run `cc` → **`z`** (or click **Uninstall ccMerlin** in the WebUI **Settings** tab). Cleanly removes the WebUI tab, cron jobs, `services-start` / `firewall-start` / `service-event` hooks, `CC_BLOCK` firewall chains, `ccMerlin` SSH keys on primary and satellite nodes, shell alias, and `/jffs/addons/command-center/`.
