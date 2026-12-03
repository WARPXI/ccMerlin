<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://w3.org">
<html xmlns="http://w3.org">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta HTTP-EQUIV="Pragma" CONTENT="no-cache">
<meta HTTP-EQUIV="Expires" CONTENT="-1">
<link rel="shortcut icon" href="images/favicon.png">
<link rel="icon" href="images/favicon.png">
<title>Command Center</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/js/httpApi.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/popup.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<style>
.cc-wrap { font-family: Arial, Helvetica, sans-serif; color: #e6edf3; padding: 8px 4px; width: 100%; max-width: 760px; box-sizing: border-box; }
.cc-header { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; background: #363f43; border: 1px solid #566368; border-radius: 6px; padding: 12px 16px; margin-bottom: 12px; }
.cc-title { font-size: 16px; font-weight: bold; color: #58a6ff; }
.cc-sub { font-size: 12px; color: #c2ccd0; margin-top: 3px; }
.cc-controls { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin-bottom: 12px; }
.cc-btn { background: #1a2c32; color: #b6d6df; border: 1px solid #2f4f58; border-radius: 999px; padding: 5px 14px; font-size: 11px; font-weight: 600; cursor: pointer; transition: all 0.15s ease; }
.cc-btn:hover { background: #233b43; color: #ffffff; border-color: #44707d; }
.cc-btn.active { background: #0d7377; color: #ffffff; border-color: #14a0a6; }
.cc-btn.refresh { background: var(--cc-refresh) !important; border: 1px solid #2ea043 !important; color: #e6edf3 !important; }
.cc-search { background: #444f53; color: #e6edf3; border: 1px solid #566368; border-radius: 5px; padding: 6px 10px; font-size: 12px; min-width: 200px; }
.cc-table-box { width: 100%; max-width: 752px; overflow-x: auto; background: #363f43; border: 1px solid #566368; border-radius: 6px; }
.cc-table { width: 100%; border-collapse: collapse; font-size: 11px; text-align: left; }
.cc-table th { background: #3d474b; color: #c2ccd0; padding: 7px 6px; border-bottom: 1px solid #566368; white-space: nowrap; }
.cc-table td { padding: 6px 6px; border-bottom: 1px solid #3d474b; white-space: nowrap; }
.cc-table tr:hover { background: #1f242c; }
.badge { display: inline-block; padding: 2px 7px; border-radius: 10px; font-size: 11px; font-weight: bold; }
.b-axe { background: #1f6feb33; color: #58a6ff; border: 1px solid #1f6feb; }
.b-et8 { background: #8957e533; color: #bc8cff; border: 1px solid #8957e5; }
.b-iot { background: #d2992233; color: #e3b341; border: 1px solid #d29922; }
.b-reg { background: #2ea04333; color: #3fb950; border: 1px solid #2ea043; }
.b-band { background: #3d474b; color: #c2ccd0; border: 1px solid #566368; }
.rssi-good { color: #3fb950 !important; font-weight: bold; }
.rssi-warn { color: #e3b341 !important; font-weight: bold; }
.rssi-bad { color: #f85149 !important; font-weight: bold; }
.band-bar { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; margin-bottom: 6px; width: 100%; flex-basis: 100%; }
.band-btn { border-radius: 999px; padding: 4px 12px; font-size: 11px; font-weight: 600; background: #232136; color: #c7c2e8; border: 1px solid #3f3b63; cursor: pointer; transition: all 0.15s ease; }
.band-btn:hover { background: #2e2b47; color: #ffffff; border-color: #5c568c; }
.band-btn.active { background: #6e40c9; color: #ffffff; border-color: #a371f7; }
.band-btn.et8.active { background: #8957e5; color: #ffffff; border-color: #bc8cff; }
.rssi-warn { color: #e3b341; font-weight: bold; }
.rssi-bad  { color: #f85149; font-weight: bold; }
.badge { display: inline-block; padding: 3px 10px; border-radius: 999px; font-size: 10px; font-weight: bold; letter-spacing: 0.3px; margin-right: 6px; margin-bottom: 2px; vertical-align: middle; }
.b-band { background: #3d474b; color: #c2ccd0; border: 1px solid #566368; }
.rssi-good { color: #3fb950 !important; font-weight: bold; }
.rssi-warn { color: #e3b341 !important; font-weight: bold; }
.rssi-bad { color: #f85149 !important; font-weight: bold; }
.band-bar { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; margin-bottom: 6px; width: 100%; flex-basis: 100%; }
.band-btn { border-radius: 999px; padding: 4px 12px; font-size: 11px; font-weight: 600; background: #232136; color: #c7c2e8; border: 1px solid #3f3b63; cursor: pointer; transition: all 0.15s ease; }
.band-btn:hover { background: #2e2b47; color: #ffffff; border-color: #5c568c; }
.band-btn.active { background: #6e40c9; color: #ffffff; border-color: #a371f7; }
.band-btn.et8.active { background: #8957e5; color: #ffffff; border-color: #bc8cff; }
.cc-drawer { background: #363f43; border: 1px solid #566368; border-left: 4px solid #1f6feb; border-radius: 8px; padding: 12px 14px; margin-bottom: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.45); }
.cc-console { background: #444f53; color: #e6edf3; border: 1px solid #566368; border-left: 3px solid #2ea043; border-radius: 6px; padding: 10px 12px; font-family: monospace; font-size: 11px; line-height: 1.45; white-space: pre-wrap; max-height: 310px; overflow-y: auto; }
.cc-diag-btns { display: flex; flex-wrap: wrap; gap: 10px; margin: 12px 0 14px 0; }
.cc-diag-btns .cc-btn { border-radius: 999px !important; padding: 6px 14px; font-size: 11px; font-weight: 500; letter-spacing: 0.2px; background: rgba(139, 148, 158, 0.10); color: #adbac7; border: 1px solid rgba(139, 148, 158, 0.24); }
.cc-diag-btns .cc-btn:hover { background: rgba(139, 148, 158, 0.20); color: #e6edf3; }
.cc-diag-btns .cc-btn:hover { background: rgba(139, 148, 158, 0.20); color: #e6edf3; }
.cc-diag-btns .cc-btn.danger { background: #da3633; color: #ffffff; border: 1px solid #ff7b72; }
.cc-btn.refresh { background: var(--cc-refresh) !important; border: 1px solid #2ea043 !important; color: #e6edf3 !important; }
.cc-drawer-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 8px; }
.cc-drawer-title { font-size: 13px; font-weight: bold; color: #58a6ff; flex: 1; }
.cc-diag-btns .cc-btn { border-radius: 999px !important; padding: 6px 14px; font-size: 11px; font-weight: 500; letter-spacing: 0.2px; background: rgba(88, 166, 255, 0.14) !important; color: #c9d1d9 !important; border: 1px solid rgba(88, 166, 255, 0.35) !important; }
.cc-diag-btns .cc-btn:hover { background: rgba(88, 166, 255, 0.24) !important; color: #ffffff !important; }
.cc-nav-bar { display:flex; gap:10px; padding-bottom:12px; margin-bottom:14px; border-bottom:1px solid #566368; }
.cc-nav-tab { border:1px solid rgba(255,255,255,0.22) !important; border-radius:5px !important; padding:8px 24px !important; font-family:Arial,Helvetica,sans-serif !important; font-size:13.5px !important; font-weight:bold !important; color:var(--cc-text) !important; background:linear-gradient(to bottom,rgba(255,255,255,0.12) 0%,rgba(0,0,0,0.28) 100%),var(--cc-btn) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.18),0 1px 2px rgba(0,0,0,0.4) !important; cursor:pointer !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; }
.cc-nav-tab:hover { background:linear-gradient(to bottom,rgba(255,255,255,0.20) 0%,rgba(0,0,0,0.22) 100%),var(--cc-btn) !important; border-color:var(--cc-accent) !important; color:#ffffff !important; }
.cc-nav-tab.active { background:linear-gradient(to bottom,rgba(255,255,255,0.22) 0%,rgba(0,0,0,0.25) 100%),var(--cc-active,var(--cc-accent)) !important; border:1px solid var(--cc-accent) !important; color:#ffffff !important; font-weight:bold !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.28),0 1px 6px rgba(0,0,0,0.45) !important; }
:root {
    --cc-card: #262d31;
    --cc-header: #262d31;
    --cc-accent: #58a6ff;
    --cc-btn: #1a2c32;
    --cc-band: #232136;
    --cc-reg: #2ea043;
    --cc-iot: #d29922;
    --cc-et8: #8957e5;
    --cc-refresh: #1e5631;
    --cc-text: #e6edf3;
}
.cc-wrap { color: var(--cc-text) !important; }
.cc-header { background: var(--cc-header) !important; }
.cc-title[style*="#58a6ff"] { color: var(--cc-accent) !important; }
.cc-table-box, .cc-drawer, #hltAxeBox, #hltEt8Box, .cc-sat-card, #tabHealth > div { background: var(--cc-card) !important; }
.cc-btn, .filter-btn { background: var(--cc-btn) !important; }
.cc-btn.active, .cc-nav-tab.active { background: var(--cc-accent) !important; border-color: var(--cc-accent) !important; color: #0d1117 !important; }
.cc-btn.refresh { background: var(--cc-refresh) !important; border: 1px solid #2ea043 !important; color: #e6edf3 !important; }
.band-btn { background: var(--cc-band) !important; }
.band-btn.active { background: var(--cc-accent) !important; border-color: var(--cc-accent) !important; color: #0d1117 !important; }
.b-axe { border-color: var(--cc-accent) !important; color: var(--cc-accent) !important; }
.b-reg { border-color: var(--cc-reg) !important; color: var(--cc-reg) !important; }
.b-iot { border-color: var(--cc-iot) !important; color: var(--cc-iot) !important; }
.b-et8 { border-color: var(--cc-et8) !important; color: var(--cc-et8) !important; }
:root {
    --cc-card: #262d31;
    --cc-header: #262d31;
    --cc-accent: #58a6ff;
    --cc-active: #1d6370;
    --cc-btn: #143d45;
    --cc-band: #312e4c;
    --cc-pri: #58a6ff;
    --cc-et8: #8957e5;
    --cc-reg: #2ea043;
    --cc-iot: #d29922;
    --cc-ok: #3fb950;
    --cc-attn: #d29922;
    --cc-warn: #f85149;
    --cc-refresh: #1e5631;
    --cc-text: #e6edf3;
    --cc-subtext: #c2ccd0;
}
.cc-wrap, .cc-table td, .cc-table strong, #hltAxeBox strong, #hltEt8Box strong, #scriptEditorArea, #diagOutput { color: var(--cc-text) !important; }
.cc-sub, .cc-table th, .cc-sub, .cc-table th { color: var(--cc-subtext) !important; }
.cc-header { background: var(--cc-header) !important; }
.cc-title { color: var(--cc-accent) !important; }
.cc-table-box, .cc-drawer, #hltAxeBox, #hltEt8Box, .cc-sat-card, #tabHealth > div { background: var(--cc-card) !important; }
.cc-btn, .filter-btn, .cc-nav-tab { background: var(--cc-btn) !important; border: 1px solid #56656c !important; color: var(--cc-text) !important; }
.cc-btn.active, .cc-nav-tab.active { background: var(--cc-active) !important; border-color: var(--cc-active) !important; color: #0d1117 !important; }
.cc-btn.refresh { background: var(--cc-refresh) !important; border: 1px solid #2ea043 !important; color: #e6edf3 !important; }
.band-btn { background: var(--cc-band) !important; color: var(--cc-text) !important; }
.band-btn.active { background: var(--cc-active) !important; border-color: var(--cc-active) !important; color: #0d1117 !important; }
.b-axe { border-color: var(--cc-pri) !important; color: var(--cc-pri) !important; }
.b-et8 { border-color: var(--cc-et8) !important; color: var(--cc-et8) !important; }
.b-reg { border-color: var(--cc-reg) !important; color: var(--cc-reg) !important; }
.b-iot { border-color: var(--cc-iot) !important; color: var(--cc-iot) !important; }
.rssi-good { color: var(--cc-ok) !important; }
.rssi-warn { color: var(--cc-attn) !important; }
.rssi-bad { color: var(--cc-warn) !important; }
:root { --cc-input: #1d2428; --cc-console: #1a2024; }
.cc-search, #selBackupRestore { background: var(--cc-input) !important; color: var(--cc-text) !important; border: 1px solid #56656c !important; }
.cc-console, #diagOutput, #scriptEditorArea, #hltCronBox, #hltCronList { background: var(--cc-console) !important; color: var(--cc-text) !important; }
#btnBlockToggle { background: rgba(248,81,73,0.16) !important; color: #ff7b72 !important; border: 1px solid rgba(248,81,73,0.45) !important; }
#btnBlockToggle.cc-restore-btn, #btnBlockWifi.cc-restore-btn, #btnBlockWan.cc-restore-btn, #btnBlockLan.cc-restore-btn { background: rgba(46,160,67,0.18) !important; color: #3fb950 !important; border: 1px solid rgba(46,160,67,0.45) !important; }
#btnBlockWifi, #btnBlockWan, #btnBlockLan { background: rgba(210,153,34,0.18) !important; color: #e3b341 !important; border: 1px solid rgba(210,153,34,0.45) !important; }
:root {
    --cc-card: #262d31;
    --cc-header: #262d31;
    --cc-input: #1d2428;
    --cc-console: #1a2024;
    --cc-accent: #58a6ff;
    --cc-active: #1d6370;
    --cc-btn: #143d45;
    --cc-band: #282544;
    --cc-band-act: #4a4388;
    --cc-pri: #58a6ff;
    --cc-et8: #8957e5;
    --cc-reg: #2ea043;
    --cc-iot: #d29922;
    --cc-ok: #3fb950;
    --cc-attn: #d29922;
    --cc-warn: #f85149;
    --cc-refresh: #1e5631;
    --cc-text: #e6edf3;
    --cc-subtext: #c2ccd0;
}
.cc-btn, .filter-btn, .cc-nav-tab { background: var(--cc-btn) !important; border: 1px solid #2b6772 !important; color: var(--cc-text) !important; }
.cc-btn.active, .cc-nav-tab.active { background: var(--cc-active) !important; border: 1px solid #2dd4bf !important; color: #ffffff !important; font-weight: 700 !important; }
.band-btn { background: var(--cc-band) !important; border: 1px solid #48427a !important; color: var(--cc-text) !important; }
.band-btn.active { background: var(--cc-band-act) !important; border: 1px solid #8b80f9 !important; color: #ffffff !important; font-weight: 700 !important; }
.cc-nav-tab { border:1px solid rgba(255,255,255,0.22) !important; border-radius:5px !important; padding:8px 24px !important; font-family:Arial,Helvetica,sans-serif !important; font-size:13.5px !important; font-weight:bold !important; color:var(--cc-text) !important; background:linear-gradient(to bottom,rgba(255,255,255,0.12) 0%,rgba(0,0,0,0.28) 100%),var(--cc-btn) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.18),0 1px 2px rgba(0,0,0,0.4) !important; cursor:pointer !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; }
.cc-nav-tab.active { background:linear-gradient(to bottom,rgba(255,255,255,0.22) 0%,rgba(0,0,0,0.25) 100%),var(--cc-active,var(--cc-accent)) !important; border:1px solid var(--cc-accent) !important; color:#ffffff !important; font-weight:bold !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.28),0 1px 6px rgba(0,0,0,0.45) !important; }
#tabHealth table, #tabHealth div[style*="background:#363f43"], #tabHealth div[style*="background:#161b22"], #hltScriptRows, #hltScriptRows tr {
    background: var(--cc-card) !important;
}
#hltSvcRow {
    gap: 8px !important;
    margin-top: 10px !important;
    padding-top: 10px !important;
}
#hltSvcRow button {
    border-radius: 999px !important;
    padding: 5px 12px !important;
    font-size: 11px !important;
    font-weight: 600 !important;
    letter-spacing: 0.2px;
    border: 1px solid #3b7a87 !important;
    box-shadow: 0 1px 2px rgba(0,0,0,0.28);
    transition: transform 0.1s ease, filter 0.15s ease;
}
#hltSvcRow button:hover {
    filter: brightness(1.18);
    transform: translateY(-1px);
}
#hltSvcRow button[onclick*="toggleCronDrawer"] {
    background: var(--cc-band) !important;
    border: 1px solid #6b63b5 !important;
}
#tabHealth > div, #tabHealth div[style*="border-radius:8px"] {
    background: var(--cc-card) !important;
}
.cc-svc-bar {
    display: flex !important;
    flex-wrap: wrap !important;
    align-items: center !important;
    gap: 8px !important;
    margin-top: 10px !important;
    padding-top: 10px !important;
    border-top: 1px solid #4c585c !important;
}
.cc-svc-pill {
    display: inline-flex !important;
    align-items: center !important;
    gap: 6px !important;
    background: var(--cc-btn) !important;
    color: var(--cc-text) !important;
    border: 1px solid #357a87 !important;
    border-radius: 999px !important;
    padding: 5px 13px !important;
    font-size: 11px !important;
    font-weight: 600 !important;
    cursor: pointer !important;
    box-shadow: 0 1px 3px rgba(0,0,0,0.3) !important;
    transition: transform 0.1s ease, filter 0.15s ease !important;
}
.cc-svc-pill:hover {
    filter: brightness(1.2) !important;
    transform: translateY(-1px) !important;
}
.cc-svc-dot {
    width: 7px;
    height: 7px;
    border-radius: 50%;
    background: var(--cc-ok);
    box-shadow: 0 0 5px var(--cc-ok);
    display: inline-block;
}
.cc-cron-pill {
    display: inline-flex !important;
    align-items: center !important;
    gap: 6px !important;
    background: var(--cc-band) !important;
    color: var(--cc-text) !important;
    border: 1px solid #6b63b5 !important;
    border-radius: 999px !important;
    padding: 5px 13px !important;
    font-size: 11px !important;
    font-weight: 600 !important;
    cursor: pointer !important;
    margin-left: auto !important;
    box-shadow: 0 1px 3px rgba(0,0,0,0.3) !important;
}
.cc-cron-pill:hover {
    filter: brightness(1.2) !important;
}
.cc-table td { font-size: 12px !important; line-height: 1.4 !important; }
.cc-table td strong { font-size: 12px !important; }
.cc-table td span, .cc-table td div, .cc-table td small { font-size: 12px !important; }
.cc-table td .badge, .cc-table td span[style*="border-radius:999px"], .cc-table td span[style*="border-radius:10px"] { font-size: 11px !important; padding: 2px 8px !important; }
.cc-table th { font-size: 12px !important; }
.filter-btn, .band-btn, .cc-btn { font-size: 12.5px !important; padding: 6px 13px !important; }
#hltAddons > span { font-size: 12px !important; padding: 4px 11px !important; }
.cc-svc-pill {
    display: inline-flex !important;
    align-items: center !important;
    gap: 8px !important;
    background: var(--cc-btn) !important;
    color: var(--cc-text) !important;
    border: 1px solid #357a87 !important;
    border-radius: 999px !important;
    padding: 5px 13px !important;
    font-size: 12.5px !important;
    font-weight: 600 !important;
    cursor: pointer !important;
    box-shadow: 0 1px 3px rgba(0,0,0,0.3) !important;
}
.cc-svc-pill svg {
    width: 22px !important;
    height: 22px !important;
    min-width: 22px !important;
    min-height: 22px !important;
    flex-shrink: 0 !important;
}
#hltSvcRow {
    display: flex !important;
    flex-wrap: wrap !important;
    justify-content: flex-start !important;
    align-items: center !important;
    gap: 8px !important;
}
.cc-svc-pill {
    padding: 4px 12px !important;
    font-size: 12px !important;
    gap: 6px !important;
}
.cc-svc-pill svg {
    width: 16px !important;
    height: 16px !important;
    min-width: 16px !important;
    min-height: 16px !important;
}
#hltSvcRow button[onclick*="toggleCronDrawer"] {
    margin-left: auto !important;
    border-radius: 999px !important;
    padding: 4px 12px !important;
    font-size: 12px !important;
    font-weight: 600 !important;
    background: var(--cc-band) !important;
    border: 1px solid #6b63b5 !important;
    color: var(--cc-text) !important;
}
#tabHealth button, #scriptDrawer button, #cronDrawer button { border-radius: 999px !important; padding: 4px 12px !important; }
.cc-act-pill {
    display: inline-block !important;
    background: var(--cc-btn) !important;
    color: var(--cc-text) !important;
    border: 1px solid #357a87 !important;
    border-radius: 999px !important;
    padding: 5px 14px !important;
    font-size: 12px !important;
    font-weight: 600 !important;
    cursor: pointer !important;
    box-shadow: 0 1px 2px rgba(0,0,0,0.28) !important;
}
.cc-act-pill:hover {
    filter: brightness(1.2) !important;
}
.cc-wrap {
    width: 100% !important;
    max-width: 752px !important;
    box-sizing: border-box !important;
}
.cc-header, .cc-table-box, #tabHealth, #tabHealth > div {
    width: 100% !important;
    max-width: 752px !important;
    box-sizing: border-box !important;
}
#dynSatBandRows {
    width: 100% !important;
    flex: 0 0 100% !important;
}
.cc-table th, .cc-table td {
    padding: 6px 4px !important;
}
.cc-table, .cc-table th, .cc-table td, .cc-table td strong { font-size: 12px !important; }
.cc-table td span, .cc-table td div, .cc-table td small { font-size: 11px !important; }
.cc-table td .badge { font-size: 11px !important; padding: 2px 7px !important; }
.cc-controls, .band-bar, #hltAddons, #hltSvcRow { gap: 5px !important; }
.cc-table td .badge { margin-right: 2px !important; margin-bottom: 2px !important; }
.band-bar .filter-btn, .band-bar button, .band-bar .cc-btn { font-size: 11px !important; padding: 3px 10px !important; line-height: 1.2 !important; }
#secBandRow {
    display: none !important;
}
#tabDevices > .cc-controls:first-of-type .filter-btn,
.cc-controls .filter-btn {
    font-size: 11.5px !important;
    padding: 4px 12px !important;
    line-height: 1.25 !important;
}
.band-bar .filter-btn, .band-bar button, .band-bar .cc-btn {
    font-size: 10.5px !important;
    padding: 2px 8px !important;
    line-height: 1.2 !important;
}
#secBandRow {
    display: none !important;
}
#tabDevices > .cc-controls:first-of-type .filter-btn,
.cc-controls .filter-btn {
    font-size: 11.5px !important;
    padding: 4px 12px !important;
    line-height: 1.25 !important;
}
.band-bar .filter-btn, .band-bar button, .band-bar .cc-btn {
    font-size: 10.5px !important;
    padding: 2px 8px !important;
    line-height: 1.2 !important;
}
#mainTabDevices, #mainTabHealth {
    font-size: 14px !important;
    padding: 7px 18px !important;
}
#tabDevices > .cc-controls:first-of-type .filter-btn,
.cc-controls .filter-btn {
    font-size: 12.5px !important;
    padding: 5px 13px !important;
    line-height: 1.25 !important;
}
.band-bar .filter-btn, .band-bar button, .band-bar .cc-btn {
    font-size: 12px !important;
    padding: 4.5px 12px !important;
    line-height: 1.2 !important;
}
.cc-wrap {
    padding: 8px 4px !important;
    width: 100% !important;
    max-width: 760px !important;
    box-sizing: border-box !important;
}
.cc-header, .cc-table-box, #tabHealth, #tabHealth > div {
    width: 100% !important;
    max-width: 752px !important;
    box-sizing: border-box !important;
}
.cc-nav-bar, .cc-controls, .band-bar {
    padding-left: 8px !important;
    padding-right: 4px !important;
}
.cc-nav-bar, .cc-controls, .band-bar {
    padding-left: 8px !important;
    padding-right: 4px !important;
}
.cc-th-box{display:flex;flex-direction:column;gap:3px;align-items:flex-start}
.cc-th-box-r{align-items:flex-end}
.cc-th-lbl{font-size:14px !important;font-weight:700;color:#9fb1ba !important;line-height:1.15;white-space:nowrap}
.cc-th-wrap{display:inline-flex;align-items:center;gap:3px}
.cc-sort-sel{-webkit-appearance:none !important;appearance:none !important;color-scheme:dark !important;background:#171c1f url("data:image/svg+xml;utf8,<svg xmlns='http://w3.org' width='8' height='5' viewBox='0 0 8 5'><path fill='%239fb1ba' d='M0 0l4 5 4-5z'/></svg>") no-repeat right 6px center !important;color:#c9d1d9 !important;border:1px solid #566368 !important;border-radius:999px !important;padding:2px 17px 2px 8px !important;font-size:13px !important;font-weight:600 !important;cursor:pointer;outline:none;max-width:112px;text-overflow:ellipsis}
.cc-sort-sel option{background:#171c1f !important;color:#c9d1d9 !important}
.cc-sort-dir{-webkit-appearance:none !important;appearance:none !important;background:#262d31 !important;color:#c9d1d9 !important;border:1px solid #566368 !important;border-radius:999px !important;padding:1px 6px !important;font-size:13px !important;font-weight:700 !important;cursor:pointer;line-height:1.3}
.cc-th-active .cc-sort-sel,.cc-th-active .cc-sort-dir{border-color:#58a6ff !important;color:#58a6ff !important;background-color:#1e2a38 !important;box-shadow:0 0 0 1px rgba(88,166,255,0.25) !important}
#clientRows td:first-child,#tabDevices th:first-child{text-align:left !important;padding-left:4px !important}
#clientRows td:last-child,#hltScriptRows td:last-child{text-align:right !important;padding-right:4px !important}
#clientRows td{font-size:13px !important}#clientRows td strong{font-size:14px !important}
@media(max-width:760px){#clientRows td{font-size:11px !important}#clientRows td strong{font-size:12px !important}#tabDevices th,#clientRows td{padding-left:2px !important;padding-right:2px !important}.cc-th-wrap{gap:2px !important}.cc-th-lbl{font-size:11.5px !important}.cc-sort-sel{max-width:62px !important;padding:2px 12px 2px 5px !important;font-size:11px !important}.cc-sort-dir{padding:1px 4px !important;font-size:11px !important}}
.content_bg,#tabMenu,#mainMenu{height:auto !important;min-height:0 !important}.cc-table-box{height:auto !important;overflow:visible !important}#clientRows{contain:layout style}
#tabDevices th,#clientRows td{padding-left:4px !important;padding-right:4px !important}#tabDevices th:last-child,#clientRows td:last-child{padding-right:8px !important}
#diagDrawer{box-sizing:border-box !important;width:100% !important;max-width:100% !important;overflow-x:hidden !important}#diagDrawer > div:first-child,#diagTitle{white-space:normal !important;word-break:break-word !important;overflow-wrap:anywhere !important}
#inlineDiagTr td,#diagDrawer,#diagTitle,#diagOutput{text-align:left !important}
#tabDevices th,#clientRows td{padding-left:3px !important;padding-right:3px !important;box-sizing:border-box !important}#clientRows td{font-size:13px !important}#clientRows td strong{font-size:13.5px !important}#clientRows td .badge{padding:1px 6px !important}#tabDevices thead th:nth-child(1),#clientRows tr:not(#inlineDiagTr) td:nth-child(1){width:192px !important;max-width:192px !important;overflow:hidden !important;text-overflow:ellipsis !important}#tabDevices thead th:nth-child(2),#clientRows tr:not(#inlineDiagTr) td:nth-child(2){width:285px !important;max-width:285px !important;overflow:hidden !important;text-overflow:ellipsis !important}#tabDevices thead th:nth-child(3),#clientRows tr:not(#inlineDiagTr) td:nth-child(3){width:195px !important;max-width:195px !important}#clientRows tr:not(#inlineDiagTr) td:nth-child(3) > span:first-child{font-size:14px !important}#clientRows tr:not(#inlineDiagTr) td:nth-child(3) span[style*="font-size:11px"]{font-size:12px !important}#tabDevices thead th:nth-child(4),#clientRows tr:not(#inlineDiagTr) td:nth-child(4){width:72px !important;max-width:72px !important}
#hltScriptRows td:first-child strong { font-size: 14px !important; } </style>
<script>
var allClients = [];
var priRouterName = 'Primary';
var secRouterName = '';
var activeFilter = 'ALL';
var selectedBands = [];
var selectedClient = null;
var activePollTimer = null;
var wifiSvg = '<svg width="11" height="11" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" style="vertical-align:-1px;margin-right:3px;"><path d="M1.5 6.2a10 10 0 0 1 13 0"/><path d="M4.2 8.9a6.2 6.2 0 0 1 7.6 0"/><path d="M6.9 11.6a2.4 2.4 0 0 1 2.2 0"/><circle cx="8" cy="13.8" r="0.9" fill="currentColor" stroke="none"/></svg>';
var ethSvg = '<svg viewBox="0 0 16 16" width="12" height="12" ' +
    'style="vertical-align:-2px;margin-right:4px;fill:currentColor;">' +
    '<path d="M2 2h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1h-3v2H5v-2H2a1 1 ' +
    '0 0 1-1-1V3a1 1 0 0 1 1-1zm1 2v6h10V4H3zm2 1h1v2H5V5zm2.5 ' +
    '0h1v2h-1V5zM10 5h1v2h-1V5z"/></svg>';

function pokeRouter(actName) {
    if (actName && !/^(start_|restart_|stop_)/.test(actName)) actName = 'start_' + actName;
    var pg = window.location.pathname.split('/').pop() || '__CC_WEBUI_PAGE__';
    var body = 'current_page=' + pg + '&next_page=' + pg + '&action_mode=apply&action_script=' + encodeURIComponent(actName) + '&action_wait=';
    var ac = (typeof AbortController !== "undefined") ? new AbortController() : null;
    if (ac) setTimeout(function(){ try{ ac.abort(); }catch(e){} }, 2500);
    return fetch("/start_apply.htm", { method: "POST", credentials: "same-origin", keepalive: true, signal: ac ? ac.signal : undefined, headers: { "Content-Type": "application/x-www-form-urlencoded" }, body: body }).catch(function(){});
}

function initial() {
    if (typeof show_menu === 'function') show_menu();
    loadData();
    if (typeof loadHealth === 'function') loadHealth();
try { var _nav=(performance.getEntriesByType&&performance.getEntriesByType('navigation')[0])?performance.getEntriesByType('navigation')[0].type:'';var savedTab=(_nav==='reload')?localStorage.getItem('cc_active_tab'):'DEVICES'; if (savedTab) switchMainTab(savedTab); } catch (e) {}
}

var CC_THEME_DEFAULTS = {
    '--cc-card': '#262d31',
    '--cc-header': '#262d31',
    '--cc-accent': '#58a6ff',
    '--cc-btn': '#1a2c32',
    '--cc-band': '#232136',
    '--cc-reg': '#2ea043',
    '--cc-iot': '#d29922',
    '--cc-et8': '#8957e5',
    '--cc-refresh': '#1e5631',
    '--cc-text': '#e6edf3'
};
var CC_THEME_PRESETS = {
    slate: CC_THEME_DEFAULTS,
  rog: {'--cc-card':'#1d1719','--cc-header':'#141012','--cc-accent':'#ff4d5a','--cc-active':'#c92a37','--cc-btn':'#2d2125','--cc-band':'#241b1e','--cc-pri':'#ff4d5a','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#ff6b6b','--cc-refresh':'#1e5631','--cc-text':'#f5f0f1','--cc-subtext':'#b8a6ab'},
  nord: {'--cc-card':'#242933','--cc-header':'#1c2029','--cc-accent':'#88c0d0','--cc-active':'#4c7899','--cc-btn':'#2e3440','--cc-band':'#272c36','--cc-pri':'#88c0d0','--cc-et8':'#b48ead','--cc-reg':'#a3be8c','--cc-iot':'#ebcb8b','--cc-ok':'#a3be8c','--cc-attn':'#ebcb8b','--cc-warn':'#bf616a','--cc-refresh':'#2d6a4f','--cc-text':'#eceff4','--cc-subtext':'#aeb7c4'},
  nebula: {'--cc-card':'#1e1a2e','--cc-header':'#141120','--cc-accent':'#a371f7','--cc-active':'#794bc4','--cc-btn':'#2b2442','--cc-band':'#231d36','--cc-pri':'#a371f7','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#f0ecfc','--cc-subtext':'#a99ec7'},
  teal: {'--cc-card':'#172328','--cc-header':'#10191d','--cc-accent':'#2dd4bf','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#2dd4bf','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'},
    midnight: {'--cc-card':'#161b22','--cc-header':'#0d1117','--cc-accent':'#58a6ff','--cc-btn':'#1f2937','--cc-band':'#1e1b4b','--cc-reg':'#3fb950','--cc-iot':'#e3b341','--cc-et8':'#a371f7','--cc-refresh': '#1e5631','--cc-text':'#f0f6fc'},
    emerald: {'--cc-card':'#1d2926','--cc-header':'#16221f','--cc-accent':'#34d399','--cc-btn':'#18332c','--cc-band':'#1a2e29','--cc-reg':'#10b981','--cc-iot':'#f59e0b','--cc-et8':'#38bdf8','--cc-refresh':'#059669','--cc-text':'#ecfdf5'},
    amber: {'--cc-card':'#29241e','--cc-header':'#1f1b16','--cc-accent':'#fbbf24','--cc-btn':'#332a1e','--cc-band':'#2e2419','--cc-reg':'#34d399','--cc-iot':'#f97316','--cc-et8':'#c084fc','--cc-refresh':'#d97706','--cc-text':'#fef3c7'}
};
var CC_CUR_TAB = 'DEVICES';
function ccThemeKey(tab) { return 'cc_theme_' + (tab || CC_CUR_TAB); }
function applyCcTheme(obj, saveTab) {
    var t = Object.assign({}, CC_THEME_DEFAULTS, obj || {});
    var root = document.documentElement;
    for (var k in t) {
        if (Object.prototype.hasOwnProperty.call(t, k)) {
            root.style.setProperty(k, t[k]);
            var inp = document.getElementById('cp_' + k.replace('--cc-', ''));
            if (inp) inp.value = t[k];
        }
    }
    var lbl = document.getElementById('ccColorTabLbl');
    if (lbl) lbl.innerText = (CC_CUR_TAB === 'HEALTH') ? 'Scripts & Health' : 'Wi-Fi & LAN Devices';
    if (saveTab !== false) {
        try { localStorage.setItem(ccThemeKey(CC_CUR_TAB), JSON.stringify(t)); } catch (e) {}
    }
}
function loadCcTabTheme(tab) {
    CC_CUR_TAB = tab || 'DEVICES';
    var saved = null;
    try { saved = JSON.parse(localStorage.getItem(ccThemeKey(CC_CUR_TAB)) || 'null'); } catch (e) {}
    applyCcTheme(saved || CC_THEME_DEFAULTS, false);
}
function updateCcColor(varName, val) {
    var cur = {};
    try { cur = JSON.parse(localStorage.getItem(ccThemeKey(CC_CUR_TAB)) || '{}'); } catch (e) {}
    cur[varName] = val;
    applyCcTheme(cur, true);
}
function applyCcPreset(name) {
    if (CC_THEME_PRESETS[name]) applyCcTheme(CC_THEME_PRESETS[name], true);
}
function resetBothTabsToDefault() {
    if (!confirm('Reset ALL colors back to the default theme?')) return;
    try {
        localStorage.removeItem('cc_theme_DEVICES');
        localStorage.removeItem('cc_theme_HEALTH');
    } catch (e) {}
    applyCcTheme(CC_THEME_DEFAULTS, true);
    buildColorPickerGrid();
}
function copyThemeToBothTabs() {
    var cur = {};
    try { cur = JSON.parse(localStorage.getItem(ccThemeKey(CC_CUR_TAB)) || '{}'); } catch (e) {}
    var t = Object.assign({}, CC_THEME_DEFAULTS, cur);
    try {
        localStorage.setItem('cc_theme_DEVICES', JSON.stringify(t));
        localStorage.setItem('cc_theme_HEALTH', JSON.stringify(t));
    } catch (e) {}
    alert('Applied current colors to both tabs!');
}
CC_THEME_DEFAULTS = {
    '--cc-card': '#262d31',
    '--cc-header': '#262d31',
    '--cc-accent': '#58a6ff',
    '--cc-active': '#1d6370',
    '--cc-btn': '#143d45',
    '--cc-band': '#282544',
    '--cc-pri': '#58a6ff',
    '--cc-et8': '#8957e5',
    '--cc-reg': '#2ea043',
    '--cc-iot': '#d29922',
    '--cc-ok': '#3fb950',
    '--cc-attn': '#d29922',
    '--cc-warn': '#f85149',
    '--cc-refresh': '#1e5631',
    '--cc-text': '#e6edf3',
    '--cc-subtext': '#c2ccd0'
};
CC_THEME_PRESETS = {
    slate: CC_THEME_DEFAULTS,
  rog: {'--cc-card':'#1d1719','--cc-header':'#141012','--cc-accent':'#ff4d5a','--cc-active':'#c92a37','--cc-btn':'#2d2125','--cc-band':'#241b1e','--cc-pri':'#ff4d5a','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#ff6b6b','--cc-refresh':'#1e5631','--cc-text':'#f5f0f1','--cc-subtext':'#b8a6ab'},
  nord: {'--cc-card':'#242933','--cc-header':'#1c2029','--cc-accent':'#88c0d0','--cc-active':'#4c7899','--cc-btn':'#2e3440','--cc-band':'#272c36','--cc-pri':'#88c0d0','--cc-et8':'#b48ead','--cc-reg':'#a3be8c','--cc-iot':'#ebcb8b','--cc-ok':'#a3be8c','--cc-attn':'#ebcb8b','--cc-warn':'#bf616a','--cc-refresh':'#2d6a4f','--cc-text':'#eceff4','--cc-subtext':'#aeb7c4'},
  nebula: {'--cc-card':'#1e1a2e','--cc-header':'#141120','--cc-accent':'#a371f7','--cc-active':'#794bc4','--cc-btn':'#2b2442','--cc-band':'#231d36','--cc-pri':'#a371f7','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#f0ecfc','--cc-subtext':'#a99ec7'},
  teal: {'--cc-card':'#172328','--cc-header':'#10191d','--cc-accent':'#2dd4bf','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#2dd4bf','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'},
    midnight: {'--cc-card':'#161b22','--cc-header':'#0d1117','--cc-accent':'#58a6ff','--cc-active': '#1d6370','--cc-btn':'#1f2937','--cc-band':'#1e1b4b','--cc-pri':'#58a6ff','--cc-et8':'#a371f7','--cc-reg':'#3fb950','--cc-iot':'#e3b341','--cc-ok':'#3fb950','--cc-attn':'#e3b341','--cc-warn':'#f85149','--cc-refresh': '#1e5631','--cc-text':'#f0f6fc','--cc-subtext':'#8b949e'},
    emerald: {'--cc-card':'#1d2926','--cc-header':'#16221f','--cc-accent':'#34d399','--cc-active':'#34d399','--cc-btn':'#233c35','--cc-band':'#1a2e29','--cc-pri':'#38bdf8','--cc-et8':'#a78bfa','--cc-reg':'#10b981','--cc-iot':'#f59e0b','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#059669','--cc-text':'#ecfdf5','--cc-subtext':'#a7f3d0'},
    amber: {'--cc-card':'#29241e','--cc-header':'#1f1b16','--cc-accent':'#fbbf24','--cc-active':'#fbbf24','--cc-btn':'#3a3022','--cc-band':'#2e2419','--cc-pri':'#60a5fa','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#f97316','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#d97706','--cc-text':'#fef3c7','--cc-subtext':'#fde68a'}
};
var CC_COLOR_SPECS = new Array(
    'card|--cc-card|Card & Table Surface|Inner cards, tables, script editor & diagnostic drawers',
    'header|--cc-header|Header Banner Surface|Top title banner box above the navigation tabs',
    'accent|--cc-accent|Title & Section Accent|Main page title and section headings (Addons, Scripts)',
    'active|--cc-active|Active Tab & Filter Pill|Currently selected tab, category filter & band button',
    'btn|--cc-btn|Action & Filter Pills|Inactive tabs, category filters, View/Edit & service buttons',
    'band|--cc-band|Band Filter Pills|Unselected Wi-Fi radio band buttons (2.4 GHz, 5GHz, 6E)',
    'pri|--cc-pri|Primary Router Badge|Primary router node pill in the client & script tables',
    'et8|--cc-et8|Satellite Node Badge|Satellite node pill in the client & script tables',
    'reg|--cc-reg|Regular Client Badge|Green Regular pill on trusted LAN/Wi-Fi devices',
    'iot|--cc-iot|IoT Client Badge|Amber IoT pill on smart home & camera devices',
    'ok|--cc-ok|Good Signal & Healthy|Strong RSSI values, Healthy status & OK syntax checks',
    'attn|--cc-attn|Attention (Medium)|Moderate Wi-Fi RSSI (-68 to -76 dBm) & Drive Attn pills',
    'warn|--cc-warn|Warning & Critical|Weak RSSI (<-76 dBm), Urgent drive alerts & Syntax Errors',
    'refresh|--cc-refresh|Refresh Now Button|Primary Refresh Now pill in the top header',
    'text|--cc-text|Primary Font Color|Device names, router names, script names & console text',
    'subtext|--cc-subtext|Secondary Font Color|Subtitles, IP/MAC details, uptime, RAM & table headers'
);
CC_THEME_DEFAULTS['--cc-input'] = '#1d2428';
CC_THEME_DEFAULTS['--cc-console'] = '#1a2024';
CC_THEME_PRESETS.slate['--cc-input'] = '#1d2428'; CC_THEME_PRESETS.slate['--cc-console'] = '#1a2024';
CC_THEME_PRESETS.midnight['--cc-input'] = '#0d1117'; CC_THEME_PRESETS.midnight['--cc-console'] = '#090d13';
CC_THEME_PRESETS.emerald['--cc-input'] = '#131f1c'; CC_THEME_PRESETS.emerald['--cc-console'] = '#101a17';
CC_THEME_PRESETS.amber['--cc-input'] = '#1c1813'; CC_THEME_PRESETS.amber['--cc-console'] = '#17130f';
CC_COLOR_SPECS = new Array(
    'card|--cc-card|Card & Table Surface|Inner cards, tables & drawer containers',
    'header|--cc-header|Header Banner Surface|Top title banner box above the navigation tabs',
    'input|--cc-input|Search & Filter Input Boxes|Client search bar & backup selector dropdowns',
    'console|--cc-console|Script Editor & Console Boxes|Script editor textarea, diagnostic output & cron drawer',
    'accent|--cc-accent|Title & Section Accent|Main page title and section headings (Addons, Scripts)',
    'active|--cc-active|Active Tab & Filter Pill|Currently selected tab, category filter & band button',
    'btn|--cc-btn|Action & Filter Pills|Inactive tabs, category filters, View/Edit & service buttons',
    'band|--cc-band|Band Filter Pills|Unselected Wi-Fi radio band buttons (2.4 GHz, 5GHz, 6E)',
    'pri|--cc-pri|Primary Router Badge|Primary router node pill in the client & script tables',
    'et8|--cc-et8|Satellite Node Badge|Satellite node pill in the client & script tables',
    'reg|--cc-reg|Regular Client Badge|Regular pill on trusted LAN/Wi-Fi devices',
    'iot|--cc-iot|IoT Client Badge|IoT pill on smart home & camera devices',
    'ok|--cc-ok|Good Signal & Healthy|Strong RSSI values, Healthy status & OK syntax checks',
    'attn|--cc-attn|Attention (Medium)|Moderate Wi-Fi RSSI (-68 to -76 dBm) & Drive Attn pills',
    'warn|--cc-warn|Warning & Critical|Weak RSSI (<-76 dBm), Urgent drive alerts & Syntax Errors',
    'refresh|--cc-refresh|Refresh Now Button|Primary Refresh Now pill in the top header',
    'text|--cc-text|Primary Font Color|Device names, router names, script names & console text',
    'subtext|--cc-subtext|Secondary Font Color|Subtitles, IP/MAC details, uptime, RAM & table headers'
);
function buildColorPickerGrid() {
    var m = document.getElementById('ccColorModal');
    if (!m) return;
    var g = document.getElementById('ccColorGrid') || m.querySelector('div[style*="grid"]');
    if (!g) return;
    g.id = 'ccColorGrid';
    g.style.gridTemplateColumns = 'repeat(auto-fit,minmax(220px,1fr))';
    var saved = {};
    try { saved = JSON.parse(localStorage.getItem(ccThemeKey(CC_CUR_TAB)) || '{}'); } catch (e) {}
    var cur = Object.assign({}, CC_THEME_DEFAULTS, saved);
    var list = CC_COLOR_SPECS.slice();
    var h = '';
    while (list.length > 0) {
        var parts = list.shift().split('|');
        var id = parts.shift(), vname = parts.shift(), title = parts.shift(), desc = parts.shift();
        var curVal = cur[vname] || '#262d31';
        h += '<label style="display:flex;align-items:flex-start;gap:8px;background:rgba(0,0,0,0.22);border:1px solid #4c585c;border-radius:6px;padding:7px 8px;cursor:pointer;">' +
             '<input type="color" id="cp_' + id + '" value="' + curVal + '" style="margin-top:2px;flex-shrink:0;" oninput="updateCcColor(\'' + vname + '\',this.value)">' +
             '<div><div style="font-weight:700;font-size:11px;color:var(--cc-text);">' + title + '</div>' +
             '<div style="font-size:10px;color:var(--cc-subtext);line-height:1.25;margin-top:2px;">' + desc + '</div></div></label>';
    }
    g.innerHTML = h;
}
function uninstallCcMerlin() {
    if (!confirm("Completely uninstall ccMerlin?\n\nThis removes the WebUI tab, cron jobs, service-event hooks, firewall rules, ccMerlin SSH keys, and /jffs/addons/command-center/.")) return;
    if (!confirm("Are you sure you want to permanently remove ccMerlin now?")) return;
    pokeRouter("start_command_center_uninstall");
    alert("Uninstalling ccMerlin... Redirecting to router home in 3 seconds.");
    setTimeout(function(){ window.location.href = "/index.asp"; }, 3000);
}
function toggleColorModal() {
    buildColorPickerGrid();
    var m = document.getElementById('ccColorModal');
    if (!m) return;
    m.style.display = (m.style.display === 'none') ? 'block' : 'none';
}
(function() {
    var initTab = 'DEVICES';
    try { if (localStorage.getItem('cc_active_tab') === 'HEALTH') initTab = 'HEALTH'; } catch (e) {}
    buildColorPickerGrid();
    loadCcTabTheme(initTab);
})();
var ccAutoTmr=null;
function updateAutoRef(){var c=document.getElementById("chkAutoRef"),s=document.getElementById("selAutoSec");if(!c||!s)return;var on=c.checked,sec=parseInt(s.value,10)||15;try{localStorage.setItem("cc_ar_on",on?"1":"0");localStorage.setItem("cc_ar_sec",String(sec));}catch(e){}if(ccAutoTmr){clearInterval(ccAutoTmr);ccAutoTmr=null;}if(on)ccAutoTmr=setInterval(function(){if(!window.ccRefreshing)triggerRefresh();},sec*1000);}
function triggerRefresh() {
    if (window.ccRefreshing) return;
    window.ccRefreshing = true;
    var btn = document.getElementById('btnRefresh');
    var prevTs = (document.getElementById('lastUpdated') || {}).innerText || '';
    if (btn) { btn.disabled = true; btn.innerText = 'Refreshing...'; }
    pokeRouter('start_command_center_refresh');
    var tries = 0;
    var tmr = setInterval(function() {
        tries++;
        fetch('/user/command_center_data.json?_=' + Date.now())
            .then(function(r) { return r.json(); })
            .then(function(data) {
                var newTs = 'Last Updated: ' + (data.updated || '');
                if ((data.updated && newTs !== prevTs) || tries >= 25) {
                    clearInterval(tmr);
                    loadData();
                    if (btn) { btn.disabled = false; btn.innerText = 'Refresh Now'; }
                    window.ccRefreshing = false;
                }
            })
            .catch(function() {
                if (tries >= 25) {
                    clearInterval(tmr);
                    if (btn) { btn.disabled = false; btn.innerText = 'Refresh Now'; }
                    window.ccRefreshing = false;
                }
            });
    }, 600);
}

function loadData() {
    fetch('/user/command_center_data.json?_=' + Date.now())
        .then(function(r) { return r.json(); })
        .then(function(data) {
            document.getElementById('lastUpdated').innerText =
                'Last Updated: ' + (data.updated || 'Unknown');
            priRouterName = data.primary_router || 'Primary';
            secRouterName = data.secondary_router || '';
            var tEl = document.getElementById('ccMainTitle');
        if (tEl) tEl.innerHTML = 'ccMerlin &mdash; ' + (secRouterName ? 'Multi-Node' : 'Router') + ' Command Center &mdash; Diagnostics, Health &amp; Script Control';
            var pLbl = document.getElementById('priBandLbl');
            if (pLbl) pLbl.innerText = priRouterName + ' Bands:';
            var sRow = document.getElementById('secBandRow');
            var sLbl = document.getElementById('secBandLbl');
            if (sRow && sLbl) {
                sRow.style.display = secRouterName ? 'flex' : 'none';
                sLbl.innerText = secRouterName + ' Bands:';
            }
if(!window.ccPendingCustomHold||Date.now()>window.ccPendingCustomHold)window.ccRouterCustomTags=data.custom_labels||[];refreshCustomTagUI();
var _sm=(selectedClient&&document.getElementById("diagDrawer")&&document.getElementById("diagDrawer").style.display!=="none")?selectedClient.mac.toUpperCase():"";
            window.lastClientData = data; renderNodesSettings(data); allClients = data.clients || [];
for(var i=0;i<allClients.length;i++){var p=(window.ccPendingTags||{})[(allClients[i].mac||"").toUpperCase()];if(p&&p.exp>Date.now())allClients[i].dtype=p.val;}
            var nowTs = Date.now();
            for (var pi = 0; pi < allClients.length; pi++) {
                var pm = (allClients[pi].mac || '').toUpperCase();
                if (window.ccPendingTags && window.ccPendingTags[pm]) {
                    if (window.ccPendingTags[pm].exp > nowTs) allClients[pi].dtype = window.ccPendingTags[pm].val;
                    else delete window.ccPendingTags[pm];
                }
            }
            renderTable();
            var savedOut = document.getElementById('diagOutput').innerText;
        if(_sm){curIdx=-1;for(var _k=0;_k<allClients.length;_k++){if((allClients[_k].mac||"").toUpperCase()===_sm){curIdx=_k;break;}}}
        if (curIdx !== -1) { selectDevice(curIdx, true); document.getElementById("diagOutput").innerText = savedOut; }
        });
}

function setFilter(f, el) {
    if (f === 'WIRED') { selectedBands = []; var bbs = document.getElementsByClassName('band-btn'); for (var j = 0; j < bbs.length; j++) bbs[j].classList.remove('active'); }
    closeDrawer();
    activeFilter = f;
    var btns = document.getElementsByClassName('filter-btn');
    for (var i = 0; i < btns.length; i++) btns[i].classList.remove('active');
    el.classList.add('active');
    saveDevView();
    renderTable();
}

function toggleBand(b, el) {
    closeDrawer();
    var idx = selectedBands.indexOf(b);
    if (idx === -1) {
        selectedBands.push(b);
        el.classList.add('active');
    } else {
        selectedBands.splice(idx, 1);
        el.classList.remove('active');
    }
    saveDevView();
    renderTable();
}

function fmtUptime(sec) {
    if (!sec || sec <= 0) return '0s';
    var h = Math.floor(sec / 3600);
    var m = Math.floor((sec % 3600) / 60);
    var s = sec % 60;
    if (h > 0) return h + 'h ' + m + 'm';
    if (m > 0) return m + 'm ' + s + 's';
    return s + 's';
}

function fmtMbps(kbps) {
    if (!kbps || kbps <= 0) return '0 Mbps';
    return (kbps / 1000).toFixed(1) + ' Mbps';
}

function fmtFails(f, t) {
    var fs = (f >= 1000000) ? ((f / 1000000).toFixed(1).replace(/\.0$/, '') + 'M') : ((f >= 10000) ? ((f / 1000).toFixed(1).replace(/\.0$/, '') + 'k') : String(f));
    if (!t || t <= 0) return fs + ' fails';
    return fs + ' fails<br>(' + ((f / t) * 100).toFixed(1) + '%)';
}

function mountInlineDrawer(rowEl, drawerEl, trId, colSpan) {
    if (!rowEl || !drawerEl) return;
    var oldTr = document.getElementById(trId);
    if (oldTr && oldTr.parentNode) oldTr.parentNode.removeChild(oldTr);
    var tr = document.createElement('tr');
    tr.id = trId;
    var td = document.createElement('td');
    td.colSpan = colSpan;
    td.style.padding = '8px 6px';
    td.style.background = '#2b3337';
    drawerEl.style.marginTop = '0';
    drawerEl.style.marginBottom = '0';
    drawerEl.style.display = 'block';
    td.appendChild(drawerEl);
    tr.appendChild(td);
    rowEl.parentNode.insertBefore(tr, rowEl.nextSibling);
}
function parkInlineDrawer(drawerEl, trId) {
    if (drawerEl) {
        drawerEl.style.display = 'none';
        document.body.appendChild(drawerEl);
    }
    var oldTr = document.getElementById(trId);
    if (oldTr && oldTr.parentNode) oldTr.parentNode.removeChild(oldTr);
}
function selectDevice(idx, keepOpen) {
    if (!keepOpen && selectedClient && selectedClient === allClients[idx] && document.getElementById("inlineDiagTr")) { closeDrawer(); return; }
    selectedClient = allClients[idx];
    if (!selectedClient) return;
    var rows = document.getElementById('clientRows').getElementsByTagName('tr');
    for (var i = 0; i < rows.length; i++) rows[i].classList.remove('selected');
    var rowEl = document.getElementById('devRow_' + idx);
    if (rowEl) rowEl.classList.add('selected');
    mountInlineDrawer(rowEl, document.getElementById('diagDrawer'), 'inlineDiagTr', 4);
    document.getElementById('diagDrawer').style.display = 'block';
    var blkTag = selectedClient.blocked
        ? (' [' + (selectedClient.flags || 'BLOCKED') + ']') : '';
    document.getElementById('diagTitle').innerHTML = 'Selected: ' +
        (selectedClient.band === 'Wired' ? ethSvg : '') +
        selectedClient.name + ' (' + selectedClient.ip + ' | ' +
        selectedClient.mac + ' | ' + selectedClient.router + ' &bull; ' + (selectedClient.band || '') + ' (' + selectedClient.iface + ')' + blkTag;
        selectedClient.iface + ')' + blkTag;

    var isWired = (selectedClient.band === 'Wired');
    var kBtn = document.getElementById('btnKickWifi');
    if (kBtn) kBtn.style.display = isWired ? 'none' : 'inline-block';
    var rBtn = document.getElementById('btnRfWifi');
    if (rBtn) rBtn.style.display = isWired ? 'none' : 'inline-block';

    var bBtn = document.getElementById('btnBlockToggle');
    var wBtn = document.getElementById('btnBlockWan');
    var lBtn = document.getElementById('btnBlockLan');
    var wfBtn = document.getElementById('btnBlockWifi');
    if (bBtn) {
        bBtn.classList.toggle('cc-restore-btn', !!selectedClient.blocked);
        if (selectedClient.blocked) {
            var fStr = selectedClient.flags || '';
            bBtn.innerText = (fStr.indexOf('WAN Only') !== -1)
                ? 'Restore WAN Access'
                : ((fStr.indexOf('LAN Only') !== -1)
                    ? 'Restore LAN Access'
                    : ((fStr.indexOf('Wi-Fi Only') !== -1)
                        ? 'Restore Wi-Fi Access' : 'Restore All Access'));
            bBtn.style.background = 'rgba(63,185,80,0.18)';
            bBtn.style.color = '#56d364';
            bBtn.style.borderColor = 'rgba(63,185,80,0.45)';
            if (wBtn) wBtn.style.display = 'none';
            if (lBtn) lBtn.style.display = 'none';
            if (wfBtn) wfBtn.style.display = 'none';
        } else {
            bBtn.innerText = 'Block All Access';
            bBtn.style.background = 'rgba(248,81,73,0.16)';
            bBtn.style.color = '#ff7b72';
            bBtn.style.borderColor = 'rgba(248,81,73,0.45)';
            if (wBtn) wBtn.style.display = 'inline-block';
            if (lBtn) lBtn.style.display = 'inline-block';
            if (wfBtn) wfBtn.style.display = isWired ? 'none' : 'inline-block';
        }
    }
    document.getElementById('diagOutput').innerText =
        'Tap a diagnostic button below to inspect ' + selectedClient.name + '.';
}

function closeDrawer() {
    selectedClient = null;
    parkInlineDrawer(document.getElementById('diagDrawer'), 'inlineDiagTr');
    if (activePollTimer) { clearInterval(activePollTimer); activePollTimer = null; }
}

function runDiag(act, onComplete) {
    if (!selectedClient) return;
    var label = selectedClient.name + ' (' + selectedClient.ip + ' | ' + selectedClient.mac + ')';
    if (act === 'kick' && !confirm('Kick & re-auth ' + label + '?')) return;
    if (activePollTimer) { clearInterval(activePollTimer); activePollTimer = null; }
    var reqId = (Date.now() % 100000).toString();
    var cleanMac = selectedClient.mac.replace(/:/g, '');
    var rIdx = (secRouterName && selectedClient.router === secRouterName) ? '1' : '0';
    var payload = 'start_cc_d_' + act + '_' + rIdx + '_' + selectedClient.iface + '_' + cleanMac + '_' + selectedClient.ip + '_' + reqId;
    var outBox = document.getElementById('diagOutput');
    outBox.innerText = 'Running ' + act + ' for ' + label + '...';
if(typeof _ci!=="undefined"&&_ci!==-1)selectDevice(_ci);
    pokeRouter(payload);
    var tries = 0;
    activePollTimer = setInterval(function() {
        tries++;
        fetch('/user/command_center_diag.json?_=' + Date.now())
            .then(function(r) { return r.text(); })
            .then(function(txt) {
                if (txt && txt.indexOf('[REQ:' + reqId + ']') !== -1) {
                    clearInterval(activePollTimer); activePollTimer = null;
                    outBox.innerText = txt;
                    if (typeof onComplete === 'function') onComplete();
                } else if (tries >= 35) {
                    clearInterval(activePollTimer); activePollTimer = null;
                    outBox.innerText = 'Timed out waiting for response.';
                }
            });
    }, 500);
}
function toggleBlock(mode) {
    if (!selectedClient) return;
    var isBlk = !!selectedClient.blocked;
    var act = isBlk ? 'unblock' : (mode || 'block');
    var label = selectedClient.name + ' (' + selectedClient.ip + ' | ' + selectedClient.mac + ')';
    var scope = (act === 'blockwan') ? 'WAN access' : ((act === 'blocklan') ? 'LAN access' : ((act === 'blockwifi') ? 'Wi-Fi access' : 'all access (LAN & WAN)'));
    var msg = isBlk ? ('Restore access for ' + label + '?') : ('Block ' + scope + ' for ' + label + '?');
    if (!confirm(msg)) return;
    runDiag(act, function() {
        if (selectedClient) {
            selectedClient.blocked = (act !== 'unblock');
            selectedClient.flags = (act === 'unblock') ? 'Restored' : ((act === 'blockwan') ? 'BLOCKED: WAN Only' : ((act === 'blocklan') ? 'BLOCKED: LAN Only' : ((act === 'blockwifi') ? 'BLOCKED: Wi-Fi Only' : 'BLOCKED: All Access')));
            renderTable();
        }
        if ((document.getElementById('chkAutoRef') || {}).checked) { setTimeout(loadData, 6000); }
    });
}
function setDeviceTag(val) {
    if (!selectedClient || !val) return;
    var wrap = document.getElementById('customTagWrap');
    var inp = document.getElementById('customTagInput');
    if (val === 'CUSTOM') {
        if (wrap) {
            wrap.style.display = 'inline-flex';
            if (inp) { inp.value = ""; inp.focus(); }
        }
        return;
    }
    if (wrap) wrap.style.display = 'none';
    sendDeviceTag(val);
}
function applyCustomTag() {
    var inp = document.getElementById('customTagInput');
    var wrap = document.getElementById('customTagWrap');
    if (!inp) return;
    var v = inp.value.replace(/[^A-Za-z0-9 &\/_-]/g, '').trim();
    if (!v) return;
var _a=getSavedCustomTags();if(_a.indexOf(v)===-1){_a.push(v);setSavedCustomTags(_a);}
var _ch="";for(var _i=0;_i<v.length&&_i<18;_i++)_ch+=("0"+v.charCodeAt(_i).toString(16)).slice(-2);
    if (wrap) wrap.style.display = 'none';
    sendDeviceTag(v);
}
window.ccPendingTags = window.ccPendingTags || {};
function sendDeviceTag(tagVal) {
    if (!selectedClient) return;
    var cleanMac = selectedClient.mac.replace(/:/g, '');
    var hex = '';
    for (var i = 0; i < tagVal.length && i < 18; i++) {
        hex += ("0" + tagVal.charCodeAt(i).toString(16)).slice(-2);
    }
    var disp = (tagVal === "NONE") ? "" : ((tagVal === "AUTO") ? "General Device" : tagVal);
    window.ccPendingTags[selectedClient.mac.toUpperCase()] = { val: disp, exp: Date.now() + 25000 };
    selectedClient.dtype = disp;
    var _ci=allClients.indexOf(selectedClient);
    var lblMsg = (tagVal === "NONE") ? "No Label" : ((tagVal === "AUTO") ? "Auto-Detect" : tagVal);
    var out = document.getElementById("diagOutput");
    if (out) out.innerText = "Saved permanent label [" + lblMsg + "] for " + selectedClient.name + " (" + selectedClient.mac + ").";
    if (_ci !== -1) { selectDevice(_ci, true); if (out) document.getElementById("diagOutput").innerText = "Saved permanent label [" + lblMsg + "] for " + selectedClient.name + " (" + selectedClient.mac + ")."; }
    renderTable();
    var cmds = ["start_cc_t0_" + cleanMac];
    for (var j = 0; j < hex.length; j += 14) cmds.push("start_cc_t1_" + hex.substr(j, 14));
    cmds.push("start_cc_t2_save");
    (function sendNext(idx){ if(idx>=cmds.length) return; pokeRouter(cmds[idx]); setTimeout(function(){ sendNext(idx+1); }, 250); })(0);
    return;
    var disp = (tagVal === "NONE") ? "" : ((tagVal === "AUTO") ? "General Device" : tagVal);
    window.ccPendingTags[selectedClient.mac.toUpperCase()] = { val: disp, exp: Date.now() + 25000 };
    selectedClient.dtype = disp;
var _ci=allClients.indexOf(selectedClient);
    var lblMsg = (tagVal === 'NONE') ? 'No Label' : ((tagVal === 'AUTO') ? 'Auto-Detect' : tagVal);
    var out = document.getElementById('diagOutput');
    if (out) out.innerText = 'Saved permanent label [' + lblMsg + '] for ' + selectedClient.name + ' (' + selectedClient.mac + ').';
    renderTable();
if(typeof _ci!=="undefined"&&_ci!==-1)selectDevice(_ci);
    pokeRouter(payload);
    setTimeout(loadData, 10000);
}
function toggleCat() {
    if (!selectedClient) return;
    var nextCat = (selectedClient.cat === 'IoT') ? 'Non IoT' : 'IoT';
    var label = selectedClient.name + ' (' + selectedClient.ip +
        ' | ' + selectedClient.mac + ')';
    if (!confirm('Relabel ' + label + ' as ' + (nextCat === 'Non IoT' ? 'Non IoT' : nextCat) + '?')) return;
    if (activePollTimer) { clearInterval(activePollTimer); activePollTimer = null; }
    var reqId = (Date.now() % 100000).toString();
    var cleanMac = selectedClient.mac.replace(/:/g, '');
    var payload = 'cc_d_setcat_' + (nextCat === 'Non IoT' ? 'Regular' : nextCat) + '_' +
        selectedClient.iface + '_' + cleanMac + '_' +
        selectedClient.ip + '_' + reqId;
    document.getElementById('diagOutput').innerText =
        'Relabeling ' + label + ' as ' + (nextCat === 'Non IoT' ? 'Non IoT' : nextCat) + '...';
if(typeof _ci!=="undefined"&&_ci!==-1)selectDevice(_ci);
    pokeRouter(payload);
    var tries = 0;
    activePollTimer = setInterval(function() {
        tries++;
        fetch('/user/command_center_diag.json?_=' + Date.now())
            .then(function(r) { return r.text(); })
            .then(function(txt) {
                if (txt && txt.indexOf('[REQ:' + reqId + ']') !== -1) {
                    clearInterval(activePollTimer);
                    activePollTimer = null;
                    loadData();
                    closeDrawer();
                } else if (tries >= 35) {
                    clearInterval(activePollTimer);
                    activePollTimer = null;
                }
            });
    }, 500);
}

var devSort={col:3,key:'rssi',dir:'desc'},hltSort={col:1,key:'name',dir:'asc'};
function saveDevView(){try{localStorage.setItem('cc_dev_view',JSON.stringify({sort:devSort,flt:activeFilter,bands:selectedBands,q:(document.getElementById('devSearch')||{}).value||''}));}catch(e){}}
function resetDevView(){devSort={col:3,key:'rssi',dir:'desc'};activeFilter='ALL';selectedBands=[];try{localStorage.removeItem('cc_dev_view');}catch(e){}var sq=document.getElementById('devSearch');if(sq)sq.value='';syncSortUI('dev',4,devSort);renderTable();}
function syncFilterUI(){var bs=document.getElementsByClassName('filter-btn');for(var i=0;i<bs.length;i++){var oc=bs[i].getAttribute('onclick')||'';bs[i].classList.toggle('active',oc.indexOf("'"+activeFilter+"'")!==-1);}var bbs=document.getElementsByClassName('band-btn');for(var j=0;j<bbs.length;j++){var boc=bbs[j].getAttribute('onclick')||'';var on=false;for(var k=0;k<selectedBands.length;k++){if(boc.indexOf("'"+selectedBands[k]+"'")!==-1)on=true;}bbs[j].classList.toggle('active',on);}var _wHide=(activeFilter==='WIRED');var _brs=document.querySelectorAll('#priBandRow,#secBandRow,[id^="satBandRow"]');for(var _r=0;_r<_brs.length;_r++){if(_brs[_r].id==='secBandRow'&&!_brs[_r].querySelector('.band-btn'))continue;_brs[_r].style.display=_wHide?'none':'flex';}}
function ipNum(ip){var p=(ip||'0.0.0.0').split('.');return((+p[0]||0)*16777216)+((+p[1]||0)*65536)+((+p[2]||0)*256)+(+p[3]||0);}
function devVal(c,k){
  if(k==='name')return(c.name||'').toLowerCase();if(k==='ip')return ipNum(c.ip);if(k==='mac')return(c.mac||'').toLowerCase();if(k==='uptime')return Number(c.uptime)||0;
  if(k==='chan')return Number(c.chan)||0;if(k==='band')return(c.band||'').toLowerCase();if(k==='ssid')return(c.ssid||'').toLowerCase();if(k==='router')return(c.router||'').toLowerCase();
  if(k==='iface')return(c.iface||'').toLowerCase();if(k==='cat')return(c.cat||'').toLowerCase();if(k==='dtype')return(c.dtype||'').toLowerCase();
  if(k==='rssi')return(c.band==='Wired'||!c.rssi)?-999:Number(c.rssi);if(k==='snr')return(c.band==='Wired')?-999:(Number(c.snr)||0);if(k==='noise')return(c.band==='Wired')?-999:(Number(c.noise)||-92);
  if(k==='tx')return Number(c.tx_kbps)||0;if(k==='rx')return Number(c.rx_kbps)||0;if(k==='fail')return Number(c.tx_fail)||0;if(k==='tot')return Number(c.tx_tot)||0;
  if(k==='fpct')return(c.tx_tot>0)?(c.tx_fail/c.tx_tot):0;if(k==='flags')return(c.flags==='0x4008')?1:0;if(k==='blk')return c.blocked?1:0;return 0;
}
function sortDevIdx(arr){var idx=[],m=devSort.dir==='asc'?1:-1;for(var i=0;i<arr.length;i++)idx.push(i);idx.sort(function(a,b){var va=devVal(arr[a],devSort.key),vb=devVal(arr[b],devSort.key);return(va<vb?-1:(va>vb?1:0))*m;});return idx;}
function hltVal(s,k){if(k==='name')return(s.name||'').toLowerCase();if(k==='path')return(s.path||'').toLowerCase();if(k==='info')return(s.info||'').toLowerCase();if(k==='node')return(s.node||'').toLowerCase();if(k==='type')return s.editable?0:1;if(k==='syn')return(s.syntax==='OK')?1:0;return 0;}
function sortHltIdx(arr){var idx=[],m=hltSort.dir==='asc'?1:-1;for(var i=0;i<arr.length;i++)idx.push(i);idx.sort(function(a,b){var va=hltVal(arr[a],hltSort.key),vb=hltVal(arr[b],hltSort.key);return(va<vb?-1:(va>vb?1:0))*m;});return idx;}
function setDevSort(col,k,flip){var _s=document.querySelector('#devTh'+col+' select');if(!k&&_s)k=_s.value;if(flip&&devSort.col===col)devSort.dir=(devSort.dir==='asc'?'desc':'asc');else{devSort.col=col;if(k)devSort.key=k;}saveDevView();syncSortUI('dev',4,devSort);renderTable();}
function setHltSort(col,k,flip){var _s=document.querySelector('#hltTh'+col+' select');if(!k&&_s)k=_s.value;if(flip&&hltSort.col===col)hltSort.dir=(hltSort.dir==='asc'?'desc':'asc');else{hltSort.col=col;if(k)hltSort.key=k;}syncSortUI('hlt',3,hltSort);if(window.lastHealthScripts)renderHltRows(window.lastHealthScripts);}
function syncSortUI(p,n,st){for(var i=1;i<=n;i++){var w=document.getElementById(p+'Th'+i),b=document.getElementById(p+'Dir'+i),s=w?w.querySelector('select'):null;if(w)w.classList.toggle('cc-th-active',st.col===i);if(b)b.textContent=(st.col===i&&st.dir==='desc')?'↓':'↑';if(s&&st.col===i)s.value=st.key;}}
function renderTable() {
var _keepMac=(selectedClient&&document.getElementById("diagDrawer")&&document.getElementById("diagDrawer").style.display!=="none")?selectedClient.mac:"";
    var q = (document.getElementById('searchBox').value || '').toLowerCase();
    var reopenMac = (selectedClient && document.getElementById('inlineDiagTr')) ? selectedClient.mac : '';
    parkInlineDrawer(document.getElementById('diagDrawer'), 'inlineDiagTr');
    var tbody = document.getElementById('clientRows');
    var html = '';
    var cntAll = 0, cntIoT = 0, cntReg = 0, cntWeak = 0, cntWired = 0, cntBlk = 0;

var _dIdx=sortDevIdx(allClients);for(var _ii=0;_ii<_dIdx.length;_ii++){var i=_dIdx[_ii];
        var c = allClients[i];
        var isWeak = (c.rssi <= -73 && c.rssi !== 0) || (c.flags === '0x4008');
        if (c.blocked) {
            cntBlk++;
        } else {
            cntAll++;
            if (c.cat === 'IoT') cntIoT++; else cntReg++;
            if (isWeak) cntWeak++;
            if (c.band === 'Wired') cntWired++;
        }

        if (activeFilter === 'BLOCKED') {
            if (!c.blocked) continue;
        } else if (c.blocked) {
            continue;
        }
        if (activeFilter === 'IOT' && c.cat !== 'IoT') continue;
        if (activeFilter === 'REG' && c.cat === 'IoT') continue;
        if (activeFilter === 'WEAK' && !isWeak) continue;
        if (activeFilter === 'WIRED' && c.band !== 'Wired') continue;
        if (selectedBands.length > 0 &&
            selectedBands.indexOf(c.router + ':' + (c.band || '')) === -1) continue;

        var hay = (c.name + ' ' + c.ip + ' ' + c.mac + ' ' +
            c.ssid + ' ' + c.router + ' ' + (c.band || '')).toLowerCase();
        if (q && hay.indexOf(q) === -1) continue;

        var rCls = 'rssi-good';
        if (c.rssi <= -73) rCls = 'rssi-bad';
        else if (c.rssi <= -66) rCls = 'rssi-warn';

        var snrVal = c.snr || 0;
        var sCls = (snrVal >= 25) ? 'rssi-good'
            : ((snrVal >= 15) ? 'rssi-warn' : 'rssi-bad');

                var rBadge = (secRouterName && c.router === secRouterName)
            ? '<span class="badge b-et8">' + c.router + '</span>'
            : '<span class="badge b-axe">' + c.router + '</span>';
        var cBadge = (c.cat === 'IoT') ? '<span class="badge b-iot">IoT</span>' : '';
        var tPill = c.dtype ? (' <span style="display:inline-block;padding:2px 7px;border-radius:10px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:var(--cc-subtext);border:1px solid #4c585c;">' + c.dtype + '</span>') : '';
        cBadge += tPill;
        var bLbl = (c.band === 'Wired') ? (ethSvg + c.band) : (wifiSvg + c.band + (c.chan ? (' &bull; Ch ' + c.chan) : ''));
        var bPill = c.band
            ? '<span style="display:inline-block;padding:1px 6px;' +
              'border-radius:999px;font-size:10px;font-weight:600;' +
              'background:#3d474b;color:#adbac7;border:1px solid #566368;' +
              'margin-right:5px;vertical-align:middle;">' + bLbl + '</span>'
            : '';
        var flgHtml = c.blocked
            ? '<span class="rssi-bad">' + (c.flags || 'BLOCKED') + '</span>'
            : ((c.flags === '0x4008')
                ? '<span class="rssi-bad">0x4008 (UNAUTH!)</span>' : c.flags);

        var col1Sub = (c.band === 'Wired')
            ? ('Ethernet LAN (' + c.iface + ')')
            : ('Connected: ' + fmtUptime(c.uptime));
        var col3Html = (c.band === 'Wired')
            ? '<td><span style="color:#3fb950;font-weight:bold;font-size:13px;">' +
              'Wired LAN</span><br><span style="color:#c2ccd0;font-size:11px;">' +
              '1 Gbps Link</span></td>'
            : '<td><span class="' + rCls + '" style="font-size:13px;">' +
              c.rssi + ' dBm</span> <span style="color:#c2ccd0;">&bull;</span> ' +
              '<span class="' + sCls + '" style="font-size:11px;">SNR ' +
              snrVal + 'dB</span> <span style="color:#c2ccd0;font-size:11px;">' +
              '&bull; N:' + (c.noise || -92) + '</span><br>' +
              '<span style="font-size:11px;">Tx ' + fmtMbps(c.tx_kbps) +
              ' / Rx ' + fmtMbps(c.rx_kbps) + '</span></td>';

        html += '<tr id="devRow_' + i + '" onclick="selectDevice(' + i + ');">' +
            '<td><strong>' + c.name +
            '</strong><br><span style="color:#c2ccd0;font-size:11px;">' +
            c.ip + '<br>' + c.mac + '</span><br>' +
            '<span style="color:#79c0ff;font-size:11px;">' + col1Sub + '</span></td>' +
            '<td>' + rBadge + ' ' + cBadge + '<br>' + bPill +
            '<span style="color:#c2ccd0;font-size:11px;vertical-align:middle;">' +
            c.ssid + ' (' + c.iface + ')</span></td>' +
            col3Html +
            '<td>' + fmtFails(c.tx_fail, c.tx_tot) +
            '<br><span style="font-size:11px;">' + flgHtml + '</span></td>' +
            '</tr>';
    }

    document.getElementById('cntAll').innerText = cntAll;
    document.getElementById('cntIoT').innerText = cntIoT;
    document.getElementById('cntReg').innerText = cntReg;
    document.getElementById('cntWeak').innerText = cntWeak;
    var cwEl = document.getElementById('cntWired');
    if (cwEl) cwEl.innerText = cntWired;
    syncSortUI('dev',4,devSort);syncFilterUI();
    document.getElementById('cntBlk').innerText = cntBlk;
    tbody.innerHTML = html ||
        '<tr><td colspan="4" style="text-align:center;color:#c2ccd0;' +
        'padding:16px;">No matching devices found.</td></tr>';
}
var activeMainTab = (function(){try{return localStorage.getItem('cc_active_tab')||'DEVICES';}catch(e){return 'DEVICES';}})();
var currentEditPath = '';
var currentEditIdx = -1;
var currentEditNode = 'axe';
var currentEditEditable = false;

function getSavedCustomTags(){var raw=window.ccRouterCustomTags||[];var s=document.getElementById("selDeviceTag"),b={};if(s){for(var i=0;i<s.options.length;i++){var o=s.options[i];if((!o.parentNode||o.parentNode.id!=="ccSavedTagGrp")&&o.value&&o.value!=="CUSTOM"&&o.value!=="AUTO"&&o.value!=="NONE")b[o.value.toLowerCase()]=1;}}return raw.filter(function(x){return x&&!b[x.toLowerCase()];});}
function setSavedCustomTags(a){window.ccRouterCustomTags=a;window.ccPendingCustomHold=Date.now()+18000;refreshCustomTagUI();}
function delCustomTag(i){var a=getSavedCustomTags(),t=a[i];if(!t)return;a.splice(i,1);setSavedCustomTags(a);var h="";for(var x=0;x<t.length&&x<18;x++)h+=("0"+t.charCodeAt(x).toString(16)).slice(-2);pokeRouter("start_cc_d_tag_DEL_"+h);}
var ccNodeMeta = {key:"", user:"", port:"22", key_path:"/jffs/configs/id_dropbear_cc"};
var ccEditOldIp = "";
function toHexStr(s){var h="";for(var i=0;i<s.length;i++)h+=("0"+s.charCodeAt(i).toString(16)).slice(-2);return h;}
function sendNodeCmd(payload, cb){
  var hex = toHexStr(payload);
  var cmds = ["start_cc_n0_init"];
  for(var i=0;i<hex.length;i+=14) cmds.push("start_cc_n1_"+hex.substr(i,14));
  cmds.push("start_cc_n2_run");
  (function next(k){
    if(k>=cmds.length){if(cb)cb();return;}
    pokeRouter(cmds[k]);
    setTimeout(function(){next(k+1);},220);
  })(0);
}
function pollNodeResult(tries){
  if(tries<=0){
    var b=document.querySelector(".cc-node-status-pill");
    if(b){b.style.cssText="margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;font-weight:700;white-space:nowrap;";b.innerText="FAILED — Timed out";}
    return;
  }
  fetch("/user/command_center_node_test.json?t="+Date.now())
    .then(function(r){if(!r.ok)throw 0;return r.json();})
    .then(function(j){
      var b=document.querySelector(".cc-node-status-pill");
      if(b){
        if(j.ok){
          b.style.cssText="margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(46,160,67,0.18);border:1px solid #2ea043;color:#3fb950;font-weight:700;white-space:nowrap;";
          b.innerText="SUCCESS — "+j.msg;
        }else{
          b.style.cssText="margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;font-weight:700;white-space:nowrap;";
          b.innerText="FAILED — "+j.msg;
        }
      }
    }).catch(function(){setTimeout(function(){pollNodeResult(tries-1);},1000);});
}
function loadNodeMeta(){
  fetch("/user/command_center_pubkey.json?t="+Date.now())
    .then(function(r){return r.json();})
    .then(function(j){
      ccNodeMeta=j;
      var pk=document.getElementById("ccNodePubKey");
      if(pk) pk.value=j.key||"";
      var db=document.getElementById("ccDetectedNodesBar");
      if(db){
        db.innerHTML="";
        if(j.detected && j.detected.length){
          var lbl=document.createElement("div");
          lbl.style.cssText="font-size:10px;color:#3fb950;margin-bottom:4px;";
          lbl.innerText="Auto-Detected LAN ASUS Nodes / APs (click to fill):";
          db.appendChild(lbl);
          var row=document.createElement("div");
          row.style.cssText="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px;";
          for(var i=0;i<j.detected.length;i++){
            (function(nd){
              var b=document.createElement("button");
              b.type="button";
              b.className="cc-btn";
              b.style.cssText="padding:3px 9px;font-size:10px;border-color:#2ea043;color:#3fb950;";
              b.innerText="+ "+nd.name+" ("+nd.ip+")";
              b.onclick=function(){var el=document.getElementById("ccNodeIpIn");if(el)el.value=nd.ip;};
              row.appendChild(b);
            })(j.detected[i]);
          }
          db.appendChild(row);
        }
      }
    }).catch(function(){});
}
function openNodeForm(ip){
  var f=document.getElementById("ccNodeFormBox");
  if(!f)return;
  ccEditOldIp = ip || "";
  f.style.display="block";
  document.getElementById("ccNodeFormTitle").innerText = ip ? ("Edit Node: "+ip) : "Add / Configure New Node or AP";
  document.getElementById("ccNodeIpIn").value = ip || "";
  document.getElementById("ccNodeUserIn").value = ip ? (ccNodeMeta.user || "") : "";
  document.getElementById("ccNodePortIn").value = ccNodeMeta.port || "22";
  document.getElementById("ccNodeKeyIn").value = ccNodeMeta.key_path || "/jffs/configs/id_dropbear_cc";
  loadNodeMeta();
}
function closeNodeForm(){
  var f=document.getElementById("ccNodeFormBox");
  if(f) f.style.display="none";
}
function copyNodePubKey(){
  var pk=document.getElementById("ccNodePubKey");
  if(!pk)return;
  pk.select();
  try{document.execCommand("copy");}catch(e){}
  if(navigator.clipboard) navigator.clipboard.writeText(pk.value).catch(function(){});
  var m=document.getElementById("settingsNodeMsg");
  if(m){m.style.color="#3fb950";m.innerText="Public SSH key copied! Paste into target node Administration -> System -> Authorized Keys.";}
}
function saveAndTestNode(){
  var ip=(document.getElementById("ccNodeIpIn").value||"").trim();
  var u=(document.getElementById("ccNodeUserIn").value||"").trim();
  var p=(document.getElementById("ccNodePortIn").value||"22").trim();
  var k=(document.getElementById("ccNodeKeyIn").value||"").trim();var pw=(document.getElementById("ccNodePassIn")?document.getElementById("ccNodePassIn").value:"");
  var m=document.getElementById("settingsNodeMsg");
  if(!ip){if(m){m.style.color="#ff7b72";m.innerText="Enter a valid Node IP address.";}return;}
  if(m){m.style.color="#58a6ff";m.innerText="Testing SSH & saving "+ip+"...";}
  sendNodeCmd("save_node|"+ccEditOldIp+"|"+ip+"|"+u+"|"+p+"|"+k+"|"+pw, function(){
    if(document.getElementById("ccNodePassIn"))document.getElementById("ccNodePassIn").value="";setTimeout(function(){pollNodeResult(12);},2500);
  });
}
function toggleNodeDrawer(ip){
  var dr=document.getElementById("ccNodeDrawer_"+ip.replace(/\./g,"_"));
  if(!dr)return;
  if(dr.style.display==="none"||!dr.style.display){
    if(!ccNodeMeta.key)loadNodeMeta();
    dr.style.display="block";
    var ta=dr.querySelector("textarea");if(ta)ta.value=ccNodeMeta.key||"Loading public key...";
    var meta=dr.querySelector(".cc-nd-meta");if(meta)meta.innerText="User: "+(ccNodeMeta.user||"-")+"  |  Port: "+(ccNodeMeta.port||"22")+"  |  Key: "+(ccNodeMeta.key_path||"/jffs/configs/id_dropbear_cc");
  }else{dr.style.display="none";}
}
function renderNodesSettings(d){
  var box=document.getElementById("settingsNodesList");
  if(!box||!d)return;
  if(!ccNodeMeta.key)loadNodeMeta();
  box.innerHTML="";
  var pRow=document.createElement("div");
  pRow.style.cssText="display:flex;justify-content:space-between;align-items:center;padding:8px 10px;background:rgba(0,0,0,0.2);border:1px solid #30363d;border-radius:6px;";
  pRow.innerHTML="<div style=\"display:flex;align-items:center;\"><strong style=\"color:#e6edf3;font-size:13px;\">"+(d.primary_router||"Primary Router")+"</strong><span style=\"margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(46,160,67,0.18);border:1px solid #2ea043;color:#3fb950;font-weight:700;white-space:nowrap;\">Primary</span></div><span style=\"font-size:12px;color:#8b949e;\">Local Host</span>";
  box.appendChild(pRow);
  var sats=d.satellites||[];
  for(var i=0;i<sats.length;i++){
    (function(s){
      var wrap=document.createElement("div");
      wrap.style.cssText="background:rgba(0,0,0,0.2);border:1px solid #30363d;border-radius:6px;overflow:hidden;";
      var row=document.createElement("div");
      row.style.cssText="display:flex;justify-content:space-between;align-items:center;padding:8px 10px;flex-wrap:wrap;gap:8px;";
      var info=document.createElement("div");
      info.style.cssText="display:flex;align-items:center;gap:8px;flex-wrap:wrap;";
      info.innerHTML="<strong style=\"color:#e6edf3;font-size:13px;\">"+(s.name||"Satellite Node")+"</strong> <span style=\"font-size:12px;color:#c9d1d9;\">"+s.ip+"</span> <span class=\"cc-node-status-pill\" data-ip=\""+s.ip+"\" style=\"margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(46,160,67,0.18);border:1px solid #2ea043;color:#3fb950;font-weight:700;white-space:nowrap;\">SUCCESS — Connected</span>";
      var btns=document.createElement("div");
      btns.style.cssText="display:flex;gap:6px;";
      var bDet=document.createElement("button");
      bDet.type="button";bDet.className="cc-btn";bDet.style.cssText="padding:3px 9px;font-size:11px;";bDet.innerText="Details";
      bDet.onclick=function(){toggleNodeDrawer(s.ip);};
      var bTest=document.createElement("button");
      bTest.type="button";bTest.className="cc-btn";bTest.style.cssText="padding:3px 9px;font-size:11px;";bTest.innerText="Test SSH";
      bTest.onclick=function(){testManagedNode(s.ip);};
      btns.appendChild(bDet);btns.appendChild(bTest);row.appendChild(info);row.appendChild(btns);wrap.appendChild(row);
      var dr=document.createElement("div");
      dr.id="ccNodeDrawer_"+s.ip.replace(/\./g,"_");
      dr.style.cssText="display:none;padding:10px 12px;background:rgba(13,17,23,0.75);border-top:1px solid #30363d;font-size:11px;color:#c9d1d9;";
      dr.innerHTML="<div class=\"cc-nd-meta\" style=\"color:#e6edf3;font-size:13.5px;margin-bottom:8px;font-family:monospace;\"></div><div style=\"display:flex;justify-content:space-between;align-items:center;margin-bottom:4px;\"><span style=\"color:#e6edf3;font-size:12.5px;font-weight:600;\">Authorized Public SSH Key (ccMerlin):</span><button type=\"button\" class=\"cc-btn\" style=\"padding:2px 8px;font-size:10px;\" onclick=\"var t=this.parentNode.nextSibling;t.select();document.execCommand('copy');this.innerText='Copied!';\">Copy Key</button></div><textarea readonly rows=\"5\" style=\"width:100%;min-height:84px;box-sizing:border-box;background:#0d1117;color:#e6edf3;border:1px solid #30363d;border-radius:5px;padding:9px;font-size:12.5px;font-family:monospace;line-height:1.45;resize:vertical;\"></textarea>";
      wrap.appendChild(dr);box.appendChild(wrap);
    })(sats[i]);
  }
}
function testManagedNode(ip){
  var pills=document.querySelectorAll(".cc-node-status-pill");
  for(var i=0;i<pills.length;i++){
    if(pills[i].getAttribute("data-ip")===ip){
      pills[i].style.cssText="margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(88,166,255,0.16);border:1px solid #58a6ff;color:#79c0ff;font-weight:700;white-space:nowrap;";
      pills[i].innerText="Testing SSH...";
    }
  }
  sendNodeCmd("test_ip|"+ip, function(){
    setTimeout(function(){pollNodeResult(12);},2500);
  });
}
function removeManagedNode(ip,nm){
  if(!confirm("Remove node "+nm+" ("+ip+") from ccMerlin?"))return;
  var m=document.getElementById("settingsNodeMsg");
  if(m){m.style.color="#ff7b72";m.innerText="Removing "+ip+" & stripping SSH key...";}
  sendNodeCmd("del_ip|"+ip, function(){
    var tries=0;
    var chk=setInterval(function(){
      tries++;
      var x=new XMLHttpRequest();
      x.open("GET","/user/command_center.json?_="+Date.now(),true);
      x.onreadystatechange=function(){
        if(x.readyState===4 && x.status===200){
          var stillThere=x.responseText.indexOf('"ip":"'+ip+'"')!==-1;
          if(!stillThere || tries>=12){
            clearInterval(chk);
            loadData();
            if(m){m.style.color="#3fb950";m.innerText="Removed "+ip+".";}
          }
        }
      };
      x.send();
    },1000);
  });
}
function refreshCustomTagUI(){if(typeof renderNodesSettings==="function"&&window.lastClientData)renderNodesSettings(window.lastClientData);var a=getSavedCustomTags(),s=document.getElementById("selDeviceTag"),b=document.getElementById("settingsCustomTagList");if(s){var g=document.getElementById("ccSavedTagGrp");if(!g){g=document.createElement("optgroup");g.id="ccSavedTagGrp";g.label="Saved Custom";var n=s.querySelector("option[value=CUSTOM]");if(n&&n.nextSibling)s.insertBefore(g,n.nextSibling);else s.appendChild(g);}g.innerHTML="";g.style.display=a.length?"":"none";for(var i=0;i<a.length;i++){var o=document.createElement("option");o.value=a[i];o.textContent=a[i];g.appendChild(o);}}
if(b){b.innerHTML=a.length?a.map(function(t,j){return "<span style=\"display:inline-flex;align-items:center;gap:6px;background:var(--cc-input);border:1px solid #56656c;border-radius:999px;padding:4px 10px;font-size:11px;\">"+t+" <button type=\"button\" onclick=\"delCustomTag("+j+")\" style=\"background:rgba(248,81,73,0.2);color:#ff7b72;border:1px solid rgba(248,81,73,0.45);border-radius:999px;padding:1px 7px;font-size:10px;cursor:pointer;\">Delete</button></span>";}).join(""):"<span style=\"color:var(--cc-subtext);font-size:11px;\">No custom labels saved yet.</span>";}}
function switchMainTab(t){try{localStorage.setItem("cc_active_tab",t);}catch(e){}activeMainTab=t;if(t!=='DEVICES')resetDevView();var d=document.getElementById("tabDevices"),h=document.getElementById("tabHealth"),s=document.getElementById("tabSettings"),bd=document.getElementById("mainTabDev"),bh=document.getElementById("mainTabHlt"),bs=document.getElementById("mainTabSet");if(d)d.style.display=(t==="DEVICES")?"block":"none";if(h)h.style.display=(t==="HEALTH")?"block":"none";if(s)s.style.display=(t==="SETTINGS")?"block":"none";
  var ap=document.getElementById("arPill");var ac=document.getElementById("chkAutoRef");
  if(t==="DEVICES"){if(ap)ap.style.display="inline-flex";}else{if(ac&&ac.checked){ac.checked=false;if(typeof updateAutoRef==="function")updateAutoRef();}if(ap)ap.style.display="none";}
if(bd)bd.classList.toggle("active",t==="DEVICES");if(bh)bh.classList.toggle("active",t==="HEALTH");if(bs)bs.classList.toggle("active",t==="SETTINGS");if(t==="HEALTH")loadHealth();if(t==="SETTINGS"){refreshCustomTagUI();if(typeof renderNodesSettings==="function"&&window.lastClientData)renderNodesSettings(window.lastClientData);var g=document.getElementById("settingsColorGrid"),m=document.getElementById("ccColorModal");if(g&&m){m.style.display="block";m.style.border="none";m.style.padding="0";m.style.margin="0";g.appendChild(m);buildColorPickerGrid();}}}

function strToHex(s) {
    var out = '';
    for (var i = 0; i < s.length; i++) {
        var h = s.charCodeAt(i).toString(16);
        out += (h.length < 2 ? '0' + h : h);
    }
    return out;
}

function renderDrivesHtml(rawStr, nodeKey) {
    if (!rawStr || rawStr === 'None mounted') return '<br>Drives: None mounted';
    var items = rawStr.split(';');
    var rows = '';
    for (var i = 0; i < items.length; i++) {
        var p = items[i].split('|');
        var lbl = p.shift() || '';
        if (!lbl) continue;
        var usage = p.shift() || '', gen = p.shift() || 'USB', st = p.shift() || 'Healthy', rsn = p.shift() || '';
        var badge = (st === 'Healthy')
            ? '<span style="color:#3fb950;font-weight:600;">Healthy</span>'
            : (st === 'Urgent'
                ? '<span style="background:rgba(248,81,73,0.18);color:#ff7b72;border:1px solid #f85149;border-radius:999px;padding:1px 7px;font-size:10px;font-weight:600;cursor:pointer;" onclick="toggleUsbAttn(\'' + nodeKey + '_' + i + '\');">&#9888; Urgent</span>'
                : '<span style="background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid #d29922;border-radius:999px;padding:1px 7px;font-size:10px;font-weight:600;cursor:pointer;" onclick="toggleUsbAttn(\'' + nodeKey + '_' + i + '\');">&#9888; Attn</span>');
        var line = '<strong>' + lbl + '</strong>: ' + usage + ' &bull; ' + gen + ' &bull; ' + badge;
        if (st !== 'Healthy') {
            line += '<div id="usbAttn_' + nodeKey + '_' + i + '" style="display:none;margin-top:4px;background:#3b2e14;border:1px solid #d29922;color:#f2cc60;border-radius:6px;padding:6px 8px;font-size:10px;">' +
                '<div>' + (rsn || 'Drive attention needed.') + '</div>' +
                '<div style="margin-top:4px;color:#c2ccd0;">Manual fix: Check USB cable/port or run <code>amtm &rarr; dc</code> (disk check).</div>' +
                '<button type="button" style="margin-top:5px;background:#238636;color:#fff;border:1px solid #2ea043;border-radius:999px;padding:2px 10px;font-size:10px;font-weight:600;cursor:pointer;" onclick="nodeAction(\'' + nodeKey + '_fixusb\',\'USB Remount R/W\');">Auto-Fix (Remount R/W)</button></div>';
        }
        rows += '<div style="margin-bottom:2px;">' + line + '</div>';
    }
    if (!rows) return '<br>Drives: None mounted';
    return '<div style="display:flex;align-items:flex-start;gap:5px;margin-top:2px;"><span>Drives:</span><div>' + rows + '</div></div>';
}
function toggleUsbAttn(id) {
    var el = document.getElementById('usbAttn_' + id);
    if (el) el.style.display = (el.style.display === 'none') ? 'block' : 'none';
}
function renderDynamicBandRow(rowId, lblId, routerVarName, displayName, radios, extraCls) {
    var row = document.getElementById(rowId);
    if (!row) return;
    var list = (radios || []).slice();
    if (!displayName || list.length === 0) {
        row.style.display = 'none';
        return;
    }
    row.style.display = 'flex';
    var html = '<span id="' + lblId + '" style="color:#c9d1d9;font-size:11px;font-weight:bold;min-width:125px;">' + displayName + ' Bands:</span>';
    while (list.length > 0) {
        var item = list.shift();
        var rawLbl = (item && item.label) ? item.label : '';
        if (!rawLbl) continue;
        var bandKey = rawLbl.replace('5 GHz', '5GHz');
        var fullKey = displayName + ':' + bandKey;
      var actCls = (typeof selectedBands !== 'undefined' && selectedBands.indexOf(fullKey) !== -1) ? ' active' : '';
      html += '<button type="button" class="band-btn' + (extraCls ? ' ' + extraCls : '') + actCls + '" onclick="toggleBand(\'' + fullKey + '\', this);">' + bandKey + '</button>';
    }
    row.innerHTML = html;
}
function buildNodeCardHtml(n, fallbackName, nodeKey) {
    var hText = n.health || n.status || 'Offline';
    var hCol = (hText === 'Healthy') ? '#3fb950' : (hText.indexOf('Attn') !== -1 ? '#e3b341' : '#f85149');
    var hBg = (hText === 'Healthy') ? 'rgba(63,185,80,0.14)' : (hText.indexOf('Attn') !== -1 ? 'rgba(210,153,34,0.18)' : 'rgba(248,81,73,0.18)');
    var hPill = '<span style="background:' + hBg + ';color:' + hCol + ';border:1px solid ' + hCol + ';border-radius:999px;padding:1px 8px;font-size:10px;font-weight:600;margin-left:6px;">' + hText + '</span>';
    var tmpHtml = n.temps ? ('<br>Radio Temps: ' + n.temps) : '';
    return '<div style="flex:1;"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px;"><div><strong>' + (n.name || fallbackName) + '</strong>' + hPill + '</div>' + buildRebootPill(nodeKey) + '</div>' +
        '<span style="color:#c2ccd0;font-size:11px;">Uptime: ' + (n.uptime || 'N/A') + '<br>RAM: ' + (n.mem || 'N/A') + ' &bull; JFFS: ' + (n.jffs || 'N/A') + tmpHtml + renderDrivesHtml(n.usb, nodeKey) + '</span></div>' +
        '<div>' + buildNodePills(nodeKey, n.radios) + '</div>';
}
function loadHealth() {
    fetch('/user/cc_health_data.json?_=' + Date.now())
        .then(function(r) { return r.json(); })
        .then(function(h) {
            var a = h.axe || {};
            var e = h.et8 || {};
            var elAxe = document.getElementById('hltAxeBox');
            var topUpd = document.getElementById('ccLastUpdated');
            if (topUpd && h.updated) topUpd.innerText = 'Last Updated: ' + h.updated;
            if (elAxe) { elAxe.style.display = 'flex'; elAxe.style.flexDirection = 'column'; elAxe.innerHTML = buildNodeCardHtml(a, priRouterName, 'axe'); }
            renderDynamicBandRow('priBandRow', 'priBandLbl', 'priRouterName', a.name || priRouterName, a.radios, '');
            var elEt8 = document.getElementById('hltEt8Box');
            var sats = (h.satellites && h.satellites.length) ? h.satellites : ((secRouterName || (e && e.status && e.status !== 'Offline')) ? [Object.assign({key:'sat1', name: secRouterName || e.name || 'Node 2'}, e)] : []);
            window.ccSatellites = sats;
            var satWrap = document.getElementById('hltSatContainer');
            if (!satWrap && elEt8 && elEt8.parentNode) {
                elEt8.style.display = 'none';
                satWrap = document.createElement('div');
                satWrap.id = 'hltSatContainer';
                satWrap.style.cssText = 'display:contents;';
                elEt8.parentNode.appendChild(satWrap);
            }
            if (satWrap) {
                var cardsHtml = '';
                for (var si = 0; si < sats.length; si++) {
                    var sn = sats[si];
                    var skey = sn.key || ('sat' + (si + 1));
                    cardsHtml += '<div class="cc-sat-card" style="flex:1;min-width:240px;background:var(--cc-card);border:1px solid #56656c;border-radius:8px;padding:10px;display:flex;flex-direction:column;">' + buildNodeCardHtml(sn, sn.name || ('Node ' + (si + 2)), skey) + '</div>';
                }
                satWrap.innerHTML = cardsHtml;
            }
            var secRowOrig = document.getElementById('secBandRow');
            if (secRowOrig) secRowOrig.style.display = 'none';
            var dynBands = document.getElementById('dynSatBandRows');
            if (!dynBands && secRowOrig && secRowOrig.parentNode) {
                dynBands = document.createElement('div');
                dynBands.id = 'dynSatBandRows';
                secRowOrig.parentNode.insertBefore(dynBands, secRowOrig.nextSibling);
            }
            if (dynBands) {
                var bRows = '';
                for (var bi = 0; bi < sats.length; bi++) {
                    var bs = sats[bi];
                    bRows += '<div class="band-bar" id="satBandRow_' + bi + '" style="margin-bottom:8px;"><span id="satBandLbl_' + bi + '" style="color:var(--cc-subtext);font-size:11px;font-weight:bold;min-width:125px;">' + (bs.name || ('Node ' + (bi + 2))) + ' Bands:</span></div>';
                }
                dynBands.innerHTML = bRows;
                for (var rbi = 0; rbi < sats.length; rbi++) {
                    renderDynamicBandRow('satBandRow_' + rbi, 'satBandLbl_' + rbi, sats[rbi].name, sats[rbi].name, sats[rbi].radios, sats[rbi].key || ('sat' + (rbi + 1)));
                }
            }
            window.lastHealthBackups = h.backups || [];
            window.lastHealthCrons = h.crons || [];
            var crCnt = document.getElementById('hltCronCnt');
            if (crCnt) crCnt.innerText = window.lastHealthCrons.length;
            var crList = document.getElementById('hltCronList');
            if (crList) crList.innerText = window.lastHealthCrons.join('\n') || 'No active cron jobs.';
            var adBox = document.getElementById('hltAddons');
            if (adBox && h.addons) {
                var aHtml = '';
                for (var i = 0; i < h.addons.length; i++) {
                    var ad = h.addons[i];
                    var ok = (ad.status === 'Running' ||
                        ad.status === 'Scheduled' || ad.status === 'Installed');
                    var cls = ok ? 'rssi-good' : 'rssi-bad';
                aHtml += '<span style="display:inline-flex;align-items:center;gap:4px;padding:3px 10px;border-radius:999px;font-size:11px;background:rgba(22,59,66,0.65);border:1px solid #2b6772;color:var(--cc-text);">' +
                        ad.name + ': <span class="' + cls + '">' +
                        ad.status + '</span></span>';
                }
                adBox.innerHTML = aHtml;
            }
            window.lastHealthScripts = h.scripts || [];
            parkInlineDrawer(document.getElementById('scriptEditorBox'), 'inlineScriptTr');
window.renderHltRows=function(list){var scBody=document.getElementById('hltScriptRows');if(!scBody||!list)return;var sHtml='',hIdx=(typeof sortHltIdx==="function"?sortHltIdx(list):list.map(function(_,i){return i;}));for(var _jj=0;_jj<hIdx.length;_jj++){var j=hIdx[_jj];var sc=list[j];
                    var synCls = (sc.syntax === 'OK') ? 'rssi-good' : 'rssi-bad';
                    var axeHdr = document.querySelector('#hltAxeBox strong');
                    var et8Hdr = document.querySelector('#hltEt8Box strong');
                    var priLbl = (axeHdr && axeHdr.innerText) ? axeHdr.innerText.trim() : ((h.axe && h.axe.name) || 'Primary');
                    var secLbl = (et8Hdr && et8Hdr.innerText) ? et8Hdr.innerText.trim() : ((h.et8 && h.et8.name) || 'Satellite');
                    var nBadge = (sc.node !== 'axe') ? ('<span class="badge b-et8" style="margin-right:4px;">' + (sc.node_name || secLbl) + '</span>') : ('<span class="badge b-axe" style="margin-right:4px;">' + priLbl + '</span>');
                    var modeBadge = nBadge + (sc.editable ? '<span class="badge b-iot">Editable</span>' : '<span class="badge b-axe">Hook</span>');
                    var actBtn = sc.editable ? 'View / Edit' : 'Inspect';
                    sHtml += '<tr id="scrRow_' + j + '" onclick="openScript(' + j + ',' + sc.editable + ');"><td><strong>' + sc.name +
                        '</strong><br><span style="color:#c2ccd0;font-size:10px;">' +
                        sc.path + ' &bull; ' + sc.info + '</span></td>' +
                        '<td>' + modeBadge + ' <span class="' + synCls +
                        '" style="font-size:10px;margin-left:4px;">' +
                        sc.syntax + '</span></td><td><span class="cc-act-pill">' +
                        actBtn + '</span></td></tr>';
                }
                scBody.innerHTML = sHtml ||
                    '<tr><td colspan="3" style="text-align:center;color:#c2ccd0;">' +
                    'No scripts found.</td></tr>';
            }
        renderHltRows(window.lastHealthScripts);
        });
}

function buildRebootPill(nodeKey) {
    return '<button type="button" style="background:rgba(248,81,73,0.14);color:#ff7b72;border:1px solid #da3633;border-radius:999px;padding:3px 12px;font-size:10px;font-weight:600;letter-spacing:0.3px;cursor:pointer;" onclick="nodeAction(\'' + nodeKey + '_reboot\',\'Reboot\');">Reboot</button>';
}
function buildNodePills(nodeKey, radios) {
    var list = radios || [];
    var html = '<div style="margin-top:10px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);"><div style="font-size:10px;font-weight:600;color:#9fb0b6;letter-spacing:0.4px;margin-bottom:6px;">Restart Wi-Fi Radios:</div><div style="display:flex;flex-wrap:wrap;gap:6px;">';
    var pStyle = 'background:rgba(255,255,255,0.06);color:#e6edf3;border:1px solid #5c6d74;border-radius:999px;padding:4px 12px;font-size:11px;font-weight:500;cursor:pointer;';
    for (var i = 0; i < list.length; i++) {
        var r = list[i];
        html += '<button type="button" style="' + pStyle + '" onclick="nodeAction(\'' + nodeKey + '_' + r.ifc + '\',\'' + r.label + '\');">' + r.label + '</button>';
    }
    html += '<button type="button" style="background:rgba(56,139,253,0.16);color:#79c0ff;border:1px solid #388bfd;border-radius:999px;padding:4px 12px;font-size:11px;font-weight:600;cursor:pointer;" onclick="nodeAction(\'' + nodeKey + '_allwifi\',\'All Wi-Fi\');">All Wi-Fi</button></div></div>';
    return html;
}
function nodeAction(act, label) {
    var msg = (act.indexOf('_reboot') !== -1) ? 'Reboot this router node now?' : ('Restart ' + (label || 'Wi-Fi') + ' on this node now?');
    if (!confirm(msg)) return;
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Running ' + (label || act) + '...';
    pokeRouter('start_cc_h_node_' + act).finally(function() {
        setTimeout(function() { loadHealth(); if (st) st.innerText = (label || act) + ' completed.'; }, 3500);
    });
}
function refreshHealthNow() {
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Polling router & addon health...';
    pokeRouter('start_cc_h_refresh').finally(function() {
        setTimeout(function() {
            loadHealth();
            if (st) st.innerText = 'Health telemetry refreshed.';
        }, 1800);
    });
}

function runSvcRestart(svc, label) {
    if (!confirm('Restart ' + label + ' now?')) return;
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Restarting ' + label + '...';
    pokeRouter('start_cc_h_svc_' + svc);
    setTimeout(function() { loadHealth(); if (st) st.innerText = label + ' restarted.'; }, 2200);
}
function toggleCronDrawer() {
    var box = document.getElementById('hltCronBox');
    if (box) box.style.display = (box.style.display === 'none') ? 'block' : 'none';
}
function populateBackupDropdown(spath, nodeKey) {
    var sel = document.getElementById('selBackupRestore');
    var btn = document.getElementById('btnRestoreBak');
    if (!sel || !btn) return;
    var bname = (spath || '').split('/').pop();
    var pfx = (nodeKey === 'et8') ? ('et8_' + bname + '.') : (bname + '.');
    var all = (window.lastHealthBackups || []).slice();
    var matches = [];
    while (all.length > 0) {
        var item = all.shift();
        if (item && item.indexOf(pfx) === 0) matches.push(item);
    }
    if (matches.length === 0) {
        sel.style.display = 'none';
        btn.style.display = 'none';
        return;
    }
    var opts = '<option value="">-- Backups (' + matches.length + ') --</option>';
    while (matches.length > 0) {
        var fn = matches.shift();
        opts += '<option value="' + fn + '">' + fn + '</option>';
    }
    sel.innerHTML = opts;
    sel.style.display = 'inline-block';
    btn.style.display = 'inline-block';
}
function restoreSelectedBackup() {
    var sel = document.getElementById('selBackupRestore');
    if (!sel || !sel.value) { alert('Select a backup file first.'); return; }
    var fn = sel.value;
    if (!confirm('Restore ' + fn + ' over ' + currentEditPath + '?')) return;
    var msg = document.getElementById('scriptSaveMsg');
    if (msg) msg.innerText = 'Restoring ' + fn + '...';
    pokeRouter('start_cc_h_restore_' + fn);
    setTimeout(function() {
        loadHealth();
        setTimeout(function() { openScript(currentEditIdx, currentEditEditable); if (msg) msg.innerText = 'Restored ' + fn + '.'; }, 600);
    }, 2200);
}
function promptNewScript() {
    var name = prompt('New custom script filename (e.g. my-check.sh):');
    if (!name) return;
    var node = 'axe';
    if (secRouterName && confirm('Create on ' + secRouterName + ' instead of ' + priRouterName + '? (OK = ' + secRouterName + ', Cancel = ' + priRouterName + ')')) node = 'et8';
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Creating ' + name + '...';
    pokeRouter('start_cc_h_new_' + node + '_' + name.replace(/[^A-Za-z0-9._-]/g, ''));
    setTimeout(function() { loadHealth(); if (st) st.innerText = 'Created ' + name + '.'; }, 2200);
}
function openScript(idx, editable) {
    if (currentEditIdx === idx && currentEditEditable === !!editable && document.getElementById('inlineScriptTr')) { closeScriptEditor(); return; }
    currentEditIdx = idx;
    currentEditNode = (window.lastHealthScripts && window.lastHealthScripts[idx]) ? (window.lastHealthScripts[idx].node || 'axe') : 'axe';
    var spath = (window.lastHealthScripts && window.lastHealthScripts[idx]) ? window.lastHealthScripts[idx].path : '';
    currentEditPath = spath;
    currentEditEditable = !!editable;
    var box = document.getElementById('scriptEditorBox');
    var ttl = document.getElementById('scriptEditorTitle');
    var ta = document.getElementById('scriptEditorArea');
    var sBtn = document.getElementById('btnSaveScript');
    var uBtn = document.getElementById('btnUnlockHook');
    var cBox = document.getElementById('hookCautionBox');
    var msg = document.getElementById('scriptSaveMsg');
    mountInlineDrawer(document.getElementById('scrRow_' + idx), box, 'inlineScriptTr', 3);
    var nTag = (currentEditNode === 'et8') ? '[' + (secRouterName || 'Satellite') + '] ' : '[' + priRouterName + '] ';
    if (ttl) ttl.innerText = nTag + (editable ? 'Editing: ' : 'Viewing (Read-Only): ') + spath;
    if (ta) { ta.value = 'Loading ' + spath + '...'; ta.readOnly = !editable; }
    if (sBtn) sBtn.style.display = editable ? 'inline-block' : 'none';
    if (uBtn) uBtn.style.display = editable ? 'none' : 'inline-block';
    if (cBox) cBox.style.display = editable ? 'none' : 'block';
    if (msg) msg.innerText = '';
    populateBackupDropdown(spath, currentEditNode);

    var cacheKey = currentEditNode + ':' + spath;
    fetch('/user/cc_scripts_cache.json?_' + Date.now())
        .then(function(r) { return r.json(); })
        .then(function(c) {
            var b64 = (c && c.files) ? c.files[cacheKey] : null;
            if (typeof b64 === 'string' && ta) {
                try { ta.value = b64 ? atob(b64) : '# (Empty file)'; }
                catch (ex) { ta.value = 'Decode error: ' + ex; }
            } else if (ta) {
                ta.value = 'Script not in cache yet — tap Refresh Health and try again.';
            }
        })
        .catch(function() {
            if (ta) ta.value = 'Failed to load script cache.';
        });
}
function unlockHookEdit() {
    if (!confirm('Unlock this shared system hook for editing?\nAuto-backup and sh -n syntax checks remain active.')) return;
    currentEditEditable = true;
    var ta = document.getElementById('scriptEditorArea');
    var ttl = document.getElementById('scriptEditorTitle');
    var sBtn = document.getElementById('btnSaveScript');
    var uBtn = document.getElementById('btnUnlockHook');
    if (ta) ta.readOnly = false;
    if (ttl) ttl.innerText = 'Editing (Shared Hook): ' + currentEditPath;
    if (sBtn) sBtn.style.display = 'inline-block';
    if (uBtn) uBtn.style.display = 'none';
}
function closeScriptEditor() {
    parkInlineDrawer(document.getElementById('scriptEditorBox'), 'inlineScriptTr');
    currentEditPath = '';
}

function saveScriptNow() {
    if (!currentEditPath || !currentEditEditable) return;
    if (!confirm('Save changes to ' + currentEditPath + '?\n(Auto-backup & sh -n syntax check will run first.)')) return;
    var ta = document.getElementById('scriptEditorArea');
    var msg = document.getElementById('scriptSaveMsg');
    var b64 = btoa(ta.value);
    var rid = 'r' + currentEditIdx;
    if (msg) msg.innerText = 'Uploading & running syntax check...';

    var chunks = [];
    for (var i = 0; i < b64.length; i += 32) chunks.push(b64.slice(i, i + 32));
    var p = Promise.resolve();
    chunks.forEach(function(c) {
        p = p.then(function() {
            return pokeRouter('start_cc_h_chunk_' + rid + '_' + c);
        });
    });
    p.then(function() {
        return pokeRouter('start_cc_h_save_' + rid + '_' + currentEditIdx);
    });

    var tries = 0;
    var tmr = setInterval(function() {
        tries++;
        fetch('/user/cc_script_io.json?_=' + Date.now())
            .then(function(r) { return r.json(); })
            .then(function(res) {
                if (res && res.req === rid) {
                    clearInterval(tmr);
                    if (msg) {
                        msg.style.color = res.ok ? '#56d364' : '#ff7b72';
                        msg.innerText = res.msg || '';
                    }
                    if (res.ok) loadHealth();
                } else if (tries >= 25) {
                    clearInterval(tmr);
                    if (msg) msg.innerText = 'Timed out waiting for save response.';
                }
            });
    }, 400);
}
</script>
<style id="cc3dPillStyle"> .cc-nav-tab,.filter-btn,.band-btn,.cc-btn.refresh,#tabSettings button,#tabSettings .cc-btn { background-image:linear-gradient(to bottom,rgba(255,255,255,0.16) 0%,rgba(0,0,0,0.30) 100%) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.22),0 1px 3px rgba(0,0,0,0.48) !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; border-color:rgba(255,255,255,0.24) !important; } .cc-nav-tab:hover,.filter-btn:hover,.band-btn:hover,.cc-btn.refresh:hover,#tabSettings button:hover,#tabSettings .cc-btn:hover { background-image:linear-gradient(to bottom,rgba(255,255,255,0.24) 0%,rgba(0,0,0,0.22) 100%) !important; } .cc-nav-tab.active,.filter-btn.active,.band-btn.active,#tabSettings button.active,#tabSettings .cc-btn.active { background-image:linear-gradient(to bottom,rgba(255,255,255,0.26) 0%,rgba(0,0,0,0.24) 100%) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.32),0 1px 6px rgba(0,0,0,0.52) !important; } #hltScriptRows td:first-child strong { font-size: 14px !important; } </style>
</head>
<body onload="initial();" class="bg">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value="__CC_WEBUI_PAGE__">
<input type="hidden" name="next_page" value="__CC_WEBUI_PAGE__">
<input type="hidden" name="action_mode" value="">
<input type="hidden" name="action_script" value="">
<table class="content" align="center" cellpadding="0" cellspacing="0">
<tr>
<td width="17">&nbsp;</td>
<td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td>
<td valign="top">
<div id="tabMenu" class="submenuBlock"></div>
<table width="760" border="0" align="left" cellpadding="0" cellspacing="0" style="table-layout:fixed;max-width:760px;">
<tr>
<td align="left" valign="top" bgcolor="#444f53" style="background:#444f53;">
<div class="cc-wrap">
  <div class="cc-header">
    <div>
            <div style="display:inline-block;vertical-align:middle;color:#e6edf3 !important;" class="cc-title" id="ccMainTitle">Router Command Center &mdash; Diagnostics, Health &amp; Script Control</div> <span id="ccVerBadge" style="display:inline-block;margin-left:8px;padding:3px 11px;border-radius:999px;font-size:12.5px;font-weight:700;vertical-align:middle;background:rgba(88,166,255,0.15);border:1px solid rgba(88,166,255,0.45);color:#ffffff;">v1.0.0</span>
      <div class="cc-sub" id="lastUpdated">Loading live telemetry...</div>
    </div>
        <div style="display:flex;gap:14px;align-items:center;width:100%;margin-top:8px;">
            <button type="button" id="btnRefresh" class="cc-btn refresh" style="border-radius:999px;padding:6px 16px;font-weight:600;" onclick="triggerRefresh();">Refresh Now</button><span id="arPill" style="display:inline-flex;align-items:center;gap:8px;"><input type="checkbox" id="chkAutoRef" onchange="updateAutoRef();" style="color-scheme:dark;accent-color:var(--cc-accent);width:16px;height:16px;cursor:pointer;margin:0;"><label for="chkAutoRef" style="font-size:13px;color:var(--cc-text);cursor:pointer;">Auto-Refresh</label><select id="selAutoSec" onchange="updateAutoRef();" style="background:#161b22;color:var(--cc-text);border:1px solid #444d56;border-radius:999px;padding:3px 10px;font-size:13px;outline:none;"><option value="10">10s</option><option value="15">15s</option><option value="30" selected>30s</option><option value="60">60s</option></select></span>
        </div>
  </div>

    <div id="ccColorModal" style="display:none;background:var(--cc-card);border:1px solid var(--cc-accent);border-radius:8px;padding:12px;margin-bottom:12px;">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
            <strong style="color:var(--cc-accent);font-size:12px;">Theme Colors &mdash; <span id="ccColorTabLbl">Wi-Fi &amp; LAN Devices</span></strong>
            <div style="display:flex;flex-wrap:wrap;gap:6px;">
                <button type="button" style="background:#0d1117;color:#79c0ff;border:1px solid #388bfd;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('midnight');">Midnight</button>
                <button type="button" style="background:#16221f;color:#34d399;border:1px solid #10b981;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('emerald');">Emerald</button>
                <button type="button" style="background:#1f1b16;color:#fbbf24;border:1px solid #d97706;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('amber');">Cyber Amber</button>
<button type="button" style="background:#141012;color:#ff4d5a;border:1px solid #c92a37;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('rog');">ROG Crimson</button>
<button type="button" style="background:#1c2029;color:#88c0d0;border:1px solid #4c7899;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('nord');">Nord Frost</button>
<button type="button" style="background:#141120;color:#a371f7;border:1px solid #794bc4;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('nebula');">Violet Nebula</button>
<button type="button" style="background:#10191d;color:#2dd4bf;border:1px solid #0f766e;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="applyCcPreset('teal');">Carbon Teal</button>
                <button type="button" style="background:#33434a;color:#e6edf3;border:1px solid #768390;border-radius:999px;padding:4px 10px;font-size:11px;font-weight:600;white-space:nowrap;cursor:pointer;" onclick="resetBothTabsToDefault();">Default</button>
                
            </div>
        </div>
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(165px,1fr));gap:8px;font-size:11px;">
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_card" value="#262d31" oninput="updateCcColor('--cc-card',this.value)"> Card &amp; Table Surface</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_header" value="#262d31" oninput="updateCcColor('--cc-header',this.value)"> Header Surface</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_accent" value="#58a6ff" oninput="updateCcColor('--cc-accent',this.value)"> Accent &amp; Active Tab</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_btn" value="#1a2c32" oninput="updateCcColor('--cc-btn',this.value)"> Filter &amp; Action Pills</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_band" value="#232136" oninput="updateCcColor('--cc-band',this.value)"> Band Filter Pills</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_reg" value="#2ea043" oninput="updateCcColor('--cc-reg',this.value)"> Regular &amp; Healthy</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_iot" value="#d29922" oninput="updateCcColor('--cc-iot',this.value)"> IoT &amp; Warning</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_et8" value="#8957e5" oninput="updateCcColor('--cc-et8',this.value)"> Satellite Node</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_refresh" value="#238636" oninput="updateCcColor('--cc-refresh',this.value)"> Refresh Button</label>
            <label style="display:flex;align-items:center;gap:6px;"><input type="color" id="cp_text" value="#e6edf3" oninput="updateCcColor('--cc-text',this.value)"> Primary Text</label>
        </div>
    </div>
    <div class="cc-nav-bar" style="display:flex;justify-content:center;gap:12px;flex-wrap:wrap;">
        <button type="button" id="mainTabDev" class="cc-nav-tab active" onclick="switchMainTab('DEVICES');">Wi-Fi &amp; LAN Devices</button>
        <button type="button" id="mainTabHlt" class="cc-nav-tab" onclick="switchMainTab('HEALTH');">Scripts &amp; Health</button>
<button type="button" id="mainTabSet" class="cc-nav-tab" onclick="switchMainTab('SETTINGS');">Settings</button>
    </div>
    <div id="tabHealth" style="display:none;">
        <div style="display:flex;flex-wrap:wrap;gap:10px;margin-bottom:12px;">
            <div id="hltAxeBox" style="flex:1;min-width:240px;background:#363f43;border:1px solid #566368;border-radius:8px;padding:10px;">Loading primary router...</div>
            <div id="hltEt8Box" style="flex:1;min-width:240px;background:#363f43;border:1px solid #566368;border-radius:8px;padding:10px;">Loading secondary node...</div>
        </div>
        <div style="background:#363f43;border:1px solid #566368;border-radius:8px;padding:10px;margin-bottom:12px;">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                <strong style="color:#58a6ff;font-size:12px;">Installed Addons &amp; Services</strong>
                <button type="button" class="filter-btn" style="border-radius:999px;padding:5px 14px;font-weight:600;" onclick="refreshHealthNow();">Refresh Health</button>
            </div>
            <div id="hltStatusMsg" style="color:#c2ccd0;font-size:10px;margin-bottom:6px;"></div>
            <div id="hltAddons" style="display:flex;flex-wrap:wrap;gap:6px;"></div>
            <div style="display:flex;flex-wrap:wrap;align-items:center;gap:6px;margin-top:8px;padding-top:8px;border-top:1px solid #4c585c;">
            </div><div class="cc-svc-bar">
                <span style="color:var(--cc-subtext);font-size:11px;font-weight:700;margin-right:2px;">Quick Services:</span>
                <button type="button" class="cc-svc-pill" onclick="runSvcRestart('dnsmasq','dnsmasq');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>dnsmasq</span></button>
                <button type="button" class="cc-svc-pill" onclick="runSvcRestart('unbound','Unbound');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Unbound</span></button>
                <button type="button" class="cc-svc-pill" onclick="runSvcRestart('syslog','Syslog-ng');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Syslog-ng</span></button>
                <button type="button" class="cc-svc-pill" onclick="runSvcRestart('cron','Cron');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Cron</span></button>
                <button type="button" class="cc-cron-pill" onclick="toggleCronDrawer();">&#9201; Cron Jobs (<span id="hltCronCnt">0</span>)</button>
            </div>
            <div id="hltCronBox" style="display:none;margin-top:8px;background:#262d31;border:1px solid #566368;border-radius:6px;padding:8px;">
                <pre id="hltCronList" style="margin:0;color:#c9d1d9;font-size:10px;white-space:pre-wrap;word-break:break-all;"></pre>
            </div>
        </div>
        <div id="scriptEditorBox" style="display:none;background:#363f43;border:1px solid #58a6ff;border-radius:8px;padding:10px;margin-bottom:12px;">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                <strong id="scriptEditorTitle" style="color:#58a6ff;font-size:12px;">Script Viewer</strong>
                <button type="button" class="filter-btn" onclick="closeScriptEditor();">Close</button>
            </div>
            <div id="hookCautionBox" style="display:none;background:#3b2e14;border:1px solid #d29922;color:#f2cc60;border-radius:6px;padding:7px 10px;font-size:11px;margin-bottom:8px;"><strong>Caution:</strong> Shared system hook used by multiple router/amtm scripts. An invalid edit can affect boot, firewall, or mount behavior. Auto-backup &amp; <code>sh -n</code> syntax validation are enforced on save.</div>
            <textarea id="scriptEditorArea" rows="14" style="width:100%;box-sizing:border-box;background:#444f53;color:#c9d1d9;border:1px solid #566368;border-radius:6px;padding:8px;font-family:monospace;font-size:11px;"></textarea>
            <div style="display:flex;align-items:center;gap:10px;margin-top:8px;">
                <button type="button" id="btnSaveScript" class="cc-btn refresh" onclick="saveScriptNow();">Backup &amp; Save Script</button>
                <button type="button" id="btnUnlockHook" style="display:none;background:rgba(210,153,34,0.18);color:#f2cc60;border:1px solid #d29922;border-radius:999px;padding:5px 14px;font-size:11px;font-weight:600;cursor:pointer;" onclick="unlockHookEdit();">Unlock Hook for Editing</button>
                <select id="selBackupRestore" style="display:none;background:#262d31;color:#c9d1d9;border:1px solid #566368;border-radius:999px;padding:4px 10px;font-size:11px;"></select>
                <button type="button" id="btnRestoreBak" class="filter-btn" style="display:none;" onclick="restoreSelectedBackup();">Restore Backup</button>
                <span id="scriptSaveMsg" style="font-size:11px;"></span>
            </div>
        </div>
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                <strong style="color:#58a6ff;font-size:12px;">Scripts &amp; Hooks</strong>
                <button type="button" class="filter-btn" onclick="promptNewScript();">+ New Script</button>
            </div>
        <table class="cc-table">
<thead><tr>
<th><div class="cc-th-box"><span id="hltTh1" class="cc-th-wrap cc-th-active"><select class="cc-sort-sel" onfocus="setHltSort(1,this.value,0)" onchange="setHltSort(1,this.value,0)"><option value="name" selected>Name</option><option value="path">Path</option><option value="info">Info</option></select><button type="button" id="hltDir1" class="cc-sort-dir" onclick="setHltSort(1,0,1)">↑</button></span><span class="cc-th-lbl">Script / Hook</span></div></th>
<th><div class="cc-th-box"><span id="hltTh2" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setHltSort(2,this.value,0)" onchange="setHltSort(2,this.value,0)"><option value="node">Node</option><option value="type">Type</option><option value="syn">Syntax</option></select><button type="button" id="hltDir2" class="cc-sort-dir" onclick="setHltSort(2,0,1)">↑</button></span><span class="cc-th-lbl">Status &amp; Syntax</span></div></th>
<th style="text-align:right;"><div class="cc-th-box cc-th-box-r"><span id="hltTh3" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setHltSort(3,this.value,0)" onchange="setHltSort(3,this.value,0)"><option value="type">Type</option></select><button type="button" id="hltDir3" class="cc-sort-dir" onclick="setHltSort(3,0,1)">↑</button></span><span class="cc-th-lbl">Action</span></div></th>
</tr></thead>
            <tbody id="hltScriptRows"></tbody>
        </table>
    </div>
<div id="tabSettings" style="display:none;display:none;"><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><strong style="color:#58a6ff;font-size:13.5px;">Managed Nodes &amp; Access Points</strong></div><div id="settingsNodesList" style="display:flex;flex-direction:column;gap:8px;margin-top:10px;"></div><div style="margin-top:10px;padding:10px 12px;background:rgba(88,166,255,0.07);border:1px solid rgba(88,166,255,0.28);border-radius:6px;font-size:12.5px;color:#e6edf3;line-height:1.65;"><strong style="color:#58a6ff;font-size:13.5px;">Managing Nodes &amp; Standalone APs (CLI):</strong><br>&bull; To <strong>add or remove</strong> AiMesh nodes or Standalone APs (with automatic LAN detection &amp; one-time SSH key setup), run <code style="color:#79c0ff;">cc</code> or <code style="color:#79c0ff;">/jffs/addons/command-center/node-manager.sh</code> in an SSH terminal on your primary router.<br>&bull; <strong>Standalone APs / Media Bridges:</strong> Enable <strong>SSH = LAN only</strong> on the node first so auto-detection and key setup can reach it.<br>&bull; <strong>Refresh this page</strong> after adding or removing a node in the terminal to update the node list above.</div></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><strong style="color:#58a6ff;font-size:13.5px;">Saved Custom Device Labels</strong><div id="settingsCustomTagList" style="display:flex;flex-wrap:wrap;gap:8px;margin-top:10px;max-height:140px;overflow-y:auto;padding-right:4px;"></div></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;"><strong style="color:#58a6ff;font-size:13.5px;">Theme &amp; Color Settings</strong><div id="settingsColorGrid" style="margin-top:10px;"></div></div><div style="background:var(--cc-card);border:1px solid rgba(248,81,73,0.45);border-radius:8px;padding:12px;margin-top:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><div><strong style="color:#ff7b72;font-size:13.5px;">Uninstall ccMerlin</strong><div style="font-size:12.5px;color:var(--cc-subtext);margin-top:2px;">Cleanly removes WebUI tab, cron jobs, hooks, firewall chains, ccMerlin SSH keys, and addon files.</div></div><button type="button" class="cc-btn" style="padding:5px 14px;font-size:12.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;" onclick="uninstallCcMerlin();">Uninstall ccMerlin</button></div></div>
    <div id="tabDevices">
  <div class="cc-controls">
    <button type="button" class="cc-btn filter-btn active" onclick="setFilter('ALL', this);">All (<span id="cntAll">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('IOT', this);">IoT (<span id="cntIoT">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('REG', this);">Non IoT (<span id="cntReg">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('WEAK', this);">Weak / Unauth (<span id="cntWeak">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('WIRED', this);"><svg viewBox="0 0 16 16" width="12" height="12" style="vertical-align:-2px;margin-right:4px;fill:currentColor;"><path d="M2 2h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1h-3v2H5v-2H2a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1zm1 2v6h10V4H3zm2 1h1v2H5V5zm2.5 0h1v2h-1V5zM10 5h1v2h-1V5z"/></svg>Wired (<span id="cntWired">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('BLOCKED', this);">Blocked (<span id="cntBlk">0</span>)</button>
  <div class="band-bar">
        <div class="band-bar" id="priBandRow">
            <span id="priBandLbl" style="color:#c9d1d9;font-size:11px;font-weight:bold;min-width:125px;">Primary Bands:</span>
        </div>
        <div class="band-bar" id="secBandRow" style="display:none;margin-bottom:10px;">
            <span id="secBandLbl" style="color:#c9d1d9;font-size:11px;font-weight:bold;min-width:125px;">Secondary Bands:</span>
        </div>
    <input type="text" id="searchBox" class="cc-search" placeholder="Search name, IP, MAC, SSID..." onkeyup="renderTable();" onkeydown="if(event.keyCode===13){event.preventDefault();return false;}" />
  </div>

  <div id="diagDrawer" class="cc-drawer" style="display:none;">
    <div class="cc-drawer-top">
      <div class="cc-drawer-title" id="diagTitle">Selected Device</div>
    </div>
    <div id="diagOutput" class="cc-console" style="margin-bottom:10px;">Tap a diagnostic button below...</div>
    <div class="cc-diag-btns">
      <button type="button" id="btnKickWifi" class="cc-btn" onclick="runDiag('kick');">Kick / Re-Auth Wi-Fi</button>
      <button type="button" id="btnRfWifi" class="cc-btn" onclick="runDiag('rf');">RF Signal &amp; Noise</button>
      <button type="button" class="cc-btn" onclick="toggleCat();">Toggle IoT / Non IoT</button>
      <button type="button" class="cc-btn" onclick="runDiag('diversion');">Diversion Blocks</button>
      <button type="button" class="cc-btn" onclick="runDiag('skynet');">Skynet Blocks</button>
      <button type="button" class="cc-btn" onclick="runDiag('unbound');">Unbound &amp; Conntrack</button>
      <button type="button" class="cc-btn" onclick="runDiag('ping');">Ping (4x)</button>
    </div>
    <div style="margin-top:14px;padding-top:14px;border-top:1px solid #566368;display:flex;flex-direction:column;align-items:flex-start;gap:12px;">
      <div style="display:flex;flex-wrap:wrap;gap:10px;">
        <button type="button" id="btnBlockToggle" class="cc-btn" style="border-radius:999px;padding:6px 15px;font-size:11px;font-weight:600;background:rgba(248,81,73,0.16);color:#ff7b72;border:1px solid rgba(248,81,73,0.45);" onclick="toggleBlock('block');">Block All Access</button>
        <button type="button" id="btnBlockWifi" class="cc-btn" style="display:none;border-radius:999px;padding:6px 15px;font-size:11px;font-weight:600;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.45);" onclick="toggleBlock('blockwifi');">Block Wi-Fi Access</button>
        <button type="button" id="btnBlockWan" class="cc-btn" style="display:none;border-radius:999px;padding:6px 15px;font-size:11px;font-weight:600;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.45);" onclick="toggleBlock('blockwan');">Block WAN Access</button>
        <button type="button" id="btnBlockLan" class="cc-btn" style="display:none;border-radius:999px;padding:6px 15px;font-size:11px;font-weight:600;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.45);" onclick="toggleBlock('blocklan');">Block LAN Access</button>
      </div>
<div style="display:flex;flex-wrap:wrap;align-items:center;gap:8px;width:100%;">
      <button type="button" class="cc-btn" style="border-radius:999px;padding:5px 14px;font-size:11px;background:rgba(139,148,158,0.12);color:#c9d1d9;border:1px solid rgba(139,148,158,0.3);" onclick="closeDrawer();">Close</button>
                <select id="selDeviceTag" style="background:var(--cc-input);color:var(--cc-text);border:1px solid #56656c;border-radius:999px;padding:5px 12px;font-size:11px;font-weight:600;cursor:pointer;" onchange="if(this.value){setDeviceTag(this.value);this.selectedIndex=0;}">
                    <option value="" selected>Label Device...</option>
                    <option value="AUTO">Auto-Detect</option>
<option value="NONE">No Label</option>
<option value="CUSTOM">Custom Label...</option>
<optgroup label="Preset Labels">
                    <option value="TV & Streaming">TV &amp; Streaming</option>
                    <option value="Game Console">Game Console</option>
                    <option value="PC / Workstation">PC / Workstation</option>
                    <option value="Laptop">Laptop</option>
                    <option value="Phone / Tablet">Phone / Tablet</option>
                    <option value="Smart Camera">Smart Camera</option>
                    <option value="Smart Home">Smart Home</option>
                    <option value="NAS / Server">NAS / Server</option>
                    <option value="Printer / Scanner">Printer / Scanner</option>
                    <option value="Network Gear">Network Gear</option>
</optgroup>
                </select>
                <span id="customTagWrap" style="display:none;align-items:center;gap:6px;"><input type="text" id="customTagInput" placeholder="Enter custom label..." maxlength="24" style="background:var(--cc-input);color:var(--cc-text);border:1px solid #56656c;border-radius:999px;padding:4px 12px;font-size:11px;width:155px;outline:none;" onkeydown="if(event.key==='Enter'){event.preventDefault();applyCustomTag();}"><button type="button" class="cc-btn" style="border-radius:999px;padding:4px 12px;font-size:11px;" onclick="applyCustomTag();">Save</button></span>

</div>
    </div>
  </div>
  </div>
  <div class="cc-table-box">
    <table class="cc-table">
      <thead>
        <tr>
<thead><tr>
<th><div class="cc-th-box"><span id="devTh1" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setDevSort(1,this.value,0)" onchange="setDevSort(1,this.value,0)"><option value="name">Name</option><option value="ip">IP</option><option value="mac">MAC</option><option value="uptime">Uptime</option></select><button type="button" id="devDir1" class="cc-sort-dir" onclick="setDevSort(1,0,1)">↑</button></span><span class="cc-th-lbl">Device / IP / MAC</span></div></th>
<th style="text-align:left;padding-left:4px;"><div class="cc-th-box"><span id="devTh2" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setDevSort(2,this.value,0)" onchange="setDevSort(2,this.value,0)"><option value="chan">Chan #</option><option value="band">Band</option><option value="ssid">SSID</option><option value="router">Router</option><option value="iface">Iface</option><option value="cat">IoT/Reg</option><option value="dtype">Label</option></select><button type="button" id="devDir2" class="cc-sort-dir" onclick="setDevSort(2,0,1)">↑</button></span><span class="cc-th-lbl">Router &amp; SSID</span></div></th>
<th style="text-align:left;padding-left:4px;"><div class="cc-th-box"><span id="devTh3" class="cc-th-wrap cc-th-active"><select class="cc-sort-sel" onfocus="setDevSort(3,this.value,0)" onchange="setDevSort(3,this.value,0)"><option value="rssi" selected>RSSI</option><option value="snr">SNR</option><option value="noise">Noise</option><option value="tx">TX Rate</option><option value="rx">RX Rate</option></select><button type="button" id="devDir3" class="cc-sort-dir" onclick="setDevSort(3,0,1)">↓</button></span><span class="cc-th-lbl">Signal &amp; Rates</span></div></th>
<th style="text-align:right;"><div class="cc-th-box cc-th-box-r"><span id="devTh4" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setDevSort(4,this.value,0)" onchange="setDevSort(4,this.value,0)"><option value="fail">TX Fails</option><option value="tot">TX Total</option><option value="fpct">Fail %</option><option value="flags">Flags</option><option value="blk">Blocked</option></select><button type="button" id="devDir4" class="cc-sort-dir" onclick="setDevSort(4,0,1)">↑</button></span><span class="cc-th-lbl">Fails</span></div></th>
</tr></thead>
      <tbody id="clientRows"></tbody>
    </table>
    </div>
  </div>
</div>
</td>
</tr>
</table>
</td>
<td width="10" align="center" valign="top">&nbsp;</td>
</tr>
</table>
</form>
<div id="footer"></div>
</body>
</html>
