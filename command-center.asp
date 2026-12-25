<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://w3.org">
<html xmlns="http://w3.org">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta HTTP-EQUIV="Pragma" CONTENT="no-cache">
<meta HTTP-EQUIV="Expires" CONTENT="-1">
<link rel="shortcut icon" href="images/favicon.png">
<link rel="icon" href="images/favicon.png">
<title>ccMerlin Command Center</title>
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
.cc-btn:disabled { cursor: default !important; pointer-events: none !important; opacity: 0.42 !important; filter: grayscale(0.5) !important; cursor: not-allowed !important; }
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
.cc-diag-btns .cc-btn:disabled { cursor: default !important; pointer-events: none !important; opacity: 0.42 !important; filter: grayscale(0.5) !important; cursor: not-allowed !important; }
.cc-btn:hover { background: rgba(139, 148, 158, 0.20); color: #e6edf3; }
.cc-diag-btns .cc-btn:disabled { cursor: default !important; pointer-events: none !important; opacity: 0.42 !important; filter: grayscale(0.5) !important; cursor: not-allowed !important; }
.cc-btn:hover { background: rgba(139, 148, 158, 0.20); color: #e6edf3; }
.cc-diag-btns .cc-btn.danger { background: #da3633; color: #ffffff; border: 1px solid #ff7b72; }
.cc-btn.refresh { background: var(--cc-refresh) !important; border: 1px solid #2ea043 !important; color: #e6edf3 !important; }
.cc-drawer-top { display: flex; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 8px; }
.cc-drawer-title { font-size: 13px; font-weight: bold; color: #58a6ff; flex: 1; }
.cc-diag-btns .cc-btn { border-radius: 999px !important; padding: 6px 14px; font-size: 11px; font-weight: 500; letter-spacing: 0.2px; background: rgba(88, 166, 255, 0.14) !important; color: #c9d1d9 !important; border: 1px solid rgba(88, 166, 255, 0.35) !important; }
.cc-diag-btns .cc-btn:disabled { cursor: default !important; pointer-events: none !important; opacity: 0.42 !important; filter: grayscale(0.5) !important; cursor: not-allowed !important; }
.cc-btn:hover { background: rgba(88, 166, 255, 0.24) !important; color: #ffffff !important; }
.cc-nav-bar { min-height:44px;visibility:hidden;display:flex; gap:10px; padding-bottom:12px; margin-bottom:14px; border-bottom:1px solid #566368; }
.cc-nav-tab { border:1px solid rgba(255,255,255,0.22) !important; border-radius:5px !important; padding:8px 17px !important; font-family:Arial,Helvetica,sans-serif !important; font-size:13.5px !important; font-weight:bold !important; color:var(--cc-text) !important; background:linear-gradient(to bottom,rgba(255,255,255,0.12) 0%,rgba(0,0,0,0.28) 100%),var(--cc-btn) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.18),0 1px 2px rgba(0,0,0,0.4) !important; cursor:pointer !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; }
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
    --cc-et8: #d2a8ff;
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
    --cc-et8: #d2a8ff;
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
    --cc-et8: #d2a8ff;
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
.cc-nav-tab { border:1px solid rgba(255,255,255,0.22) !important; border-radius:5px !important; padding:8px 17px !important; font-family:Arial,Helvetica,sans-serif !important; font-size:13.5px !important; font-weight:bold !important; color:var(--cc-text) !important; background:linear-gradient(to bottom,rgba(255,255,255,0.12) 0%,rgba(0,0,0,0.28) 100%),var(--cc-btn) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.18),0 1px 2px rgba(0,0,0,0.4) !important; cursor:pointer !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; }
.cc-nav-tab.active { background:linear-gradient(to bottom,rgba(255,255,255,0.22) 0%,rgba(0,0,0,0.25) 100%),var(--cc-active,var(--cc-accent)) !important; border:1px solid var(--cc-accent) !important; color:#ffffff !important; font-weight:bold !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.28),0 1px 6px rgba(0,0,0,0.45) !important; }
#tabHealth table, #tabScripts table, #tabHealth div[style*="background:#363f43"], #tabScripts div[style*="background:#363f43"], #tabHealth div[style*="background:#161b22"], #tabScripts div[style*="background:#161b22"], #hltScriptRows, #hltScriptRows tr, #hltConfigRows, #hltConfigRows tr {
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
#tabHealth > div, #tabHealth div[style*="border-radius:8px"], #tabScripts > div, #tabScripts div[style*="border-radius:8px"] {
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
#tabHealth button, #tabScripts button:not([style*="none"]), #scriptDrawer button, #cronDrawer button { border-radius: 999px !important; padding: 4px 12px !important; }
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
.cc-header, .cc-table-box, #tabHealth, #tabHealth > div, #tabScripts, #tabScripts > div {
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
.cc-header, .cc-table-box, #tabHealth, #tabHealth > div, #tabScripts, #tabScripts > div {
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
.cc-th-active .cc-sort-sel,.cc-th-active .cc-sort-dir{border-color:var(--cc-accent) !important;color:var(--cc-accent) !important;background-color:#1e2a38 !important;box-shadow:0 0 0 1px rgba(88,166,255,0.25) !important}
#clientRows td:first-child,#tabDevices th:first-child{text-align:left !important;padding-left:4px !important}
#clientRows td:last-child,#hltScriptRows td:last-child{text-align:right !important;padding-right:4px !important}
#clientRows td{font-size:13px !important}#clientRows td strong{font-size:14px !important}
@media(max-width:760px){#clientRows td{font-size:11px !important}#clientRows td strong{font-size:12px !important}#tabDevices th,#clientRows td{padding-left:2px !important;padding-right:2px !important}.cc-th-wrap{gap:2px !important}.cc-th-lbl{font-size:11.5px !important}.cc-sort-sel{max-width:62px !important;padding:2px 12px 2px 5px !important;font-size:11px !important}.cc-sort-dir{padding:1px 4px !important;font-size:11px !important}}
.content_bg,#tabMenu,#mainMenu{height:auto !important;min-height:0 !important}.cc-table-box{border-radius:10px !important;overflow:hidden !important;height:auto !important;overflow:visible !important}#clientRows{contain:layout style}
#tabDevices th,#clientRows td{padding-left:4px !important;padding-right:4px !important}#tabDevices th:last-child,#clientRows td:last-child{padding-right:8px !important}
#diagDrawer{box-sizing:border-box !important;width:100% !important;max-width:100% !important;overflow-x:hidden !important}#diagDrawer > div:first-child,#diagTitle{white-space:normal !important;word-break:break-word !important;overflow-wrap:anywhere !important}
#inlineDiagTr td,#diagDrawer,#diagTitle,#diagOutput{text-align:left !important}
#tabDevices th,#clientRows td{padding-left:3px !important;padding-right:3px !important;box-sizing:border-box !important}#clientRows td{font-size:13px !important}#clientRows td strong{font-size:13.5px !important}#clientRows td .badge{padding:1px 6px !important}#tabDevices thead th:nth-child(1),#clientRows tr:not(#inlineDiagTr) td:nth-child(1){width:192px !important;max-width:192px !important;overflow:hidden !important;text-overflow:ellipsis !important}#tabDevices thead th:nth-child(2),#clientRows tr:not(#inlineDiagTr) td:nth-child(2){width:285px !important;max-width:285px !important;overflow:hidden !important;text-overflow:ellipsis !important}#tabDevices thead th:nth-child(3),#clientRows tr:not(#inlineDiagTr) td:nth-child(3){width:195px !important;max-width:195px !important}#clientRows tr:not(#inlineDiagTr) td:nth-child(3) > span:first-child{font-size:14px !important}#clientRows tr:not(#inlineDiagTr) td:nth-child(3) span[style*="font-size:11px"]{font-size:12px !important}#tabDevices thead th:nth-child(4),#clientRows tr:not(#inlineDiagTr) td:nth-child(4){width:72px !important;max-width:72px !important}
  .cc-btn { transition: transform 0.08s ease, filter 0.12s ease, opacity 0.12s ease; }
  .cc-btn:disabled { cursor: default !important; pointer-events: none !important; opacity: 0.42 !important; filter: grayscale(0.5) !important; cursor: not-allowed !important; }
.cc-btn:hover { filter: brightness(1.12); }
  .cc-btn:active { transform: translateY(1px) scale(0.97); filter: brightness(0.88); }
.cc-qsvc-dot { display:inline-block; width:8px; height:8px; border-radius:50%; margin-right:2px; background:#64748b; flex-shrink:0; }
.cc-qsvc-dot.on { background:#3fb950; box-shadow:0 0 7px rgba(63,185,80,0.85); }
.cc-qsvc-dot.off { background:#f85149; box-shadow:0 0 7px rgba(248,81,73,0.85); }
.cc-qsvc-dot.warn { background:#e3b341; box-shadow:0 0 7px rgba(227,179,65,0.85); }
button.cc-cron-pill.cc-active-pill { border-color:#8b80f9 !important; box-shadow:0 0 0 1px #8b80f9 !important; }
button.cc-svc-pill.cc-active-pill, button#btnNtpDiag.cc-active-pill { border-color:#58a6ff !important; box-shadow:0 0 0 1px #58a6ff !important; }
.cc-addon-click { cursor:pointer !important; transition:transform 0.14s ease, border-color 0.18s ease; }
.cc-addon-click:hover { transform:translateY(-1px); border-color:#58a6ff !important; }
.cc-addon-click.cc-active-pill { border-color:#58a6ff !important; box-shadow:0 0 0 1px #58a6ff; }
.cc-inspect-drawer { display:none; width:100%; margin-top:10px; padding:14px 16px; background:#1c2430; border:1px solid #388bfd; border-radius:9px; box-sizing:border-box; }
.cc-inspect-head { display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; padding-bottom:10px; margin-bottom:10px; border-bottom:1px solid rgba(148,163,184,0.18); }
.cc-inspect-title { font-size:15.5px; font-weight:700; color:#ffffff; margin-right:8px; }
.cc-inspect-ver { font-size:12px; font-weight:600; color:#79c0ff; background:rgba(56,139,253,0.15); border:1px solid rgba(56,139,253,0.4); padding:2px 9px; border-radius:999px; margin-right:6px; }
.cc-inspect-desc { font-size:14px; line-height:1.55; color:#c9d1d9; margin-bottom:12px; }
.cc-inspect-grid { display:grid; grid-template-columns:repeat(auto-fit, minmax(230px, 1fr)); gap:10px; margin-bottom:10px; }
.cc-inspect-box { background:#262d31; border:1px solid #48545c; border-radius:7px; padding:10px 12px; }
.cc-inspect-lbl { font-size:11px; font-weight:700; text-transform:uppercase; color:#8b949e; margin-bottom:5px; }
.cc-inspect-val { font-size:14px; line-height:1.5; color:#f0f6fc; word-break:break-word; }
.cc-inspect-pre { font-family:monospace; font-size:12px; line-height:1.5; color:#c9d1d9; background:#161b22; border:1px solid #30363d; border-radius:6px; padding:8px 10px; margin:0; white-space:pre-wrap; word-break:break-all; max-height:140px; overflow-y:auto; }
.cc-qsvc-dot { display:inline-block; width:8px; height:8px; border-radius:50%; margin-right:2px; background:#64748b; flex-shrink:0; }
.cc-qsvc-dot.on { background:#3fb950; box-shadow:0 0 7px rgba(63,185,80,0.85); }
.cc-qsvc-dot.off { background:#f85149; box-shadow:0 0 7px rgba(248,81,73,0.85); }
.cc-addon-click { cursor:pointer !important; transition:transform 0.14s ease, border-color 0.18s ease; }
.cc-addon-click:hover { transform:translateY(-1px); border-color:#58a6ff !important; }
.cc-addon-click.cc-active-pill { border-color:#58a6ff !important; box-shadow:0 0 0 1px #58a6ff; }
.cc-inspect-drawer { display:none; width:100%; margin-top:10px; padding:14px 16px; background:#1c2430; border:1px solid #388bfd; border-radius:9px; box-sizing:border-box; }
.cc-inspect-head { display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; padding-bottom:10px; margin-bottom:10px; border-bottom:1px solid rgba(148,163,184,0.18); }
.cc-inspect-title { font-size:15.5px; font-weight:700; color:#ffffff; margin-right:8px; }
.cc-inspect-ver { font-size:12px; font-weight:600; color:#79c0ff; background:rgba(56,139,253,0.15); border:1px solid rgba(56,139,253,0.4); padding:2px 9px; border-radius:999px; margin-right:6px; }
.cc-inspect-desc { font-size:14px; line-height:1.55; color:#c9d1d9; margin-bottom:12px; }
.cc-inspect-grid { display:grid; grid-template-columns:repeat(auto-fit, minmax(230px, 1fr)); gap:10px; margin-bottom:10px; }
.cc-inspect-box { background:#262d31; border:1px solid #48545c; border-radius:7px; padding:10px 12px; }
.cc-inspect-lbl { font-size:11px; font-weight:700; text-transform:uppercase; color:#8b949e; margin-bottom:5px; }
.cc-inspect-val { font-size:14px; line-height:1.5; color:#f0f6fc; word-break:break-word; }
.cc-inspect-pre { font-family:monospace; font-size:12px; line-height:1.5; color:#c9d1d9; background:#161b22; border:1px solid #30363d; border-radius:6px; padding:8px 10px; margin:0; white-space:pre-wrap; word-break:break-all; max-height:140px; overflow-y:auto; }
#hltScriptRows td:first-child strong { font-size: 14px !important; } </style>
<script>
function lockBtnW(b){if(!b||b.tagName==="SELECT"||b.tagName==="INPUT"||b.classList.contains("cc-nav-tab")||b.classList.contains("filter-btn")||b.classList.contains("band-btn"))return;if(!b.dataset.fixw){var w=Math.ceil(b.getBoundingClientRect().width);if(w>0){b.style.width=w+"px";b.style.minWidth=w+"px";b.style.maxWidth=w+"px";b.dataset.fixw="1";}}}
document.addEventListener("pointerdown",function(e){var b=e.target&&e.target.closest?e.target.closest("button,.cc-btn"):null;if(b)lockBtnW(b);},true);
function escHtml(s){return String(s==null?"":s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;").replace(/'/g,"&#39;");}
var WOL_PC_DETECT_CONFIG = {
  includeKeywords: ['pc', 'laptop', 'desktop', 'macbook', 'imac', 'macmini', 'macstudio', 'nuc', 'workstation', 'rig', 'tower', 'book', 'mini', 'studio', 'gaming', 'gamer', 'htpc', 'linux', 'ubuntu', 'debian', 'windows', 'win10', 'win11'],
  includeBrands: ['asus', 'rog', 'msi', 'gigabyte', 'aorus', 'asrock', 'evga', 'dell', 'alienware', 'xps', 'hp', 'omen', 'pavilion', 'envy', 'lenovo', 'thinkpad', 'ideapad', 'legion', 'acer', 'predator', 'nitro', 'apple', 'microsoft', 'surface', 'razer', 'corsair', 'nzxt', 'ibuypower', 'cyberpowerpc', 'origin', 'framework', 'system76', 'intel', 'amd', 'ryzen', 'minisforum', 'beelink'],
  excludeKeywords: ['chromebook', 'rog ally', 'ally', 'steam deck', 'nas', 'synology', 'qnap', 'mybook', 'wdmycloud', 'mycloud', 'truenas', 'unraid', 'diskstation', 'tv', 'roku', 'appletv', 'shield', 'xbox', 'playstation', 'ps4', 'ps5', 'nintendo', 'printer', 'camera', 'ring', 'nest', 'echo', 'alexa', 'hub', 'bridge', 'lutron', 'hue', 'sonos', 'receiver', 'avr', 'iphone', 'ipad', 'galaxy', 'pixel', 'android', 'phone', 'tablet', 'watch', 'plug', 'bulb', 'thermostat', 'garage', 'doorbell', 'vacuum', 'roomba']
};
var allClients = [];
var priRouterName = 'Primary';
var secRouterName = '';
var activeFilter = 'ALL';
var selectedBands = [];
var selectedSpeeds = [];
var selectedClient = null;
var activePollTimer = null;
var wifiSvg = '<svg width="11" height="11" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" style="vertical-align:-1px;margin-right:3px;"><path d="M1.5 6.2a10 10 0 0 1 13 0"/><path d="M4.2 8.9a6.2 6.2 0 0 1 7.6 0"/><path d="M6.9 11.6a2.4 2.4 0 0 1 2.2 0"/><circle cx="8" cy="13.8" r="0.9" fill="currentColor" stroke="none"/></svg>';
var ethSvg = '<svg viewBox="0 0 16 16" width="12" height="12" ' +
    'style="vertical-align:-2px;margin-right:4px;fill:currentColor;">' +
    '<path d="M2 2h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1h-3v2H5v-2H2a1 1 ' +
    '0 0 1-1-1V3a1 1 0 0 1 1-1zm1 2v6h10V4H3zm2 1h1v2H5V5zm2.5 ' +
    '0h1v2h-1V5zM10 5h1v2h-1V5z"/></svg>';
function pokeRouter(actName) { if (actName && !/^(start_|restart_|stop_)/.test(actName)) actName = 'start_' + actName; var pg = window.location.pathname.split('/').pop() || '__CC_WEBUI_PAGE__'; var body = 'current_page=' + pg + '&next_page=' + pg + '&action_mode=apply&action_script=' + encodeURIComponent(actName) + '&action_wait='; return fetch("/start_apply.htm", { method: "POST", credentials: "same-origin", headers: { "Content-Type": "application/x-www-form-urlencoded" }, body: body }).catch(function(){}); }
function initial() {
  if (typeof loadDevRules === 'function') loadDevRules();
    if (typeof show_menu === 'function') show_menu();
    loadData();
    if (typeof loadHealth === 'function') loadHealth();
  if (typeof loadTimeSched === 'function') loadTimeSched();
  if (typeof initCcSections === 'function') initCcSections();
try { var _urlTab=(new URLSearchParams(window.location.search).get('tab')||'').toUpperCase(); if(_urlTab){switchMainTab(_urlTab);} else { var _nav=(performance.getEntriesByType&&performance.getEntriesByType('navigation')[0])?performance.getEntriesByType('navigation')[0].type:'';var savedTab=(_nav==='reload')?localStorage.getItem('cc_active_tab'):'HEALTH'; if (savedTab) switchMainTab(savedTab); } } catch (e) {}
}
var CC_THEME_DEFAULTS = {
    '--cc-card': '#262d31',
    '--cc-header': '#262d31',
    '--cc-accent': '#58a6ff',
    '--cc-btn': '#1a2c32',
    '--cc-band': '#232136',
    '--cc-reg': '#2ea043',
    '--cc-iot': '#d29922',
    '--cc-et8': '#d2a8ff',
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
function ccThemeKey(tab) { var k = tab || CC_CUR_TAB; if (k === 'SCRIPTS') k = 'HEALTH'; return 'cc_theme_' + k; }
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
    if (lbl) lbl.innerText = (CC_CUR_TAB === 'HEALTH' || CC_CUR_TAB === 'SCRIPTS') ? 'Health / Scripts' : 'Wi-Fi & LAN Devices';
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
    '--cc-et8': '#d2a8ff',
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
             '<div style="font-size:11px;color:var(--cc-subtext);line-height:1.25;margin-top:2px;">' + desc + '</div></div></label>';
    }
    g.innerHTML = h;
}
function checkCcUpdate(btn) {
  if (btn && btn.dataset.ready === '1') {
    if (!confirm('Install ccMerlin v' + btn.dataset.rver + ' from GitHub now?')) return;
    btn.disabled = true; btn.innerText = 'Updating...';
    pokeRouter('start_cc_d_amtmupdate');
    setTimeout(function(){ location.reload(); }, 6500); return;
  }
  if (btn) { lockBtnW(btn); btn.disabled = true; btn.innerText = 'Checking...'; }
  pokeRouter('start_cc_d_chkupdate');
  var tr = 0, tm = setInterval(function() {
    tr++; fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
        if (j || tr >= 14) {
          clearInterval(tm); if (btn) btn.disabled = false;
          var sub = document.getElementById('ccUpdSub');
          if (j && j.avail) {
            if (btn) { btn.dataset.ready = '1'; btn.dataset.rver = j.remote; btn.style.borderColor = '#3fb950'; btn.style.color = '#3fb950'; btn.innerText = 'Install v' + j.remote; }
            if (sub) sub.innerHTML = 'New version <strong style="color:#3fb950;">v' + escHtml(j.remote) + '</strong> is available (current: v' + escHtml(j.cur) + ').';
          } else {
            if (btn) { btn.disabled = true; btn.innerText = 'Up to Date'; setTimeout(function(){ if (btn) { btn.disabled = false; btn.innerText = 'Check for Update'; } }, 5000); }
            if (sub && j) sub.innerText = 'You are running the latest version (v' + j.cur + ').';
          }
        }
      }).catch(function(){});
  }, 550);
}
function uninstallCcMerlin() {
    if (!confirm("Completely uninstall ccMerlin?\n\nThis removes the WebUI tab, cron jobs, service-event hooks, firewall rules, ccMerlin SSH keys, and /jffs/addons/command-center/.\n\nNote: The router WebUI service will restart to clear the Addons menu, so you will be returned to the router login screen.")) return;
    pokeRouter("start_command_center_uninstall");
    var ub=document.querySelector("button[onclick*=uninstallCcMerlin]");if(ub){ub.disabled=true;ub.innerText="Uninstalling...";}
    setTimeout(function(){ window.location.href = "/index.asp"; }, 3000);
}
function toggleColorModal() {
    buildColorPickerGrid();
    var m = document.getElementById('ccColorModal');
    if (!m) return;
    m.style.display = (m.style.display === 'none') ? 'block' : 'none';
}
(function() {
    var initTab = 'HEALTH';
    try { var _urlTab=(new URLSearchParams(window.location.search).get('tab')||'').toUpperCase(); if(_urlTab){switchMainTab(_urlTab);} else { if (localStorage.getItem('cc_active_tab') === 'HEALTH' || localStorage.getItem('cc_active_tab') === 'SCRIPTS') initTab = 'HEALTH'; } } catch (e) {}
    buildColorPickerGrid();
    loadCcTabTheme(initTab);
})();
var ccAutoTmr=null;
function updateAutoRef(){var c=document.getElementById("chkAutoRef"),s=document.getElementById("selAutoSec");if(!c||!s)return;var on=c.checked,sec=parseInt(s.value,10)||15;try{localStorage.setItem("cc_ar_on",on?"1":"0");localStorage.setItem("cc_ar_sec",String(sec));}catch(e){}if(ccAutoTmr){clearInterval(ccAutoTmr);ccAutoTmr=null;}if(on)ccAutoTmr=setInterval(function(){if(!window.ccRefreshing)triggerRefresh();},sec*1000);}
function triggerRefresh() {
  if (activeMainTab === 'HEALTH' || activeMainTab === 'SCRIPTS') {
    if (window.ccRefreshing) return; window.ccRefreshing = true;
    var bH = document.getElementById('btnRefresh'), pH = window._hltUpdatedTs || '';
    lockBtnW(bH); if (bH) { bH.disabled = true; bH.innerText = 'Refreshing...'; }
    pokeRouter('start_cc_h_refresh');
    var trH = 0, tmH = setInterval(function() {
      trH++; loadHealth();
      if ((window._hltUpdatedTs && window._hltUpdatedTs !== pH) || trH >= 20) {
        clearInterval(tmH);
        if (bH) { bH.disabled = false; bH.innerText = 'Refresh Now'; }
        window.ccRefreshing = false;
      }
    }, 600); return;
  }
    if (window.ccRefreshing) return;
    window.ccRefreshing = true;
    var btn = document.getElementById('btnRefresh');
    var prevTs = (document.getElementById('lastUpdated') || {}).innerText || '';
    lockBtnW(btn);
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
      window._devUpdatedTs = 'Last Updated: ' + (data.updated || 'Unknown');
      if (activeMainTab === 'DEVICES') document.getElementById('lastUpdated').innerText = window._devUpdatedTs;
            priRouterName = data.primary_router || 'Primary';
            secRouterName = data.secondary_router || '';
            var tEl = document.getElementById('ccMainTitle');
        if (tEl) tEl.innerHTML = 'ccMerlin &mdash; ' + (secRouterName ? 'Multi-Node' : 'Single-Node') + ' Command Center &mdash; Telemetry, Health, Security &amp; Scripts';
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
            renderTable();
        var _do = document.getElementById('diagOutput'); var savedOut = _do ? _do.innerText : '';
        var curIdx = -1;
        if (curIdx !== -1) { selectDevice(curIdx, true); document.getElementById("diagOutput").innerText = savedOut; }
      });
}
function setFilter(f, el) {
    if (f === 'WIRED') { selectedBands = []; var bbs = document.getElementsByClassName('band-btn'); for (var j = 0; j < bbs.length; j++) bbs[j].classList.remove('active'); }
  if (f !== 'ALL' && f !== 'WIRED') { selectedSpeeds = []; var sbs = document.getElementsByClassName('speed-btn'); for (var sj = 0; sj < sbs.length; sj++) sbs[sj].classList.remove('active'); }
    closeDrawer();
    activeFilter = f;
    var btns = document.getElementsByClassName('filter-btn');
    for (var i = 0; i < btns.length; i++) btns[i].classList.remove('active');
    el.classList.add('active');
    saveDevView();
    renderTable();
}
function toggleSpeed(sp, el) {
  closeDrawer();
  var idx = selectedSpeeds.indexOf(sp);
  if (idx === -1) { selectedSpeeds.push(sp); el.classList.add('active'); }
  else { selectedSpeeds.splice(idx, 1); el.classList.remove('active'); }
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
        escHtml(selectedClient.name) + ' (' + escHtml(selectedClient.ip) + ' | ' +
        selectedClient.mac + ' | ' + selectedClient.router + ' &bull; ' + (selectedClient.band || '') + ' (' + selectedClient.iface + ')' + blkTag;
    var isWired = (selectedClient.band === 'Wired');
    var kBtn = document.getElementById('btnKickWifi');
    if (kBtn) kBtn.style.setProperty('display', isWired ? 'none' : 'inline-flex', 'important');
    var rBtn = document.getElementById('btnRfWifi');
    if (rBtn) rBtn.style.setProperty('display', isWired ? 'none' : 'inline-flex', 'important');
    var sBtn = document.getElementById('selWiredSpeed');
    if (sBtn) { sBtn.style.setProperty('display', isWired ? 'inline-flex' : 'none', 'important'); sBtn.value = ''; }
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
            if (wfBtn) wfBtn.style.setProperty('display', isWired ? 'none' : 'inline-flex', 'important');
        }
    }
    document.getElementById('diagOutput').innerText =
        'Tap a diagnostic button below to inspect ' + selectedClient.name + '.';
}
document.addEventListener('click', function(e) { var tr = document.getElementById('inlineDiagTr'); if (!tr || tr.contains(e.target)) return; if (e.target.closest && e.target.closest('tr[onclick*="selectDevice"], #diagDrawer, #ccUnifiedConfirmModal')) return; closeDrawer(); });
function closeDrawer() {
    selectedClient = null;
    parkInlineDrawer(document.getElementById('diagDrawer'), 'inlineDiagTr');
    if (activePollTimer) { clearInterval(activePollTimer); activePollTimer = null; }
}
function runDiag(act, onComplete) {
    var _db = document.activeElement;
    window.ccLockScope('#diagDrawer', true, _db);
    var _origDone = onComplete;
    onComplete = function() { window.ccLockScope('#diagDrawer', false); if (typeof _origDone === 'function') _origDone(); };
    if (!selectedClient) return;
    var label = escHtml(selectedClient.name) + ' (' + escHtml(selectedClient.ip) + ' | ' + selectedClient.mac + ')';
    if (act === 'kick' && !confirm('Kick & re-auth ' + label + '?')) return;
    if (activePollTimer) { clearInterval(activePollTimer); activePollTimer = null; }
    var reqId = (Date.now() % 100000).toString();
    var cleanMac = selectedClient.mac.replace(/:/g, '');
    var rIdx = (secRouterName && selectedClient.router === secRouterName) ? '1' : '0';
    var payload = 'start_cc_d_' + act + '_' + rIdx + '_' + selectedClient.iface + '_' + cleanMac + '_' + selectedClient.ip + '_' + reqId;
    var outBox = document.getElementById('diagOutput');
    outBox.innerText = 'Running ' + act + ' for ' + label + '...';
    pokeRouter(payload);
    var tries = 0;
    activePollTimer = setInterval(function() {
        tries++;
        fetch('/user/command_center_diag.json?_=' + Date.now())
            .then(function(r) { return r.text(); })
            .then(function(txt) {
                if (txt && txt.indexOf('[REQ:' + reqId + ']') !== -1) {
                    clearInterval(activePollTimer); activePollTimer = null;
                    outBox.innerText = txt; window.ccLockScope('#diagDrawer', false);
                    if (typeof onComplete === 'function') onComplete();
                } else if (tries >= 35) {
                    clearInterval(activePollTimer); activePollTimer = null;
                    outBox.innerText = 'Timed out waiting for response.'; window.ccLockScope('#diagDrawer', false);
                }
            });
    }, 500);
}
function toggleBlock(mode) {
    if (!selectedClient) return;
    var isBlk = !!selectedClient.blocked;
    var act = isBlk ? 'unblock' : (mode || 'block');
    var label = escHtml(selectedClient.name) + ' (' + escHtml(selectedClient.ip) + ' | ' + selectedClient.mac + ')';
    var scope = (act === 'blockwan') ? 'WAN access' : ((act === 'blocklan') ? 'LAN access' : ((act === 'blockwifi') ? 'Wi-Fi access' : 'all access (LAN & WAN)'));
    var msg = isBlk ? ('Restore access for ' + label + '?') : ('Block ' + scope + ' for ' + label + '?');
    if (!window._ccSkipBlkConf) { window.ccShowStyledConfirm({title:isBlk?'Restore Device Access?':'Block Device Access?',borderColor:'#38bdf8',html:msg,buttons:[{text:isBlk?'Restore Access':'Block Access',color:isBlk?'#3fb950':'#ff7b72',onClick:function(){window._ccSkipBlkConf=true;toggleBlock(mode);window._ccSkipBlkConf=false;}}]}); return; }
    runDiag(act, function() {
        if (selectedClient) {
            selectedClient.blocked = (act !== 'unblock');
            selectedClient.flags = (act === 'unblock') ? 'Restored' : ((act === 'blockwan') ? 'BLOCKED: WAN Only' : ((act === 'blocklan') ? 'BLOCKED: LAN Only' : ((act === 'blockwifi') ? 'BLOCKED: Wi-Fi Only' : 'BLOCKED: All Access')));
            renderTable();
            var _bi = allClients.indexOf(selectedClient); if (_bi !== -1) { var _bo = document.getElementById("diagOutput").innerText; selectDevice(_bi, true); document.getElementById("diagOutput").innerText = _bo; }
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
function setWiredSpeed(spd) {
  if (!selectedClient || !spd) return;
  var lbl = (spd === 'AUTO') ? 'Auto-Detect' : (spd === '10000' ? '10 Gbps' : (spd === '5000' ? '5 Gbps' : (spd === '2500' ? '2.5 Gbps' : (spd === '1000' ? '1 Gbps' : (spd === '10' ? '10 Mbps' : '100 Mbps')))));
  var out = document.getElementById('diagOutput');
  if (out) out.innerText = "Saved wired link speed [" + lbl + "] for " + selectedClient.name + " (" + selectedClient.mac + ").";
  var _pt=selectedClient.dtype, _kb=(spd==='AUTO')?1000000:(parseInt(spd,10)*1000); window.ccPendingSpeed=window.ccPendingSpeed||{}; window.ccPendingSpeed[selectedClient.mac.toUpperCase()]={kb:_kb,exp:Date.now()+15000}; selectedClient.tx_kbps=_kb; selectedClient.rx_kbps=_kb; sendDeviceTag('SPD_'+spd); selectedClient.dtype=_pt; if(window.ccPendingTags) delete window.ccPendingTags[selectedClient.mac]; renderTable();
  var sel = document.getElementById('selWiredSpeed'); if (sel) sel.value = '';
  setTimeout(loadData, 2000);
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
  if (window.ccTagBusy) { var _bo = document.getElementById("diagOutput"); if (_bo) _bo.innerText = "Please wait 1 second for the previous save to finish..."; return; }
  window.ccTagBusy = true;
  ["selDeviceTag","selWiredSpeed"].forEach(function(id){ var el = document.getElementById(id); if (el) el.disabled = true; });
  setTimeout(function(){ window.ccTagBusy = false; ["selDeviceTag","selWiredSpeed"].forEach(function(id){ var el = document.getElementById(id); if (el) el.disabled = false; }); }, 1600);
    if (!selectedClient) return;
    var cleanMac = selectedClient.mac.replace(/:/g, '');
    var hex = '';
    for (var i = 0; i < tagVal.length && i < 18; i++) {
        hex += ("0" + tagVal.charCodeAt(i).toString(16)).slice(-2);
    }
    var disp = (tagVal === "NONE") ? "" : ((tagVal === "AUTO") ? "General Device" : tagVal);
  if (tagVal.indexOf('SPD_') !== 0) {
    window.ccPendingTags[selectedClient.mac.toUpperCase()] = { val: disp, exp: Date.now() + 25000 };
    selectedClient.dtype = disp;
  }
    var _ci=allClients.indexOf(selectedClient);
    var disp = (tagVal === "NONE") ? "No Label" : ((tagVal === "AUTO") ? "Auto-Detect" : tagVal);
    var out = document.getElementById("diagOutput");
    if (out) out.innerText = "Saved permanent label [" + disp + "] for " + selectedClient.name + " (" + selectedClient.mac + ").";
    if (_ci !== -1) { selectDevice(_ci, true); if (out) document.getElementById("diagOutput").innerText = "Saved permanent label [" + disp + "] for " + selectedClient.name + " (" + selectedClient.mac + ")."; }
    renderTable();
  if (_ci !== -1) { selectDevice(_ci, true); var _o2 = document.getElementById("diagOutput"); if (_o2) _o2.innerText = "Saved permanent label [" + disp + "] for " + selectedClient.name + " (" + selectedClient.mac + ")."; }
    var cmds = ["start_cc_t0_" + cleanMac];
    for (var j = 0; j < hex.length; j += 14) cmds.push("start_cc_t1_" + hex.substr(j, 14));
    cmds.push("start_cc_t2_save");
    (function sendNext(idx){ if(idx>=cmds.length) return; pokeRouter(cmds[idx]); setTimeout(function(){ sendNext(idx+1); }, 250); })(0);
    return;
}
function toggleCat() {
    if (!selectedClient) return;
    var nextCat = (selectedClient.cat === 'IoT') ? 'Non IoT' : 'IoT';
    var label = escHtml(selectedClient.name) + ' (' + escHtml(selectedClient.ip) +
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
  var _nc = (nextCat === 'Non IoT') ? 'Regular' : 'IoT';
  window.ccPendingCat = window.ccPendingCat || {}; window.ccPendingCat[selectedClient.mac.toUpperCase()] = { cat: _nc, exp: Date.now() + 15000 };
  selectedClient.cat = _nc;
  renderTable();
  var _tIdx = allClients.indexOf(selectedClient); if (_tIdx !== -1) selectDevice(_tIdx, true);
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
                } else if (tries >= 35) {
                    clearInterval(activePollTimer);
                    activePollTimer = null;
                }
            });
    }, 500);
}
var devSort={col:3,key:'rssi',dir:'desc'},hltSort={col:1,key:'name',dir:'asc'};
function saveDevView(){try{localStorage.setItem('cc_dev_view',JSON.stringify({sort:devSort,flt:activeFilter,bands:selectedBands,q:(document.getElementById('devSearch')||{}).value||''}));}catch(e){}}
function resetDevView(){devSort={col:3,key:'rssi',dir:'desc'};activeFilter='ALL';selectedBands=[];selectedSpeeds=[];try{localStorage.removeItem('cc_dev_view');}catch(e){}var sq=document.getElementById('devSearch');if(sq)sq.value='';syncSortUI('dev',4,devSort);renderTable();}
function syncFilterUI(){var bs=document.getElementsByClassName('filter-btn');for(var i=0;i<bs.length;i++){var oc=bs[i].getAttribute('onclick')||'';bs[i].classList.toggle('active',oc.indexOf("'"+activeFilter+"'")!==-1);}var bbs=document.getElementsByClassName('band-btn');for(var j=0;j<bbs.length;j++){var boc=bbs[j].getAttribute('onclick')||'';var on=false;for(var k=0;k<selectedBands.length;k++){if(boc.indexOf("'"+selectedBands[k]+"'")!==-1)on=true;}if(!bbs[j].classList.contains('speed-btn'))bbs[j].classList.toggle('active',on);}var _wHide=(activeFilter==='WIRED');var _brs=document.querySelectorAll('#priBandRow,#secBandRow,[id^="satBandRow"]');for(var _r=0;_r<_brs.length;_r++){if(_brs[_r].id==='secBandRow'&&!_brs[_r].querySelector('.band-btn'))continue;_brs[_r].style.display=_wHide?'none':'flex';}}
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
function hltVal(s,k){if(k==='name')return(s.name||'').toLowerCase();if(k==='path')return(s.path||'').toLowerCase();if(k==='info')return(s.info||'').toLowerCase();if(k==='node')return(s.node||'').toLowerCase();if(k==='type')return s.user_script?0:(s.editable?1:2);if(k==='syn')return(s.syntax==='OK')?1:0;return 0;}
function sortHltIdx(arr){var idx=[],m=hltSort.dir==='asc'?1:-1;for(var i=0;i<arr.length;i++)idx.push(i);idx.sort(function(a,b){var va=hltVal(arr[a],hltSort.key),vb=hltVal(arr[b],hltSort.key);return(va<vb?-1:(va>vb?1:0))*m;});return idx;}
function setDevSort(col,k,flip){var _s=document.querySelector('#devTh'+col+' select');if(!k&&_s)k=_s.value;if(flip&&devSort.col===col)devSort.dir=(devSort.dir==='asc'?'desc':'asc');else{devSort.col=col;if(k)devSort.key=k;}saveDevView();syncSortUI('dev',4,devSort);renderTable();}
function setHltSort(col,k,flip){var _s=document.querySelector('#hltTh'+col+' select');if(!k&&_s)k=_s.value;if(flip&&hltSort.col===col)hltSort.dir=(hltSort.dir==='asc'?'desc':'asc');else{hltSort.col=col;if(k)hltSort.key=k;}syncSortUI('hlt',3,hltSort);if(window.lastHealthScripts)renderHltRows(window.lastHealthScripts);}
function syncSortUI(p,n,st){for(var i=1;i<=n;i++){var w=document.getElementById(p+'Th'+i),b=document.getElementById(p+'Dir'+i),s=w?w.querySelector('select'):null;if(w)w.classList.toggle('cc-th-active',st.col===i);if(b)b.textContent=(st.col===i&&st.dir==='desc')?'↓':'↑';if(s&&st.col===i)s.value=st.key;}}
function genDebugReport() {
  var box = document.getElementById('ccDebugBox');
  var b1 = document.getElementById('btnCopyDbg'), b2 = document.getElementById('btnDlDbg');
  if (b1) b1.style.display = 'none'; if (b2) b2.style.display = 'none';
  if (box) { box.style.display = 'block'; box.value = 'Generating debug report... please stand by...'; }
  fetch('/user/cc_debug_report.js?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.text() : ''; }).catch(function(){ return ''; }).then(function(prevTxt) {
    var prevHdr = (prevTxt.match(/^Generated:.*$/m) || [''])[0];
    if (typeof pokeRouter === 'function') pokeRouter('cc_d_debug');
    var tries = 0;
    var pollDbg = setInterval(function() {
      tries++;
      fetch('/user/cc_debug_report.js?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.text() : ''; }).then(function(txt) {
        var curHdr = (txt.match(/^Generated:.*$/m) || [''])[0];
        if (txt && txt.length > 1000 && txt !== prevTxt) {
          clearInterval(pollDbg);
          if (box) box.value = txt;
          if (b1) b1.style.display = 'inline-flex';
          if (b2) b2.style.display = 'inline-flex';
          if (typeof pokeRouter === 'function') pokeRouter('cc_d_cleardbg');
        } else if (tries >= 34) {
          clearInterval(pollDbg);
          if (box) box.value = txt || 'Timeout generating debug report. Try again.';
        }
      }).catch(function(){});
    }, 750);
  });
}
function copyDebugReport() {
  var box = document.getElementById('ccDebugBox');
  if (!box || !box.value) return;
  box.select(); document.execCommand('copy');
  var btn = document.getElementById('btnCopyDbg');
  if (btn) { btn.innerText = 'Copied!'; setTimeout(function(){ btn.innerText = 'Copy Report'; }, 1800); }
}
function ccExportStamp() { var d = new Date(), p = function(n){ return (n < 10 ? "0" : "") + n; }; return d.getFullYear() + "" + p(d.getMonth() + 1) + p(d.getDate()) + "-" + p(d.getHours()) + p(d.getMinutes()) + p(d.getSeconds()); }
function dlDebugReport() {
  var box = document.getElementById('ccDebugBox');
  if (!box || !box.value) return;
  var a = document.createElement('a'); a.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(box.value);
  var _v = ((document.getElementById('ccVerBadge')||{}).innerText||'v1.2.0').trim().replace(/[^A-Za-z0-9._-]/g,''); a.download = 'ccMerlin-' + _v + '-debug-' + ccExportStamp() + '.txt'; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
}
function dlUserScriptsTar() {
  var btn = document.getElementById("btnDevUsTar");
  lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = "Packing Scripts..."; }
  fetch("/user/cc_dev_ustar.js?t=" + Date.now(), {cache: "no-store"}).then(function(r){ return r.ok ? r.text() : ""; }).catch(function(){ return ""; }).then(function(prevTxt) {
    if (typeof pokeRouter === "function") pokeRouter("cc_d_devustar");
    var tries = 0;
    var pollUs = setInterval(function() {
      tries++;
      fetch("/user/cc_dev_ustar.js?t=" + Date.now(), {cache: "no-store"}).then(function(r){ return r.ok ? r.text() : ""; }).then(function(txt) {
        if (txt && txt.length > 100 && txt !== prevTxt) {
          clearInterval(pollUs);
          if (btn) { btn.disabled = false; btn.innerText = "Download User Scripts (.tar.gz)"; }
          var raw = atob(txt.trim()), arr = new Uint8Array(raw.length);
          for (var i = 0; i < raw.length; i++) arr[i] = raw.charCodeAt(i);
          var a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([arr], {type: "application/gzip"}));
          a.download = "ccMerlin-user-scripts-" + ccExportStamp() + ".tar.gz"; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
          if (typeof pokeRouter === "function") pokeRouter("cc_d_clearustar");
        } else if (tries >= 34) {
          clearInterval(pollUs);
          if (btn) { btn.disabled = false; btn.innerText = "Download User Scripts (.tar.gz)"; }
          alert("Timed out generating user scripts archive. Please try again.");
        }
      }).catch(function(){});
    }, 750);
  });
}
function dlDevTar() {
  var btn = document.getElementById("btnDevTar");
  lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = "Packing .tar.gz..."; }
  fetch("/user/cc_dev_tar.js?t=" + Date.now(), {cache: "no-store"}).then(function(r){ return r.ok ? r.text() : ""; }).catch(function(){ return ""; }).then(function(prevTxt) {
    if (typeof pokeRouter === "function") pokeRouter("cc_d_devtar");
    var tries = 0;
    var pollTar = setInterval(function() {
      tries++;
      fetch("/user/cc_dev_tar.js?t=" + Date.now(), {cache: "no-store"}).then(function(r){ return r.ok ? r.text() : ""; }).then(function(txt) {
        if (txt && txt.length > 100 && txt !== prevTxt) {
          clearInterval(pollTar);
          if (btn) { btn.disabled = false; btn.innerText = "Download GitHub Archive (.tar.gz)"; }
          var raw = atob(txt.trim()), arr = new Uint8Array(raw.length);
          for (var i = 0; i < raw.length; i++) arr[i] = raw.charCodeAt(i);
          var a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([arr], {type: "application/gzip"}));
          var v=(document.getElementById("ccVerBadge")||{}).innerText||"v1.2.0";a.download = "ccMerlin-" + v.trim().replace(/[^A-Za-z0-9._-]/g,"") + "-github-files-" + ccExportStamp() + ".tar.gz"; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
          if (typeof pokeRouter === "function") pokeRouter("cc_d_cleartar");
        } else if (tries >= 34) {
          clearInterval(pollTar);
          if (btn) { btn.disabled = false; btn.innerText = "Download GitHub Archive (.tar.gz)"; }
          alert("Timed out generating archive. Please try again.");
        }
      }).catch(function(){});
    }, 750);
  });
}
function dlDevBundle() {
  var btn = document.getElementById('btnDevBundle');
  lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = 'Generating bundle...'; }
  fetch('/user/cc_dev_bundle.js?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.text() : ''; }).catch(function(){ return ''; }).then(function(prevTxt) {
    if (typeof pokeRouter === 'function') pokeRouter('cc_d_devexport');
    var tries = 0;
    var pollBnd = setInterval(function() {
      tries++;
      fetch('/user/cc_dev_bundle.js?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.text() : ''; }).then(function(txt) {
        if (txt && txt.length > 1000 && txt !== prevTxt) {
          clearInterval(pollBnd);
          if (btn) { btn.disabled = false; btn.innerText = 'Download Full Code Bundle (.txt)'; }
          var bin = atob(txt.trim()), bytes = new Uint8Array(bin.length);
          for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
          var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([bytes], {type: 'text/plain;charset=utf-8'}));
          var _v = ((document.getElementById('ccVerBadge')||{}).innerText||'v1.2.0').trim().replace(/[^A-Za-z0-9._-]/g,''); a.download = 'ccMerlin-' + _v + '-full-code-bundle-' + ccExportStamp() + '.txt'; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
          if (typeof pokeRouter === 'function') pokeRouter('cc_d_clearbnd');
        } else if (tries >= 34) {
          clearInterval(pollBnd);
          if (btn) { btn.disabled = false; btn.innerText = 'Download Full Code Bundle (.txt)'; }
          alert('Timed out generating bundle. Please try again.');
        }
      }).catch(function(){});
    }, 750);
  });
}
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
      var _pc = window.ccPendingCat && window.ccPendingCat[(c.mac||"").toUpperCase()]; if (_pc && _pc.exp > Date.now()) { c.cat = _pc.cat; }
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
    if (selectedBands.length > 0 || selectedSpeeds.length > 0) {
      var matchBand = (selectedBands.length > 0 && selectedBands.indexOf(c.router + ':' + (c.band || '')) !== -1);
      var matchSpeed = false;
      if (selectedSpeeds.length > 0 && c.band === 'Wired') {
        var wKbps = Number(c.tx_kbps || c.rx_kbps || 0);
        var wTier = wKbps >= 10000000 ? '10G' : (wKbps >= 5000000 ? '5G' : (wKbps >= 2500000 ? '2.5G' : (wKbps >= 1000000 ? '1G' : (wKbps >= 100000 ? '100M' : (wKbps > 0 ? '10M' : '')))));
        if (selectedSpeeds.indexOf(wTier) !== -1) matchSpeed = true;
      }
      if (!matchBand && !matchSpeed) continue;
    }
        var hay = ((c.dtype || "") + " " + escHtml(c.name) + ' ' + c.ip + ' ' + c.mac + ' ' +
            c.ssid + ' ' + c.router + ' ' + (c.band || '')).toLowerCase();
        if (q && hay.indexOf(q) === -1) continue;
        var rCls = 'rssi-good';
        if (c.rssi <= -73) rCls = 'rssi-bad';
        else if (c.rssi <= -66) rCls = 'rssi-warn';
        var snrVal = c.snr || 0;
        var sCls = (snrVal >= 25) ? 'rssi-good'
            : ((snrVal >= 15) ? 'rssi-warn' : 'rssi-bad');
                var rBadge = (secRouterName && c.router === secRouterName)
            ? '<span class="badge b-et8">' + escHtml(c.router) + '</span>'
            : '<span class="badge b-axe">' + escHtml(c.router) + '</span>';
        var cBadge = (c.cat === 'IoT') ? '<span class="badge b-iot">IoT</span>' : '';
        var dLbl = c.dtype || 'General Device'; var tPill = '<span style="display:inline-block;padding:2px 7px;border-radius:10px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:var(--cc-subtext);border:1px solid #4c585c;">' + escHtml(dLbl) + '</span>';
        cBadge += tPill;
        var bLbl = (c.band === 'Wired') ? (ethSvg + c.band) : (wifiSvg + c.band + (c.chan ? (' &bull; Ch ' + c.chan) : ''));
        var bPill = c.band
            ? '<span style="display:inline-block;padding:1px 6px;' +
              'border-radius:999px;font-size:11px;font-weight:600;' +
              'background:#3d474b;color:#adbac7;border:1px solid #566368;' +
              'margin-right:5px;vertical-align:middle;">' + bLbl + '</span>'
            : '';
        var flgHtml = c.blocked
            ? '<span class="rssi-bad">' + (c.flags || 'BLOCKED') + '</span>'
            : ((c.flags === '0x4008')
                ? '<span class="rssi-bad">0x4008 (UNAUTH!)</span>' : c.flags);
        var col1Sub = 'Connected: ' + fmtUptime(c.uptime);
      var _ps = window.ccPendingSpeed && window.ccPendingSpeed[(c.mac||'').toUpperCase()]; if (_ps && _ps.exp > Date.now()) c.tx_kbps = _ps.kb;
        var col3Html = (c.band === 'Wired')
            ? '<td><span style="color:#3fb950;font-weight:bold;font-size:13px;">' +
              'Wired LAN</span><br><span style="color:#c2ccd0;font-size:11px;">' +
            ((c.tx_kbps && c.tx_kbps >= 1000000) ? (c.tx_kbps / 1000000).toFixed(1).replace(/\.0$/, '') + ' Gbps Link' : ((c.tx_kbps ? Math.round(c.tx_kbps / 1000) : 1000) + ' Mbps Link')) + '</span></td>'
            : '<td><span class="' + rCls + '" style="font-size:13px;">' +
              c.rssi + ' dBm</span> <span style="color:#c2ccd0;">&bull;</span> ' +
              '<span class="' + sCls + '" style="font-size:11px;">SNR ' +
              snrVal + 'dB</span> <span style="color:#c2ccd0;font-size:11px;">' +
              '&bull; N:' + (c.noise || -92) + '</span><br>' +
              '<span style="font-size:11px;">Tx ' + fmtMbps(c.tx_kbps) +
              ' / Rx ' + fmtMbps(c.rx_kbps) + '</span></td>';
        html += '<tr id="devRow_' + i + '" onclick="selectDevice(' + i + ');">' +
            '<td><strong>' + escHtml(c.name) +
            '</strong><br><span style="color:#c2ccd0;font-size:11px;">' +
            c.ip + '<br>' + c.mac + '</span><br>' +
            '<span style="color:#79c0ff;font-size:11px;">' + col1Sub + '</span></td>' +
            '<td>' + rBadge + ' ' + cBadge + '<br>' + bPill +
            '<span style="color:#c2ccd0;font-size:11px;vertical-align:middle;">' +
            escHtml(c.ssid) + ' (' + escHtml(c.iface) + ')</span></td>' +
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
var activeMainTab = (function(){try{return localStorage.getItem('cc_active_tab')||'HEALTH';}catch(e){return 'HEALTH';}})();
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
window.ccLockScope = function(sel, busy, activeBtn) {
  var root = (typeof sel === 'string') ? document.querySelector(sel) : sel;
  if (!root) return;
  if (root._ccLockTmr) { clearTimeout(root._ccLockTmr); root._ccLockTmr = null; }
  var bs = root.querySelectorAll('button, select, .cc-act-pill, tr[onclick], div[onclick^="toggleSclSec"]');
  for (var i = 0; i < bs.length; i++) {
    if (bs[i].classList.contains('cc-nav-tab') || bs[i].classList.contains('cc-sec-hint')) continue;
    if ('disabled' in bs[i]) bs[i].disabled = !!busy;
    bs[i].style.pointerEvents = busy ? 'none' : '';
    bs[i].style.opacity = ''; bs[i].style.filter = '';
  }
  if (busy) root._ccLockTmr = setTimeout(function(){ window.ccLockScope(root, false); }, 10000);
};
window._ccNodeQ = window._ccNodeQ || []; window._ccNodeBusy = false;
function sendNodeCmd(payload, cb){
  var _ab = document.activeElement, _sc = (_ab && _ab.closest) ? _ab.closest('#tabEmail,#tabAdminLock,#tabDev,#settingsNodesList') : null;
  window._ccNodeQ.push({payload:payload, cb:cb, ab:_ab, sc:_sc});
  if (window._ccNodeBusy) return;
  (function runNext(){
    if (!window._ccNodeQ.length) { window._ccNodeBusy = false; return; }
    window._ccNodeBusy = true;
    var job = window._ccNodeQ.shift();
    if (job.sc) window.ccLockScope(job.sc, true, job.ab);
    var hex = toHexStr(job.payload), cmds = ["start_cc_n0_init"];
    for (var i = 0; i < hex.length; i += 24) cmds.push("start_cc_n1_" + hex.substr(i, 24));
    cmds.push("start_cc_n2_run");
    (function next(k){
      if (k >= cmds.length) {
        if (job.sc && !job.cb) setTimeout(function(){ window.ccLockScope(job.sc, false); }, 1400);
        if (job.cb) job.cb();
        setTimeout(runNext, 350);
        return;
      }
      pokeRouter(cmds[k]);
      setTimeout(function(){ next(k + 1); }, 180);
    })(0);
  })();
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
      var tas=document.querySelectorAll("#settingsNodesList textarea");
      for(var ti=0;ti<tas.length;ti++) tas[ti].value=j.key||"No public key generated yet.";
      var mts=document.querySelectorAll("#settingsNodesList .cc-nd-meta");
      for(var mi=0;mi<mts.length;mi++) mts[mi].innerText="User: "+(j.user||"-")+"  |  Port: "+(j.port||"22")+"  |  Key: "+(j.key_path||"/jffs/configs/id_dropbear_cc");
      var db=document.getElementById("ccDetectedNodesBar");
      if(db){
        db.innerHTML="";
        if(j.detected && j.detected.length){
          var lbl=document.createElement("div");
          lbl.style.cssText="font-size:11px;color:#3fb950;margin-bottom:4px;";
          lbl.innerText="Auto-Detected LAN ASUS Nodes / APs (click to fill):";
          db.appendChild(lbl);
          var row=document.createElement("div");
          row.style.cssText="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px;";
          for(var i=0;i<j.detected.length;i++){
            (function(nd){
              var b=document.createElement("button");
              b.type="button";
              b.className="cc-btn";
              b.style.cssText="padding:3px 9px;font-size:11px;border-color:#2ea043;color:#3fb950;";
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
      if(pk) pk.value=j.key||"";
      var tas=document.querySelectorAll("#settingsNodesList textarea");
      for(var ti=0;ti<tas.length;ti++) tas[ti].value=j.key||"No public key generated yet.";
      var mts=document.querySelectorAll("#settingsNodesList .cc-nd-meta");
      for(var mi=0;mi<mts.length;mi++) mts[mi].innerText="User: "+(j.user||"-")+"  |  Port: "+(j.port||"22")+"  |  Key: "+(j.key_path||"/jffs/configs/id_dropbear_cc");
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
      info.innerHTML="<strong style=\"color:#e6edf3;font-size:13px;\">"+escHtml(s.name||"Satellite Node")+"</strong> <span style=\"font-size:12px;color:#c9d1d9;\">"+s.ip+"</span> <span class=\"cc-node-status-pill\" data-ip=\""+s.ip+"\" style=\"margin-left:10px;display:inline-flex;align-items:center;height:22px;box-sizing:border-box;font-size:11.5px;padding:0 10px;border-radius:10px;background:rgba(46,160,67,0.18);border:1px solid #2ea043;color:#3fb950;font-weight:700;white-space:nowrap;\">SUCCESS — Connected</span>";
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
      dr.innerHTML="<div class=\"cc-nd-meta\" style=\"color:#e6edf3;font-size:13.5px;margin-bottom:8px;font-family:monospace;\"></div><div style=\"display:flex;justify-content:space-between;align-items:center;margin-bottom:4px;\"><span style=\"color:#e6edf3;font-size:12.5px;font-weight:600;\">Authorized Public SSH Key (ccMerlin):</span><button type=\"button\" class=\"cc-btn cc-copy-key-btn\" style=\"padding:2px 8px;font-size:11px;\" onclick=\"var t=this.parentNode.nextSibling;t.select();document.execCommand('copy');this.innerText='Copied!';\">Copy Key</button></div><textarea readonly rows=\"5\" style=\"width:100%;min-height:84px;box-sizing:border-box;background:#0d1117;color:#e6edf3;border:1px solid #30363d;border-radius:5px;padding:9px;font-size:12.5px;font-family:monospace;line-height:1.45;resize:vertical;\"></textarea>";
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
if(b){b.innerHTML=a.length?a.map(function(t,j){return "<span style=\"display:inline-flex;align-items:center;gap:6px;background:var(--cc-input);border:1px solid #56656c;border-radius:999px;padding:4px 10px;font-size:11px;\">"+t+" <button type=\"button\" onclick=\"delCustomTag("+j+")\" style=\"background:rgba(248,81,73,0.2);color:#ff7b72;border:1px solid rgba(248,81,73,0.45);border-radius:999px;padding:1px 7px;font-size:11px;cursor:pointer;\">Delete</button></span>";}).join(""):"<span style=\"color:var(--cc-subtext);font-size:11px;\">No custom labels saved yet.</span>";}}
var tsFlusherOn = 1;
var tsLastData = null;
function getTs12Hr() {
  try { return localStorage.getItem('cc_ts_time_fmt') !== '24'; } catch (e) { return true; }
}
function fmtTs24To12(hh, mm) {
  var h = parseInt(hh, 10);
  var ap = h >= 12 ? 'PM' : 'AM';
  var h12 = h % 12; if (h12 === 0) h12 = 12;
  return h12 + ':' + mm + ' ' + ap;
}
function fmtTsSched(str) {
  if (!str || !getTs12Hr()) return str || '';
  return str.replace(/\b([01]?\d|2[0-4]):([0-5]\d)-([01]?\d|2[0-4]):([0-5]\d)\b/g, function(_, h1, m1, h2, m2) {
    if (h1 === '24') h1 = '00';
    if (h2 === '24') h2 = '00';
    return fmtTs24To12(h1, m1) + ' - ' + fmtTs24To12(h2, m2);
  });
}
function fmtTsLogLine(line) {
  if (!line || !getTs12Hr()) return line || '';
  return line.replace(/^(\d{4}-\d{2}-\d{2})\s+(\d{2}):(\d{2}):(\d{2})/, function(_, dt, hh, mm, ss) {
    var h = parseInt(hh, 10);
    var ap = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12; if (h12 === 0) h12 = 12;
    var pad = h12 < 10 ? '0' + h12 : '' + h12;
    return dt + ' ' + pad + ':' + mm + ':' + ss + ' ' + ap;
  });
}
function updateTsFmtBtn() {
  var b = document.getElementById('btnTsTimeFmt');
  if (!b) return;
  b.innerText = getTs12Hr() ? 'Time: 12-Hr (AM/PM)' : 'Time: 24-Hr';
}
function toggleTsTimeFmt() {
  try { localStorage.setItem('cc_ts_time_fmt', getTs12Hr() ? '24' : '12'); } catch (e) {}
  updateTsFmtBtn();
  if (tsLastData) renderTimeSchedData(tsLastData);
  else loadTimeSched();
}
function loadTimeSched() {
  updateTsFmtBtn();
  fetch('/user/cc_timesched_data.json?t=' + Date.now(), {cache: 'no-store'})
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(d){ if (d) { tsLastData = d; renderTimeSchedData(d); } }).catch(function(){});
}
function renderTimeSchedData(d) {
      updateTsFmtBtn();
      if (!d) return;
      tsFlusherOn = d.flusher_enabled ? 1 : 0;
      var bt = document.getElementById('btnTsToggle');
      if (bt) {
        bt.innerText = tsFlusherOn ? 'Flusher: Enabled' : 'Flusher: Disabled';
        bt.style.borderColor = tsFlusherOn ? '#3fb950' : '#f85149';
        bt.style.color = tsFlusherOn ? '#3fb950' : '#ff7b72';
      }
      var km = document.getElementById('tsKpiMaster');
      if (km) {
        km.innerText = d.master_enabled ? 'ON (Active)' : 'OFF';
        km.style.color = d.master_enabled ? '#3fb950' : '#d29922';
      }
      var s = d.summary || {};
      var kt = document.getElementById('tsKpiTotal'); if (kt) kt.innerText = s.total || 0;
      var kb = document.getElementById('tsKpiBlocked'); if (kb) kb.innerText = s.blocked || 0;
      var ka = document.getElementById('tsKpiAllowed'); if (ka) ka.innerText = s.allowed || 0;
      var ul = document.getElementById('tsUpdatedLbl'); if (ul && d.updated) ul.innerText = 'Last Checked: ' + d.updated;
      var tb = document.getElementById('tsDevTbody');
      if (tb) {
        var list = d.devices || [];
        if (!list.length) {
          tb.innerHTML = '<tr><td colspan="7" style="padding:16px;text-align:center;color:var(--cc-subtext);">No devices configured in Parental Controls &rarr; Time Scheduling yet.</td></tr>';
        } else {
          tb.innerHTML = list.map(function(x){
            var badgeBg = x.status === 'BLOCKED' ? 'rgba(248,81,73,0.18)' : (x.status === 'ALLOWED' ? 'rgba(63,185,80,0.18)' : 'rgba(139,148,158,0.18)');
            var badgeCol = x.status === 'BLOCKED' ? '#ff7b72' : (x.status === 'ALLOWED' ? '#3fb950' : '#8b949e');
            var togTxt = (d.master_enabled && x.enabled) ? '<span style="color:#3fb950;font-weight:bold;">Enabled</span>' : '<span style="color:#8b949e;">Off</span>';
            var safeMac = (x.mac || '').replace(/:/g, '_');
            return '<tr style="border-bottom:1px solid rgba(48,54,61,0.6);">'
              + '<td style="padding:8px 5px;font-weight:bold;color:var(--cc-text);"><div>' + escHtml(x.name) + '</div><div style="margin-top:4px;">' + (x.online ? '<span style="display:inline-flex;align-items:center;gap:5px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(63,185,80,0.16);color:#56d364;border:1px solid rgba(63,185,80,0.38);"><span style="width:6px;height:6px;border-radius:50%;background:#3fb950;box-shadow:0 0 5px #3fb950;"></span>CONNECTED</span>' : '<span style="display:inline-flex;align-items:center;gap:5px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid rgba(148,163,184,0.3);"><span style="width:6px;height:6px;border-radius:50%;background:#64748b;"></span>OFFLINE</span>') + '</div></td>'
              + '<td style="padding:8px 5px;color:var(--cc-subtext);font-family:Consolas,monospace;font-size:12.5px;line-height:1.45;">' + x.ip + '<br>' + x.mac + '</td>'
              + '<td style="padding:8px 5px;color:var(--cc-text);">' + fmtTsSched(x.schedule) + '</td>'
              + '<td style="padding:8px 5px;">' + togTxt + '</td>'
              + '<td style="padding:8px 5px;"><span style="background:' + badgeBg + ';color:' + badgeCol + ';border:1px solid ' + badgeCol + ';padding:4px 11px;border-radius:999px;font-weight:bold;font-size:12.5px;">' + x.status + '</span></td>'
              + '<td style="padding:8px 5px;color:var(--cc-subtext);">' + (x.last_result || '--') + '</td>'
              + '<td style="padding:8px 5px;text-align:right;"><button type="button" class="cc-btn cc-ts-kick-btn" style="padding:6px 13px;font-size:13px;" onclick="kickTimeSchedDev(\'' + safeMac + '\', this)">Kick Now</button></td>'
              + '</tr>';
          }).join('');
        }
      }
      var lb = document.getElementById('tsLogBox');
      if (lb) {
        var logs = d.logs || [];
        lb.innerText = logs.length ? logs.map(fmtTsLogLine).join('\n') : 'No kick or block transitions logged yet.';
      }
    }
function landTimeSchedOnce() {
  loadTimeSched();
  if (window._tsLandBusy) return;
  window._tsLandBusy = true;
  var prevUpd = (tsLastData && tsLastData.updated) || "";
  var ul = document.getElementById("tsUpdatedLbl");
  if (ul) ul.innerText = "Checking live device presence...";
  if (typeof pokeRouter === "function") pokeRouter("cc_ts_sync");
  var tries = 0;
  var tmr = setInterval(function() {
    tries++;
    fetch("/user/cc_timesched_data.json?t=" + Date.now(), {cache: "no-store"})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(d) {
        if (d && ((d.updated && d.updated !== prevUpd) || tries >= 10)) {
          clearInterval(tmr);
          window._tsLandBusy = false;
          tsLastData = d;
          renderTimeSchedData(d);
        }
      }).catch(function() {
        if (tries >= 10) { clearInterval(tmr); window._tsLandBusy = false; }
      });
  }, 450);
}
function syncTimeSched() {
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', true, document.getElementById('btnTsSync'));
  var b = document.getElementById('btnTsSync');
  lockBtnW(b);
  if (b) { b.disabled = true; b.innerText = 'Syncing...'; }
  if (typeof pokeRouter === 'function') pokeRouter('cc_ts_sync');
  setTimeout(function(){ loadTimeSched(); if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', false); if (b) { b.disabled = false; b.innerText = 'Sync & Check Now'; } }, 2200);
}
function toggleTimeSched() {
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', true, document.getElementById('btnTsToggle'));
  setTimeout(function(){ if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', false); }, 2000);
  var nextVal = tsFlusherOn ? 0 : 1;
  if (typeof pokeRouter === 'function') pokeRouter('cc_ts_tog_' + nextVal);
  setTimeout(loadTimeSched, 1800);
}
function kickTimeSchedDev(safeMac, btn) {
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', true, btn);
  lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = 'Kicking...'; }
  if (typeof pokeRouter === 'function') pokeRouter('cc_ts_kick_' + safeMac);
  setTimeout(function(){ loadTimeSched(); if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', false); if (btn) { btn.disabled = false; btn.innerText = 'Kick Now'; } }, 2200);
}
function dlTimeSchedLog() {
  var lb = document.getElementById('tsLogBox');
  var txt = (lb && lb.innerText) ? lb.innerText : '';
  if (!txt || txt.indexOf('No kick or block transitions') !== -1) { alert('No Time Scheduling log entries to download yet.'); return; }
  var a = document.createElement('a');
  a.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent('=== ccMerlin Dynamic Time Scheduling Log (' + new Date().toLocaleString() + ') ===\n\n' + txt + '\n');
  a.download = 'ccMerlin-timesched-log-' + ccExportStamp() + '.txt';
  a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window}));
}
function dlWolHistoryLog() {
  var hs = (window.lastWolData && window.lastWolData.history) || [];
  if (!hs.length) { alert('No Wake-on-LAN history entries to download yet.'); return; }
  var lines = ['=== ccMerlin VPN & WebUI Wake-on-LAN History (' + new Date().toLocaleString() + ') ===', ''];
  for (var i = 0; i < hs.length; i++) {
    var h = hs[i];
    lines.push((h.time || '') + ' | ' + (h.name || '') + ' (' + (h.ip || '-') + ' / ' + (h.mac || '-') + ') | Source: ' + (h.source || '-') + ' (' + (h.peer || '-') + ') | Status: ' + (h.status || '-') + ' | ' + (h.elapsed || '-'));
  }
  var a = document.createElement('a');
  a.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(lines.join('\n') + '\n');
  a.download = 'ccMerlin-wol-history-' + ccExportStamp() + '.txt';
  a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window}));
}
function dlCronList() {
  var cl = document.getElementById('hltCronList');
  var txt = (cl && cl.innerText) ? cl.innerText : '';
  if (!txt || txt.indexOf('No active cron') !== -1) { alert('No cron jobs to download.'); return; }
  var a = document.createElement('a');
  a.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent('=== ccMerlin Active Cron Jobs (' + new Date().toLocaleString() + ') ===\n\n' + txt + '\n');
  a.download = 'ccMerlin-cron-jobs-' + ccExportStamp() + '.txt';
  a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window}));
}
function switchMainTab(t){
  try{localStorage.setItem('cc_active_tab',t);}catch(e){}
  if (t === 'SCRIPTS' && typeof rescanScriptsNow === 'function') rescanScriptsNow(document.getElementById('btnRescanScripts'));
  activeMainTab=t; if(t!=='DEVICES')resetDevView();
  if(t!=='SETTINGS'){var db=document.getElementById('ccDebugBox'),b1=document.getElementById('btnCopyDbg'),b2=document.getElementById('btnDlDbg');if(db){db.style.display='none';db.value='';}if(b1)b1.style.display='none';if(b2)b2.style.display='none';}
  var m={DEVICES:['tabDevices','mainTabDev'],HEALTH:['tabHealth','mainTabHlt'],SCRIPTS:['tabScripts','mainTabScr'],WOL:['tabWol','mainTabWol'],SCHED:['tabSched','mainTabSched'],SETTINGS:['tabSettings','mainTabSet'],DEV:['tabDev','mainTabDevTools']};
  for(var k in m){var v=document.getElementById(m[k][0]),b=document.getElementById(m[k][1]);if(v)v.style.display=(t===k)?'block':'none';if(b)b.classList.toggle('active',t===k);}
  var ap=document.getElementById('arPill'),ac=document.getElementById('chkAutoRef');
  var hm=document.getElementById('hltStatusMsg');if(hm&&t!=='HEALTH'&&t!=='SCRIPTS')hm.innerText='';
  var rb=document.getElementById('btnRefresh');if(rb)rb.style.visibility=(t==='DEVICES'||t==='HEALTH')?'visible':'hidden';
  var lu=document.getElementById('lastUpdated');if(lu){lu.style.visibility=(t==='DEVICES'||(t==='HEALTH'||t==='SCRIPTS'))?'visible':'hidden';if(t==='DEVICES'&&window._devUpdatedTs)lu.innerText=window._devUpdatedTs;if((t==='HEALTH'||t==='SCRIPTS'))lu.innerText=window._hltUpdatedTs||'Loading health telemetry...';}
  if(t==='DEVICES'){if(ap)ap.style.display='inline-flex';}else{if(ac&&ac.checked){ac.checked=false;if(typeof updateAutoRef==='function')updateAutoRef();}if(ap)ap.style.display='none';}
  if(t==='WOL'){window._wolVerified=false;loadDevRules();loadWolData();loadHistData();wolStartPoll();}else{wolStopPoll();}
  if(t==='HEALTH'){landHealthOnce();}if(t==='SCHED'){landTimeSchedOnce();}if(t==='DEV'){loadDevRules();}if(t==='SETTINGS'){if(typeof loadNtpStatus==='function')loadNtpStatus();loadDevRules();loadWolData();loadHistData();refreshCustomTagUI();if(typeof renderNodesSettings==='function'&&window.lastClientData)renderNodesSettings(window.lastClientData);var g=document.getElementById('settingsColorGrid'),md=document.getElementById('ccColorModal');if(g&&md){md.style.display='block';md.style.border='none';md.style.padding='0';md.style.margin='0';g.appendChild(md);buildColorPickerGrid();}}
    var nd = document.getElementById('hltNtpDiagDrawer');
    if (nd && nd.style.display === 'block' && typeof toggleNtpDiag === 'function') toggleNtpDiag(true);
}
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
                ? '<span style="background:rgba(248,81,73,0.18);color:#ff7b72;border:1px solid #f85149;border-radius:999px;padding:1px 7px;font-size:11px;font-weight:600;cursor:pointer;" onclick="toggleUsbAttn(\'' + nodeKey + '_' + i + '\');">&#9888; Urgent</span>'
                : '<span style="background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid #d29922;border-radius:999px;padding:1px 7px;font-size:11px;font-weight:600;cursor:pointer;" onclick="toggleUsbAttn(\'' + nodeKey + '_' + i + '\');">&#9888; Attn</span>');
        var line = '<strong>' + lbl + '</strong>: ' + usage + ' &bull; ' + gen + ' &bull; ' + badge;
        if (st !== 'Healthy') {
            line += '<div id="usbAttn_' + nodeKey + '_' + i + '" style="display:none;margin-top:4px;background:#3b2e14;border:1px solid #d29922;color:#f2cc60;border-radius:6px;padding:6px 8px;font-size:11px;">' +
                '<div>' + (rsn || 'Drive attention needed.') + '</div>' +
                '<div style="margin-top:4px;color:#c2ccd0;">Manual fix: Check USB cable/port or run <code>amtm &rarr; dc</code> (disk check).</div>' +
                '<button type="button" style="margin-top:5px;background:#238636;color:#fff;border:1px solid #2ea043;border-radius:999px;padding:2px 10px;font-size:11px;font-weight:600;cursor:pointer;" onclick="nodeAction(\'' + nodeKey + '_fixusb\',\'USB Remount R/W\');">Auto-Fix (Remount R/W)</button></div>';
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
    var html = '<span id="' + lblId + '" style="color:#c9d1d9;font-size:12.5px;font-weight:bold;min-width:142px;">' + displayName + ' Bands:</span>';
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
function fmtCleanUptime(raw) {
  if (!raw || raw === 'N/A') return { up: 'N/A', load: '' };
  var upPart = raw, loadPart = '';
  var lm = raw.match(/load average:\s*(.+)$/i);
  if (lm) { loadPart = lm[1].replace(/,\s*/g, ' / ').trim(); }
  var um = raw.match(/\bup\s+(.+?),\s*\d+\s+user/i) || raw.match(/\bup\s+(.+?),\s*load average/i);
  if (um) {
    upPart = um[1].trim()
      .replace(/(\d+)\s+days?,?\s*(\d+):(\d+)/i, '$1d $2h $3m')
      .replace(/(\d+)\s+days?,?\s*(\d+)\s+min/i, '$1d $2m')
      .replace(/^(\d+):(\d+)$/, '$1h $2m')
      .replace(/(\d+)\s+min/i, '$1m');
  }
  return { up: upPart, load: loadPart };
}
function buildMeterRow(lbl, valStr) {
  var pct = 0, m = String(valStr || "").match(/(\d+(?:\.\d+)?)\s*%/);
  if (m) pct = Math.min(100, Math.max(0, parseFloat(m[1])));
  var barCol = (pct >= 85) ? "#f85149" : ((pct >= 70) ? "#e3b341" : "#3fb950");
  if (/^NVRAM/i.test(lbl)) {
    var km = String(valStr || "").match(/\((\d+(?:\.\d+)?)\s*\/\s*(\d+(?:\.\d+)?)\s*KB\)/i);
    var freeKb = km ? (parseFloat(km[2]) - parseFloat(km[1])) : 99;
    if (pct >= 96 || freeKb < 5) barCol = "#f85149";
    else if (pct >= 92 || freeKb < 10) barCol = "#e3b341";
    else barCol = "#3fb950";
  }
  var cleanVal = String(valStr || 'N/A');
  return '<div style="margin-top:8px;">' +
    '<div style="display:flex;justify-content:space-between;align-items:baseline;font-size:12.5px;margin-bottom:4px;">' +
      '<span style="font-weight:700;color:#ffffff;letter-spacing:0.2px;">' + lbl + '</span>' +
      '<span style="color:var(--cc-subtext);font-size:12px;font-family:Consolas,monospace;">' + escHtml(cleanVal) + '</span>' +
    '</div>' +
    '<div style="height:6px;width:100%;background:rgba(0,0,0,0.38);border:1px solid rgba(255,255,255,0.07);border-radius:999px;overflow:hidden;">' +
      '<div style="height:100%;width:' + pct + '%;background:linear-gradient(90deg,' + barCol + 'cc,' + barCol + ');border-radius:999px;transition:width 0.35s ease;"></div>' +
    '</div>' +
  '</div>';
}
function buildTempPills(tStr) {
  if (!tStr) return '';
  var parts = String(tStr).split('|'), chips = '';
  for (var i = 0; i < parts.length; i++) {
    var seg = parts[i].trim();
    if (!seg) continue;
    var tm = seg.match(/(\d+)\s*°C/);
    var deg = tm ? parseInt(tm[1], 10) : 0;
    var isCpu = /^CPU/i.test(seg);
    var col = '#3fb950', bg = 'rgba(63,185,80,0.12)', bd = 'rgba(63,185,80,0.35)';
    if ((isCpu && deg >= 90) || (!isCpu && deg >= 78)) { col = '#ff7b72'; bg = 'rgba(248,81,73,0.16)'; bd = 'rgba(248,81,73,0.45)'; }
    else if ((isCpu && deg >= 78) || (!isCpu && deg >= 65)) { col = '#f0a85c'; bg = 'rgba(227,179,65,0.14)'; bd = 'rgba(227,179,65,0.38)'; }
    chips += '<span style="display:inline-flex;align-items:center;padding:2px 8px;border-radius:6px;font-size:11.5px;font-weight:600;background:' + bg + ';color:' + col + ';border:1px solid ' + bd + ';">' + escHtml(seg) + '</span>';
  }
  return '<div style="margin-top:10px;"><div style="font-size:12px;font-weight:700;color:#ffffff;margin-bottom:5px;">Thermals</div><div style="display:flex;flex-wrap:wrap;gap:5px;">' + chips + '</div></div>';
}
function buildNodeCardHtml(n, fallbackName, nodeKey) {
  var hText = n.health || n.status || 'Offline';
  var hCol = (hText === 'Healthy') ? '#3fb950' : (hText.indexOf('Attn') !== -1 ? '#e3b341' : '#f85149');
  var hBg = (hText === 'Healthy') ? 'rgba(63,185,80,0.15)' : (hText.indexOf('Attn') !== -1 ? 'rgba(210,153,34,0.18)' : 'rgba(248,81,73,0.18)');
  var accentCol = (nodeKey === 'axe') ? 'var(--cc-pri)' : '#d2a8ff';
  var roleTag = (nodeKey === 'axe') ? 'Primary Router' : (n.ip ? ('Managed Node \u2022 ' + n.ip) : 'Managed Node');
  var hPill = '<span style="display:inline-flex;align-items:center;gap:5px;background:' + hBg + ';color:' + hCol + ';border:1px solid ' + hCol + ';border-radius:999px;padding:2px 9px;font-size:11px;font-weight:700;"><span style="width:6px;height:6px;border-radius:50%;background:' + hCol + ';box-shadow:0 0 5px ' + hCol + ';"></span>' + escHtml(hText) + '</span>';
  var uObj = fmtCleanUptime(n.uptime);
  var fwBadge = (nodeKey !== 'axe' && n.fw) ? '<span style="background:rgba(137,87,229,0.16);color:#d2a8ff;border:1px solid rgba(137,87,229,0.42);border-radius:6px;padding:2px 8px;font-size:11.5px;font-family:Consolas,monospace;font-weight:600;">FW ' + escHtml(n.fw) + '</span>' : '';
  var loadBadge = uObj.load ? '<span style="background:rgba(255,255,255,0.05);color:var(--cc-subtext);border:1px solid rgba(255,255,255,0.1);border-radius:6px;padding:2px 8px;font-size:11.5px;font-family:Consolas,monospace;">Load ' + escHtml(uObj.load) + '</span>' : '';
  var hasUsb = (n.usb && n.usb !== 'None mounted');
  var drvInner = hasUsb
    ? renderDrivesHtml(n.usb, nodeKey).replace(/<span>Drives:<\/span>/i, '').replace(/gap:5px;/i, 'gap:0;').replace(/^(<br[^>]*>|[ \t\r\n])+/gi, '')
    : '<span style="color:var(--cc-subtext);font-size:12px;font-style:italic;">No USB storage mounted</span>';
  return '<div style="flex:1;display:flex;flex-direction:column;height:100%;">' +
    '<div style="display:flex;justify-content:space-between;align-items:flex-start;gap:8px;padding-bottom:9px;margin-bottom:8px;border-bottom:1px solid rgba(255,255,255,0.09);">' +
      '<div>' +
        '<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;"><strong style="font-size:15px;color:#ffffff;letter-spacing:0.2px;">' + escHtml(n.name || fallbackName) + '</strong>' + hPill + '</div>' +
        '<div style="font-size:11.5px;color:' + accentCol + ';font-weight:600;margin-top:3px;">' + escHtml(roleTag) + '</div>' +
      '</div>' +
      buildRebootPill(nodeKey) +
    '</div>' +
    '<div style="display:flex;flex-wrap:wrap;align-items:center;gap:6px;margin-bottom:4px;">' +
      '<span style="background:rgba(88,166,255,0.10);color:#e6edf3;border:1px solid rgba(88,166,255,0.28);border-radius:6px;padding:2px 8px;font-size:12px;"><strong>Up:</strong> ' + escHtml(uObj.up) + '</span>' +
      loadBadge + fwBadge +
      (n.flows ? '<span style="background:rgba(45,212,191,0.10);color:#99f6e4;border:1px solid rgba(45,212,191,0.30);border-radius:6px;padding:2px 8px;font-size:11.5px;font-family:Consolas,monospace;"><strong>Flows:</strong> ' + escHtml(n.flows) + '</span>' : '') +
      (n.swap ? '<span style="background:rgba(163,113,247,0.11);color:#d2a8ff;border:1px solid rgba(163,113,247,0.32);border-radius:6px;padding:2px 8px;font-size:11.5px;font-family:Consolas,monospace;"><strong>Swap:</strong> ' + escHtml(n.swap) + '</span>' : '') +
    '</div>' +
    buildMeterRow('RAM Usage', n.mem || 'N/A') +
    buildMeterRow('JFFS Flash', n.jffs || 'N/A') +
    (n.nvram && n.nvram !== 'N/A' ? buildMeterRow('NVRAM Flash', n.nvram) : '') +
    buildTempPills(n.temps) +
    '<div style="margin-top:10px;padding:8px 10px;background:rgba(0,0,0,0.22);border:1px solid rgba(255,255,255,0.07);border-radius:7px;font-size:12px;">' +
      '<div style="font-size:11.5px;font-weight:700;color:#ffffff;margin-bottom:4px;">USB Storage</div>' +
      drvInner +
    '</div>' +
    '<div style="margin-top:auto;padding-top:4px;">' + buildNodePills(nodeKey, n.radios) + '</div>' +
  '</div>';
}
window._ccAddonsMap = {};
window._ccActiveAddon = "";
function ccSyncQuickDots(qsvc) {
  var pills = document.querySelectorAll("button.cc-svc-pill");
  for (var i = 0; i < pills.length; i++) {
    var k = pills[i].getAttribute("data-qsvc") || "";
    if (!k) { var m = (pills[i].getAttribute("onclick") || "").match(/(?:runSvcRestart|openQuickSvcDiag)\(['"]([^'"]+)['"]/); if (m) k = m.pop(); }
    if (!k) continue;
    var dot = pills[i].querySelector(".cc-qsvc-dot");
    if (!dot) { dot = document.createElement("span"); dot.className = "cc-qsvc-dot"; pills[i].insertBefore(dot, pills[i].firstChild); }
    if (qsvc && typeof qsvc[k] === "boolean") { dot.className = "cc-qsvc-dot " + (qsvc[k] ? "on" : "off"); dot.title = k + ": " + (qsvc[k] ? "Running" : "Stopped"); }
  }
}
function ccCloseInspect() {
  window._ccActiveAddon = "";
  var d = document.getElementById("ccAddonInspectDrawer"); if (d) d.style.display = "none";
  var p = document.querySelectorAll("#hltAddons .cc-active-pill"); for (var i = 0; i < p.length; i++) p[i].classList.remove("cc-active-pill");
}
function ccOpenInspect(el) {
  if (typeof ccCloseQsvcDiag === 'function') ccCloseQsvcDiag();
  var cb = document.getElementById('hltCronBox'); if (cb) cb.style.display = 'none';
  var cp = document.querySelector('button.cc-cron-pill'); if (cp) cp.classList.remove('cc-active-pill');
  var name = el && el.getAttribute ? el.getAttribute("data-addon") : String(el || "");
  var adBox = document.getElementById("hltAddons"), item = window._ccAddonsMap[name];
  if (!adBox || !item) return;
  var d = document.getElementById("ccAddonInspectDrawer");
  if (!d) { d = document.createElement("div"); d.id = "ccAddonInspectDrawer"; d.className = "cc-inspect-drawer"; adBox.parentNode.insertBefore(d, adBox.nextSibling); }
  if (window._ccActiveAddon === name && d.style.display === "block") { ccCloseInspect(); return; }
  window._ccActiveAddon = name;
  var pills = adBox.querySelectorAll("[data-addon]");
  for (var i = 0; i < pills.length; i++) pills[i].classList.toggle("cc-active-pill", pills[i].getAttribute("data-addon") === name);
  var st = item.status || "Installed", act = (item.svc === "spdmerlin" || item.svc === "connmon" || item.svc === "vnstat") ? ("Refresh " + item.name) : (item.svc ? ("Restart " + item.name) : "");
  d.innerHTML = '<div class="cc-inspect-head"><div><span class="cc-inspect-title">' + escHtml(item.name) + '</span>' + (item.ver ? '<span class="cc-inspect-ver">' + escHtml(item.ver) + '</span>' : '') + '<span class="badge b-reg">' + escHtml(st) + '</span></div><button type="button" class="cc-btn" onclick="ccCloseInspect()">Close</button></div>'
    + (item.detail ? '<div class="cc-inspect-desc">' + escHtml(item.detail) + '</div>' : '')
    + '<div class="cc-inspect-grid"><div class="cc-inspect-box"><div class="cc-inspect-lbl">Process / Daemon State</div><div class="cc-inspect-val">' + escHtml(item.proc || st) + '</div></div>'
    + '<div class="cc-inspect-box"><div class="cc-inspect-lbl">Cron Schedule</div>' + (item.cron ? '<pre class="cc-inspect-pre">' + escHtml(item.cron) + '</pre>' : '<div class="cc-inspect-val" style="color:#8b949e;">No direct cron entries</div>') + '</div></div>'
    + '<div class="cc-inspect-box"><div class="cc-inspect-lbl">Recent Syslog Activity</div>' + (item.log ? '<pre class="cc-inspect-pre">' + escHtml(item.log) + '</pre>' : '<div class="cc-inspect-val" style="color:#8b949e;">No recent log lines</div>') + '</div>'
    + ((item.webui || act) ? ('<div style="display:flex;gap:10px;margin-top:12px;flex-wrap:wrap;">' + (item.webui ? '<a class="cc-btn" style="text-decoration:none;border-color:#388bfd;color:#79c0ff;" href="' + escHtml(item.webui) + '" target="_blank">Open WebUI Tab &rarr;</a>' : '') + (act ? '<button type="button" class="cc-btn" style="border-color:#d29922;color:#f2cc60;" onclick="runSvcRestart(\'' + escHtml(item.svc) + '\',\'' + escHtml(item.name) + '\')">' + escHtml(act) + '</button>' : '') + '</div>') : '');
  d.style.display = "block";
}
window._ccActiveQsvc = "";
window._ccQsvcTimer = null;
function ccCloseQsvcDiag() {
  window._ccActiveQsvc = "";
  if (window._ccQsvcTimer) { clearInterval(window._ccQsvcTimer); window._ccQsvcTimer = null; }
  var d = document.getElementById("ccQsvcDiagDrawer"); if (d) d.style.display = "none";
  var p = document.querySelectorAll("button.cc-svc-pill");
  for (var i = 0; i < p.length; i++) p[i].classList.remove("cc-active-pill");
}
function openQuickSvcDiag(svc, label, forceRun) {
  if (typeof ccCloseInspect === 'function') ccCloseInspect();
  var cb = document.getElementById("hltCronBox"); if (cb) cb.style.display = "none";
  var cp = document.querySelector("button.cc-cron-pill"); if (cp) cp.classList.remove("cc-active-pill");
  var bar = document.querySelector(".cc-svc-bar");
  if (!bar) return;
  var d = document.getElementById("ccQsvcDiagDrawer");
  if (!d) {
    d = document.createElement("div");
    d.id = "ccQsvcDiagDrawer";
    d.className = "cc-inspect-drawer";
    bar.parentNode.insertBefore(d, bar.nextSibling);
  }
  if (!forceRun && window._ccActiveQsvc === svc && d.style.display === "block") { ccCloseQsvcDiag(); return; }
  window._ccActiveQsvc = svc;
  var pills = document.querySelectorAll("button.cc-svc-pill");
  for (var i = 0; i < pills.length; i++) {
    pills[i].classList.toggle("cc-active-pill", (pills[i].getAttribute("data-qsvc") || "") === svc);
  }
  var rid = "q" + (Date.now() % 1000000);
  d.style.display = "block";
  d.innerHTML = '<div class="cc-inspect-head"><div><span class="cc-inspect-title">' + escHtml(label) + ' Live Diagnostics</span><span class="cc-inspect-ver">Probing...</span></div>'
    + '<div style="display:flex;gap:8px;align-items:center;">'
    + '<button type="button" class="cc-btn" style="border-color:#d29922;color:#f2cc60;" onclick="restartFromQsvcDiag(\'' + escHtml(svc) + '\',\'' + escHtml(label) + '\')">Restart ' + escHtml(label) + '</button>'
    + '<button type="button" class="cc-btn" onclick="ccCloseQsvcDiag()">Close</button></div></div>'
    + '<div class="cc-inspect-desc">Running live process, hung-state (D/Z), socket responsiveness, and secondary fork audit for <strong>' + escHtml(label) + '</strong>...</div>';
  if (window._ccQsvcTimer) { clearInterval(window._ccQsvcTimer); window._ccQsvcTimer = null; }
  pokeRouter("start_cc_h_qdiag_" + svc + "_" + rid);
  var tries = 0;
  window._ccQsvcTimer = setInterval(function() {
    tries++;
    fetch("/user/cc_qsvc_diag.json?t=" + Date.now(), {cache: "no-store"})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(res) {
        if (!res || res.req !== rid) {
          if (tries >= 20) {
            clearInterval(window._ccQsvcTimer); window._ccQsvcTimer = null;
            if (window._ccActiveQsvc === svc) { var el = d.querySelector(".cc-inspect-desc"); if (el) el.innerText = "Timed out waiting for diagnostic probe. Click Re-Test Now."; }
          }
          return;
        }
        clearInterval(window._ccQsvcTimer); window._ccQsvcTimer = null;
        if (window._ccActiveQsvc !== svc) return;
        var v = res.verdict || "HEALTHY";
        var bCls = (v === "HEALTHY") ? "b-reg" : ((v === "WARN") ? "b-iot" : "rssi-bad");
        var bSty = (v === "HUNG") ? 'background:rgba(248,81,73,0.18);color:#ff7b72;border:1px solid #f85149;padding:3px 10px;border-radius:999px;font-size:11px;font-weight:700;' : '';
        var dotEl = document.querySelector('button.cc-svc-pill[data-qsvc="' + svc + '"] .cc-qsvc-dot');
        if (dotEl) {
          dotEl.className = "cc-qsvc-dot " + (v === "HEALTHY" ? "on" : (v === "WARN" ? "warn" : "off"));
          dotEl.title = label + ": " + v;
        }
        d.innerHTML = '<div class="cc-inspect-head"><div style="display:flex;align-items:center;flex-wrap:wrap;gap:6px;flex:1;min-width:0;"><span class="cc-inspect-title">' + escHtml(label) + ' Live Diagnostics</span>'
          + '<span class="' + (bSty ? '' : ('badge ' + bCls)) + '" style="' + bSty + '">' + escHtml(v) + '</span>'
          + '<span style="font-size:12px;color:var(--cc-subtext);">Checked ' + escHtml(res.checked || "") + '</span></div>'
          + '<div style="display:flex;gap:8px;align-items:center;flex-shrink:0;">'
          + '<button type="button" class="cc-btn" style="border-color:#388bfd;color:#79c0ff;" onclick="openQuickSvcDiag(\'' + escHtml(svc) + '\',\'' + escHtml(label) + '\',true)">Re-Test Now</button>'
          + '<button type="button" class="cc-btn" style="border-color:#d29922;color:#f2cc60;" onclick="restartFromQsvcDiag(\'' + escHtml(svc) + '\',\'' + escHtml(label) + '\')">Restart ' + escHtml(label) + '</button>'
          + '<button type="button" class="cc-btn" onclick="ccCloseQsvcDiag()">Close</button></div></div>'
          + '<div class="cc-inspect-desc">' + escHtml(res.summary || "") + '</div>'
          + '<div class="cc-inspect-grid">'
          + '<div class="cc-inspect-box"><div class="cc-inspect-lbl">' + escHtml(res.b1_t || "Daemon State") + '</div><div class="cc-inspect-val">' + escHtml(res.b1_v || "") + '</div></div>'
          + '<div class="cc-inspect-box"><div class="cc-inspect-lbl">' + escHtml(res.b2_t || "Health Check") + '</div><div class="cc-inspect-val">' + escHtml(res.b2_v || "") + '</div></div>'
          + '</div>'
          + '<div class="cc-inspect-box" style="margin-bottom:10px;"><div class="cc-inspect-lbl">Live Process Tree, Forks &amp; Socket Probes</div><pre class="cc-inspect-pre" style="max-height:175px;">' + escHtml(res.procs || "No process data") + '</pre></div>'
          + ccRenderLogBox('Recent Syslog Entries', res.logs, 'clearQsvcDiagLog(\'' + escHtml(svc) + '\',\'' + escHtml(label) + '\')', '-- No recent syslog entries --');
      }).catch(function(){});
  }, 450);
}
function restartFromQsvcDiag(svc, label) {
  if (!confirm("Restart " + label + " now?")) return;
  var st = document.getElementById("hltStatusMsg");
  if (st) st.innerText = "Restarting " + label + "...";
  var d = document.getElementById("ccQsvcDiagDrawer");
  if (d && d.style.display === "block") {
    var desc = d.querySelector(".cc-inspect-desc");
    if (desc) desc.innerHTML = "Restarting <strong>" + escHtml(label) + "</strong> and re-verifying processes &amp; listeners...";
  }
  pokeRouter("start_cc_h_svc_" + svc);
  setTimeout(function() {
    loadHealth();
    if (st) { st.innerText = label + " restarted."; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ""; }, 3000); }
    if (window._ccActiveQsvc === svc) openQuickSvcDiag(svc, label, true);
  }, 2500);
}
window._ccNtpDiagTimer = null;
function loadNtpStatus() {
  fetch('/user/cc_ntp_status.json?t=' + Date.now(), {cache: 'no-store'})
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(d) {
      if (!d) return;
      var card = document.getElementById('hltNtpCard');
      var bIds = ['btnSetNtpMod', 'btnHltNtpTog'];
      for (var bi = 0; bi < bIds.length; bi++) {
        var sb = document.getElementById(bIds[bi]);
        if (sb && typeof d.enabled !== 'undefined') { var on = !!Number(d.enabled); sb.dataset.on = on ? '1' : '0'; sb.innerText = on ? 'NTP Relay: Enabled' : 'NTP Relay: Disabled'; sb.style.borderColor = on ? '#3fb950' : '#f85149'; sb.style.color = on ? '#3fb950' : '#ff7b72'; }
      }
      if (card && typeof d.enabled !== 'undefined') card.style.display = Number(d.enabled) ? 'block' : 'none';
      var ul = document.getElementById('ntpUpdatedLbl'); if (ul && d.updated) ul.innerText = 'Checked ' + d.updated;
      var rc = document.getElementById('ntpRelayCounts'); if (rc) rc.innerText = 'IPv4: ' + (d.v4_count || 0) + '  \u2022  IPv6: ' + (d.v6_count || 0);
      var ti = document.getElementById('ntpTargetIp'); if (ti && d.lan_ip) ti.innerText = d.lan_ip + ':123';
      var ds = document.getElementById('ntpDaemonState');
      if (ds) { ds.innerText = Number(d.ntpd_enable) ? 'Local ntpd Active' : 'Local ntpd Disabled'; ds.style.color = Number(d.ntpd_enable) ? '#3fb950' : '#f85149'; }
      var bNtpPs = document.getElementById('btnNtpPause'); if (bNtpPs) bNtpPs.style.display = (Number(d.enabled) && !d.paused) ? 'inline-flex' : 'none';
      var sp = document.getElementById('ntpStatusPill'), tot = Number(d.v4_count || 0) + Number(d.v6_count || 0);
      if (sp && d.paused) { sp.innerText = 'WATCHDOG PAUSED'; sp.style.background = 'rgba(210,153,34,0.18)'; sp.style.color = '#e3b341'; sp.style.borderColor = '#d29922'; } else
      if (sp) {
        if (!Number(d.ntpd_enable)) { sp.innerText = 'ntpd OFF'; sp.style.background = 'rgba(248,81,73,0.18)'; sp.style.color = '#ff7b72'; sp.style.borderColor = '#f85149'; }
        else if (tot > 0) { sp.innerText = 'ACTIVE (' + tot + ' Relays)'; sp.style.background = 'rgba(63,185,80,0.16)'; sp.style.color = '#56d364'; sp.style.borderColor = 'rgba(63,185,80,0.4)'; }
        else { sp.innerText = 'STANDBY (No Guest VLAN)'; sp.style.background = 'rgba(56,189,248,0.15)'; sp.style.color = '#79c0ff'; sp.style.borderColor = 'rgba(56,189,248,0.4)'; }
      }
      var lb = document.getElementById('ntpListenerBadges');
      if (lb) {
        var list = d.relays || [];
        lb.innerHTML = list.length ? list.map(function(x) {
          return '<span style="display:inline-flex;align-items:center;gap:5px;padding:3px 10px;border-radius:999px;font-size:11.5px;font-weight:600;background:rgba(63,185,80,0.14);color:#56d364;border:1px solid rgba(63,185,80,0.35);font-family:Consolas,monospace;"><span style="width:6px;height:6px;border-radius:50%;background:#3fb950;"></span>' + escHtml(x.proto) + ' ' + escHtml(x.bind) + ':123 &#8594; ' + escHtml(x.target) + '</span>';
        }).join('') : '<span style="font-size:12px;color:var(--cc-subtext);">No secondary Guest/IoT bridge listeners bound right now.</span>';
      }
    }).catch(function(){});
}
window._ccPendingNtpNext = "1";
function closeNtpModal() {
  var m = document.getElementById("ccNtpConfirmModal");
  if (m) m.style.display = "none";
}
function toggleNtpModule(btn) { window._ccPendingNtpNext = (btn && btn.dataset.on === "1") ? "0" : "1"; confirmNtpToggle(); return;
  var nxt = (btn && btn.dataset.on === "1") ? "0" : "1";
  window._ccPendingNtpNext = nxt;
  var m = document.getElementById("ccNtpConfirmModal");
  var t = document.getElementById("ccNtpModalTitle");
  var b = document.getElementById("ccNtpModalBody");
  var c = document.getElementById("ccNtpModalConfirmBtn");
  if (!m) return;
  if (nxt === "1") {
    if (t) t.innerText = "Enable Guest / IoT Dual-Stack NTP Relay?";
    if (b) b.innerHTML = "This will start lightweight IPv4 &amp; IPv6 <code>socat</code> <strong>UDP:123</strong> listeners on active Guest/IoT/VPN bridges (<code>br1+</code>, <code>tun2+</code>) to forward time sync requests locally to your router&#39;s <code>ntpd</code> server, and display the live relay card on the <strong>Health</strong> tab.";
    if (c) { c.innerText = "Enable NTP Relay"; c.style.background = "#238636"; c.style.borderColor = "#2ea043"; c.style.color = "#ffffff"; }
  } else {
    if (t) t.innerText = "Disable Guest / IoT Dual-Stack NTP Relay?";
    if (b) b.innerHTML = "This will stop all active IPv4 &amp; IPv6 <code>socat</code> <strong>UDP:123</strong> relays on Guest/IoT/VPN bridges and hide the NTP Relay card from the <strong>Health</strong> tab. You can re-enable it anytime in <strong>Settings &rarr; Optional Modules</strong> or via CLI (<code>ccmerlin</code>).";
    if (c) { c.innerText = "Disable NTP Relay"; c.style.background = "rgba(248,81,73,0.22)"; c.style.borderColor = "#f85149"; c.style.color = "#ff7b72"; }
  }
  m.style.display = "flex";
}
function confirmNtpToggle() {
  var nxt = window._ccPendingNtpNext || '1'; closeNtpModal();
  var btns = [document.getElementById('btnSetNtpMod'), document.getElementById('btnHltNtpTog')];
  for (var i = 0; i < btns.length; i++) {
    if (btns[i]) { lockBtnW(btns[i]); btns[i].disabled = true; btns[i].innerText = (nxt === "1") ? "Enabling..." : "Disabling..."; if (typeof window.ccLockModButtons === "function") window.ccLockModButtons(true, btns[i]); }
  }
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_ntp_tog_' + nxt);
  var nt = 0, ntm = setInterval(function() {
    nt++; fetch('/user/cc_ntp_status.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).then(function(d) {
        if ((d && String(d.enabled) === String(nxt)) || nt >= 16) {
          clearInterval(ntm); if (typeof window.ccLockModButtons === "function") window.ccLockModButtons(false); loadNtpStatus();
          for (var j = 0; j < btns.length; j++) { if (btns[j]) btns[j].disabled = false; }
        }
      }).catch(function(){});
  }, 500);
}
function ntpCmd(evName, btn, lbl) {
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#hltNtpCard', true, btn);
  var orig = btn ? btn.innerText : ''; if (btn) { lockBtnW(btn); btn.disabled = true; btn.innerText = lbl; }
  if (typeof pokeRouter === 'function') pokeRouter(evName);
  setTimeout(function() { loadNtpStatus(); if (typeof window.ccLockScope === 'function') window.ccLockScope('#hltNtpCard', false); if (btn) { btn.disabled = false; btn.innerText = orig; } }, 1800);
}
function syncNtpRelay(btn) {
  lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = 'Syncing...'; }
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_ntp_sync');
  setTimeout(function() { loadNtpStatus(); if (btn) { btn.disabled = false; btn.innerText = 'Sync Relays'; } }, 1800);
}
function toggleNtpDiag(forceRun) {
  var d = document.getElementById('ntpDiagDrawer'), b = document.getElementById('btnNtpDiag');
  if (!d) return;
  if (!forceRun && d.style.display === 'block') {
    d.style.display = 'none'; if (b) b.classList.remove('cc-active-pill');
    if (window._ccNtpDiagTimer) { clearInterval(window._ccNtpDiagTimer); window._ccNtpDiagTimer = null; }
    return;
  }
  if (b) b.classList.add('cc-active-pill');
  var rid = 'n' + (Date.now() % 1000000);
  d.style.display = 'block';
  d.innerHTML = '<div class="cc-inspect-head"><div><span class="cc-inspect-title">NTP Relay &amp; Clock Diagnostics</span><span class="cc-inspect-ver">Probing...</span></div><button type="button" class="cc-btn" onclick="toggleNtpDiag()">Close</button></div><div class="cc-inspect-desc">Checking local ntpd daemon, bound UDP:123 IPv4/IPv6 listeners, and Guest/IoT interfaces...</div>';
  if (window._ccNtpDiagTimer) { clearInterval(window._ccNtpDiagTimer); window._ccNtpDiagTimer = null; }
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_ntp_diag_' + rid);
  var tries = 0;
  window._ccNtpDiagTimer = setInterval(function() {
    tries++;
    fetch('/user/cc_ntp_diag.json?t=' + Date.now(), {cache: 'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(res) {
        if (!res || res.req !== rid) {
          if (tries >= 18) { clearInterval(window._ccNtpDiagTimer); window._ccNtpDiagTimer = null; var el = d.querySelector('.cc-inspect-desc'); if (el) el.innerText = 'Timed out waiting for NTP diagnostic probe.'; }
          return;
        }
        clearInterval(window._ccNtpDiagTimer); window._ccNtpDiagTimer = null;
        var bCls = ((res.verdict || 'HEALTHY') === 'HEALTHY') ? 'b-reg' : 'b-iot';
        var h = '<div class="cc-inspect-head"><div style="display:flex;align-items:center;flex-wrap:wrap;gap:6px;"><span class="cc-inspect-title">NTP Relay &amp; Clock Diagnostics</span><span class="badge ' + bCls + '">' + escHtml(res.verdict || 'HEALTHY') + '</span><span style="font-size:12px;color:var(--cc-subtext);">Checked ' + escHtml(res.checked || '') + '</span></div>';
        h += '<div style="display:flex;gap:8px;align-items:center;"><button type="button" class="cc-btn" style="border-color:#388bfd;color:#79c0ff;" onclick="toggleNtpDiag(true)">Re-Test Now</button><button type="button" class="cc-btn" onclick="toggleNtpDiag()">Close</button></div></div>';
        h += '<div class="cc-inspect-desc">' + escHtml(res.summary || '') + '</div>';
        h += '<div class="cc-inspect-grid"><div class="cc-inspect-box"><div class="cc-inspect-lbl">' + escHtml(res.b1_t || 'ntpd State') + '</div><div class="cc-inspect-val">' + escHtml(res.b1_v || '') + '</div></div>';
        h += '<div class="cc-inspect-box"><div class="cc-inspect-lbl">' + escHtml(res.b2_t || 'Relays') + '</div><div class="cc-inspect-val">' + escHtml(res.b2_v || '') + '</div></div></div>';
        h += '<div class="cc-inspect-box" style="margin-bottom:10px;"><div class="cc-inspect-lbl">Bound UDP:123 Listeners &amp; Guest/IoT Subnets</div><pre class="cc-inspect-pre" style="max-height:160px;">' + escHtml(res.detail || '') + '</pre></div>';
        h += ccRenderLogBox('Recent NTP Syslog Activity', res.logs, 'clearNtpDiagLog()', '-- No recent NTP log entries --');
        d.innerHTML = h;
      }).catch(function(){});
  }, 450);
}
function applyCcSecState(hdr, open) {
  if (!hdr) return;
  var hint = hdr.querySelector(".cc-sec-hint");
  if (hint) hint.textContent = open ? "▼ Collapse" : "▶ Expand";
  hdr.style.marginBottom = open ? (hdr.getAttribute("data-mb") || "8px") : "0px";
  var sib = hdr.nextElementSibling;
  while (sib) {
    if (!open) {
      if (sib.style.display !== "none") sib.setAttribute("data-prev-disp", sib.style.display || "");
      sib.style.setProperty("display", "none", "important");
    } else {
      var pd = sib.getAttribute("data-prev-disp");
      if (pd !== null) {
        if (pd) sib.style.display = pd; else sib.style.removeProperty("display");
        sib.removeAttribute("data-prev-disp");
      } else if (sib.id !== "hltInspectDrawer" && sib.id !== "ccQsvcDiagDrawer" && sib.id !== "hltCronBox" && sib.id !== "hltNtpDiagDrawer") {
        sib.style.removeProperty("display");
      }
    }
    sib = sib.nextElementSibling;
  }
}
function toggleCcSec(key, ev) {
  if (ev && ev.target && ev.target.closest && ev.target.closest("button,select,input,a,label")) return;
  var hdr = document.querySelector('[data-cc-sec="' + key + '"]');
  if (!hdr) return;
  var cur = hdr.getAttribute("data-open") !== "0";
  var next = !cur;
  hdr.setAttribute("data-open", next ? "1" : "0");
  applyCcSecState(hdr, next);
  try { localStorage.setItem("cc_sec2_" + key, next ? "1" : "0"); } catch (e) {}
}
function initCcSections() {
  var hdrs = document.querySelectorAll("[data-cc-sec]");
  for (var i = 0; i < hdrs.length; i++) {
    var h = hdrs[i], k = h.getAttribute("data-cc-sec");
    if (!h.getAttribute("data-mb")) h.setAttribute("data-mb", h.style.marginBottom || "10px");
    var open = true;
    try { if (k.indexOf("hlt_") !== 0 && localStorage.getItem("cc_sec2_" + k) === "0") open = false; } catch (e) {}
    h.setAttribute("data-open", open ? "1" : "0");
    if (!open) applyCcSecState(h, false);
  }
}
function dlInspectBoxLog(btn, title) {
  var box = btn ? btn.closest(".cc-inspect-box") : null;
  var pre = box ? box.querySelector(".cc-inspect-pre") : null;
  var txt = pre ? (pre.innerText || "").trim() : "";
  if (!txt || txt.indexOf("-- No recent") === 0) return;
  var slug = String(title || "health-log").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "") || "health-log";
  var a = document.createElement("a");
  a.href = "data:text/plain;charset=utf-8," + encodeURIComponent("=== ccMerlin " + (title || "Diagnostic Log") + " (" + new Date().toLocaleString() + ") ===\n\n" + txt + "\n");
  a.download = "ccMerlin-" + slug + "-" + ccExportStamp() + ".txt";
  a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window}));
}
function ccRenderLogBox(title, logsText, clearJs, emptyLabel) {
  var has = !!(logsText && String(logsText).trim());
  var dlSty = "padding:2px 10px;font-size:11px;border-color:#388bfd;color:#79c0ff;" + (has ? "" : "opacity:0.42;cursor:default;");
  var dlAttr = has ? ('onclick="dlInspectBoxLog(this,\'' + escHtml(String(title || "Log").replace(/[\'"\\]/g, "")) + '\')"') : "disabled";
  var btnSty = "padding:2px 10px;font-size:11px;background:rgba(248,81,73,0.18);color:#ff7b72;border-color:rgba(248,81,73,0.45);" + (has ? "" : "opacity:0.42;cursor:default;");
  var btnAttr = has ? ('onclick="' + clearJs + '"') : "disabled";
  var body = has ? escHtml(logsText) : ('<span style="color:#6e7681;font-style:italic;">' + escHtml(emptyLabel || "-- No recent log entries --") + '</span>');
  return '<div class="cc-inspect-box"><div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:6px;"><span class="cc-inspect-lbl" style="margin-bottom:0;">' + escHtml(title) + '</span><div style="display:flex;align-items:center;gap:6px;"><button type="button" class="cc-btn" style="' + dlSty + '" ' + dlAttr + '>Download Log</button><button type="button" class="cc-btn" style="' + btnSty + '" ' + btnAttr + '>Clear Log</button></div></div><pre class="cc-inspect-pre" style="min-height:54px;">' + body + '</pre></div>';
}
function clearNtpDiagLog() {
  var rid = "n" + (Date.now() % 1000000);
  var d = document.getElementById("hltNtpDiagDrawer");
  if (d) { var pre = d.querySelectorAll(".cc-inspect-pre"); if (pre.length > 1) pre[1].textContent = "Clearing log..."; }
  if (typeof pokeRouter === "function") pokeRouter("start_cc_ntp_clear_" + rid);
  setTimeout(function() { toggleNtpDiag(true); }, 650);
}
function clearQsvcDiagLog(svc, label) {
  var rid = "q" + (Date.now() % 1000000);
  if (typeof pokeRouter === "function") pokeRouter("start_cc_h_qclr_" + svc + "_" + rid);
  setTimeout(function() { openQuickSvcDiag(svc, label, true); }, 650);
}
function ccFilterAddonLogs(name, raw) {
  if (!raw) return "";
  var cut = "";
  try { cut = localStorage.getItem("cc_adn_lcut_" + name) || ""; } catch (e) {}
  if (!cut) return raw;
  var lines = String(raw).split("\n");
  var idx = lines.lastIndexOf(cut);
  if (idx === -1) return raw;
  return lines.slice(idx + 1).join("\n").trim();
}
function ccClearAddonLog(name) {
  var list = window._ccAddonList || [];
  for (var i = 0; i < list.length; i++) {
    if (list[i].name === name && list[i].log) {
      var lines = String(list[i].log).split("\n");
      var last = lines[lines.length - 1] || "";
      try { if (last) localStorage.setItem("cc_adn_lcut_" + name, last); } catch (e) {}
      break;
    }
  }
  window._ccActiveAddon = "";
  ccOpenInspect(name);
}
function loadHealth() {
    if (typeof loadNtpStatus === 'function') loadNtpStatus();
    fetch('/user/cc_health_data.json?_=' + Date.now())
        .then(function(r) { return r.json(); })
        .then(function(h) {
      window._hltUpdatedTs = 'Last Updated: ' + (h.updated || h.timestamp || 'Unknown');
      if ((activeMainTab === 'HEALTH' || activeMainTab === 'SCRIPTS')) { var lu=document.getElementById('lastUpdated'); if(lu) lu.innerText = window._hltUpdatedTs; }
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
                    cardsHtml += '<div class="cc-sat-card" style="flex:1;min-width:280px;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid var(--cc-et8);border-radius:10px;padding:14px;display:flex;flex-direction:column;box-shadow:0 4px 12px rgba(0,0,0,0.28);">' + buildNodeCardHtml(sn, sn.name || ('Node ' + (si + 2)), skey) + '</div>';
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
                    bRows += '<div class="band-bar" id="satBandRow_' + bi + '" style="margin-bottom:8px;"><span id="satBandLbl_' + bi + '" style="color:var(--cc-subtext);font-size:12.5px;font-weight:bold;min-width:142px;">' + (bs.name || ('Node ' + (bi + 2))) + ' Bands:</span></div>';
                }
                dynBands.innerHTML = bRows;
                for (var rbi = 0; rbi < sats.length; rbi++) {
                    renderDynamicBandRow('satBandRow_' + rbi, 'satBandLbl_' + rbi, sats[rbi].name, sats[rbi].name, sats[rbi].radios, sats[rbi].key || ('sat' + (rbi + 1)));
                }
            }
            var _dm = window.ccDeletedBackups || {}, _nw = Date.now();
            window.lastHealthBackups = (h.backups || []).filter(function(x){ return !(_dm[x] && _dm[x] > _nw); });
            window.lastHealthCrons = h.crons || [];
            var crCnt = document.getElementById('hltCronCnt');
            if (crCnt) crCnt.innerText = window.lastHealthCrons.length;
            var crList = document.getElementById('hltCronList');
            if (crList) crList.innerText = window.lastHealthCrons.join('\n') || 'No active cron jobs.';
  if (h.qsvc) ccSyncQuickDots(h.qsvc); else ccSyncQuickDots(null);
  if (h.addons) { for (var _ai=0; _ai<h.addons.length; _ai++) window._ccAddonsMap[h.addons[_ai].name] = h.addons[_ai]; }
  var adBox = document.getElementById('hltAddons');
  if (adBox && h.addons) {
    var act = [], inst = [];
    for (var i = 0; i < h.addons.length; i++) {
      var ad = h.addons[i];
      if (ad.status === 'Installed') inst.push(ad); else act.push(ad);
    }
    var mkPill = function(ad, showStatus) {
      var dot = ad.status === 'Running' ? '#3fb950' : (ad.status === 'Scheduled' ? '#58a6ff' : '#f85149');
      var cls = (ad.status === 'Running' || ad.status === 'Scheduled') ? 'rssi-good' : 'rssi-bad';
      var tip = (ad.name + ': ' + ad.status + (ad.info ? ' — ' + ad.info : '')).replace(/"/g, '&quot;');
      var dotHtml = showStatus ? '<span style="width:7px;height:7px;border-radius:50%;background:' + dot + ';display:inline-block;"></span>' : '';
      var st = showStatus ? ' <span class="' + cls + '">' + ad.status + '</span>' : '';
      return '<span class="cc-addon-click" data-addon="' + escHtml(ad.name) + '" onclick="ccOpenInspect(this)" title="' + tip + '" style="display:inline-flex;align-items:center;gap:5px;padding:3px 10px;border-radius:999px;font-size:11.5px;background:rgba(22,59,66,0.65);border:1px solid #2b6772;color:var(--cc-text);">' + dotHtml + ad.name + st + '</span>';
    };
    var hOut = '';
    if (act.length) hOut += '<div style="display:flex;align-items:flex-start;gap:6px;width:100%;"><span style="font-size:12.5px;font-weight:700;color:#ffffff;min-width:74px;padding-top:4px;">Services:</span><div style="display:flex;flex-wrap:wrap;gap:6px;flex:1;">' + act.map(function(x){ return mkPill(x, true); }).join('') + '</div></div>';
    if (inst.length) hOut += '<div style="display:flex;align-items:flex-start;gap:6px;width:100%;margin-top:6px;"><span style="font-size:12.5px;font-weight:700;color:#ffffff;min-width:74px;padding-top:4px;">Utilities:</span><div style="display:flex;flex-wrap:wrap;gap:6px;flex:1;">' + inst.map(function(x){ return mkPill(x, false); }).join('') + '</div></div>';
    adBox.innerHTML = hOut;
  }
            window.lastHealthScripts = h.scripts || [];
            parkInlineDrawer(document.getElementById('scriptEditorBox'), 'inlineScriptTr');
window.renderHltRows=function(list){var scBody=document.getElementById('hltScriptRows');var usBody=document.getElementById('hltUserScriptRows');var usCntEl=document.getElementById('hltUserScrCnt');var scrCntEl=document.getElementById('hltScrCnt');if(!scBody||!list)return;var sHtml='',uHtml='',uCnt=0,hIdx=(typeof sortHltIdx==="function"?sortHltIdx(list):list.map(function(_,i){return i;}));for(var _jj=0;_jj<hIdx.length;_jj++){var j=hIdx[_jj];var sc=list[j];
                    var synCls = (sc.syntax === 'OK') ? 'rssi-good' : 'rssi-bad';
                    var axeHdr = document.querySelector('#hltAxeBox strong');
                    var et8Hdr = document.querySelector('#hltEt8Box strong');
                    var priLbl = (axeHdr && axeHdr.innerText) ? axeHdr.innerText.trim() : ((window.lastHealthObj && window.lastHealthObj.axe && window.lastHealthObj.axe.name) || 'Primary');
                    var secLbl = (et8Hdr && et8Hdr.innerText) ? et8Hdr.innerText.trim() : ((window.lastHealthObj && window.lastHealthObj.et8 && window.lastHealthObj.et8.name) || 'Satellite');
                    var nBadge = (sc.node !== 'axe') ? ('<span class="badge b-et8" style="margin-right:4px;">' + (sc.node_name || secLbl) + '</span>') : ('<span class="badge b-axe" style="margin-right:4px;">' + priLbl + '</span>');
                    var isUserSc = !!sc.user_script;
                    var modeBadge = nBadge + (isUserSc ? '' : (sc.editable ? '<span class="badge b-iot">Addon</span>' : '<span class="badge b-axe">Hook</span>'));
                    var actBtn = sc.editable ? 'View / Edit' : 'Inspect';
                    var rowHtml = '<tr id="scrRow_' + j + '" onclick="openScript(' + j + ',' + sc.editable + ');"><td><strong>' + escHtml(sc.name) +
                        '</strong><br><span style="color:#c2ccd0;font-size:11px;">' +
                        sc.path + ' &bull; ' + sc.info + '</span></td>' +
                        '<td>' + modeBadge + ' <span class="' + synCls +
                        '" style="font-size:11px;margin-left:4px;">' +
                        sc.syntax + '</span></td><td><span class="cc-act-pill">' +
                        actBtn + '</span></td></tr>';
                    if (isUserSc && usBody) { uHtml += rowHtml; uCnt++; }
                    else { sHtml += rowHtml; }
                }
                if (usCntEl) usCntEl.innerText = '(' + uCnt + ')';
                if (scrCntEl) scrCntEl.innerText = '(' + (list.length - uCnt) + ')';
                if (usBody) usBody.innerHTML = uHtml || '<tr><td colspan="3" style="text-align:center;color:#c2ccd0;">No custom user scripts found yet &mdash; click + New Script above to create one.</td></tr>';
                scBody.innerHTML = sHtml ||
                    '<tr><td colspan="3" style="text-align:center;color:#c2ccd0;">' +
                    'No system hooks or addon scripts found.</td></tr>';
            };
        renderHltRows(window.lastHealthScripts);
        window.lastHealthConfigs = h.configs || [];
        if (typeof renderHltConfigs === 'function') renderHltConfigs(window.lastHealthConfigs);
        var cfCnt = document.getElementById("hltCfgCnt"); if (cfCnt) cfCnt.innerText = "(" + window.lastHealthConfigs.length + ")";
        if (typeof renderHltLogs === "function") renderHltLogs(h.logs || []);
        if (typeof initSclSections === "function") initSclSections();
        });
}
function buildRebootPill(nodeKey) {
    return '<button type="button" style="background:rgba(248,81,73,0.14);color:#ff7b72;border:1px solid #da3633;border-radius:999px;padding:3px 12px;font-size:11px;font-weight:600;letter-spacing:0.3px;cursor:pointer;" onclick="nodeAction(\'' + nodeKey + '_reboot\',\'Reboot\');">Reboot</button>';
}
function buildNodePills(nodeKey, radios) {
    var list = radios || [];
    var html = '<div style="margin-top:auto;padding-top:10px;border-top:1px solid rgba(255,255,255,0.08);"><div style="font-size:12.5px;font-weight:700;color:#ffffff;letter-spacing:0.4px;margin-bottom:6px;">Restart Wi-Fi Radios:</div><div style="display:flex;flex-wrap:wrap;gap:6px;">';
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
    if (!window._ccSkipBlkConf) { window.ccShowStyledConfirm({title:isBlk?'Restore Device Access?':'Block Device Access?',borderColor:'#38bdf8',html:msg,buttons:[{text:isBlk?'Restore Access':'Block Access',color:isBlk?'#3fb950':'#ff7b72',onClick:function(){window._ccSkipBlkConf=true;toggleBlock(mode);window._ccSkipBlkConf=false;}}]}); return; }
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Running ' + (label || act) + '...';
    pokeRouter('start_cc_h_node_' + act).finally(function() {
        setTimeout(function() { loadHealth(); if (st) { st.innerText = (label || act) + ' completed.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); } }, 3500);
    });
}
function rescanScriptsNow(btn) {
  var orig = btn ? btn.innerText : 'Rescan Scripts';
  if (typeof lockBtnW === 'function') lockBtnW(btn);
  if (btn) { btn.disabled = true; btn.innerText = 'Rescanning...'; }
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabScripts', true, btn);
  var prevHltTs = window._hltUpdatedTs || '';
  pokeRouter('start_cc_h_refresh').finally(function() {
    var tries = 0, tmr = setInterval(function() {
      tries++; loadHealth();
      if ((window._hltUpdatedTs && window._hltUpdatedTs !== prevHltTs) || tries >= 16) {
        clearInterval(tmr);
        if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabScripts', false);
        if (btn) { btn.innerText = 'Updated!'; setTimeout(function(){ btn.disabled = false; btn.innerText = orig; }, 1400); }
      }
    }, 600);
  });
}
function landHealthOnce() {
  if (window._hltLandBusy) return;
  window._hltLandBusy = true;
  fetch('/user/cc_health_data.json?t=' + Date.now(), {cache: 'no-store'})
    .then(function(r){ return r.ok ? r.json() : null; })
    .catch(function(){ return null; })
    .then(function(oldH) {
      var prevUpd = (oldH && (oldH.updated || oldH.timestamp)) || '';
      if (oldH) loadHealth();
      var lu = document.getElementById('lastUpdated');
      if (lu && prevUpd) lu.innerText = 'Last Updated: ' + prevUpd + ' (refreshing...)';
      if (typeof pokeRouter === 'function') pokeRouter('start_cc_h_refresh');
      var tries = 0;
      var tmr = setInterval(function() {
        tries++;
        fetch('/user/cc_health_data.json?t=' + Date.now(), {cache: 'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(newH) {
            var curUpd = (newH && (newH.updated || newH.timestamp)) || '';
            if ((curUpd && curUpd !== prevUpd) || tries >= 16) {
              clearInterval(tmr);
              window._hltLandBusy = false;
              loadHealth();
            }
          })
          .catch(function() {
            if (tries >= 16) { clearInterval(tmr); window._hltLandBusy = false; loadHealth(); }
          });
      }, 500);
    });
}
function refreshHealthNow() {
  var st = document.getElementById('hltStatusMsg');
  var prevHltTs = window._hltUpdatedTs || '';
  if (st) st.innerText = 'Polling addon health...';
  pokeRouter('start_cc_h_refresh').finally(function() {
    var tries = 0;
    var tmr = setInterval(function() {
      tries++;
      loadHealth();
      if ((window._hltUpdatedTs && window._hltUpdatedTs !== prevHltTs) || tries >= 16) {
        clearInterval(tmr);
        if (st) { st.innerText = 'Health telemetry refreshed.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); }
      }
    }, 600);
  });
}
function runSvcRestart(svc, label) {
    if (!confirm('Restart ' + label + ' now?')) return;
    var st = document.getElementById('hltStatusMsg');
    if (st) st.innerText = 'Restarting ' + label + '...';
    pokeRouter('start_cc_h_svc_' + svc);
    setTimeout(function() { loadHealth(); if (st) { st.innerText = label + ' restarted.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); } }, 2200);
}
function toggleCronDrawer() {
    if (typeof ccCloseInspect === 'function') ccCloseInspect();
    var box = document.getElementById('hltCronBox');
    var cp = document.querySelector('button.cc-cron-pill');
    if (!box) return;
    var opening = (box.style.display === 'none' || !box.style.display);
    if (opening && typeof ccCloseQsvcDiag === 'function') ccCloseQsvcDiag();
    box.style.display = opening ? 'block' : 'none';
    if (cp) cp.classList.toggle('cc-active-pill', opening);
}
function populateBackupDropdown(spath, nodeKey) {
    var sel = document.getElementById('selBackupRestore');
    var btn = document.getElementById('btnRestoreBak');
    var dbtn = document.getElementById('btnDeleteBak');
    if (!sel || !btn) return;
    var bname = (spath || '').split('/').pop();
    var pfx = (nodeKey && nodeKey !== 'axe') ? (nodeKey + '_' + bname + '.') : (bname + '.');
    var pfxAlt = (nodeKey === 'sat1' || nodeKey === 'et8') ? ('et8_' + bname + '.') : '';
    var delMap = window.ccDeletedBackups || {};
    var now = Date.now();
    var all = (window.lastHealthBackups || []).slice();
    var matches = [];
    while (all.length > 0) {
        var item = all.shift();
        if (!item || (delMap[item] && delMap[item] > now)) continue;
        if (item.indexOf(pfx) === 0 || (pfxAlt && item.indexOf(pfxAlt) === 0)) matches.push(item);
    }
    if (matches.length === 0) {
        sel.style.display = 'none';
        btn.style.display = 'none';
        if (dbtn) dbtn.style.display = 'none';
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
    if (dbtn) dbtn.style.display = 'inline-block';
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
function deleteSelectedBackup() {
    var sel = document.getElementById('selBackupRestore');
    if (!sel || !sel.value) { alert('Select a backup file to delete first.'); return; }
    var fn = sel.value;
    if (!confirm('Permanently delete backup file ' + fn + '?')) return;
    window.ccDeletedBackups = window.ccDeletedBackups || {};
    window.ccDeletedBackups[fn] = Date.now() + 25000;
    window.lastHealthBackups = (window.lastHealthBackups || []).filter(function(x){ return x !== fn; });
    populateBackupDropdown(currentEditPath, currentEditNode);
    var msg = document.getElementById('scriptSaveMsg');
    if (msg) { msg.style.color = '#3fb950'; msg.innerText = 'Deleted ' + fn + '.'; setTimeout(function(){ if (msg && msg.innerText === 'Deleted ' + fn + '.') msg.innerText = ''; }, 3000); }
    pokeRouter('start_cc_h_delbak_' + fn);
}
function dlSingleScript(idx, e) {
  if (e && e.stopPropagation) e.stopPropagation();
  var sc = (typeof idx === 'number' && window.lastHealthScripts) ? window.lastHealthScripts[idx] : {node: currentEditNode, path: currentEditPath, name: (currentEditPath || '').split('/').pop()};
  if (!sc || !sc.path) return;
  var key = (sc.node || 'axe') + ':' + sc.path;
  var ta = document.getElementById('scriptEditorArea');
  var fn = (sc.node && sc.node !== 'axe' ? (sc.node + '_') : '') + (sc.name || sc.path.split('/').pop() || 'script.sh');
  if (typeof idx !== 'number' && ta && ta.value && currentEditPath === sc.path) {
    var a0 = document.createElement('a'); a0.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(ta.value);
        var d0 = fn.lastIndexOf('.'), fn0 = (d0 > 0) ? (fn.slice(0, d0) + '-' + ccExportStamp() + fn.slice(d0)) : (fn + '-' + ccExportStamp() + '.txt'); a0.download = fn0; a0.click(); return;
  }
  fetch('/user/cc_scripts_cache.json?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.json(); }).then(function(c){
    var b64 = c && c.files ? c.files[key] : null;
    if (typeof b64 !== 'string') { alert('Script not cached yet. Click Refresh Now first.'); return; }
    var txt = b64 ? atob(b64) : '';
    var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([txt], {type: 'text/plain;charset=utf-8'}));
        var d1 = fn.lastIndexOf('.'), fn1 = (d1 > 0) ? (fn.slice(0, d1) + '-' + ccExportStamp() + fn.slice(d1)) : (fn + '-' + ccExportStamp() + '.txt'); a.download = fn1; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
  }).catch(function(){});
}
function dlAllScriptsBundle() {
  var btn = document.getElementById('btnDlAllScripts');
  lockBtnW(btn);
  if (btn) btn.innerText = 'Packing...';
  fetch('/user/cc_scripts_cache.json?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.json(); }).then(function(c){
    if (btn) btn.innerText = 'Download All (.txt)';
    var files = (c && c.files) || {};
    var keys = Object.keys(files).sort();
    if (!keys.length) { alert('No scripts cached yet. Click Refresh Now first.'); return; }
    var out = ['=== Router & Node Custom Scripts Bundle (Generated: ' + (c.updated || new Date().toLocaleString()) + ') ==='];
    for (var i = 0; i < keys.length; i++) {
      var k = keys[i], txt = '';
      try { txt = files[k] ? atob(files[k]) : '# (Empty file)'; } catch (e) { txt = '# Decode error'; }
      out.push('\n==================== SCRIPT: ' + k + ' ====================');
      out.push(txt);
    }
    var a = document.createElement('a'); a.href = 'data:text/plain;charset=utf-8,' + encodeURIComponent(out.join('\n'));
        a.download = 'ccMerlin-scripts-bundle-' + ccExportStamp() + '.txt'; document.body.appendChild(a); a.dispatchEvent(new MouseEvent("click",{bubbles:true,cancelable:true,view:window})); setTimeout(function(){ document.body.removeChild(a); }, 1000);
  }).catch(function(){ if (btn) btn.innerText = 'Download All (.txt)'; });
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
function openConfig(idx) {
  var list = window.lastHealthConfigs || [];
  var cf = list[idx]; if (!cf) return;
  if (currentEditIdx === (1000 + idx) && document.getElementById('inlineScriptTr')) { closeScriptEditor(); return; }
  currentEditIdx = 1000 + idx; currentEditNode = cf.node || 'axe'; currentEditPath = cf.path; currentEditEditable = true;
  var box = document.getElementById('scriptEditorBox'), ttl = document.getElementById('scriptEditorTitle'), ta = document.getElementById('scriptEditorArea');
  var sBtn = document.getElementById('btnSaveScript'), uBtn = document.getElementById('btnUnlockHook'), cBox = document.getElementById('hookCautionBox'), msg = document.getElementById('scriptSaveMsg');
  mountInlineDrawer(document.getElementById('cfgRow_' + idx), box, 'inlineScriptTr', 3);
  var nTag = (currentEditNode !== 'axe') ? '[' + (cf.node_name || secRouterName || 'Satellite') + '] ' : '[' + priRouterName + '] ';
  if (ttl) ttl.innerText = nTag + 'Editing Config: ' + cf.path;
  if (ta) { ta.value = 'Loading ' + cf.path + '...'; ta.readOnly = false; ta.disabled = false; }
  if (sBtn) { sBtn.style.display = 'inline-block'; sBtn.disabled = false; } if (uBtn) uBtn.style.display = 'none'; if (cBox) cBox.style.display = 'none'; if (msg) msg.innerText = '';
  populateBackupDropdown(cf.path, currentEditNode);
  fetch('/user/cc_scripts_cache.json?_' + Date.now()).then(function(r){ return r.json(); }).then(function(c){
    var b64 = (c && c.files) ? c.files[currentEditNode + ':' + cf.path] : null;
    if (typeof b64 === 'string' && ta) { try { ta.value = b64 ? atob(b64) : '# (Empty file)'; } catch(ex){ ta.value = 'Decode error'; } }
    else if (ta) { if (sBtn) sBtn.disabled = true; ta.value = 'Config not in cache yet — tap Refresh Now and try again.'; if (sBtn) sBtn.disabled = true; }
  });
}
function describeConfig(cf) {
  var p = (cf.path || '').toLowerCase(), n = (cf.name || '').toLowerCase();
  if (p.indexOf('unbound') !== -1) return 'Unbound Recursive DNS Server Configuration';
  if (p.indexOf('diversion') !== -1) return 'Diversion Ad-Blocker & DNS Filtering Config';
  if (p.indexOf('wifiinsight') !== -1) return 'WiFiInsight Wireless Diagnostics & Patch Config';
  if (p.indexOf('skynet') !== -1) return 'Skynet IPSet Firewall & Threat Blocking Config';
  if (p.indexOf('backupmon') !== -1) return 'BACKUPMON Router Backup & Drive Target Config';
  if (p.indexOf('spdmerlin') !== -1) return 'spdMerlin Automated Speedtest Config';
  if (p.indexOf('connmon') !== -1) return 'connmon Ping & Connection Monitor Config';
  if (p.indexOf('scmerlin') !== -1) return 'scMerlin Service & System Manager Config';
  if (p.indexOf('vnstat') !== -1) return 'vnStat Bandwidth & Traffic Monitor Config';
  if (p.indexOf('uiscribe') !== -1 || p.indexOf('scribe') !== -1) return 'Scribe / uiScribe Syslog-ng Routing Config';
  if (n.indexOf('dnsmasq') !== -1) return 'dnsmasq DHCP, Static Lease & Local DNS Overrides';
  if (n.indexOf('hosts') !== -1) return 'Custom Local LAN Hostname / IP Mappings';
  if (n.indexOf('profile') !== -1) return 'Custom SSH Shell Aliases & Environment Profile';
  if (n.indexOf('stubby') !== -1) return 'Stubby DNS-over-TLS Resolver Config';
  if (n.indexOf('smb') !== -1) return 'Samba / USB Network File Share Config';
  return 'Custom Router / Addon Configuration File';
}
window._hltLogsList = [];
function applySclSecState(k, open) {
  var b = document.getElementById("sclBody_" + k);
  var a = document.getElementById("sclArr_" + k);
  if (b) b.style.display = open ? "block" : "none";
  if (a) a.innerHTML = open ? "&#9660; Collapse" : "&#9654; Expand";
}
function initSclSections() {
  var keys = ["scr", "cfg", "log"];
  for (var i = 0; i < keys.length; i++) {
    var k = keys[i], isOpen = false;
    try { isOpen = (localStorage.getItem("cc_scl_open_" + k) === "1"); } catch (e) {}
    applySclSecState(k, isOpen);
  }
}
function toggleSclSec(k) {
  var b = document.getElementById('sclBody_' + k);
  var a = document.getElementById('sclArr_' + k);
  if (!b) return;
  var open = (b.style.display === 'none' || !b.style.display);
  b.style.display = open ? 'block' : 'none';
  if (a) a.innerHTML = open ? "&#9660; Collapse" : "&#9654; Expand";
  try { localStorage.setItem("cc_scl_open_" + k, open ? "1" : "0"); } catch (e) {}
}
function renderHltLogs(list) {
  window._hltLogsList = list || [];
  var cnt = document.getElementById("hltLogCnt");
  if (cnt) cnt.innerText = "(" + window._hltLogsList.length + ")";
  var tb = document.getElementById("hltLogRows");
  if (!tb) return;
  tb.innerHTML = "";
  if (!window._hltLogsList.length) {
    var tr0 = document.createElement("tr");
    var td0 = document.createElement("td");
    td0.colSpan = 3;
    td0.style.cssText = "text-align:center;color:#c2ccd0;padding:12px;";
    td0.innerText = "No addon or custom script log files found.";
    tr0.appendChild(td0);
    tb.appendChild(tr0);
    return;
  }
  for (var j = 0; j < window._hltLogsList.length; j++) {
    (function(idx, lg) {
      var tr = document.createElement("tr");
      tr.id = "logRow_" + idx;
      tr.onclick = function() { openLogViewer(idx); };
      var td1 = document.createElement("td");
      var stN = document.createElement("strong");
      stN.style.fontSize = "14px";
      stN.innerText = lg.name || "";
      var br1 = document.createElement("br");
      var spP = document.createElement("span");
      spP.style.cssText = "color:#c2ccd0;font-size:11px;";
      spP.innerText = (lg.path || "") + " \u2022 " + (lg.info || "");
      td1.appendChild(stN); td1.appendChild(br1); td1.appendChild(spP);

      var td2 = document.createElement("td");
      var spN = document.createElement("span");
      spN.className = (lg.node !== "axe") ? "badge b-et8" : "badge b-axe";
      spN.style.marginRight = "4px";
      spN.innerText = lg.node_name || priRouterName;
      
      td2.appendChild(spN); 

      var td3 = document.createElement("td");
      td3.style.textAlign = "right";
      var spB = document.createElement("span");
      spB.className = "cc-act-pill";
      spB.innerText = "View";
      td3.appendChild(spB);

      tr.appendChild(td1); tr.appendChild(td2); tr.appendChild(td3);
      tb.appendChild(tr);
    })(j, window._hltLogsList[j]);
  }
}
function openLogViewer(idx) {
  var lg = (window._hltLogsList || [])[idx];
  if (!lg) return;
  if (currentEditIdx === (2000 + idx) && document.getElementById("inlineScriptTr")) { closeScriptEditor(); return; }
  currentEditIdx = 2000 + idx; currentEditNode = lg.node || "axe"; currentEditPath = lg.path; currentEditEditable = false;
  var box = document.getElementById("scriptEditorBox"), ttl = document.getElementById("scriptEditorTitle"), ta = document.getElementById("scriptEditorArea");
  var sBtn = document.getElementById("btnSaveScript"), uBtn = document.getElementById("btnUnlockHook"), cBox = document.getElementById("hookCautionBox"), msg = document.getElementById("scriptSaveMsg");
  mountInlineDrawer(document.getElementById("logRow_" + idx), box, "inlineScriptTr", 3);
  if (ttl) ttl.innerText = "[" + (lg.node_name || priRouterName) + "] Viewing Log: " + lg.path;
  if (ta) { ta.value = "Loading " + lg.path + "..."; ta.readOnly = true; ta.disabled = true; }
  if (sBtn) sBtn.style.display = "none"; if (uBtn) uBtn.style.display = "none"; if (cBox) cBox.style.display = "none"; if (msg) msg.innerText = "";
  populateBackupDropdown("", "");
  fetch("/user/cc_scripts_cache.json?_" + Date.now()).then(function(r){ return r.json(); }).then(function(c){
    var b64 = (c && c.files) ? c.files[currentEditNode + ":" + lg.path] : null;
    if (typeof b64 === "string" && ta) { try { ta.value = b64 ? atob(b64) : "# (Empty log)"; } catch(ex){ ta.value = "Decode error"; } }
    else if (ta) ta.value = "Log not in cache yet — tap Rescan Scripts and try again.";
  });
}
function renderHltConfigs(list) {
  var tb = document.getElementById('hltConfigRows'); if (!tb) return;
  var h = '';
  for (var j = 0; j < (list || []).length; j++) {
    var cf = list[j];
    var nBadge = (cf.node !== 'axe') ? ('<span class="badge b-et8" style="margin-right:4px;">' + (cf.node_name || secRouterName || 'Node') + '</span>') : ('<span class="badge b-axe" style="margin-right:4px;">' + priRouterName + '</span>');
    var desc = describeConfig(cf);
    h += '<tr id="cfgRow_' + j + '" onclick="openConfig(' + j + ');"><td><strong style="font-size:14px;">' + escHtml(cf.name) + '</strong><br><span style="color:#79c0ff;font-size:11px;">' + desc + '</span><br><span style="color:#c2ccd0;font-size:11px;">' + cf.path + ' &bull; ' + cf.info + '</span></td><td>' + nBadge + '</td><td style="text-align:right;"><span class="cc-act-pill">View / Edit</span></td></tr>';
  }
  tb.innerHTML = h || '<tr><td colspan="3" style="text-align:center;color:#c2ccd0;">No custom config files found in /jffs/configs/.</td></tr>';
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
    var nTag = (currentEditNode !== 'axe') ? '[' + (secRouterName || 'Satellite') + '] ' : '[' + priRouterName + '] ';
    if (ttl) ttl.innerText = nTag + (editable ? 'Editing: ' : 'Viewing (Read-Only): ') + spath;
    if (ta) { ta.value = 'Loading ' + spath + '...'; ta.readOnly = !editable; ta.disabled = !editable; }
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
            } else if (ta) { if (sBtn) sBtn.disabled = true;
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
    if (ta) { ta.readOnly = false; ta.disabled = false; }
    if (ttl) ttl.innerText = 'Editing (Shared Hook): ' + currentEditPath;
    if (sBtn) { sBtn.style.display = 'inline-block'; sBtn.disabled = false; }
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
    var sBtn = document.getElementById('btnSaveScript');
    var raw = String(ta.value || '').replace(/\r\n/g, '\n').replace(/\r/g, '\n');
    var utf8 = unescape(encodeURIComponent(raw)), hex = '';
    for (var hi = 0; hi < utf8.length; hi++) hex += ('0' + utf8.charCodeAt(hi).toString(16)).slice(-2);
    var rid = 'r' + (Date.now() % 10000);
    if (sBtn) { lockBtnW(sBtn); sBtn.disabled = true; sBtn.innerText = 'Saving...'; }
    var chunks = new Array();
    for (var i = 0; i < hex.length; i += 32) chunks.push(hex.slice(i, i + 32));
    if (!chunks.length) chunks.push('');
    function startPollResult() {
        if (msg) { msg.style.color = '#e3b341'; msg.innerText = 'Validating syntax (sh -n) & writing backup...'; }
        var tries = 0;
        var tmr = setInterval(function() {
            tries++;
            fetch('/user/cc_script_io.json?_=' + Date.now(), {cache:'no-store'})
                .then(function(r) { return r.ok ? r.json() : null; })
                .then(function(res) {
                    if (res && res.req === rid) {
                        clearInterval(tmr);
                        if (sBtn) {
                            sBtn.disabled = false;
                            sBtn.innerText = res.ok ? 'Saved!' : 'Backup & Save Script';
                            if (res.ok) setTimeout(function(){ if (sBtn) sBtn.innerText = 'Backup & Save Script'; }, 2200);
                        }
                        if (msg) {
                            msg.style.color = res.ok ? '#56d364' : '#ff7b72';
                            msg.innerText = res.msg || '';
                        }
                        if (res.ok) setTimeout(loadHealth, 1500);
                    } else if (tries >= 60) {
                        clearInterval(tmr);
                        if (sBtn) { sBtn.disabled = false; sBtn.innerText = 'Backup & Save Script'; }
                        if (msg) { msg.style.color = '#ff7b72'; msg.innerText = 'Timed out waiting for save response.'; }
                    }
                }).catch(function(){});
        }, 500);
    }
    (function sendChk(idx) {
        if (idx < chunks.length) {
            if (msg) { msg.style.color = '#e3b341'; msg.innerText = 'Uploading chunk ' + (idx + 1) + ' / ' + chunks.length + '...'; }
            pokeRouter('start_cc_h_chunk_' + rid + '_' + idx + '_' + chunks[idx]).finally(function() {
                setTimeout(function(){ sendChk(idx + 1); }, 65);
            });
        } else {
            setTimeout(function() {
                pokeRouter('start_cc_h_save_' + rid + '_' + currentEditIdx + '_' + chunks.length);
                startPollResult();
            }, 240);
        }
    })(0);
}
</script>
<style id="ccBtnWidthLock">
.cc-btn,.filter-btn,.band-btn,.cc-svc-pill,.cc-cron-pill,.cc-act-pill,.cc-nav-tab,#tabHealth button,#tabScripts button:not([style*="none"]),#tabSettings button,#tabSched button,#tabWol button,#tabDev button{
  display:inline-flex !important;align-items:center !important;justify-content:center !important;text-align:center !important;box-sizing:border-box !important;white-space:nowrap !important;font-variant-numeric:tabular-nums !important;overflow:hidden !important;
}
#btnSaveScript[style*="none"],#btnRestoreBak[style*="none"],#btnDeleteBak[style*="none"],#btnUnlockHook[style*="none"]{display:none !important;}
#btnRefresh{width:124px !important;min-width:124px !important;max-width:124px !important;}
#btnRescanScripts{width:138px !important;min-width:138px !important;max-width:138px !important;}
#btnDlAllScripts{width:154px !important;min-width:154px !important;max-width:154px !important;}
#btnTsToggle{width:158px !important;min-width:158px !important;max-width:158px !important;}
#btnTsTimeFmt{width:172px !important;min-width:172px !important;max-width:172px !important;}
#btnTsSync{width:160px !important;min-width:160px !important;max-width:160px !important;}
.cc-ts-kick-btn{width:66px !important;min-width:66px !important;max-width:66px !important;padding:4px 6px !important;font-size:11.5px !important;}
#btnWolWakeAll{width:138px !important;min-width:138px !important;max-width:138px !important;}
#btnSaveAdminLock{width:168px !important;min-width:168px !important;max-width:168px !important;flex-shrink:0 !important;}
#wolBtnSave{width:90px !important;min-width:90px !important;max-width:90px !important;}
#wolBtnDelSel{min-width:164px !important;}
#btnBlockToggle{min-width:152px !important;}
#btnCopyDbg{width:116px !important;min-width:116px !important;max-width:116px !important;}
.cc-copy-key-btn{width:84px !important;min-width:84px !important;max-width:84px !important;}
#btnDevBundle{width:236px !important;min-width:236px !important;max-width:236px !important;}
#btnDevTar{width:100% !important;min-width:0 !important;max-width:100% !important;white-space:nowrap;padding:7px 10px !important;font-size:12.5px !important;text-align:center;}
#btnDevUsTar{width:100% !important;min-width:0 !important;max-width:100% !important;white-space:nowrap;padding:7px 10px !important;font-size:12.5px !important;text-align:center;}
</style>
<style id="cc3dPillStyle">
.cc-nav-tab,.filter-btn,.band-btn,.cc-btn.refresh,#tabSettings button,#tabSettings .cc-btn,#tabSched button,#tabSched .cc-btn,#tabDev button,#tabDev .cc-btn,#tabWol button,#tabWol .cc-btn,#tabModules button,#tabModules .cc-btn,#tabEmail button,#tabEmail .cc-btn,#tabAdminLock button,#tabAdminLock .cc-btn,#tabNetwork button,#tabNetwork .cc-btn,#tabPortal button,#tabPortal .cc-btn,#tabHealth .cc-btn,#tabHealth .cc-cron-pill,.cc-inspect-head .filter-btn,#tabScripts button,#tabScripts .cc-btn,.cc-act-pill { background-image:linear-gradient(to bottom,rgba(255,255,255,0.16) 0%,rgba(0,0,0,0.30) 100%) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.22),0 1px 3px rgba(0,0,0,0.48) !important; text-shadow:0 -1px 0 rgba(0,0,0,0.6) !important; border-color:rgba(255,255,255,0.24) !important; }
.cc-nav-tab:hover,.filter-btn:hover,.band-btn:hover,.cc-btn.refresh:hover,#tabSettings button:hover,#tabSettings .cc-btn:hover,#tabSched button:hover,#tabSched .cc-btn:hover,#tabDev button:hover,#tabDev .cc-btn:hover,#tabWol button:hover,#tabWol .cc-btn:hover,#tabModules button:hover,#tabModules .cc-btn:hover,#tabEmail button:hover,#tabEmail .cc-btn:hover,#tabAdminLock button:hover,#tabAdminLock .cc-btn:hover,#tabNetwork button:hover,#tabNetwork .cc-btn:hover,#tabPortal button:hover,#tabPortal .cc-btn:hover,#tabHealth .cc-btn:hover,#tabHealth .cc-cron-pill:hover,.cc-inspect-head .filter-btn:hover,#tabScripts button:hover,#tabScripts .cc-btn:hover,.cc-act-pill:hover { background-image:linear-gradient(to bottom,rgba(255,255,255,0.24) 0%,rgba(0,0,0,0.22) 100%) !important; }
.cc-nav-tab.active,.filter-btn.active,.band-btn.active,#tabSettings button.active,#tabSettings .cc-btn.active { background-image:linear-gradient(to bottom,rgba(255,255,255,0.26) 0%,rgba(0,0,0,0.24) 100%) !important; box-shadow:inset 0 1px 0 rgba(255,255,255,0.32),0 1px 6px rgba(0,0,0,0.52) !important; }
#tabScripts button,#tabScripts .cc-btn,.cc-act-pill { font-weight:600 !important; } #hltScriptRows td:first-child strong { font-size: 14px !important; } </style>
<style id="ccSymWrapStyle">
.cc-wrap{width:760px !important;max-width:760px !important;padding:8px 6px 14px 6px !important;margin:0 auto !important;box-sizing:border-box !important;}
#tabDevices > div{border-radius:10px !important;overflow:hidden !important;margin-bottom:12px !important;}
.cc-header,.cc-nav-bar,.cc-table-box,#tabHealth,#tabDevices,#tabNetwork,#tabPortal,#tabWol,#tabAdminLock,#tabSched,#tabScripts,#tabEmail,#tabModules,#tabSettings,#tabDev{width:748px !important;max-width:748px !important;margin-left:auto !important;margin-right:auto !important;box-sizing:border-box !important;}
#ccHistScroll,#tsLogBox,#scriptEditorArea,#diagOutput,#ccDebugBox,.cc-inspect-pre,#tabWol div[style*="overflow-y:auto"]{scrollbar-gutter:stable;scrollbar-width:thin;scrollbar-color:#566368 #1b2226;}
#ccHistScroll::-webkit-scrollbar,#tsLogBox::-webkit-scrollbar,#scriptEditorArea::-webkit-scrollbar,#diagOutput::-webkit-scrollbar,#ccDebugBox::-webkit-scrollbar,.cc-inspect-pre::-webkit-scrollbar,#tabWol div[style*="overflow-y:auto"]::-webkit-scrollbar{width:6px;height:6px;}
#ccHistScroll::-webkit-scrollbar-track,#tsLogBox::-webkit-scrollbar-track,#scriptEditorArea::-webkit-scrollbar-track,#diagOutput::-webkit-scrollbar-track,#ccDebugBox::-webkit-scrollbar-track,.cc-inspect-pre::-webkit-scrollbar-track,#tabWol div[style*="overflow-y:auto"]::-webkit-scrollbar-track{background:#1b2226;border-radius:999px;}
#ccHistScroll::-webkit-scrollbar-thumb,#tsLogBox::-webkit-scrollbar-thumb,#scriptEditorArea::-webkit-scrollbar-thumb,#diagOutput::-webkit-scrollbar-thumb,#ccDebugBox::-webkit-scrollbar-thumb,.cc-inspect-pre::-webkit-scrollbar-thumb,#tabWol div[style*="overflow-y:auto"]::-webkit-scrollbar-thumb{background:#566368;border-radius:999px;}
</style>
<style id="ccPreNavHide">.cc-nav-bar{visibility:hidden !important;min-height:44px !important;}</style></head>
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
  <div class="cc-header" style="position:relative;overflow:hidden;padding:14px 16px !important;">
    <svg viewBox="0 0 760 110" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;z-index:0;">
      <defs><linearGradient id="ccHdrGrad" x1="0%" y1="0%" x2="100%" y2="100%">
        <stop offset="0%" style="stop-color:var(--cc-accent);stop-opacity:0.22"/>
        <stop offset="100%" style="stop-color:var(--cc-accent);stop-opacity:0.03"/>
      </linearGradient></defs>
      <path d="M0,74 C190,26 360,108 560,54 C650,30 715,44 760,34 L760,110 L0,110 Z" fill="url(#ccHdrGrad)"/>
      <path d="M0,88 C210,112 410,32 610,76 C685,92 730,82 760,74" fill="none" stroke="var(--cc-accent)" stroke-opacity="0.28" stroke-width="1.6"/>
    </svg>
    <div style="position:relative;z-index:1;width:100%;">
    <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:12px;width:100%;">
      <div>
        <div style="display:inline-block;vertical-align:middle;color:#e6edf3 !important;" class="cc-title" id="ccMainTitle" style="font-size:15.5px !important;white-space:nowrap;">ccMerlin &mdash; Single-Node Command Center &mdash; Telemetry, Health, Security &amp; Scripts</div>
        <div class="cc-sub" id="lastUpdated" style="font-size:12.5px !important;margin-top:3px;">Loading live telemetry...</div>
      </div>
      <span id="ccVerBadge" style="flex-shrink:0;display:inline-block;padding:4px 12px;border-radius:999px;font-size:12.5px;font-weight:700;background:rgba(88,166,255,0.15);border:1px solid rgba(88,166,255,0.45);color:#ffffff;white-space:nowrap;">v1.2.0</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;width:100%;margin-top:14px;gap:12px;flex-wrap:wrap;">
      <div style="display:flex;gap:14px;align-items:center;flex-wrap:wrap;">
        <button type="button" id="btnRefresh" class="cc-btn refresh" style="border-radius:999px;padding:6px 16px;font-weight:600;" onclick="triggerRefresh();">Refresh Now</button><span id="arPill" style="display:inline-flex;align-items:center;gap:8px;"><input type="checkbox" id="chkAutoRef" onchange="updateAutoRef();" style="color-scheme:dark;accent-color:var(--cc-accent);width:16px;height:16px;cursor:pointer;margin:0;"><label for="chkAutoRef" style="font-size:13px;color:var(--cc-text);cursor:pointer;">Auto-Refresh</label><select id="selAutoSec" onchange="updateAutoRef();" style="background:#2d333b !important;color:#f0f6fc !important;border:1px solid #566368 !important;color-scheme:dark;cursor:pointer;border-radius:999px;padding:3px 10px;font-size:13px;outline:none;"><option value="10">10s</option><option value="15">15s</option><option value="30" selected>30s</option><option value="60">60s</option></select></span>
      </div>
      <div style="display:flex;gap:8px;align-items:center;margin-left:auto;">
    <span style="position:absolute;right:0;top:44%;transform:translateY(-50%);font-size:11px;color:var(--cc-subtext);opacity:0.9;white-space:nowrap;z-index:2;">by: <strong style="color:var(--cc-text);font-weight:600;">WARPXI</strong> &bull; <em>Fully Developed with AI</em></span>
      <div style="display:flex;gap:8px;align-items:center;margin-left:auto;">
                <!--DEVONLY_START--><button type="button" id="mainTabDevTools" class="cc-nav-tab" style="height:28px;line-height:1;padding:0 14px;font-size:12.5px;display:inline-flex;align-items:center;justify-content:center;box-sizing:border-box;" onclick="switchMainTab('DEV');">Dev</button><!--DEVONLY_END-->
                <button type="button" id="mainTabSet" class="cc-nav-tab" style="height:28px;line-height:1;padding:0 14px;font-size:12.5px;display:inline-flex;align-items:center;justify-content:center;box-sizing:border-box;" onclick="switchMainTab('SETTINGS');">Settings</button>
      </div>
      </div>
    </div>
  </div>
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
    <div class="cc-nav-bar" style="display:flex;justify-content:center;gap:8px;flex-wrap:wrap;">
        <button type="button" id="mainTabHlt" class="cc-nav-tab active" style="padding:8px 14px !important;" onclick="switchMainTab('HEALTH');">Health</button>
        <button type="button" id="mainTabDev" style="padding:8px 14px !important;" class="cc-nav-tab" onclick="switchMainTab('DEVICES');">Wi-Fi &amp; LAN Devices</button>
    <button type="button" id="mainTabWol" style="padding:8px 14px !important;" class="cc-nav-tab" onclick="switchMainTab('WOL')">VPN Wake on LAN</button>
      <button type="button" id="mainTabSched" style="padding:8px 14px !important;" class="cc-nav-tab" onclick="switchMainTab('SCHED');">Time Scheduling</button>
        <button type="button" id="mainTabScr" class="cc-nav-tab" style="padding:8px 14px !important;" onclick="switchMainTab('SCRIPTS');">Scripts &amp; Configs</button>
    </div>
<div id="tabSched" style="display:none;padding-top:4px;">
  <div class="wol-card">
    <div class="wol-hdr" style="border-left-color:#38bdf8;padding:14px 16px;margin-bottom:14px;display:block;">
      <div>
        <strong style="color:var(--cc-text);font-size:15px;">Dynamic Time Scheduling &amp; Active Session Flusher</strong>
        <div style="color:var(--cc-subtext);font-size:14px;margin-top:5px;line-height:1.5;">Stock Parental Controls only blocks <em>new</em> connections &mdash; meaning active games, video streams, and voice calls stay connected right through a block window. This flusher immediately severs existing IPv4/IPv6 conntrack &amp; hardware-accelerated sessions the moment a block begins.</div>
      </div>
      <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-top:12px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.08);">
        <a href="/ParentalControl.asp" class="cc-btn" style="text-decoration:none;padding:7px 14px;font-size:13px;border-color:#38bdf8;color:#38bdf8;">Parental Controls &rarr;</a>
        <button type="button" id="btnTsToggle" class="cc-btn" style="padding:7px 14px;font-size:13px;" onclick="toggleTimeSched()">Flusher: Loading...</button>
        <button type="button" id="btnTsTimeFmt" class="cc-btn" style="padding:7px 14px;font-size:13px;" onclick="toggleTsTimeFmt()">Time: 12-Hr (AM/PM)</button>
        <button type="button" id="btnTsSync" class="cc-btn refresh" style="padding:7px 14px;font-size:13px;" onclick="syncTimeSched()">Sync &amp; Check Now</button>
      </div>
    </div>

    <div style="background:rgba(56,189,248,0.06);border:1px solid rgba(56,189,248,0.24);border-radius:8px;padding:12px 15px;margin-bottom:12px;font-size:14px;color:var(--cc-subtext);line-height:1.55;">
      <strong style="color:#38bdf8;">Setup Note:</strong> Add devices, edit blocked hours, or toggle rules On/Off in Asuswrt-Merlin's native <strong>Parental Controls &rarr; Time Scheduling</strong> page. <strong>ccMerlin</strong> syncs your list automatically and stops kicking any device turned Off.
    </div>

    <div style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px;margin-bottom:14px;">
      <div style="background:rgba(255,255,255,0.03);border:1px solid #30363d;border-top:2px solid #3fb950;border-radius:8px;padding:11px 13px;font-size:13.5px;color:var(--cc-subtext);line-height:1.5;">
        <div style="color:#3fb950;font-weight:700;font-size:14px;margin-bottom:4px;">Flusher Toggle</div>
        <div style="font-size:14px;line-height:1.55;"><strong>Enabled:</strong> Immediately severs open IPv4/IPv6 sessions (games, streams, calls) when a block starts.<br><strong>Disabled:</strong> Stock Time Scheduling stays active (blocking <em>new</em> connections), without dropping already-open sessions.</div>
      </div>
      <div style="background:rgba(255,255,255,0.03);border:1px solid #30363d;border-top:2px solid #38bdf8;border-radius:8px;padding:11px 13px;font-size:13.5px;color:var(--cc-subtext);line-height:1.5;">
        <div style="color:#38bdf8;font-weight:700;font-size:14px;margin-bottom:4px;">Sync &amp; Check Now</div>
        <div style="font-size:14px;line-height:1.55;">Refreshes live status on this page &mdash; immediately re-reading Parental Controls NVRAM rules, re-evaluating active block windows, and updating the device table &amp; log.</div>
      </div>
      <div style="background:rgba(255,255,255,0.03);border:1px solid #30363d;border-top:2px solid #d29922;border-radius:8px;padding:11px 13px;font-size:13.5px;color:var(--cc-subtext);line-height:1.5;">
        <div style="color:#e3b341;font-weight:700;font-size:14px;margin-bottom:4px;">Kick Now (Per-Device)</div>
        <div style="font-size:14px;line-height:1.55;">Manually drops all currently established IPv4/IPv6 conntrack &amp; hardware-offloaded sessions for that specific device on demand, then refreshes the log.</div>
      </div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;margin-bottom:18px;">
      <div style="background:linear-gradient(180deg,rgba(56,189,248,0.05),rgba(0,0,0,0.25));border:1px solid #30363d;border-left:3px solid #38bdf8;border-radius:8px;padding:10px 14px;">
        <div style="color:#38bdf8;font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:8px;padding-bottom:5px;border-bottom:1px solid rgba(56,189,248,0.18);">Parental Controls Config</div>
        <div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;">
          <div>
            <div style="color:var(--cc-subtext);font-size:11.5px;font-weight:600;text-transform:uppercase;">Master Switch</div>
            <div id="tsKpiMaster" style="font-size:17px;font-weight:bold;margin-top:3px;color:var(--cc-text);">--</div>
          </div>
          <div>
            <div style="color:var(--cc-subtext);font-size:11.5px;font-weight:600;text-transform:uppercase;">Scheduled Devices</div>
            <div id="tsKpiTotal" style="font-size:18px;font-weight:bold;margin-top:3px;color:var(--cc-accent);">0</div>
          </div>
        </div>
      </div>

      <div style="background:linear-gradient(180deg,rgba(255,255,255,0.03),rgba(0,0,0,0.25));border:1px solid #30363d;border-left:3px solid #3fb950;border-radius:8px;padding:10px 14px;">
        <div style="color:#e6edf3;font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:8px;padding-bottom:5px;border-bottom:1px solid rgba(255,255,255,0.1);">Live Enforcement Status</div>
        <div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;">
          <div>
            <div style="color:var(--cc-subtext);font-size:11.5px;font-weight:600;text-transform:uppercase;">Currently Blocked</div>
            <div id="tsKpiBlocked" style="font-size:18px;font-weight:bold;margin-top:3px;color:#f85149;">0</div>
          </div>
          <div>
            <div style="color:var(--cc-subtext);font-size:11.5px;font-weight:600;text-transform:uppercase;">Allowed / Open</div>
            <div id="tsKpiAllowed" style="font-size:18px;font-weight:bold;margin-top:3px;color:#3fb950;">0</div>
          </div>
        </div>
      </div>
    </div>
    <div style="background:rgba(0,0,0,0.28);border:1px solid #30363d;border-left:3px solid #58a6ff;border-radius:6px 6px 0 0;padding:8px 12px;display:flex;justify-content:space-between;align-items:center;">
      <strong style="color:var(--cc-text);font-size:13.5px;letter-spacing:0.2px;">Monitored Parental Controls Devices</strong>
      <span style="color:var(--cc-subtext);font-size:12px;">Synced from Parental Controls - &quot;Time Scheduling&quot;</span>
    </div>
    <div style="overflow-x:auto;border:1px solid #30363d;border-top:none;border-radius:0 0 8px 8px;background:rgba(0,0,0,0.12);">
<table style="width:100%;border-collapse:collapse;font-size:12.5px;">
<thead><tr style="background:rgba(255,255,255,0.05);border-bottom:1px solid #3d444d;color:#e6edf3;text-align:left;font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:0.4px;">
<th style="padding:8px 8px;">Device</th><th style="padding:8px 8px;">IP / MAC</th><th style="padding:8px 8px;">Blocked Schedule Window</th><th style="padding:8px 8px;">Rule</th><th style="padding:8px 8px;">Live State</th><th style="padding:8px 8px;text-align:right;">Action</th>
</tr></thead>
        <tbody id="tsDevTbody">
          <tr><td colspan="7" style="padding:16px;text-align:center;color:var(--cc-subtext);font-size:14px;">Loading Time Scheduling devices...</td></tr>
        </tbody>
      </table>
    </div>
  </div>

  <div class="wol-card">
    <div class="wol-hdr" style="border-left-color:#e3b341;padding:10px 14px;margin-bottom:12px;">
      <div>
        <strong style="color:var(--cc-text);font-size:14.5px;">Kick &amp; Schedule Enforcement Log</strong>
        <span id="tsUpdatedLbl" style="color:var(--cc-subtext);font-size:12.5px;margin-left:10px;"></span>
      </div>
      <div style="display:flex;align-items:center;gap:8px;"><button type="button" class="cc-btn" style="padding:5px 13px;font-size:12.5px;border-color:#388bfd;color:#79c0ff;" onclick="dlTimeSchedLog()">Download Log</button><button type="button" class="cc-btn" style="padding:5px 13px;font-size:12.5px;background:rgba(248,81,73,0.18);color:#ff7b72;border:1px solid rgba(248,81,73,0.4);" onclick="clearTimeSchedLog()">Clear Log</button></div>
    </div>
    <pre id="tsLogBox" style="background:#0d1117;border:1px solid #30363d;border-radius:6px;padding:12px 14px;font-family:Consolas,monospace;font-size:13px;line-height:1.55;color:#c9d1d9;max-height:240px;overflow-y:auto;margin:0;white-space:pre-wrap;">No kick or block transitions logged yet.</pre>
  </div>
</div>
<div id="tabWol" style="display:none;padding-top:4px;">
  <style>
    #tabWol .wol-card,#tabSched .wol-card{background:var(--cc-card);border:1px solid #30363d;border-radius:10px;padding:16px;margin-bottom:16px;}
    #tabWol .wol-hdr,#tabSched .wol-hdr{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:12px;padding:8px 14px;border-radius:8px;background:rgba(255,255,255,0.06);border:1px solid rgba(255,255,255,0.15);border-left:3px solid #94a3b8;}
    #tabWol .wol-title,#tabSched .wol-title{font-size:15px;font-weight:700;color:#ffffff !important;letter-spacing:0.2px;}
    #tabWol .wol-field{background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:7px 10px;font-size:12px;outline:none;}
    #tabWol .wol-field:focus{border-color:var(--cc-accent);}
    #tabWol table.cc-table th,#tabWol table.cc-table td{padding:9px 10px;vertical-align:middle;}#wolSavedRows tr.wol-main td{border-top:none!important;border-bottom:none!important;padding-top:12px!important;}#wolSavedRows tr.wol-sub td{border-top:none!important;border-bottom:2px solid #5c6970!important;padding-bottom:12px!important;}#wolSavedRows tr.wol-sub:last-child td{border-bottom:none!important;}
  </style>
  <div class="wol-card">
    <div class="wol-hdr" data-cc-sec="wol_wd" data-mb="10px" style="cursor:pointer;user-select:none;" onclick="toggleCcSec('wol_wd',event)">
      <div style="display:flex;align-items:center;flex-wrap:wrap;gap:10px;">
        <span class="wol-title">VPN Wake on LAN (socat) &amp; Watchdog</span>
        <span id="wolUpdated" style="font-size:13px;color:var(--cc-text);">Loading...</span>
      </div>
      <span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;flex-shrink:0;">&#9660; Collapse</span>
    </div>
    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin-bottom:10px;">
      <button type="button" class="cc-btn" onclick="wolAction('start_cc_w_watchdog','Starting UDP:9 listeners...')">Restart Watchdog</button>
      <button type="button" class="cc-btn" style="background:rgba(248,81,73,0.18);border-color:rgba(248,81,73,0.45);color:#ff7b72;" onclick="wolAction('start_cc_w_stop','Stopping UDP:9 listeners...')">Stop Watchdog</button>
    </div>
    <div id="wolListeners" style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;font-size:12px;"></div>
  <div id="wolWatchdogGuide" style="margin-top:10px;padding:10px 12px;border-radius:8px;background:rgba(56,139,253,0.08);border:1px solid rgba(56,139,253,0.3);font-size:13px;color:var(--cc-text);line-height:1.55;">
    <div style="font-weight:700;color:#ffffff;font-size:14.5px;display:inline-block;padding-bottom:3px;border-bottom:1px solid rgba(255,255,255,0.45);margin-bottom:4px;">Overview</div>
    <div style="color:var(--cc-text);margin-bottom:6px;"><b>Layer-3 VPN Relay:</b> Standard Wake-on-LAN relies on Layer-2 MAC broadcasts (<code>255.255.255.255</code>), which Layer-3 VPN tunnels (WireGuard, OpenVPN, IPsec) block by design. Binding <code>socat</code> ("Socket CAT", a lightweight network relay daemon) listeners to <code>UDP:9</code> on your router LAN and VPN tunnel interfaces catches your routed magic packet and re-injects it directly onto your local network.</div>
    <div style="color:var(--cc-text);"><b>Background Watchdog:</b> While <code>socat</code> listeners stay up on their own after a clean boot, router network events&mdash;such as restarting VPN servers, WAN/firewall reloads, or cold-boot VPN interface timing races&mdash;can drop or orphan a bound socket. The lightweight background watchdog verifies all listeners in RAM and automatically restarts any missing socket.</div>
    <div style="margin-top:9px;padding-top:9px;border-top:1px solid rgba(56,139,253,0.25);display:flex;flex-wrap:wrap;align-items:center;gap:10px;">
      <label for="wolWdInterval" style="font-weight:700;color:#ffffff;">Watchdog Check Interval:</label>
      <select id="wolWdInterval" class="wol-field" style="padding:5px 10px;border-radius:6px;color:#ffffff;border:1px solid #30363d;font-size:12.5px;" onchange="wolSetInterval(this.value)">
        <option value="5">5 seconds (Fastest)</option>
        <option value="15" selected>15 seconds (Default)</option>
        <option value="30">30 seconds (Balanced)</option>
        <option value="60">60 seconds (Low)</option>
        <option value="120">120 seconds (Minimal)</option>
      </select>
      <span id="wolWdDemand" style="font-size:12.5px;color:var(--cc-accent);font-weight:600;">~0.015% CPU (4 checks/min) &bull; Recommended default for near-instant recovery</span>
    </div>
  </div>
    <div id="wolVpnGuide" style="margin-top:10px;padding:10px 12px;border-radius:8px;background:rgba(56,139,253,0.08);border:1px solid rgba(56,139,253,0.3);font-size:13px;color:var(--cc-text);line-height:1.55;">
      <div style="font-weight:700;color:#ffffff;font-size:14.5px;display:inline-block;padding-bottom:3px;border-bottom:1px solid rgba(255,255,255,0.45);margin-bottom:4px;">VPN Wake-on-LAN App Setup (WireGuard, OpenVPN &amp; IPsec)</div>
      <div>VPN tunnels do not forward standard <code style="background:#0d1117;padding:1px 5px;border-radius:4px;">255.255.255.255</code> broadcasts. In your phone/PC Wake-on-LAN app (e.g. HTTP Shortcuts, WolOn, Wake Me Up), configure:</div>
      <ul style="margin:5px 0 0 18px;padding:0;color:var(--cc-subtext);">
        <li><b style="color:var(--cc-text);">Destination / Broadcast IP:</b> Set to your router LAN IP (<code id="wolGuideRouterIp" style="color:#56d364;background:#0d1117;padding:1px 5px;border-radius:4px;">Router LAN IP</code>) &mdash; <code style="background:#0d1117;padding:1px 5px;border-radius:4px;">ccMerlin</code> intercepts the packet and rebroadcasts it to <code id="wolGuideBcast" style="color:#56d364;background:#0d1117;padding:1px 5px;border-radius:4px;">Subnet Broadcast</code>.</li>
        <li><b style="color:var(--cc-text);">UDP Port:</b> <code style="background:#0d1117;padding:1px 5px;border-radius:4px;">9</code> &nbsp;|&nbsp; <b style="color:var(--cc-text);">Target MAC:</b> Your PC&apos;s physical NIC MAC address below.</li>
      </ul>
      <div style="margin-top:10px;padding-top:9px;border-top:1px solid rgba(56,139,253,0.25);font-size:13px;color:var(--cc-subtext);line-height:1.6;">
        <div style="color:var(--cc-text);font-weight:700;margin-bottom:4px;">VPN-to-LAN Relay Pipeline:</div>
        <ol style="margin:0 0 0 18px;padding:0;">
          <li><b style="color:var(--cc-text);">socat UDP:9 Listeners:</b> Because VPN tunnels drop layer-2 broadcasts, <code>socat</code> daemons bind to UDP port 9 across your LAN bridge (<code>br0</code>) and VPN tunnel interfaces (<code>wgs+</code>, <code>tun2+</code>), supervised by the <code>ccMerlin</code> watchdog.</li>
          <li><b style="color:var(--cc-text);">Packet Capture &amp; MAC Extraction:</b> When any remote VPN device (such as a phone, laptop, or handheld) sends a Wake-on-LAN magic packet to <code>Router-LAN-IP:9</code>, <code>socat</code> captures the 102-byte payload and passes it to <code>cc-vpn_wol.sh</code> to parse the target 6-byte MAC address.</li>
          <li><b style="color:var(--cc-text);">Layer-2 &amp; Subnet Broadcast Relay:</b> <code>cc-vpn_wol.sh</code> immediately fires a raw layer-2 magic frame via <code>ether-wake -i br0</code> and relays a directed UDP:9 packet to your subnet broadcast (<code>Subnet-Broadcast:9</code>), waking the target PC even after its ARP entry has expired.</li>
        </ol>
      </div>
    </div>
  </div>
  <div class="wol-card">
      <div class="wol-hdr" data-cc-sec="wol_dev" data-mb="8px" style="margin-bottom:8px;cursor:pointer;user-select:none;" onclick="toggleCcSec('wol_dev',event)">
      <span class="wol-title">Whitelisted socat Wake-on-LAN Devices</span>
      <span style="display:inline-flex;align-items:center;gap:8px;flex-shrink:0;"><button type="button" class="cc-btn" id="btnWolWakeAll" style="background:#238636;min-width:86px;text-align:center;" onclick="wolWakeAll(this)">Wake All</button><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;">&#9660; Collapse</span></span>
    </div>
      <div style="font-size:12.5px;color:var(--cc-subtext);background:rgba(210,153,34,0.10);border-left:3px solid #d29922;padding:8px 12px;border-radius:6px;margin:0 0 12px 0;line-height:1.45;"><strong style="color:#e3b341;">NOTE:</strong> Only devices saved below are allowed to wake via the router&#39;s <strong style="color:var(--cc-text);">socat</strong> relay (VPN or LAN unicast to the router). Wakes sent from ASUS Network Tools or via local <code style="color:var(--cc-text);">255.255.255.255</code> broadcasts bypass the relay and cannot be blocked here.</div>
      <div style="margin:0 0 12px 0;padding:9px 12px;border-radius:8px;background:rgba(56,139,253,0.08);border:1px solid rgba(56,139,253,0.28);font-size:12.5px;color:var(--cc-text);line-height:1.5;"><div style="display:flex;flex-wrap:wrap;align-items:center;gap:10px;"><label for="wolPollInterval" style="font-weight:700;color:#ffffff;">Device Status Polling Rate:</label><select id="wolPollInterval" class="wol-field" style="padding:5px 10px;border-radius:6px;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;font-size:12.5px;color-scheme:dark;cursor:pointer;" onchange="wolSetPollRate(this.value)"><option value="3">Every 3 seconds (Fastest)</option><option value="5">Every 5 seconds (Fast)</option><option value="10" selected>Every 10 seconds (Default)</option><option value="15">Every 15 seconds (Balanced)</option><option value="30">Every 30 seconds (Light)</option><option value="0">On Tab Open Only (Manual)</option></select><span id="wolPollDemand" style="font-size:12.5px;color:var(--cc-accent);font-weight:600;">~0.02% CPU while this tab is open (0% in background)</span></div><div style="margin-top:5px;color:var(--cc-subtext);font-size:12px;">Controls how often your router pings saved devices below to update their <b>CONNECTED / OFFLINE</b> badge. Runs <b>only while this tab is open</b> (zero background load when viewing other tabs or closed).</div></div>
      <div style="margin:0 0 12px 0;padding:10px 12px;border-radius:8px;background:rgba(255,255,255,0.04);border:1px solid #30363d;">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:8px;"><span style="font-size:12.5px;font-weight:700;color:#ffffff;">Add Device to Whitelist:</span><label style="display:inline-flex;align-items:center;gap:6px;font-size:12px;color:var(--cc-subtext);cursor:pointer;user-select:none;" title="Wake-on-LAN rarely works reliably over Wi-Fi. Uncheck to include known wireless PCs/laptops in the dropdown."><input type="checkbox" id="wolHideWifi" checked style="accent-color:var(--cc-accent);color-scheme:dark;cursor:pointer;margin:0;" onchange="try{localStorage.setItem('cc_wol_hide_wifi',this.checked?'1':'0');}catch(e){}populateWolPcSelect();">Hide Known Wi-Fi Devices</label></div>
        <div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;">
          <div id="wolPcDdWrap" style="position:relative;width:235px;"><input type="hidden" id="wolPcSelect" value=""><button type="button" id="wolPcDdBtn" class="wol-field" style="width:100%;display:flex;justify-content:space-between;align-items:center;background:#2d333b !important;border:1px solid #484f58 !important;color:#f0f6fc !important;cursor:pointer;text-align:left;padding:7px 10px;" onclick="var m=document.getElementById('wolPcDdMenu');if(m)m.style.display=(m.style.display==='block'?'none':'block');"><span id="wolPcDdLbl" style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">Pick PC / Laptop...</span><span style="font-size:11px;color:#94a3b8;margin-left:6px;"></span></button><div id="wolPcDdMenu" style="display:none;position:absolute;top:calc(100% + 4px);left:0;min-width:270px;max-height:255px;overflow-y:auto;background:#1c2128;border:1px solid #484f58;border-radius:8px;box-shadow:0 8px 22px rgba(0,0,0,0.65);z-index:99;"></div></div>
          <input type="text" id="wolInMac" class="wol-field" placeholder="Manual MAC (AA:BB:CC:DD:EE:FF)" style="width:170px;" oninput="wolLookupMacName()" onkeydown="if(event.key==='Enter')wolSaveTarget()">
          <input type="text" id="wolInName" class="wol-field" placeholder="Device Name (auto-fills from MAC)" style="width:195px;opacity:0.55;cursor:not-allowed;" disabled oninput="this.dataset.autofilled=''" onkeydown="if(event.key==='Enter')wolSaveTarget()">
          <button type="button" id="wolBtnSave" class="cc-btn" style="background:#238636;padding:6px 14px;min-width:82px;display:inline-flex;align-items:center;justify-content:center;text-align:center;" onclick="wolSaveTarget()">Save</button>
        </div>
      </div>
    <div style="overflow-x:auto;overflow-y:auto;max-height:760px;scrollbar-gutter:stable;">
      <table class="cc-table">
      <thead><tr><th>Device Name</th><th>IP / MAC</th><th>Status</th><th style="text-align:right;padding-right:28px !important;">Actions</th></tr></thead>
        <tbody id="wolSavedRows"></tbody>
      </table>
    </div>
  </div>
  <div class="wol-card">
    <div class="wol-hdr" data-cc-sec="wol_hist" data-mb="10px" style="cursor:pointer;user-select:none;" onclick="toggleCcSec('wol_hist',event)">
      <span class="wol-title">VPN &amp; WebUI Wake History Log</span>
        <div style="display:flex;align-items:center;gap:8px;" onclick="event.stopPropagation();"><span id="wolClearPill" style="display:none;align-items:center;padding:5px 13px;border-radius:999px;background:rgba(210,153,34,0.18);border:1px solid rgba(210,153,34,0.45);color:#e3b341;font-size:12.5px;font-weight:600;letter-spacing:0.2px;white-space:nowrap;">Clearing log...</span><button type="button" id="btnWolDlLog" class="cc-btn" style="border-color:#388bfd;color:#79c0ff;" onclick="dlWolHistoryLog()">Download Log</button><button type="button" id="btnWolClearLog" class="cc-btn" style="background:rgba(248,81,73,0.2);color:#ff7b72;border:1px solid rgba(248,81,73,0.4);min-width:86px;text-align:center;" onclick="wolClearHistory()">Clear Log</button><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);margin-left:8px;white-space:nowrap;" onclick="toggleCcSec('wol_hist',event)">&#9660; Collapse</span></div>
    </div>
    <div style="max-height:680px;overflow-y:auto;overflow-x:hidden;resize:vertical;border:1px solid rgba(255,255,255,0.08);border-radius:6px;">
      <table class="cc-table">
        <thead><tr><th>Timestamp</th><th>Device / IP / MAC</th><th>Source</th><th>Method</th><th>Status / Duration</th><th>Result</th></tr></thead>
        <tbody id="wolHistRows"></tbody>
      </table>
    </div>
  </div>
</div>
<script>
window.lastWolData = null;
function wolCleanMac(m) { return (m || '').replace(/[^0-9A-Fa-f]/g, '').toUpperCase(); }
function wolHexStr(s) {
  var o = '';
  for (var i = 0; i < s.length; i++) o += ('0' + s.charCodeAt(i).toString(16)).slice(-2);
  return o;
}
function wolBadge(st) {
  if (arguments[1] && !window._wolVerified && (st === 'CONNECTED' || st === 'OFFLINE')) {
    return '<span style="padding:3px 9px;border-radius:999px;background:rgba(148,163,184,0.18);color:#94a3b8;border:1px solid rgba(148,163,184,0.35);font-weight:700;font-size:11px;">CHECKING...</span>';
  }
  var ok = (st === 'ONLINE' || st === 'CONNECTED' || st === 'SUCCESS' || st === 'SENT' || st.indexOf('ACTIVE:') === 0);
  var c = (st === 'BYPASSED') ? 'rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.45)' : (st === 'LOCAL') ? 'rgba(56,189,248,0.16);color:#7dd3fc;border:1px solid rgba(56,189,248,0.38)' : (ok ? 'rgba(63,185,80,0.18);color:#56d364;border:1px solid rgba(63,185,80,0.35)' : 'rgba(248,81,73,0.18);color:#ff7b72;border:1px solid rgba(248,81,73,0.35)');
  return '<span style="padding:4px 10px;border-radius:999px;background:' + c + ';font-weight:700;font-size:12px;">' + st + '</span>';
}
window._wolLiveStatusMap = {};
window._wolMissCount = {};
document.addEventListener('visibilitychange', function() {
  if (!document.hidden && activeMainTab === 'WOL') {
    window._wolVerified = false;
    renderWolUI();
    wolStartPoll();
  }
});
window.addEventListener('pageshow', function() {
  if (activeMainTab === 'WOL') {
    window._wolVerified = false;
    renderWolUI();
    wolStartPoll();
  }
});
window.wolPollTimer = null;
function wolPollSaved() {
  if (activeMainTab !== 'WOL' || document.hidden) return;
  fetch('/user/cc_vpn_wol_status.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; }).then(function(oldRes) {
    var oldTs = (oldRes && oldRes.ts) || 0;
    if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_status');
    var tries = 0;
    var chkTmr = setInterval(function() {
      tries++;
      if (activeMainTab !== 'WOL') { clearInterval(chkTmr); return; }
      fetch('/user/cc_vpn_wol_status.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(res) {
        if (!res || !res.statuses || (res.ts && res.ts === oldTs && tries < 14)) return;
        clearInterval(chkTmr);
        if (!window.lastWolData) return;
        if (window.wolActionLockUntil && Date.now() < window.wolActionLockUntil) return;
        var changed = !window._wolVerified;
        window._wolVerified = true;
        res.statuses.forEach(function(item){
          var umac = (item.mac || "").toUpperCase();
          var effSt = item.status;
          if (effSt === "CONNECTED") { window._wolMissCount[umac] = 0; }
          else if (window._wolLiveStatusMap[umac] === "CONNECTED" && (window._wolMissCount[umac] || 0) < 1) {
            window._wolMissCount[umac] = (window._wolMissCount[umac] || 0) + 1;
            effSt = "CONNECTED";
          }
          window._wolLiveStatusMap[umac] = effSt;
          (window.lastWolData.saved || []).forEach(function(s){
            if ((s.mac || "").toUpperCase() === umac && s.status !== effSt) { s.status = effSt; changed = true; }
          });
        });
        if (res.listeners && res.listeners.length > 0 && window.lastWolData.starting) { window.lastWolData.starting = false; changed = true; }
        if (res.listeners && !(window.lastWolData.starting && !res.listeners.length) && JSON.stringify(window.lastWolData.listeners) !== JSON.stringify(res.listeners)) { window.lastWolData.listeners = res.listeners; changed = true; }
        if (typeof res.paused === 'boolean' && !(window.lastWolData.starting && res.paused) && window.lastWolData.paused !== res.paused) { window.lastWolData.paused = res.paused; changed = true; }
        if (changed) renderWolUI();
      }).catch(function(){});
    }, 300);
  });
}
window.WOL_POLL_OPTS = [3, 5, 10, 15, 30, 0];
function wolBuildPollOptions() {
  var sel = document.getElementById('wolPollInterval');
  if (!sel) return;
  var list = (window.WOL_POLL_OPTS && window.WOL_POLL_OPTS.length) ? window.WOL_POLL_OPTS : [3,5,10,15,30,0];
  var cur = String(wolGetPollSec());
  var positive = list.filter(function(x){ return Number(x) > 0; }).sort(function(a,b){ return a-b; });
  var minP = positive.length ? positive[0] : 3;
  var html = [];
  list.forEach(function(v) {
    var n = Number(v);
    if (isNaN(n) || n < 0) return;
    var tag = '';
    if (n === 0) { html.push('<option value="0">On Tab Open Only (Manual)</option>'); return; }
    if (n === minP) tag = ' (Fastest)';
    else if (n === 10) tag = ' (Default)';
    else if (n === 15) tag = ' (Balanced)';
    else if (n >= 30) tag = ' (Light)';
    else if (n <= 5) tag = ' (Fast)';
    html.push('<option value="' + n + '">Every ' + n + ' seconds' + tag + '</option>');
  });
  if (list.map(String).indexOf(cur) === -1 && Number(cur) >= 0) {
    html.push('<option value="' + cur + '">Every ' + cur + ' seconds</option>');
  }
  sel.innerHTML = html.join('');
  sel.value = cur;
}
function wolGetPollSec() {
  if (window.wolPollLock && window.wolPollLock.exp > Date.now()) return Number(window.wolPollLock.val);
  if (typeof window.wolSelectedPoll !== 'undefined') return Number(window.wolSelectedPoll);
  if (window.lastWolData && typeof window.lastWolData.poll_interval !== 'undefined') return Number(window.lastWolData.poll_interval);
  return 10;
}
function wolUpdatePollDemand(val) {
  var el = document.getElementById('wolPollDemand');
  if (!el) return;
  var sec = Number(val);
  if (sec === 0) { el.textContent = '0% continuous CPU • Checks once when opening tab or clicking Wake'; return; }
  var rtr = (typeof priRouterName !== 'undefined' && priRouterName) ? priRouterName.toUpperCase() : '';
  var mult = /AXE16000|AX11000|AX88|AX86|BE98|BE96|BE88|BE86|GT-/.test(rtr) ? 1.0 : (/AX58|AX56|AC86|AC68/.test(rtr) ? 1.8 : 1.3);
  var nDev = Math.max(1, ((window.lastWolData && window.lastWolData.saved) ? window.lastWolData.saved.length : 2));
  var pct = ((0.12 * mult * (1 + (nDev - 1) * 0.25)) / sec).toFixed(3).replace(/0+$/, '').replace(/\.$/, '');
  var rLbl = rtr && rtr !== 'PRIMARY' ? (' on ' + priRouterName) : '';
  el.textContent = '~' + pct + '% CPU' + rLbl + ' while tab is open (0% when tab closed)';
}
function wolSetPollRate(val) {
  var v = String(val);
  window.wolSelectedPoll = v;
  window.wolPollLock = { val: v, exp: Date.now() + 8000 };
  if (window.lastWolData) window.lastWolData.poll_interval = Number(v);
  wolUpdatePollDemand(v);
  wolStartPoll();
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_poll_' + v);
}
function wolStartPoll() {
  wolStopPoll(); wolPollSaved();
  clearTimeout(window._wolVerifyGuard);
  window._wolVerifyGuard = setTimeout(function(){ if(!window._wolVerified){ window._wolVerified=true; renderWolUI(); } }, 8500);
  var sec = wolGetPollSec();
  if (sec > 0) window.wolPollTimer = setInterval(wolPollSaved, sec * 1000);
}
function wolStopPoll() { if (window.wolPollTimer) { clearInterval(window.wolPollTimer); window.wolPollTimer = null; } }
function wolSetToast(msg) {
  var t = document.getElementById('wolToast');
  if (!t) return;
  t.innerText = msg || '';
  if (msg) setTimeout(function() { if (t.innerText === msg) t.innerText = ''; }, 3500);
}
function wolToggleKnown() {
  var c = document.getElementById('wolKnownCard');
  if (!c) return;
  c.style.display = (c.style.display === 'none') ? 'block' : 'none';
  if (c.style.display === 'block') renderWolUI();
}
function wolUpdateDemandText(val) {
  var el = document.getElementById('wolWdDemand');
  if (!el) return;
  var map = {
    '5': '~0.05% CPU (12 checks/min) \u2022 Fastest recovery, higher subshell fork rate',
    '15': '~0.015% CPU (4 checks/min) \u2022 Recommended default for near-instant recovery',
    '30': '~0.008% CPU (2 checks/min) \u2022 Very light load, recovers within 30s',
    '60': '~0.004% CPU (1 check/min) \u2022 Ultra-light background check',
    '120': '~0.002% CPU (every 2 min) \u2022 Lowest possible overhead'
  };
  el.textContent = map[String(val)] || map['15'];
}
function wolSetInterval(val) {
  var v = String(val || '15');
  window.wolSelectedInterval = v;
  window.wolIntervalLock = { val: v, exp: Date.now() + 5000 };
  var sl = document.getElementById('wolWdInterval'); if (sl) sl.value = v;
  wolUpdateDemandText(v);
  window.wolSelectedInterval = String(v);
  if (window.lastWolData) window.lastWolData.wd_interval = Number(v);
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_interval_' + v);
  wolSetToast('Watchdog interval set to ' + v + 's');
  setTimeout(loadWolData, 1500);
}
function wolClearHistory() {
  if (!confirm('Clear Wake-on-LAN history log?')) return;
  var p = document.getElementById('wolClearPill'), b = document.getElementById('btnWolClearLog');
  var prevUpd = (window.lastWolData && window.lastWolData.updated) || '';
  if (p) { p.style.display = 'inline-flex'; p.style.background = 'rgba(210,153,34,0.18)'; p.style.borderColor = 'rgba(210,153,34,0.45)'; p.style.color = '#e3b341'; p.innerText = 'Clearing log...'; }
  if (b) b.disabled = true;
  window._lastWolRaw = '';
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_clear');
  var tries = 0;
  var pollClr = setInterval(function() {
    tries++;
    fetch('/user/cc_vpn_wol_data.json?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
      var isFresh = j && j.updated && j.updated !== prevUpd;
      if ((isFresh && (!j.history || j.history.length === 0)) || tries >= 20) {
        clearInterval(pollClr);
        if (j) { window.lastWolData = j; renderWolUI(); }
        if (p) { p.style.background = 'rgba(46,160,67,0.18)'; p.style.borderColor = 'rgba(46,160,67,0.45)'; p.style.color = '#3fb950'; p.innerText = 'Log cleared!'; }
        if (b) b.disabled = false;
        setTimeout(function() { if (p) p.style.display = 'none'; }, 2200);
      }
      }).catch(function(){});
  }, 750);
}
function wolAction(cmd, msg) {
  if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabWol', true, document.activeElement);
  setTimeout(function(){ if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabWol', false); }, 2500);
  if (window.lastWolData) { if (cmd === 'start_cc_w_stop') { window.wolManualMode = 'stop'; renderWolUI(); } else if (cmd === 'start_cc_w_watchdog') { window.wolManualMode = 'start'; renderWolUI(); } }
  wolSetToast(msg || 'Working...');
  if (typeof pokeRouter === 'function') {
    pokeRouter(cmd);
    setTimeout(loadWolData, 1000);
    setTimeout(loadWolData, 4500);
  }
}
window.wolPendingSaves = window.wolPendingSaves || {};
function wolOptimisticSave(mac, ip, name) {
  window.wolPendingSaves[mac.toUpperCase()] = {mac:mac, ip:ip, name:name, status:"OFFLINE", last_wake:"Never", exp:Date.now()+9000};
  if (!window.lastWolData) window.lastWolData = {saved:[],known:[],listeners:[],history:[]};
  var sv = (window.lastWolData.saved || []).filter(function(x){ return x.mac !== mac; });
  sv.push({mac:mac, ip:ip, name:name, status:"OFFLINE", last_wake:"Never"});
  window.lastWolData.saved = sv;
  renderWolUI();
}
function wolSetNameLock(locked) {
  var nEl = document.getElementById('wolInName');
  if (!nEl) return;
  nEl.disabled = !!locked;
  nEl.style.opacity = locked ? '0.55' : '1';
  nEl.style.cursor = locked ? 'not-allowed' : 'text';
  if (locked) { nEl.value = ''; nEl.dataset.autofilled = ''; nEl.placeholder = 'Device Name (auto-fills from MAC)'; }
}
function wolLookupMacName() {
  var mEl = document.getElementById('wolInMac'), nEl = document.getElementById('wolInName');
  if (!mEl || !nEl) return;
  var raw = mEl.value.replace(/[^a-fA-F0-9]/g, '').toUpperCase();
  if (raw.length < 12) { wolSetNameLock(true); return; }
  if (raw.length > 12) return;
  var mac = raw.match(/.{2}/g).join(':');
  var wasLocked = nEl.disabled;
  wolSetNameLock(false);
  if (!wasLocked && nEl.value.trim() !== '' && nEl.dataset.autofilled !== '1') return;
  var found = '';
  var kw = window.lastHistKnown || (window.lastWolData && window.lastWolData.known) || [];
  for (var i = 0; i < kw.length; i++) { if (kw[i].mac && kw[i].mac.toUpperCase() === mac && kw[i].name && kw[i].name !== '*' && kw[i].name.toUpperCase() !== mac) { found = kw[i].name; break; } }
  if (!found && window.lastClientData) {
    var cls = (window.lastClientData.clients || []).concat(window.lastClientData.history || []);
    for (var j = 0; j < cls.length; j++) { if (cls[j].mac && cls[j].mac.toUpperCase() === mac) { var nm = cls[j].custom_name || cls[j].nickname || cls[j].name || cls[j].hostname; if (nm && nm !== '*' && nm.toUpperCase() !== mac) { found = nm; break; } } }
  }
  if (found) { nEl.value = found; nEl.dataset.autofilled = '1'; } else { nEl.placeholder = 'Enter Device Name'; }
}
function wolDragStart(e, mac) { window._wolDragMac = (mac || '').toUpperCase(); if (e.dataTransfer) { e.dataTransfer.effectAllowed = 'move'; try { e.dataTransfer.setData('text/plain', window._wolDragMac); } catch(err) {} } }
function wolDragOver(e, el) { e.preventDefault(); e.stopPropagation(); if (e.dataTransfer) e.dataTransfer.dropEffect = 'move'; if (!el) return; var mainTr = el.classList.contains('wol-main') ? el : el.previousElementSibling; var subTr = el.classList.contains('wol-sub') ? el : el.nextElementSibling; if (!mainTr || !subTr) return; var topY = mainTr.getBoundingClientRect().top, botY = subTr.getBoundingClientRect().bottom; var before = (e.clientY - topY) < ((botY - topY) / 2); mainTr.style.boxShadow = before ? 'inset 0 2px 0 #38bdf8' : ''; subTr.style.boxShadow = before ? '' : 'inset 0 -2px 0 #38bdf8'; mainTr.dataset.dropPos = subTr.dataset.dropPos = before ? 'before' : 'after'; }
function wolDragLeave(el) { if (!el) return; var mainTr = el.classList.contains('wol-main') ? el : el.previousElementSibling; var subTr = el.classList.contains('wol-sub') ? el : el.nextElementSibling; if (mainTr) { mainTr.style.boxShadow = ''; mainTr.style.background = ''; } if (subTr) { subTr.style.boxShadow = ''; subTr.style.background = ''; } }
function wolDrop(e, targetMac) {
  e.preventDefault(); e.stopPropagation(); var el = e.currentTarget; var pos = (el && el.dataset.dropPos) || 'before'; wolDragLeave(el);
  var srcMac = wolCleanMac(window._wolDragMac || (e.dataTransfer && e.dataTransfer.getData('text/plain')) || ''), dstMac = wolCleanMac(targetMac || '');
  if (!srcMac || !dstMac || srcMac === dstMac || !window.lastWolData || !window.lastWolData.saved) return;
  var list = window.lastWolData.saved.slice();
  var fromIdx = -1, toIdx = -1;
  for (var i = 0; i < list.length; i++) { var m = wolCleanMac(list[i].mac); if (m === srcMac) fromIdx = i; if (m === dstMac) toIdx = i; }
  if (fromIdx === -1 || toIdx === -1) return;
  var moved = list.splice(fromIdx, 1)[0]; var insIdx = toIdx; if (fromIdx < toIdx && pos === 'before') insIdx = toIdx - 1; if (fromIdx > toIdx && pos === 'after') insIdx = toIdx + 1; list.splice(Math.max(0, insIdx), 0, moved);
  window.lastWolData.saved = list;
  if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_order_' + list.map(function(x){ return wolCleanMac(x.mac); }).join('_'));
  renderWolUI();
}
function wolWakeAll(btn) {
  var sv = (window.lastWolData && window.lastWolData.saved) || [];
  var targets = sv.filter(function(s){ return s.mac && s.status !== "CONNECTED" && s.status !== "WAKING..."; });
  if (!targets.length) {
    if (btn) { var orig = btn.innerText; btn.innerText = sv.length ? 'All Online' : 'No Devices'; setTimeout(function(){ btn.innerText = orig; }, 1800); }
    return;
  }
  var names = targets.map(function(s){ return s.name || s.mac; }).join(', ');
  if (!confirm('Send Wake-on-LAN packet to ' + targets.length + ' offline device(s) now?\n\n' + names)) return;
  if (btn) { btn.disabled = true; btn.style.background = '#b58900'; }
  targets.forEach(function(s, idx) {
    setTimeout(function() {
      if (btn) btn.innerText = 'Waking (' + (idx + 1) + '/' + targets.length + ')...';
      s.status = "WAKING..."; renderWolUI(); if (typeof pokeRouter === "function") pokeRouter("start_cc_w_wake_" + wolCleanMac(s.mac));
    }, idx * 1100);
  });
  setTimeout(function() {
    if (btn) { btn.style.background = '#2ea043'; btn.innerText = 'All Sent!'; }
    setTimeout(function() { if (btn) { btn.disabled = false; btn.style.background = '#238636'; btn.innerText = 'Wake All'; } loadWolData(); }, 2000);
  }, targets.length * 1100);
}
function wolSaveTarget() {
  window._wolHoldUntil = Date.now() + 4500;
  window._wolHoldPrevUpd = (window.lastWolData && window.lastWolData.updated) || '';
  var raw = (document.getElementById('wolInMac').value || '').replace(/[^0-9A-Fa-f]/g, '').toUpperCase();
  if (raw.length !== 12) { alert('Enter a valid 12-character MAC address (e.g. AA:BB:CC:DD:EE:FF).'); return; }
  var mac = raw.match(/.{2}/g).join(':');
  var ip = '';
  var name = (document.getElementById('wolInName').value || '').trim() || 'PC';
  var btn = document.getElementById('wolBtnSave');
  if (btn) { btn.disabled = true; btn.style.background = '#b58900'; btn.innerText = 'Saving...'; }
  wolOptimisticSave(mac, ip, name);
  if (typeof pokeRouter === 'function') {
    pokeRouter('start_cc_w_add_' + wolHexStr(mac + '|' + ip + '|' + name));
    setTimeout(function(){ if (btn) { btn.style.background = '#2ea043'; btn.innerText = 'Saved!'; } }, 500);
    setTimeout(function(){ if (btn) { btn.disabled = false; btn.style.background = '#238636'; btn.innerText = 'Save'; } }, 2200);
    setTimeout(loadWolData, 5000);
  }
  document.getElementById('wolInName').value = '';
  document.getElementById('wolInMac').value = ''; var ps=document.getElementById('wolPcSelect'); if(ps) ps.value=''; var pl=document.getElementById('wolPcDdLbl'); if(pl) pl.textContent='Pick PC / Laptop...'; wolSetNameLock(true);
}
function wolQuickAdd(mac, ip, name) {
  wolOptimisticSave(mac, ip || '', name || 'PC');
  wolAction('start_cc_w_add_' + wolHexStr(mac + '|' + (ip || '') + '|' + (name || 'PC')), 'Adding ' + (name || mac) + '...');
}
function wolEditTarget(mac, ip, name) {
  var nn = prompt('Device Name for ' + mac + ':', name || '');
  if (nn === null) return;
  wolAction('start_cc_w_add_' + wolHexStr(mac + '|' + (ip || '') + '|' + (nn.trim() || 'PC')), 'Updating ' + (nn.trim() || mac) + '...');
}
function wolUpdateSelCount() {
  var c = Object.keys(window.wolSelectedMacs || {}).length;
  var b = document.getElementById('wolBtnDelSel');
  if (b) b.innerText = 'Remove Selected (' + c + ')';
}
function wolToggleChk(mac, on) {
  window.wolSelectedMacs = window.wolSelectedMacs || {};
  if (on) window.wolSelectedMacs[mac] = true; else delete window.wolSelectedMacs[mac];
  wolUpdateSelCount();
}
function wolToggleAllChk(on) {
window.wolSelectedMacs = {};
window.wolPurgedSet = window.wolPurgedSet || {};
  var boxes = document.querySelectorAll('.wol-row-chk');
  for (var i = 0; i < boxes.length; i++) { boxes[i].checked = on; if (on) window.wolSelectedMacs[boxes[i].value] = true; }
  wolUpdateSelCount();
}
function loadHistData() {
  fetch('/user/cc_historic_devices.json?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j){
    if (!j || !Array.isArray(j.known)) return;
    window.lastHistKnown = j.known;
    if (window.lastWolData) window.lastWolData.known = j.known;
    renderWolUI();
      }).catch(function(){});
}
function wolToggleHide(mac, hideOn) {
  var cm = wolCleanMac(mac);
  if (window.lastHistKnown) window.lastHistKnown.forEach(function(x){ if ((x.mac||'').toUpperCase() === mac.toUpperCase()) { x.hidden = !!hideOn; } });
  renderWolUI();
  if (typeof pokeRouter === 'function') { pokeRouter((hideOn ? 'start_cc_hist_hide_' : 'start_cc_hist_unhide_') + cm); setTimeout(loadHistData, 1800); }
}
function wolPurgeMacs(macArr, label, isAll) {
  if (!macArr || !macArr.length) return;
  if (!confirm('Permanently remove ' + label + ' from router device history?')) return;
  window.wolPurgedSet = window.wolPurgedSet || {};
  var chunks = [];
  for (var i = 0; i < macArr.length; i += 1) chunks.push(macArr.slice(i, i + 1));
  window._wolHoldUntil = Date.now() + 6000 + (chunks.length * 1000);
  window._wolHoldPrevUpd = (window.lastWolData && window.lastWolData.updated) || '';
  macArr.forEach(function(m){ window.wolPurgedSet[m.toUpperCase()] = true; if (window.wolSelectedMacs) delete window.wolSelectedMacs[m]; });
  var chkAll = document.getElementById('wolChkAll'); if (chkAll) chkAll.checked = false;
  if (window.lastWolData && window.lastWolData.known) window.lastWolData.known = window.lastWolData.known.filter(function(k){ return !window.wolPurgedSet[(k.mac||'').toUpperCase()]; });
  wolUpdateSelCount(); renderWolUI();
  if (typeof pokeRouter === 'function') {
    if (isAll) { pokeRouter('start_cc_hist_purge_all'); setTimeout(loadHistData, 2500); return; }
    (function sendChunk(idx) {
      if (idx >= chunks.length) { setTimeout(loadHistData, 1800); return; }
      pokeRouter('start_cc_hist_purge_' + wolHexStr(chunks[idx].join(',')));
      setTimeout(function(){ sendChunk(idx + 1); }, 450);
    })(0);
  }
}
function wolPurgeSelected() {
  var arr = Object.keys(window.wolSelectedMacs || {});
  if (!arr.length) { alert('Check one or more offline devices first.'); return; }
  wolPurgeMacs(arr, arr.length + ' selected device(s)');
}
function wolPurgeAllOffline() {
  if (!window.lastWolData || !window.lastWolData.known) return;
  var arr = window.lastWolData.known.filter(function(k){ return k.status === 'OFFLINE' && !k.saved; }).map(function(k){ return k.mac; });
  if (!arr.length) { alert('No unsaved offline devices to clear.'); return; }
  wolPurgeMacs(arr, 'all ' + arr.length + ' offline device(s)', true);
}
function loadDevRules() {
  fetch('/user/cc_dev_rules.json?' + Date.now(), {cache: 'no-store'})
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j) {
      if (!j) return;
      var sp = function(s){ return String(s||'').split(',').map(function(x){ return x.trim().toLowerCase(); }).filter(Boolean); };
      if (typeof WOL_PC_DETECT_CONFIG !== 'undefined') {
        WOL_PC_DETECT_CONFIG.includeKeywords = sp(j.wol_kw);
        WOL_PC_DETECT_CONFIG.includeBrands = sp(j.wol_br);
        WOL_PC_DETECT_CONFIG.excludeKeywords = sp(j.wol_ex);
      }
      var ids = {drIotKw:j.iot_kw, drIotSub:j.iot_sub, drIotSsid:j.iot_ssid, drWolKw:j.wol_kw, drWolBr:j.wol_br, drWolEx:j.wol_ex, drWolWait:j.wol_wait, drWolBlk:j.wol_blk, drWolAlr:(j.wol_alr!=null?j.wol_alr:5), drNodeTo:j.node_to, drHltWarn:j.hlt_warn, drWolPollOpts:(j.wol_poll_opts||'3,5,10,15,30,0'), drEmChkOpts:(j.em_chk_opts||'15,30,60,360'), drEmDefTemp:j.em_def_temp||85, drEmDefDisk:j.em_def_disk||85, drEmDefCd:j.em_def_cd||60,drStabRedMin:j.stab_red_min||10}; window.DEV_STAB_RED_MIN=Number(j.stab_red_min||10); window.EM_CHK_OPTS=String(j.em_chk_opts||'15,30,60,360').split(',').map(Number).filter(Boolean);
    if (j.wol_poll_opts) {
      var po = String(j.wol_poll_opts).split(',').map(function(x){return Number(x.trim());}).filter(function(x){return !isNaN(x)&&x>=0;});
      if (po.length) { window.WOL_POLL_OPTS = po; if (typeof wolBuildPollOptions==='function') wolBuildPollOptions(); }
    }
      for (var k in ids) { var el = document.getElementById(k); if (el && ids[k] !== undefined) el.value = ids[k]; }
      if (typeof populateWolPcSelect === 'function') populateWolPcSelect();
      }).catch(function(){});
}
function saveDevRules(resetDef) {
  var g = function(id){ var el = document.getElementById(id); return el ? el.value.replace(/[|\r\n]/g, '').trim() : ''; };
  var vals = [g('drIotKw'),g('drIotSub'),g('drIotSsid'),g('drWolKw'),g('drWolBr'),g('drWolEx'),g('drWolWait')||'45',g('drWolBlk')||'15',g('drNodeTo')||'5',g('drHltWarn')||'85',g('drWolPollOpts')||'3,5,10,15,30,0',g('drEmChkOpts')||'15,30,60,360',g('drEmDefTemp')||'85',g('drEmDefDisk')||'85',g('drEmDefCd')||'60','10',g('drWolAlr')||'5'];
  if (resetDef) {
    vals = ['ring,camera,nest,roku,plug,lutron,smoke,bulb,cync,kasa,vizio,tcl,hub,bridge,echo,alexa,wemo,hue,sonos,wyze,arlo,blink,eufy,myq,honeywell,ecobee,roomba','192.168.52.*','',
      'pc,laptop,desktop,macbook,imac,macmini,macstudio,nuc,workstation,rig,tower,book,mini,studio,gaming,gamer,htpc,linux,ubuntu,debian,windows,win10,win11',
      'asus,rog,msi,gigabyte,aorus,asrock,evga,dell,alienware,xps,hp,omen,pavilion,envy,lenovo,thinkpad,ideapad,legion,acer,predator,nitro,apple,microsoft,surface,razer,corsair,nzxt,ibuypower,cyberpowerpc,origin,framework,system76,intel,amd,ryzen,minisforum,beelink',
      'chromebook,rog ally,ally,steam deck,nas,synology,qnap,mybook,wdmycloud,mycloud,truenas,unraid,diskstation,tv,roku,appletv,shield,xbox,playstation,ps4,ps5,nintendo,printer,camera,ring,nest,echo,alexa,hub,bridge,lutron,hue,sonos,receiver,avr,iphone,ipad,galaxy,pixel,android,phone,tablet,watch,plug,bulb,thermostat,garage,doorbell,vacuum,roomba',
      '45','15','5','85','3,5,10,15,30,0','15,30,60,360','85','85','60'];
  }
  var st = document.getElementById('drSaveMsg');
  if (st) { st.style.color = '#e3b341'; st.innerText = 'Saving...'; }
  sendNodeCmd('save_dev_rules|' + vals.join('|'), function() {
    setTimeout(function(){ loadDevRules(); if (typeof loadData === 'function') loadData(); if (st) { st.style.color = '#3fb950'; st.innerText = 'Saved & applied!'; setTimeout(function(){ st.innerText = ''; }, 3000); } }, 1200);
  });
}
function loadWolData() {
  fetch('/user/cc_vpn_wol_data.json?' + Date.now(), {cache: 'no-store'})
    .then(function(r) { return r.text(); })
    .then(function(t) {
      if (t === window._lastWolRaw) return;
      var j = JSON.parse(t);
      if (window._wolHoldUntil && Date.now() < window._wolHoldUntil && j.updated === window._wolHoldPrevUpd) return;
      window._wolHoldUntil = 0;
      var now = Date.now(), pMap = window.wolPendingSaves || {}, have = {};
      (j.saved || []).forEach(function(s){ have[(s.mac||"").toUpperCase()] = true; delete pMap[(s.mac||"").toUpperCase()]; });
      (j.saved || []).forEach(function(s){ var lm = window._wolLiveStatusMap && window._wolLiveStatusMap[(s.mac||"").toUpperCase()]; if (lm && s.status !== "WAKING...") s.status = lm; });
      Object.keys(pMap).forEach(function(k){ if (pMap[k].exp > now && !have[k]) { j.saved = j.saved || []; j.saved.push(pMap[k]); } else { delete pMap[k]; } });
      var _firstLoad = !window.lastWolData; window._lastWolRaw = t; window.lastWolData = j; if (!window._devRulesLoaded) { window._devRulesLoaded = true; loadDevRules(); } renderWolUI(); if (_firstLoad && activeMainTab === 'WOL') wolStartPoll();
    })
    .catch(function() {});
  if (!window._wolJsonPoll) { window._wolJsonPoll = setInterval(function() { var el = document.getElementById('tabWol'); if (el && el.offsetParent !== null) loadWolData(); }, 800); }
}
document.addEventListener('click', function(e){
  var w=document.getElementById('wolPcDdWrap'),
      m=document.getElementById('wolPcDdMenu');
  if(m && w && !w.contains(e.target)) m.style.display='none';
});
function wolPickPcItem(mac, name) {
  var sel=document.getElementById('wolPcSelect'),
      lbl=document.getElementById('wolPcDdLbl'),
      menu=document.getElementById('wolPcDdMenu'),
      mIn=document.getElementById('wolInMac');
  if(sel) sel.value = mac || '';
  if(lbl) lbl.textContent = mac ? (name + ' (' + mac + ')') : 'Pick PC / Laptop...';
  if(menu) menu.style.display = 'none';
  if(mac && mIn) { mIn.value = mac; wolLookupMacName(); }
}
function populateWolPcSelect() {
  var sel = document.getElementById('wolPcSelect');
  if (!sel) return;
  var curVal = sel.value;
  var hwEl = document.getElementById('wolHideWifi');
  if (hwEl && !hwEl.dataset.init) { hwEl.dataset.init = '1'; try { var svw = localStorage.getItem('cc_wol_hide_wifi'); if (svw === '0') hwEl.checked = false; } catch(e){} }
  var hideWifi = hwEl ? hwEl.checked : true;
  var savedSet = {}; ((window.lastWolData && window.lastWolData.saved) || []).forEach(function(s){ if (s.mac) savedSet[s.mac.toUpperCase()] = true; });
  var items = [];
  var isPC = function(d) {
    var nm = (d.name || d.hostname || '').toLowerCase(), ic = (d.dtype || d.icon || d.type || '').toLowerCase(), cat = (d.cat || '').toLowerCase(), bd = (d.band || '').toLowerCase();
    var cfg = (typeof WOL_PC_DETECT_CONFIG !== 'undefined') ? WOL_PC_DETECT_CONFIG : {includeKeywords:[], includeBrands:[], excludeKeywords:[]};
    for (var i = 0; i < cfg.excludeKeywords.length; i++) { if (nm.indexOf(cfg.excludeKeywords[i]) !== -1 || ic.indexOf(cfg.excludeKeywords[i]) !== -1) return false; }
    for (var j = 0; j < cfg.includeKeywords.length; j++) { if (nm.indexOf(cfg.includeKeywords[j]) !== -1) return true; }
    for (var k = 0; k < cfg.includeBrands.length; k++) { if (nm.indexOf(cfg.includeBrands[k]) !== -1) return true; }
    if (ic.indexOf('pc') !== -1 || ic.indexOf('laptop') !== -1 || ic.indexOf('desktop') !== -1 || ic.indexOf('mac') !== -1 || ic.indexOf('workstation') !== -1 || ic.indexOf('computer') !== -1) return true;
    if (bd === 'wired' && cat !== 'iot') return true;
    return false;
  };
  var kList = (window.lastHistKnown || []).concat((window.lastWolData && (window.lastWolData.known || window.lastWolData.known_pcs)) || []);
  if (typeof allClients !== 'undefined' && Array.isArray(allClients)) kList = kList.concat(allClients);
  if (typeof allOffline !== 'undefined' && Array.isArray(allOffline)) kList = kList.concat(allOffline);
  var seenM = {};
  kList.forEach(function(d) {
    var m = (d.mac || '').toUpperCase();
    var isWifi = !!(d.wifi || (d.band && d.band !== 'Wired') || /wi-?fi|wlan|wireless/i.test(d.name || d.hostname || ''));
    if (!m || savedSet[m] || seenM[m] || (hideWifi && isWifi) || !isPC(d)) return;
    seenM[m] = true;
    var st = (d.status === 'CONNECTED' || d.status === 'Online') ? 'Online' : 'Offline';
    var wfTag = (d.wifi || (d.band && d.band !== 'Wired')) ? ' [Wi-Fi]' : '';
    var lbl = (d.name || d.hostname || 'Unknown PC') + wfTag + ' (' + st + (d.ip && d.ip !== '-' ? ' • ' + d.ip : '') + ')';
    var stCol = (st === 'Online') ? '#56d364' : '#94a3b8';
    var nmClean = (d.name || d.hostname || 'Unknown PC');
    var escNm = nmClean.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/"/g, "&quot;");
    var subLine = m + ((d.ip && d.ip !== '-') ? (' &bull; ' + d.ip) : '');
    var row = '<div onclick="wolPickPcItem(\'' + m + '\',\'' + escNm + '\')" ' +
      'onmouseover="this.style.background=\'#2d333b\'" ' +
      'onmouseout="this.style.background=\'transparent\'" ' +
      'style="padding:7px 11px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.06);">' +
      '<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;">' +
      '<span style="font-size:12.5px;font-weight:700;color:#f0f6fc;">' + nmClean + wfTag + '</span>' +
      '<span style="font-size:11px;font-weight:600;color:' + stCol + ';">' + st + '</span></div>' +
      '<div style="font-family:monospace;font-size:11.5px;color:#94a3b8;margin-top:2px;">' + subLine + '</div></div>';
    items.push(row);
  });
  var menu = document.getElementById('wolPcDdMenu'),
      lblEl = document.getElementById('wolPcDdLbl');
  if (menu) menu.innerHTML = items.length ? items.join('') :
    '<div style="padding:10px 12px;font-size:12px;color:#94a3b8;">No unsaved PCs detected</div>';
  if (!curVal || savedSet[curVal]) {
    sel.value = ''; if (lblEl) lblEl.textContent = 'Pick PC / Laptop...';
  }
}
function renderWolUI() {
  populateWolPcSelect();
  var d = window.lastWolData;
  if (!d) return;
  var u = document.getElementById('wolUpdated');
  var gb = document.getElementById('wolGuideBcast'); if (gb && d.broadcast) gb.innerText = d.broadcast;
  var gr = document.getElementById('wolGuideRouterIp'); if (gr && d.listeners && d.listeners.length) { var lanL = d.listeners.filter(function(x){ return (x.label === 'LAN / IPsec' || x.label === 'LAN-Unicast'); }); if (lanL.length) gr.innerText = lanL.shift().ip; }
  if (u) u.innerText = 'Last Updated: ' + (d.updated || '');
  var selI = document.getElementById('wolWdInterval');
  var curI = window.wolSelectedInterval || String(d.wd_interval || '15');
  if (selI && selI.value !== curI) selI.value = curI;
  wolUpdateDemandText(curI);
  wolBuildPollOptions();
  var selP = document.getElementById('wolPollInterval');
  var curP = String(wolGetPollSec());
  if (selP && selP.value !== curP) selP.value = curP;
  wolUpdatePollDemand(curP);
  var lBox = document.getElementById('wolListeners');
  if (lBox) {
  if (window.wolManualMode === 'start' && !d.paused && d.listeners && d.listeners.length > 0) window.wolManualMode = null;
  var isStarting = (window.wolManualMode === 'start');
  var isPaused = (window.wolManualMode === 'stop') ? true : (!isStarting && !!d.paused);
  var ls = (isPaused || isStarting) ? [] : (d.listeners || []);
  var pBadge = isStarting ? '<span style="display:inline-flex;align-items:center;gap:5px;padding:4px 10px;border-radius:999px;background:rgba(210,153,34,0.15);border:1px solid rgba(210,153,34,0.45);color:#e3b341;font-size:12px;font-weight:700;">&#8635; STARTING WATCHDOG...</span>' : (isPaused ? '<span style="display:inline-flex;align-items:center;gap:5px;padding:4px 10px;border-radius:999px;background:rgba(210,153,34,0.15);border:1px solid rgba(210,153,34,0.45);color:#e3b341;font-size:12px;font-weight:700;">&#9646;&#9646; WATCHDOG PAUSED</span>' : '');
  lBox.innerHTML = pBadge + (isStarting ? '' : (ls.length ? ls.map(function(x) {
      return wolBadge('ACTIVE: ' + x.label + ' (' + x.ip + ':9)');
  }).join(' ') : wolBadge('No UDP:9 socat listeners active')));
  }
  var knAll = window.lastHistKnown || d.known || [];
  var kc = document.getElementById('wolKnownCount');
  if (kc) kc.innerText = knAll.length;
  var sTb = document.getElementById('wolSavedRows');
  if (sTb) {
    var sv = (d.saved || []).slice();
    sTb.innerHTML = sv.length ? sv.map(function(s, idx) {
      var cm = wolCleanMac(s.mac), sn = (s.name || '').replace(/'/g, '');
      var sep = (idx < sv.length - 1) ? 'border-bottom:1px solid #30363d;' : '';
        return '<tr class="wol-main" data-mac="' + cm + '" draggable="true" ondragenter="event.preventDefault()" ondragstart="wolDragStart(event,\'' + cm + '\')" ondragover="wolDragOver(event,this)" ondragleave="wolDragLeave(this)" ondrop="wolDrop(event,\'' + cm + '\')" style="cursor:grab;"><td style="padding-top:11px;padding-bottom:3px;font-size:13px !important;"><span title="Drag to reorder" style="color:var(--cc-subtext);margin-right:7px;cursor:grab;user-select:none;font-size:13px;">⋮⋮</span><b style="font-size:13px !important;">' + escHtml(s.name) + '</b></td>' +
          '<td style="padding-bottom:3px;font-size:12.5px !important;line-height:1.35;">' + (s.ip || 'Auto on wake') + '<br><span style="font-family:monospace;font-size:12.5px !important;color:var(--cc-subtext);">' + s.mac + '</span></td>' +
        '<td style="padding-bottom:3px;font-size:12.5px !important;">' + wolBadge(s.status, true) + '</td>' +
          '<td style="text-align:right;white-space:nowrap;padding-bottom:3px;padding-right:28px !important;">' +
        '<button type="button" class="cc-btn" style="background:#238636;margin-right:5px;min-width:96px;display:inline-flex;align-items:center;justify-content:center;text-align:center;" onclick="var b=this;b.disabled=true;b.style.background=\'#b58900\';b.innerText=\'Waking...\';if(typeof pokeRouter===\'function\'){pokeRouter(\'start_cc_w_wake_' + cm + '\');}setTimeout(function(){b.style.background=\'#2ea043\';b.innerText=\'Sent!\';},600);setTimeout(function(){b.disabled=false;b.style.background=\'#238636\';b.innerText=\'Wake Now\';},2200);setTimeout(loadWolData,4000);">Wake Now</button>' +
        '<button type="button" class="cc-btn" style="margin-right:5px;" onclick="wolEditTarget(\'' + s.mac + '\',\'' + (s.ip || '') + '\',\'' + sn + '\')">Edit</button>' +
        '<button type="button" class="cc-btn" style="background:rgba(248,81,73,0.2);color:#ff7b72;min-width:88px;display:inline-flex;align-items:center;justify-content:center;text-align:center;" onclick="var b=this;if(confirm(\'Remove ' + sn + ' from saved targets?\')){b.disabled=true;b.style.background=\'#b58900\';b.style.color=\'#fff\';b.innerText=\'Removing...\';setTimeout(function(){wolOptimisticDel(\'' + s.mac + '\');},550);if(typeof pokeRouter===\'function\'){pokeRouter(\'start_cc_w_del_' + cm + '\');setTimeout(loadWolData,4500);}}">Remove</button></td></tr>' +
        '<tr class="wol-sub" ondragenter="event.preventDefault()" ondragover="wolDragOver(event,this)" ondragleave="wolDragLeave(this)" ondrop="wolDrop(event,\'' + cm + '\')"><td colspan="4" style="padding-top:2px;padding-bottom:10px;font-size:12.5px !important;color:var(--cc-subtext);"><strong style="display:inline-block;padding-left:18px;font-size:13.5px;color:#e6edf3;">Status:</strong> ' + (function(){ var h=(d.history||[]).find(function(x){ return (x.mac && s.mac && x.mac.toUpperCase()===s.mac.toUpperCase()) || (x.ip && s.ip && x.ip===s.ip) || (x.name && s.name && x.name===s.name); }); if (s.last_wake && s.last_wake !== 'Never') return s.last_wake; if(!h) return 'Never'; if((h.status||h.result)==='SENT') return 'Packet Sent via ' + h.source + ' (' + h.time + ') (SENT)'; if((h.status||h.result)==='SUCCESS') return 'Woke ' + h.time + ' (' + (h.elapsed || '').replace(/^Packet Sent\b/, 'Packet<br>Sent').replace(/^No IP \/ No Response/, 'No IP<br>No Response').replace(' (', '<br><span style="font-size:11.5px;color:var(--cc-subtext);">(').replace(/\)$/, ')</span>') + ') (SUCCESS)'; return (h.status||h.result) + ' (' + h.time + ')'; })()  + '  <div style="padding-left:18px;margin-top:7px;display:flex;flex-wrap:wrap;gap:10px;align-items:center;">' + (typeof window.buildWolPoSelect==='function' ? (window.buildWolPoSelect(s.mac, s.po_wol, 'wol') + window.buildWolPoSelect(s.mac, s.po_mon, 'mon')) : '') + '</div></td></tr>';
    }).join('') : '<tr><td colspan="4" style="text-align:center;color:var(--cc-subtext);">No saved devices yet. Use Quick-Pick above to add a PC.</td></tr>';
  }
  window.wolSelectedMacs = window.wolSelectedMacs || {};
  var kTb = document.getElementById('wolKnownRows');
  if (kTb) {
    var sb = document.getElementById('wolSortBy') ? document.getElementById('wolSortBy').value : 'LAST_SEEN';
    var sq = (document.getElementById('wolHistSearch') ? document.getElementById('wolHistSearch').value : '').trim().toLowerCase();
    var vMode = document.getElementById('wolHistView') ? document.getElementById('wolHistView').value : 'STD';
    var kn = knAll.filter(function(k) {
      if (k.status !== 'OFFLINE' || (window.wolPurgedSet && window.wolPurgedSet[(k.mac||'').toUpperCase()])) return false;
      var isH = !!(k.hidden || k.auto_hide);
      if (vMode === 'STD' && isH) return false;
      if (vMode === 'DUP' && !k.dup) return false;
      if (vMode === 'HID' && !isH) return false;
      if (vMode === 'RND' && !k.rand) return false;
      if (!sq) return true;
      return ((k.name || '') + ' ' + (k.mac || '') + ' ' + (k.ip || '') + ' ' + (k.last_seen || '')).toLowerCase().indexOf(sq) !== -1;
    }).slice().sort(function(a, b) {
      if (vMode === 'DUP' || vMode === 'ALL') { var nc = (a.name || '').localeCompare(b.name || ''); if (nc !== 0) return nc; }
      if (sb === 'NAME_ASC') return (a.name || '').localeCompare(b.name || '');
      if (sb === 'NAME_DESC') return (b.name || '').localeCompare(a.name || '');
      if (sb === 'IP') return (a.ip || '999').localeCompare(b.ip || '999', undefined, {numeric: true});
      if (sb === 'MAC') return (a.mac || '').localeCompare(b.mac || '');
      return (b.last_seen || '').localeCompare(a.last_seen || '');
    });
    kTb.innerHTML = kn.length ? kn.map(function(k) {
      var sn = (k.name || '').replace(/'/g, '');
      var isOff = (k.status === 'OFFLINE');
      var chk = isOff ? '<input type="checkbox" class="wol-row-chk" value="' + k.mac + '" ' + (window.wolSelectedMacs[k.mac] ? 'checked' : '') + ' style="accent-color:var(--cc-accent);color-scheme:dark;cursor:pointer;" onchange="wolToggleChk(\'' + k.mac + '\',this.checked)">' : '';
      var isHid = !!(k.hidden || k.auto_hide);
      var tags = (k.dup ? '<span style="font-size:11px;padding:1px 6px;border-radius:999px;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.4);white-space:normal;line-height:1.25;display:inline-block;width:fit-content;max-width:86%;box-sizing:border-box;">Duplicate: ' + (k.dup_why||'Same Name') + '</span>' : '') + (k.rand ? '<span style="font-size:11px;padding:1px 6px;border-radius:999px;background:rgba(163,113,247,0.18);color:#bc8cff;border:1px solid rgba(163,113,247,0.4);">Random MAC</span>' : '') + (isHid ? '<span style="font-size:11px;padding:1px 6px;border-radius:999px;background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid rgba(148,163,184,0.35);">Hidden</span>' : '');
      var hideB = isHid ? '<button type="button" class="cc-btn" style="margin-right:5px;" onclick="wolToggleHide(\'' + k.mac + '\',false)">Unhide</button>' : '<button type="button" class="cc-btn" style="margin-right:5px;" onclick="wolToggleHide(\'' + k.mac + '\',true)">Hide</button>';
      var delB = isOff ? (hideB + '<button type="button" class="cc-btn" style="background:rgba(248,81,73,0.2);color:#ff7b72;border:1px solid rgba(248,81,73,0.4);" onclick="wolPurgeMacs([\'' + k.mac + '\'],\'' + sn + '\')">Remove</button>') : '<span style="font-size:11px;color:var(--cc-subtext);">Active</span>';
      return '<tr><td style="padding:8px 5px;">' + chk + '</td>' +
        '<td style="padding:6px 2px;font-weight:600;">' + '<div style="white-space:normal;word-break:break-word;overflow-wrap:anywhere;max-width:100%;font-size:14px !important;font-weight:700;color:var(--cc-text);">' + escHtml(k.name) + '</div>' + (tags ? '<div style="display:flex;justify-content:flex-start;flex-wrap:wrap;gap:4px;margin-top:4px;">' + tags + '</div>' : '') + '</td>' +
        '<td style="padding:8px 5px;font-size:11px;font-family:monospace;">' + (k.ip || 'No IP') + '<br><span style="color:var(--cc-subtext);">' + k.mac + '</span></td>' +
        '<td style="padding:8px 5px;">' + wolBadge(k.status) + '</td>' +
        '<td style="padding:8px 5px;font-size:11px;color:var(--cc-subtext);white-space:normal;line-height:1.25;text-align:left;">' + (k.last_seen || 'Historical Cache').replace(' (', '<br>(').replace(/^([A-Za-z]+ [0-9]+, [0-9]{4}) /, '$1<br>') + '</td>' +
        '<td style="padding:8px 5px;text-align:right;white-space:nowrap;">' + delB + '</td></tr>';
    }).join('') : '<tr><td colspan="6" style="padding:12px;text-align:center;color:var(--cc-subtext);">No matching devices found.</td></tr>';
  }
  var hTb = document.getElementById('wolHistRows');
  if (hTb) {
    var hs = d.history || [];
    hTb.innerHTML = hs.length ? hs.map(function(h) {
        return window.renderWolHistRow ? window.renderWolHistRow(h) : '';
    }).join('') : '<tr><td colspan="6" style="text-align:center;color:var(--cc-subtext);">No Wake-on-LAN events logged yet.</td></tr>';
  }
}
</script>
    <div id="tabHealth">
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid var(--cc-pri);border-radius:10px;padding:12px 14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);"><div data-cc-sec="hlt_nodes" data-mb="10px" onclick="toggleCcSec('hlt_nodes',event)" style="cursor:pointer;user-select:none;display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;"><strong style="color:#ffffff;font-size:14.5px;">Router &amp; Managed Node Hardware Health</strong><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);">&#9660; Collapse</span></div><div style="display:flex;flex-wrap:wrap;gap:10px;">
            <div id="hltAxeBox" style="flex:1;min-width:280px;display:flex;flex-direction:column;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid var(--cc-pri);border-radius:10px;padding:14px;box-shadow:0 4px 12px rgba(0,0,0,0.28);">Loading primary router...</div>
            <div id="hltEt8Box" style="flex:1;min-width:240px;display:flex;flex-direction:column;background:#363f43;border:1px solid #566368;border-radius:8px;padding:10px;">Loading secondary node...</div>
        </div>
        </div>
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;padding:14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div data-cc-sec="hlt_svcs" data-mb="8px" onclick="toggleCcSec('hlt_svcs',event)" style="cursor:pointer;user-select:none;display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                <strong style="color:#ffffff;font-size:14.5px;">Installed Services &amp; Utilities</strong><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);">&#9660; Collapse</span>
            </div>
<style>#hltStatusMsg:empty{display:none;}#hltStatusMsg{display:inline-flex;align-items:center;padding:5px 13px;border-radius:999px;background:rgba(56,189,248,0.14);border:1px solid rgba(56,189,248,0.38);color:#7dd3fc;font-size:12px;font-weight:600;letter-spacing:0.2px;transition:opacity 0.25s ease;}</style>
            <div id="hltAddons" style="display:flex;flex-wrap:wrap;gap:6px;"></div>
<div class="cc-svc-bar">
                <span style="color:#ffffff;font-size:12.5px;font-weight:700;margin-right:2px;">Quick Services:</span>
                <button type="button" class="cc-svc-pill" data-qsvc="dnsmasq" onclick="openQuickSvcDiag('dnsmasq','dnsmasq');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>dnsmasq</span></button>
                <button type="button" class="cc-svc-pill" data-qsvc="unbound" onclick="openQuickSvcDiag('unbound','Unbound');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Unbound</span></button>
                <button type="button" class="cc-svc-pill" data-qsvc="syslog" onclick="openQuickSvcDiag('syslog','Syslog-ng');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Syslog-ng</span></button>
                <button type="button" class="cc-svc-pill" data-qsvc="cron" onclick="openQuickSvcDiag('cron','Cron');"><svg width="22" height="22" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 8a5.5 5.5 0 0 1 9.4-3.9L13.5 5.5"/><path d="M13.5 2v3.5H10"/><path d="M13.5 8a5.5 5.5 0 0 1-9.4 3.9L2.5 10.5"/><path d="M2.5 14v-3.5H6"/></svg><span>Cron</span></button>
                <button type="button" class="cc-cron-pill" onclick="toggleCronDrawer();">&#9201; Cron Jobs (<span id="hltCronCnt">0</span>)</button>
            </div>
            <div id="hltCronBox" style="display:none;margin-top:8px;background:#262d31;border:1px solid #566368;border-radius:6px;padding:8px;">
                <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;"><span style="font-size:11.5px;font-weight:700;color:#c9d1d9;">Active Router Crontab</span><button type="button" class="cc-btn" style="padding:2px 10px;font-size:11px;border-color:#388bfd;color:#79c0ff;" onclick="dlCronList()">Download Log</button></div>
                <pre id="hltCronList" style="margin:0;color:#c9d1d9;font-size:11px;white-space:pre-wrap;word-break:break-all;"></pre>
            </div>
        </div>
        <div id="hltNtpCard" style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div data-cc-sec="hlt_ntp" data-mb="8px" onclick="toggleCcSec('hlt_ntp',event)" style="cursor:pointer;user-select:none;display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:8px;">
                <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;min-width:0;">
                    <strong style="color:#ffffff;font-size:14.5px;white-space:nowrap;">Guest / IoT Dual-Stack NTP Relay (UDP:123)</strong>
                    <span id="ntpStatusPill" style="display:inline-flex;align-items:center;gap:5px;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;white-space:nowrap;background:rgba(63,185,80,0.16);color:#56d364;border:1px solid rgba(63,185,80,0.4);">Checking...</span>
                    <span id="ntpUpdatedLbl" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;"></span>
                </div>
                <span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;flex-shrink:0;">&#9660; Collapse</span>
            </div>
            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:10px;">
                <button type="button" id="btnNtpSync" class="cc-btn" style="padding:5px 12px;font-size:12px;" onclick="syncNtpRelay(this);">Sync Relays</button>
                <button type="button" id="btnNtpWd" class="cc-btn" style="padding:5px 12px;font-size:12px;" onclick="ntpCmd('start_cc_ntp_watchdog',this,'Restarting...');">Restart Watchdog</button>
                <button type="button" id="btnNtpPause" class="cc-btn" style="padding:5px 12px;font-size:12px;background:rgba(210,153,34,0.16);border-color:#d29922;color:#e3b341;" onclick="ntpCmd('start_cc_ntp_pause',this,'Pausing...');">Pause Watchdog</button>
                <button type="button" id="btnNtpDiag" class="cc-btn" style="padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="toggleNtpDiag();">Live NTP Diagnostics</button>
            </div>
            <div style="display:grid;grid-template-columns:minmax(0,1fr) 36px minmax(0,1.15fr) 36px minmax(0,1fr);align-items:stretch;gap:6px;background:rgba(0,0,0,0.24);border:1px solid #30363d;border-radius:8px;padding:11px 12px;margin-bottom:10px;">
                <div style="text-align:center;background:rgba(255,255,255,0.03);border:1px solid #3d444d;border-radius:7px;padding:7px 8px;display:flex;flex-direction:column;justify-content:center;">
                    <div style="font-size:11px;font-weight:700;text-transform:uppercase;color:#94a3b8;">Isolated Subnets</div>
                    <div style="font-size:13.5px;font-weight:700;color:#e6edf3;margin-top:2px;">Guest / IoT / VPN</div>
                    <div style="font-size:11.5px;color:#7dd3fc;font-family:Consolas,monospace;margin-top:1px;">br1+ &bull; tun2+ :123</div>
                </div>
                <div style="font-size:24px;line-height:1;font-weight:700;color:#38bdf8;display:flex;align-items:center;justify-content:center;">&rarr;</div>
                <div style="text-align:center;background:rgba(56,189,248,0.08);border:1px solid rgba(56,189,248,0.35);border-radius:7px;padding:7px 10px;display:flex;flex-direction:column;justify-content:center;">
                    <div style="font-size:11px;font-weight:700;text-transform:uppercase;color:#38bdf8;">socat Dual-Stack Relay</div>
                    <div id="ntpRelayCounts" style="font-size:13.5px;font-weight:700;color:#ffffff;margin-top:2px;">IPv4: 0 &bull; IPv6: 0</div>
                    <div style="font-size:11px;color:#56d364;margin-top:1px;">Zero WAN NTP Leak</div>
                </div>
                <div style="font-size:24px;line-height:1;font-weight:700;color:#3fb950;display:flex;align-items:center;justify-content:center;">&rarr;</div>
                <div style="text-align:center;background:rgba(255,255,255,0.03);border:1px solid #3d444d;border-radius:7px;padding:7px 8px;display:flex;flex-direction:column;justify-content:center;">
                    <div style="font-size:11px;font-weight:700;text-transform:uppercase;color:#94a3b8;">Local Router Clock</div>
                    <div id="ntpTargetIp" style="font-size:13.5px;font-weight:700;color:#e6edf3;margin-top:2px;">Router LAN:123</div>
                    <div id="ntpDaemonState" style="font-size:11.5px;color:#3fb950;margin-top:1px;">Local ntpd Active</div>
                </div>
            </div>
            <div id="ntpListenerBadges" style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:10px;"></div>
            <div id="ntpDiagDrawer" class="cc-inspect-drawer" style="margin-bottom:10px;"></div>
            <div style="padding:10px 12px;border-radius:8px;background:rgba(56,189,248,0.07);border:1px solid rgba(56,189,248,0.26);font-size:13px;color:var(--cc-text);line-height:1.55;">
                <div style="color:var(--cc-subtext);">Isolated Guest Network Pro / YazFi IoT VLANs and secondary VPN subnets are blocked from reaching your primary LAN IP directly. When this module is enabled in <strong style="color:var(--cc-text);">Settings</strong> (which displays this card here on <strong style="color:var(--cc-text);">Network</strong>), <code style="color:#79c0ff;">ccMerlin</code> binds lightweight IPv4 &amp; IPv6 <code style="color:#79c0ff;">socat</code> UDP:123 listeners on each active Guest/IoT bridge and forwards time sync requests directly to your router&#39;s local <code style="color:#79c0ff;">ntpd</code> server&mdash;keeping smart cameras, plugs, and thermostats accurate even without internet access.</div>
            </div>
        </div>
    </div>
    <div id="tabScripts" style="display:none;">
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #58a6ff;border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div><strong style="color:#ffffff;font-size:15px;">Scripts, Configs &amp; Logs Tools</strong><div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.45;">Inspect, edit, back up, or download custom router scripts, addon configurations, and diagnostic logs across your primary router and managed nodes.</div></div>
            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:12px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.08);">
                <button type="button" id="btnRescanScripts" class="cc-btn refresh" onclick="rescanScriptsNow(this);">Rescan Scripts</button>
                <button type="button" id="btnDlAllScripts" class="filter-btn" onclick="dlAllScriptsBundle();">Download All (.txt)</button>
                <button type="button" class="filter-btn" onclick="promptNewScript();">+ New Script</button>
            </div>
        </div>
        <div id="scriptEditorBox" style="display:none;background:#363f43;border:1px solid #58a6ff;border-radius:8px;padding:10px;margin-bottom:12px;">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                <strong id="scriptEditorTitle" style="color:var(--cc-accent);font-size:12px;">Script Viewer</strong>
                <button type="button" class="filter-btn" onclick="closeScriptEditor();">Close</button>
            </div>
            <div id="hookCautionBox" style="white-space:normal;word-break:break-word;line-height:1.45;display:none;background:#3b2e14;border:1px solid #d29922;color:#f2cc60;border-radius:6px;padding:7px 10px;font-size:11px;margin-bottom:8px;"><strong>Caution:</strong> Shared system hook used by multiple router/amtm scripts. An invalid edit can affect boot, firewall, or mount behavior. Auto-backup &amp; <code>sh -n</code> syntax validation are enforced on save.</div>
            <textarea id="scriptEditorArea" wrap="off" rows="14" style="width:100%;box-sizing:border-box;background:#444f53;color:#c9d1d9;border:1px solid #566368;border-radius:6px;padding:8px;font-family:monospace;font-size:11px;"></textarea>
            <div style="display:flex;align-items:center;gap:10px;margin-top:8px;flex-wrap:wrap;">
                <button type="button" id="btnSaveScript" class="cc-btn refresh" onclick="saveScriptNow();">Backup &amp; Save Script</button>
                <button type="button" id="btnUnlockHook" style="display:none;background:rgba(210,153,34,0.18);color:#f2cc60;border:1px solid #d29922;border-radius:999px;padding:5px 14px;font-size:11px;font-weight:600;cursor:pointer;" onclick="unlockHookEdit();">Unlock Hook for Editing</button>
                <select id="selBackupRestore" style="display:none;background:#262d31;color:#c9d1d9;border:1px solid #566368;border-radius:999px;padding:4px 10px;font-size:11px;"></select>
                <button type="button" id="btnRestoreBak" class="filter-btn" style="display:none;" onclick="restoreSelectedBackup();">Restore Backup</button>
                <button type="button" id="btnDeleteBak" class="filter-btn" style="display:none;background:rgba(248,81,73,0.18) !important;color:#ff7b72 !important;border:1px solid rgba(248,81,73,0.45) !important;" onclick="deleteSelectedBackup();">Delete Backup</button>
                <button type="button" class="filter-btn" onclick="dlSingleScript();">Download</button>
                <span id="scriptSaveMsg" style="font-size:11px;"></span>
            </div>
        </div>
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div onclick="toggleSclSec('uscr')" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;user-select:none;">
                <div><strong style="color:#ffffff;font-size:15px;">Custom User Scripts <span id="hltUserScrCnt" style="color:var(--cc-subtext);font-weight:normal;">(0)</span></strong><div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.45;">Detected standalone custom scripts across <code>/jffs/scripts/</code> and subfolders on primary and managed nodes, with automatic backups and <code>sh -n</code> syntax validation.</div></div>
                <span id="sclArr_uscr" style="font-size:11.5px;color:var(--cc-subtext);font-weight:normal;padding-left:12px;white-space:nowrap;flex-shrink:0;">&#9654; Expand</span>
            </div>
            <div id="sclBody_uscr" style="display:none;margin-top:10px;padding-top:9px;border-top:1px solid rgba(255,255,255,0.08);">
                <table class="cc-table">
                    <thead><tr><th>User Script</th><th>Node &amp; Syntax</th><th style="text-align:right;">Action</th></tr></thead>
                    <tbody id="hltUserScriptRows"></tbody>
                </table>
            </div>
        </div>
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid var(--cc-pri);border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div onclick="toggleSclSec('scr')" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;user-select:none;">
                <div><strong style="color:#ffffff;font-size:15px;">Addon Scripts &amp; System Hooks <span id="hltScrCnt" style="color:var(--cc-subtext);font-weight:normal;">(0)</span></strong><div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.45;">Inspect Asuswrt-Merlin event hooks and edit custom scripts across your primary router and managed nodes with automatic timestamped backups and <code>sh -n</code> syntax validation.</div></div>
            <span id="sclArr_scr" style="font-size:11.5px;color:var(--cc-subtext);font-weight:normal;padding-left:12px;white-space:nowrap;flex-shrink:0;">&#9654; Expand</span>
            </div>
            <div id="sclBody_scr" style="display:none;margin-top:10px;padding-top:9px;border-top:1px solid rgba(255,255,255,0.08);">
                <table class="cc-table">
                    <thead><tr>
                        <th><div class="cc-th-box"><span id="hltTh1" class="cc-th-wrap cc-th-active"><select class="cc-sort-sel" onfocus="setHltSort(1,this.value,0)" onchange="setHltSort(1,this.value,0)"><option value="name" selected>Name</option><option value="path">Path</option><option value="info">Info</option></select><button type="button" id="hltDir1" class="cc-sort-dir" onclick="setHltSort(1,0,1)">&#8593;</button></span><span class="cc-th-lbl">Script / Hook</span></div></th>
                        <th><div class="cc-th-box"><span id="hltTh2" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setHltSort(2,this.value,0)" onchange="setHltSort(2,this.value,0)"><option value="node">Node</option><option value="type">Type</option><option value="syn">Syntax</option></select><button type="button" id="hltDir2" class="cc-sort-dir" onclick="setHltSort(2,0,1)">&#8593;</button></span><span class="cc-th-lbl">Status &amp; Syntax</span></div></th>
                        <th style="text-align:right;"><div class="cc-th-box cc-th-box-r"><span id="hltTh3" class="cc-th-wrap"><select class="cc-sort-sel" onfocus="setHltSort(3,this.value,0)" onchange="setHltSort(3,this.value,0)"><option value="type">Type</option></select><button type="button" id="hltDir3" class="cc-sort-dir" onclick="setHltSort(3,0,1)">&#8593;</button></span><span class="cc-th-lbl">Action</span></div></th>
                    </tr></thead>
                    <tbody id="hltScriptRows"></tbody>
                </table>
            </div>
        </div>
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2ea043;border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div onclick="toggleSclSec('cfg')" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;user-select:none;">
                <div><strong style="color:#ffffff;font-size:15px;">Config Files <span id="hltCfgCnt" style="color:var(--cc-subtext);font-weight:normal;">(0)</span></strong><div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.45;">View and edit custom router and Entware addon configuration files in <code>/jffs/configs/</code>, Unbound, Diversion, and installed addons with automatic backup protection.</div></div>
            <span id="sclArr_cfg" style="font-size:11.5px;color:var(--cc-subtext);font-weight:normal;padding-left:12px;white-space:nowrap;flex-shrink:0;">&#9654; Expand</span>
            </div>
            <div id="sclBody_cfg" style="display:none;margin-top:10px;padding-top:9px;border-top:1px solid rgba(255,255,255,0.08);">
                <table class="cc-table">
                    <thead><tr><th>Config File</th><th>Node &amp; Type</th><th style="text-align:right;">Action</th></tr></thead>
                    <tbody id="hltConfigRows"></tbody>
                </table>
            </div>
        </div>
        <div style="background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #d29922;border-radius:10px;padding:14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);">
            <div onclick="toggleSclSec('log')" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;user-select:none;">
                <div><strong style="color:#ffffff;font-size:15px;">Log Files <span id="hltLogCnt" style="color:var(--cc-subtext);font-weight:normal;">(0)</span></strong><div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.45;">Inspect and download diagnostic logs from <code>/jffs/addons/</code> and custom script directories.</div></div>
            <span id="sclArr_log" style="font-size:11.5px;color:var(--cc-subtext);font-weight:normal;padding-left:12px;white-space:nowrap;flex-shrink:0;">&#9654; Expand</span>
            </div>
            <div id="sclBody_log" style="display:none;margin-top:10px;padding-top:9px;border-top:1px solid rgba(255,255,255,0.08);">
                <table class="cc-table">
                    <thead><tr><th>Log File</th><th>Node &amp; Info</th><th style="text-align:right;">Action</th></tr></thead>
                    <tbody id="hltLogRows"></tbody>
                </table>
            </div>
        </div>
    </div>
<div id="tabSettings" style="display:none;"><div style="background:var(--cc-card);border:1px solid rgba(56,189,248,0.45);border-radius:8px;padding:12px;margin-bottom:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><div style="flex:1 1 260px;"><strong style="color:#58a6ff;font-size:13.5px;">Check for Updates</strong><div id="ccUpdSub" style="font-size:13.5px;color:var(--cc-subtext);margin-top:2px;">Check GitHub for available ccMerlin updates.</div></div><button type="button" id="btnChkUpd" class="cc-btn" style="margin-left:auto;padding:5px 14px;font-size:13.5px;border-color:#38bdf8;color:#79c0ff;" onclick="checkCcUpdate(this);">Check for Update</button></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><div><strong style="color:var(--cc-text);font-size:17px;">Debug Report</strong><div style="font-size:13.5px;color:var(--cc-subtext);margin-top:10px;line-height:1.45;">All personal identifying information such as IPs, MACs, SSIDs, usernames, and/or device names (except for router models) will be removed from the debug report. Debug compiles script health, temps, storage, node status, and scrubbed logs.</div></div><div style="display:flex;gap:8px;flex-wrap:wrap;"><button type="button" class="cc-btn" onclick="genDebugReport()">Generate Report</button><button type="button" id="btnCopyDbg" class="cc-btn" style="display:none;" onclick="copyDebugReport()">Copy Report</button><button type="button" id="btnDlDbg" class="cc-btn" style="display:none;" onclick="dlDebugReport()">Download .txt</button></div></div><textarea id="ccDebugBox" readonly style="display:none;width:100%;height:280px;margin-top:10px;background:#0d1117;color:#c9d1d9;border:1px solid #30363d;border-radius:6px;padding:10px;font-family:monospace;font-size:13px;line-height:1.45;box-sizing:border-box;resize:vertical;"></textarea></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><strong style="color:var(--cc-text);font-size:17px;">Managed Nodes &amp; Access Points</strong></div><div id="settingsNodesList" style="display:flex;flex-direction:column;gap:8px;margin-top:10px;"></div><div style="margin-top:10px;padding:10px 12px;background:rgba(88,166,255,0.07);border:1px solid rgba(88,166,255,0.28);border-radius:6px;font-size:13.5px;color:#e6edf3;line-height:1.65;"><strong style="color:var(--cc-text);font-size:17px;">Managing Nodes &amp; Standalone APs (CLI):</strong><br>&bull; To <strong>add or remove</strong> AiMesh nodes or Standalone APs (with automatic LAN detection &amp; one-time SSH key setup), run <code style="color:#79c0ff;">ccmerlin</code> (or <code style="color:#79c0ff;">rcc</code>) or <code style="color:#79c0ff;">/jffs/addons/command-center/node-manager.sh</code> in an SSH terminal on your primary router.<br>&bull; <strong>Standalone APs / Media Bridges:</strong> Enable <strong>SSH = LAN only</strong> on the node first so auto-detection and key setup can reach it.<br>&bull; <strong>Refresh this page</strong> after adding or removing a node in the terminal to update the node list above.</div></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><strong style="color:var(--cc-text);font-size:17px;">Saved Custom Device Labels</strong><div id="settingsCustomTagList" style="display:flex;flex-wrap:wrap;gap:8px;margin-top:10px;max-height:140px;overflow-y:auto;padding-right:4px;"></div></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;"><strong style="color:var(--cc-text);font-size:17px;">Themes</strong><div id="settingsColorGrid" style="margin-top:10px;"></div></div><div style="background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-bottom:12px;">  <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:10px;">    <div>      <strong style="color:var(--cc-text);font-size:17px;">Offline &amp; Historical Device Cleanup</strong>      <div style="font-size:13.5px;color:var(--cc-subtext);margin-top:6px;line-height:1.5;background:rgba(0,0,0,0.2);border-left:3px solid var(--cc-accent);padding:8px 10px;border-radius:5px;"><strong style="color:var(--cc-text);">Overview:</strong><ul style="margin:4px 0 0 16px;padding:0;"><li><strong style="color:var(--cc-text);">Row Buttons (Hide / Unhide vs. Remove):</strong> <strong>Hide</strong> tucks a device out of the main list without deleting its ASUS nickname (marked with a <span style="padding:0 5px;border-radius:999px;background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid rgba(148,163,184,0.35);font-size:11.5px;">Hidden</span> pill; switch to <em>View: Hidden Only</em> to unhide anytime). <strong>Remove</strong> permanently deletes that MAC from ASUS NVRAM nicknames, Network Map cache, and <code>ccMerlin</code> history.</li><li><strong style="color:var(--cc-text);">Bulk Buttons:</strong> Check multiple boxes and click <strong>Remove Selected (N)</strong> to delete specific entries at once, or click <strong>Clear All Offline</strong> to purge every currently visible offline entry in one pass.</li><li><strong style="color:var(--cc-text);">Duplicate Pill &amp; View Filter:</strong> If you replaced a device and reused its old name, the older offline MAC gets a <span style="padding:0 5px;border-radius:999px;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid rgba(210,153,34,0.4);font-size:11.5px;">Duplicate</span> pill showing whether it matches an active online device or another cached MAC. Use the <strong>View</strong> dropdown to switch between <em>Standard (Auto-Hide Ghosts)</em>, <em>Duplicates &amp; Replaced Only</em>, <em>All Offline (Grouped)</em>, or <em>Hidden Only</em>.</li><li><strong style="color:var(--cc-text);">Auto-Hide Ghosts &amp; Random MACs:</strong> Phones and laptops often invent temporary randomized MAC addresses (2nd character <code>2/6/A/E</code>) or leave unnamed old-cache entries behind. <em>Standard View</em> auto-hides these so you can focus on real hardware.</li><li><strong style="color:var(--cc-text);">Wake-on-LAN Protection &amp; Reconnects:</strong> Devices saved in <strong>VPN Wake on LAN</strong> are excluded here so you never purge a PC you want to wake. If a removed device ever reconnects to your network later, it automatically reappears as active.</li></ul></div>    </div>    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;"><button type="button" id="wolBtnDelSel" class="cc-btn" style="background:rgba(248,81,73,0.2);color:#ff7b72;border:1px solid rgba(248,81,73,0.4);" onclick="wolPurgeSelected()">Remove Selected (0)</button><button type="button" class="cc-btn" style="background:rgba(248,81,73,0.25);color:#ff7b72;border:1px solid rgba(248,81,73,0.5);" onclick="wolPurgeAllOffline()">Clear All Offline</button><input type="text" id="wolHistSearch" placeholder="Search name, MAC, IP..." style="background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:5px 10px;font-size:12px;height:28px;width:190px;outline:none;color-scheme:dark;" oninput="renderWolUI()"><select id="wolHistView" class="cc-sel" style="background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:5px 10px;font-size:12px;height:28px;color-scheme:dark;" onchange="renderWolUI()"><option value="STD">View: Standard (Auto-Hide Ghosts)</option><option value="DUP">View: Duplicates &amp; Replaced Only</option><option value="ALL">View: All Offline (Grouped)</option><option value="RND">View: Randomized MACs Only</option><option value="HID">View: Hidden Only</option></select><select id="wolSortBy" class="cc-sel" style="background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:5px 10px;font-size:12px;height:28px;color-scheme:dark;" onchange="renderWolUI()"><option value="LAST_SEEN">Sort: Last Seen</option><option value="NAME_ASC">Sort: Name (A-Z)</option><option value="NAME_DESC">Sort: Name (Z-A)</option><option value="IP">Sort: IP Address</option><option value="MAC">Sort: MAC Address</option></select></div>  </div>  <style id="ccHistTblFix">#ccHistScroll th:last-child,#ccHistScroll td:last-child{padding-right:16px !important;text-align:right !important;}#ccHistScroll th:nth-child(3),#ccHistScroll td:nth-child(3){width:17% !important;padding-left:6px !important;padding-right:4px !important;}#ccHistScroll td:nth-child(3),#ccHistScroll td:nth-child(3) *{font-size:13px !important;line-height:1.35 !important;}#ccHistScroll th:nth-child(4),#ccHistScroll td:nth-child(4){width:12% !important;padding-left:18px !important;padding-right:2px !important;text-align:center !important;}#ccHistScroll th:nth-child(5),#ccHistScroll td:nth-child(5){width:17% !important;padding-left:26px !important;padding-right:4px !important;text-align:left !important;}</style><div id="ccHistScroll" style="overflow-y:auto;overflow-x:hidden;scrollbar-gutter:stable;max-height:360px;border:1px solid #30363d;border-radius:6px;">    <table class="cc-table" style="width:100%;table-layout:fixed;">      <thead><tr><th style="width:24px;padding:6px 4px;position:sticky;top:0;z-index:2;background:#161b22;"><input type="checkbox" id="wolChkAll" style="accent-color:var(--cc-accent);color-scheme:dark;cursor:pointer;" onchange="wolToggleAllChk(this.checked)" title="Select All Offline"></th><th style="width:29%;padding:6px 4px;position:sticky;top:0;z-index:2;background:#161b22;">Device Name</th><th style="width:19%;padding:6px 2px;position:sticky;top:0;z-index:2;background:#161b22;">IP / MAC</th><th style="width:10%;padding:6px 4px;position:sticky;top:0;z-index:2;background:#161b22;">Status</th><th style="width:22%;padding:6px 4px;position:sticky;top:0;z-index:2;background:#161b22;">Last Seen</th><th style="width:22%;padding:6px 6px;text-align:right;padding-right:16px;position:sticky;top:0;z-index:2;background:#161b22;">Action</th></tr></thead>      <tbody id="wolKnownRows"></tbody>    </table>  </div></div><div style="background:var(--cc-card);border:1px solid rgba(248,81,73,0.45);border-radius:8px;padding:12px;margin-top:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;"><div style="flex:1 1 260px;"><strong style="color:#ff7b72;font-size:13.5px;">Uninstall ccMerlin</strong><div style="font-size:13.5px;color:var(--cc-subtext);margin-top:2px;">Cleanly removes WebUI tab, cron jobs, hooks, firewall chains, ccMerlin SSH keys, and addon files.</div></div><button type="button" class="cc-btn" style="margin-left:auto;padding:5px 14px;font-size:13.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;" onclick="uninstallCcMerlin();">Uninstall ccMerlin</button></div></div>
      <div style="display:flex;gap:8px;align-items:center;margin-left:auto;">
        <!--DEVONLY_START-->
<div id="tabDev" style="display:none;padding-top:4px;">
<div style="background:var(--cc-card);border:1px solid #566368;border-top:3px solid #58a6ff;border-radius:8px;padding:12px;margin-bottom:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
  <div><strong style="color:var(--cc-text);font-size:14px;"><span style="display:none"></span>Developer Full Code Export (Local Only)</strong>
  <div style="font-size:12.5px;color:var(--cc-subtext);margin-top:4px;">Packs all live ccMerlin scripts, ASP WebUI, and router hooks into one .txt file.</div>
  <div style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px;margin-top:8px;"><button type="button" id="btnDevBundle" class="cc-btn" style="background:#238636;margin:0;" onclick="dlDevBundle()">Download Full Code Bundle (.txt)</button><button type="button" id="btnDevTar" class="cc-btn" style="margin:0;" onclick="dlDevTar()">Download GitHub Archive (.tar.gz)</button><button type="button" id="btnDevUsTar" class="cc-btn" style="margin:0;border-color:#38bdf8;color:#7dd3fc;" onclick="dlUserScriptsTar()">Download User Scripts (.tar.gz)</button></div>
  </div>
</div>
<div style="background:var(--cc-card);border:1px solid #566368;border-top:3px solid #e3b341;border-radius:8px;padding:12px;margin-bottom:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
  <div><strong style="color:var(--cc-text);font-size:14px;">Developer Quick Actions</strong><div style="font-size:12px;color:var(--cc-subtext);margin-top:2px;">Trigger an immediate full telemetry/health scan or re-bind the WebUI tab in menuTree.js.</div></div>
  <div style="display:flex;gap:8px;flex-wrap:wrap;">
    <button type="button" class="cc-btn" onclick="if(typeof pokeRouter==='function')pokeRouter('start_command_center_refresh');setTimeout(function(){if(typeof loadData==='function')loadData();},1500);">Force Telemetry Refresh</button>
    <button type="button" class="cc-btn" onclick="if(typeof pokeRouter==='function')pokeRouter('start_command_center_mount');">Re-Bind WebUI Tab</button>
    <button type="button" class="cc-btn" onclick="var b=this,o=b.innerText;b.disabled=true;b.innerText='Checking...';if(typeof pokeRouter==='function')pokeRouter('start_cc_d_emcheck');setTimeout(function(){b.innerText='Checked!';setTimeout(function(){b.disabled=false;b.innerText=o;},1400);},1200);">Run Alert Threshold Check</button>
    <button type="button" class="cc-btn" onclick="if(typeof pokeRouter==='function')pokeRouter('start_cc_d_v6sync');">Run IPv6 DNS Sync</button>
  </div>
</div>
<div style="background:var(--cc-card);border:1px solid #566368;border-top:3px solid #a371f7;border-radius:8px;padding:14px;margin-bottom:12px;">
  <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:12px;">
    <div><strong style="color:var(--cc-text);font-size:14.5px;">Auto-Detection &amp; Core Tuning Rules</strong>
    <div style="font-size:12px;color:var(--cc-subtext);margin-top:2px;">Persists in <code>dev_rules.conf</code> across updates.</div></div>
    <div style="display:flex;gap:8px;align-items:center;"><span id="drSaveMsg" style="font-size:12px;font-weight:600;"></span>
      <button type="button" class="cc-btn" onclick="if(confirm('Reset to defaults?'))saveDevRules(true)">Reset Defaults</button>
      <button type="button" class="cc-btn" style="background:#238636;" onclick="saveDevRules(false)">Save &amp; Apply</button>
    </div>
  </div>
  <div style="display:grid;grid-template-columns:1fr;gap:15px;font-size:12px;">
    <div><label style="display:block;font-weight:700;margin-bottom:4px;">IoT Device Name Keywords<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Used by <code>command-center.sh</code> during telemetry scans. If a device's hostname or router nickname contains any of these comma-separated words (case-insensitive), it is automatically classified as <strong>IoT</strong> instead of <strong>Regular</strong> unless you manually override it.</div></label><input type="text" id="drIotKw" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;align-items:end;">
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">IoT Subnets<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Used by <code>command-center.sh</code>. Any client assigned an IP matching these wildcard patterns (such as Guest Network Pro / YazFi IoT VLANs like <code>192.168.52.*</code>) is automatically classified as <strong>IoT</strong> regardless of its name. <em>(Comma-separated for multiple subnets.)</em></div></label><input type="text" id="drIotSub" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">IoT Wi-Fi SSIDs<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Used by <code>command-center.sh</code>. Any wireless client connected to a Wi-Fi network (SSID) whose name contains one of these strings is automatically classified as <strong>IoT</strong>. <em>(Comma-separated for multiple SSIDs.)</em></div></label><input type="text" id="drIotSsid" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    </div>
    <div><label style="display:block;font-weight:700;margin-bottom:4px;">WoL Dropdown — PC / Laptop Keywords<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Used by the <strong>VPN Wake on LAN</strong> tab. Any online or offline device (not already whitelisted) whose name contains one of these words will appear in the <strong>Pick PC / Laptop...</strong> dropdown so you can quickly whitelist it. <em>(Comma-separated.)</em></div></label><input type="text" id="drWolKw" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    <div><label style="display:block;font-weight:700;margin-bottom:4px;">WoL Dropdown — PC / Laptop Brands<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Used by the <strong>VPN Wake on LAN</strong> tab. Any device whose name or vendor string contains one of these computer/server brands (e.g. <code>asus</code>, <code>dell</code>, <code>synology</code>) is included in the <strong>Pick PC / Laptop...</strong> dropdown unless blocked by the Exclude list below. <em>(Comma-separated.)</em></div></label><input type="text" id="drWolBr" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    <div><label style="display:block;font-weight:700;margin-bottom:4px;">WoL Dropdown — Exclude Keywords<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Safety filter for the <strong>Pick PC / Laptop...</strong> dropdown. Any device matching these comma-separated words (phones, TVs, smart home gear) is hidden even if it matches a brand above.</div></label><input type="text" id="drWolEx" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(165px,1fr));gap:12px;align-items:end;">
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">WoL Wait (s)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">How many seconds <code>cc-vpn_wol.sh</code> pings a target PC after relaying a magic packet before marking the log entry <strong>SUCCESS</strong> or <strong>FAILED</strong>.</div></label><input type="number" id="drWolWait" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Block Check (s)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">How many seconds <code>cc-vpn_wol.sh</code> quietly watches a <strong>BLOCKED</strong> MAC address to log a <strong>BYPASSED</strong> warning if it wakes via local broadcast.</div></label><input type="number" id="drWolBlk" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Already-On Threshold (s)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">If a WoL target replies within this many seconds (default <strong>5s</strong>; <code>0</code> disables), Pushover &amp; logs note the PC was <strong>Likely Already On</strong>.</div></label><input type="number" id="drWolAlr" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Node SSH (s)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Maximum seconds <code>node-manager.sh</code> waits for an SSH response when polling your managed AiMesh/AP node before marking it unreachable.</div></label><input type="number" id="drNodeTo" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Health Alert (%)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Usage percentage threshold used by <code>cc-health.sh</code> to flag RAM, <code>/jffs</code>, or USB storage warnings on the <strong>Scripts &amp; Health</strong> tab.</div></label><input type="number" id="drHltWarn" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
          <div><label style="display:block;font-weight:700;margin-bottom:4px;">WoL Poll Options (s)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Comma-separated polling choices (e.g. <code>3,5,10,15,30,0</code> or <code>2.5,4.5</code>; <code>0</code> = On Tab Open Only).</div></label><input type="text" id="drWolPollOpts" class="wol-field" placeholder="3,5,10,15,30,0" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Alert Check Options (min)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Comma-separated alert check intervals in minutes (e.g. <code>15,30,60,360</code>).</div></label><input type="text" id="drEmChkOpts" class="wol-field" placeholder="15,30,60,360" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Default Max Temp (&deg;C)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Default CPU thermal alert threshold used by <code>cc-email.sh</code>.</div></label><input type="number" id="drEmDefTemp" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Default Max RAM/Disk (%)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Default memory &amp; storage alert threshold used by <code>cc-email.sh</code>.</div></label><input type="number" id="drEmDefDisk" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
      <div><label style="display:block;font-weight:700;margin-bottom:4px;">Default Cooldown (min)<div style="font-weight:400;font-size:11.5px;color:var(--cc-subtext);margin-top:2px;">Default cooldown minutes between repeated critical alerts.</div></label><input type="number" id="drEmDefCd" class="wol-field" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:9px 12px;border-radius:6px;margin-top:4px;"></div>
    </div>
  </div>
</div>
</div>
</div>
<!--DEVONLY_END-->
    <div id="tabDevices" style="display:none;">
  <div class="cc-controls">
    <button type="button" class="cc-btn filter-btn active" onclick="setFilter('ALL', this);">All (<span id="cntAll">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('IOT', this);">IoT (<span id="cntIoT">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('REG', this);">Non IoT (<span id="cntReg">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('WEAK', this);">Weak / Unauth (<span id="cntWeak">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('WIRED', this);"><svg viewBox="0 0 16 16" width="12" height="12" style="vertical-align:-2px;margin-right:4px;fill:currentColor;"><path d="M2 2h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1h-3v2H5v-2H2a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1zm1 2v6h10V4H3zm2 1h1v2H5V5zm2.5 0h1v2h-1V5zM10 5h1v2h-1V5z"/></svg>Wired (<span id="cntWired">0</span>)</button>
    <button type="button" class="cc-btn filter-btn" onclick="setFilter('BLOCKED', this);">Blocked (<span id="cntBlk">0</span>)</button>
    </div>
  <div class="band-bar">
    <div id="wiredSpeedBar" style="display:flex;padding-left:8px;align-items:center;flex-wrap:wrap;gap:6px;margin-bottom:6px;width:100%;">
      <span style="color:#c9d1d9;font-size:12.5px;font-weight:bold;min-width:142px;">Wired Link Speeds:</span>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('10M', this)">10 Mbps</button>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('100M', this)">100 Mbps</button>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('1G', this)">1 Gbps</button>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('2.5G', this)">2.5 Gbps</button>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('5G', this)">5 Gbps</button>
      <button type="button" class="cc-btn band-btn speed-btn" onclick="toggleSpeed('10G', this)">10 Gbps</button>
    </div>
        <div class="band-bar" id="priBandRow">
            <span id="priBandLbl" style="color:#c9d1d9;font-size:12.5px;font-weight:bold;min-width:142px;">Primary Bands:</span>
        </div>
        <div class="band-bar" id="secBandRow" style="display:none;margin-bottom:10px;">
            <span id="secBandLbl" style="color:#c9d1d9;font-size:12.5px;font-weight:bold;min-width:142px;">Secondary Bands:</span>
        </div>
    <input type="text" id="searchBox" class="cc-search" placeholder="Search name, IP, MAC, SSID, label..." onkeyup="renderTable();" onkeydown="if(event.keyCode===13){event.preventDefault();return false;}" />
  </div>
  <div id="diagDrawer" class="cc-drawer" style="display:none;">
    <div class="cc-drawer-top">
      <div class="cc-drawer-title" id="diagTitle">Selected Device</div>
    </div>
    <div id="diagOutput" class="cc-console" style="margin-bottom:10px;">Tap a diagnostic button below...</div>
    <div class="cc-diag-btns">
      <button type="button" id="btnKickWifi" class="cc-btn" onclick="runDiag('kick');">Kick / Re-Auth Wi-Fi</button>
      <button type="button" id="btnRfWifi" class="cc-btn" onclick="runDiag('rf');">RF Signal &amp; Noise</button>
      <select id="selWiredSpeed" class="cc-btn" style="display:none;cursor:pointer;background:var(--cc-input);color:var(--cc-text);color-scheme:dark;" onchange="setWiredSpeed(this.value)"><option value="">Link Speed...</option><option value="AUTO">Auto-Detect</option><option value="10">10 Mbps</option><option value="100">100 Mbps</option><option value="1000">1 Gbps</option><option value="2500">2.5 Gbps</option><option value="5000">5 Gbps</option><option value="10000">10 Gbps</option></select>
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
                  <option value="Smart Light">Smart Light</option>
                  <option value="Smart Plug">Smart Plug</option>
                  <option value="HVAC">HVAC</option>
                  <option value="Smart Speaker">Smart Speaker</option>
                  <option value="Smart Appliance">Smart Appliance</option>
                  <option value="Robot Vacuum">Robot Vacuum</option>
                  <option value="Smart Watch">Smart Watch</option>
                  <option value="Vehicle / EV">Vehicle / EV</option>
                    <option value="NAS / Server">NAS / Server</option>
                    <option value="Printer / Scanner">Printer / Scanner</option>
                    <option value="Network Gear">Network Gear</option>
                  <option value="General Device">General Device</option>
</optgroup>
                </select>
                <span id="customTagWrap" style="display:none;align-items:center;gap:6px;"><input type="text" id="customTagInput" placeholder="Enter custom label..." maxlength="24" style="background:var(--cc-input);color:var(--cc-text);border:1px solid #56656c;border-radius:999px;padding:4px 12px;font-size:11px;width:155px;outline:none;" onkeydown="if(event.key==='Enter'){event.preventDefault();applyCustomTag();}"><button type="button" class="cc-btn" style="border-radius:999px;padding:4px 12px;font-size:11px;" onclick="applyCustomTag();">Save</button></span>
</div>
    </div>
  </div>
  <div class="cc-table-box">
    <table class="cc-table">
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
<div id="ccNtpConfirmModal" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.68);z-index:9999;align-items:center;justify-content:center;padding:16px;">
  <div style="background:#1c2430;border:1px solid #38bdf8;border-radius:10px;max-width:460px;width:100%;padding:18px 20px;box-shadow:0 12px 32px rgba(0,0,0,0.65);color:#e6edf3;">
    <div style="margin-bottom:10px;padding-bottom:8px;border-bottom:1px solid rgba(255,255,255,0.1);">
      <strong id="ccNtpModalTitle" style="font-size:16px;color:#ffffff;">Confirm NTP Relay Action</strong>
    </div>
    <div id="ccNtpModalBody" style="font-size:14px;line-height:1.55;color:#c9d1d9;margin-bottom:16px;"></div>
    <div style="display:flex;justify-content:flex-end;gap:10px;">
      <button type="button" class="filter-btn" onclick="closeNtpModal();">Cancel</button>
      <button type="button" id="ccNtpModalConfirmBtn" class="cc-btn" style="padding:6px 16px;font-size:13px;" onclick="confirmNtpToggle();">Confirm</button>
    </div>
  </div>
</div>
<div id="footer"></div>
<script id="ccUiPluginsIsolated" src="/user/cc-ui_plugins.js?v=148"></script>
<script id="ccModulesIsolated" src="/user/cc-modules.js?v=385"></script>
</body>
</html>
