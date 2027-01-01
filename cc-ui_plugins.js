(function() {
  function el(t, a, h) {
    var e = document.createElement(t);
    if (a) for (var k in a) { if (k === 'style') e.style.cssText = a[k]; else if (k === 'className') e.className = a[k]; else e.setAttribute(k, a[k]); }
    if (h != null) e.innerHTML = h;
    return e;
  }
  window.CC_COL = { sw:1, sr:10, rw:-67, rr:-73, nw:24, nr:15, cw:78, cr:90, dw:65, dr:78, pw:70, pr:85, vw:92, vr:96 };
  window._ccFlapMap = {}; window._ccOffList = [];
  window.loadStabilityData = function() {
    fetch('/user/cc_stability.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j){ if (j && j.flaps) window._ccFlapMap = j.flaps; }).catch(function(){});
    fetch('/user/cc_historic_devices.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j){
      if (!j || !Array.isArray(j.known)) return;
      window._ccOffList = j.known.filter(function(k){ return k.status === 'OFFLINE' && !k.hidden && !k.auto_hide; });
      var ob = document.getElementById('btnFilterOffline'); if (ob) ob.classList.toggle('active', activeFilter === 'OFFLINE');
      var co = document.getElementById('cntOff'); if (co) co.innerText = window._ccOffList.length;
    }).catch(function(){});
  };
  function initDevicesStabilityPlugin() {
    var blkBtn = document.querySelector('#tabDevices button[onclick*="BLOCKED"]');
    if (!blkBtn || document.getElementById('btnFilterOffline')) return;
    document.head.appendChild(el('style', null, '#clientRows td:first-child strong{font-size:12.8px !important;} #tabDevices > .cc-controls{flex-wrap:nowrap !important;gap:4px !important;} #tabDevices > .cc-controls .filter-btn{padding:4.5px 9px !important;font-size:12px !important;} #clientRows td .cc-stab-line,#clientRows td .cc-stab-line span{font-size:12px !important;}'));
    var offBtn = el('button', {type:'button', id:'btnFilterOffline', className:'cc-btn filter-btn'}, 'Offline (<span id="cntOff">0</span>)');
    offBtn.onclick = function() { setFilter('OFFLINE', offBtn); };
    blkBtn.parentNode.insertBefore(offBtn, blkBtn.nextSibling);
    var s4 = document.querySelector('#devTh4 select');
    if (s4 && !s4.querySelector('option[value="flaps"]')) s4.appendChild(el('option', {value:'flaps'}, 'Flaps 24h'));
    window.loadStabilityData();
    var origDevVal = window.devVal;
    window.devVal = function(c, k) { if (k === 'flaps') return Number((window._ccFlapMap || {})[(c.mac || '').toUpperCase()] || 0); return origDevVal(c, k); };
    var origRender = window.renderTable;
    window.renderTable = function() {
      origRender();
      var C = window.CC_COL, fMap = window._ccFlapMap || {}, rows = document.querySelectorAll('#clientRows tr[id^="devRow_"]');
      var ob = document.getElementById('btnFilterOffline'); if (ob) ob.classList.toggle('active', activeFilter === 'OFFLINE');
      var co = document.getElementById('cntOff'); if (co) co.innerText = (window._ccOffList || []).length;
      for (var i = 0; i < rows.length; i++) {
        var idx = parseInt(rows[i].id.replace('devRow_', ''), 10), c = allClients[idx]; if (!c || c.band === 'Wired') continue;
        var fl = Number(fMap[(c.mac || '').toUpperCase()] || 0), td3 = rows[i].children[2]; if (!td3) continue;
        var sp = td3.querySelectorAll('span');
        if (sp[0] && c.rssi) sp[0].className = (c.rssi <= C.rr) ? 'rssi-bad' : ((c.rssi <= C.rw) ? 'rssi-warn' : 'rssi-good');
        if (sp[2]) sp[2].className = ((c.snr || 0) < C.nr) ? 'rssi-bad' : (((c.snr || 0) <= C.nw) ? 'rssi-warn' : 'rssi-good');
        if (!td3.querySelector('.cc-stab-line')) {
          var stHtml = fl >= C.sr ? ('<span style="color:#ff7b72;font-weight:700;">&#9888; ' + fl + ' drops / 24h</span>') : (fl >= C.sw ? ('<span style="color:#e3b341;font-weight:600;">' + fl + ' drop' + (fl > 1 ? 's' : '') + ' / 24h</span>') : '<span style="color:#3fb950;">Stability: Stable</span>');
          td3.appendChild(el('div', {className:'cc-stab-line', style:'font-size:12px !important;margin-top:2px;'}, stHtml));
        }
      }
      if (activeFilter === 'OFFLINE') {
        var q = ((document.getElementById('searchBox') || {}).value || '').toLowerCase(), list = (window._ccOffList || []).slice();
        if (devSort.key === 'flaps') list.sort(function(a, b){ var fa = Number(fMap[(a.mac||'').toUpperCase()]||0), fb = Number(fMap[(b.mac||'').toUpperCase()]||0); return (fa - fb) * (devSort.dir === 'asc' ? 1 : -1); });
        var tbody = document.getElementById('clientRows'), h = '';
        for (var j = 0; j < list.length; j++) {
          var d = list[j], hay = ((d.name||'') + ' ' + (d.ip||'') + ' ' + (d.mac||'')).toLowerCase(); if (q && hay.indexOf(q) === -1) continue;
          var fl2 = Number(fMap[(d.mac || '').toUpperCase()] || 0);
          var flCol = fl2 >= C.sr ? ('<span class="rssi-bad">&#9888; ' + fl2 + ' drops<br>/ 24h</span>') : (fl2 >= C.sw ? ('<span class="rssi-warn">' + fl2 + ' drop' + (fl2 > 1 ? 's' : '') + '<br>/ 24h</span>') : '<span class="rssi-good">0 drops<br>/ 24h</span>');
          var linkInfo = d.wifi ? 'Wi-Fi Client' : 'LAN / Cached', subInfo = d.rand ? 'Randomized MAC' : (d.ip && d.ip !== 'No IP' ? 'Reserved / Lease' : 'Historical Cache');
          h += '<tr><td><strong>' + escHtml(d.name || 'Unknown') + '</strong><br><span style="color:#c2ccd0;font-size:11px;">' + escHtml(d.ip || 'No IP') + '<br>' + escHtml(d.mac || '') + '</span></td>'
            + '<td><span class="badge" style="background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid #64748b;">OFFLINE</span><br><span style="color:#c2ccd0;font-size:11px;">Last Seen: ' + escHtml(d.last_seen || 'Unknown') + '</span></td>'
            + '<td><span style="color:#c2ccd0;font-weight:700;font-size:13px;">' + linkInfo + '</span><br><span style="color:#8b949e;font-size:11px;">' + subInfo + '</span></td>'
            + '<td style="text-align:right;white-space:nowrap;">' + flCol + '</td></tr>';
        }
        if (tbody) tbody.innerHTML = h || '<tr><td colspan="4" style="text-align:center;color:#c2ccd0;padding:16px;">No offline devices found.</td></tr>';
      }
    };
    var origLoad = window.loadData; window.loadData = function() { window.loadStabilityData(); origLoad(); };
  }
  function loadColCfg() {
    fetch('/user/cc_dev_rules.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
      if (!j) return;
      var m = { sw:j.stab_warn_min, sr:j.stab_red_min, rw:j.rssi_warn, rr:j.rssi_red, nw:j.snr_warn, nr:j.snr_red, cw:j.cpu_warn, cr:j.cpu_red, dw:j.rad_warn, dr:j.rad_red, pw:j.pct_warn, pr:j.pct_red, vw:j.nvr_warn, vr:j.nvr_red };
      for (var k in m) if (m[k] !== undefined && m[k] !== '') window.CC_COL[k] = Number(m[k]);
      for (var k2 in window.CC_COL) { var inp = document.getElementById('ccCol_' + k2); if (inp) inp.value = window.CC_COL[k2]; }
    }).catch(function(){});
  }
  window.saveCcColors = function(btn, reset) {
    var def = { sw:1, sr:10, rw:-67, rr:-73, nw:24, nr:15, cw:78, cr:90, dw:65, dr:78, pw:70, pr:85, vw:92, vr:96 };
    var keys = ['sw','sr','rw','rr','nw','nr','cw','cr','dw','dr','pw','pr','vw','vr'], vals = [];
    for (var i = 0; i < keys.length; i++) {
      var k = keys[i], el = document.getElementById('ccCol_' + k);
      var v = reset ? def[k] : (el && el.value !== '' ? Number(el.value) : def[k]);
      if (el) el.value = v; window.CC_COL[k] = v; vals.push(v);
    }
    var orig = btn ? btn.innerText : '';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = 'Saving...'; }
    sendNodeCmd('save_dev_colors|' + vals.join('|'), function() {
      setTimeout(function() {
        if (btn) { btn.disabled = false; btn.innerText = 'Saved!'; setTimeout(function(){ if (btn) btn.innerText = orig; }, 2200); }
        if (typeof renderTable === 'function') renderTable();
        if (typeof loadHealth === 'function') loadHealth();
      }, 900);
    });
  };
  function mkPair(lbl, sub, kW, kR) {
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;padding:6px 8px;border-radius:6px;font-size:12px;';
    return '<div style="background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:7px;padding:9px 11px;">'
      + '<div style="font-weight:700;font-size:12.5px;color:#fff;">' + lbl + '</div>'
      + '<div style="font-size:11px;color:var(--cc-subtext);margin:2px 0 7px;">' + sub + '</div>'
      + '<div style="display:grid;grid-template-columns:1fr 1fr;gap:7px;">'
      + '<div><span style="display:block;font-size:11px;color:#e3b341;font-weight:700;margin-bottom:2px;">Amber (&ge;)</span><input type="number" id="ccCol_' + kW + '" style="' + iS + '"></div>'
      + '<div><span style="display:block;font-size:11px;color:#ff7b72;font-weight:700;margin-bottom:2px;">Red (&ge;)</span><input type="number" id="ccCol_' + kR + '" style="' + iS + '"></div></div></div>';
  }
  function setupDevColorCards() {
    var devTab = document.getElementById('tabDev');
    if (!devTab || document.getElementById('devColNetCard')) return;
    var hdrs = devTab.querySelectorAll('strong');
    for (var i = 0; i < hdrs.length; i++) {
      if (hdrs[i].innerText.indexOf('Auto-Detection & Core Tuning Rules') !== -1) {
        var box = hdrs[i].closest('div[style*="border-radius:8px"]'), topRow = box && box.firstElementChild;
        if (box && topRow && !topRow.getAttribute('data-cc-sec')) {
          topRow.setAttribute('data-cc-sec', 'dev_core'); topRow.setAttribute('data-mb', '12px'); topRow.style.cursor = 'pointer';
          topRow.onclick = function(ev) { toggleCcSec('dev_core', ev); };
          var bRow = topRow.querySelector('div[style*="display:flex"]');
          topRow.style.flexDirection = 'column'; topRow.style.alignItems = 'stretch'; topRow.style.gap = '6px';
          var tLine = el('div', {style:'display:flex;justify-content:space-between;align-items:center;width:100%;'});
          tLine.appendChild(topRow.firstElementChild);
          tLine.appendChild(el('span', {className:'cc-sec-hint', style:'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;'}, '▼ Collapse'));
          topRow.insertBefore(tLine, topRow.firstChild);
          if (bRow) { bRow.style.justifyContent = 'flex-end'; bRow.style.marginTop = '2px'; }
        }
      }
    }
    var btnsHtml = '<div style="display:flex;gap:8px;align-items:center;justify-content:flex-end;margin-top:4px;" onclick="event.stopPropagation();"><button type="button" class="cc-btn" onclick="saveCcColors(this,true)">Reset Defaults</button><button type="button" class="cc-btn" style="background:#238636;" onclick="saveCcColors(this,false)">Save &amp; Apply</button></div>';
    var c1 = el('div', {id:'devColNetCard', style:'background:var(--cc-card);border:1px solid #566368;border-top:3px solid #38bdf8;border-radius:8px;padding:14px;margin-bottom:12px;'});
    c1.innerHTML = '<div data-cc-sec="dev_col_net" data-mb="12px" onclick="toggleCcSec(\'dev_col_net\',event)" style="cursor:pointer;margin-bottom:12px;">'
      + '<div style="display:flex;justify-content:space-between;align-items:center;"><strong style="color:var(--cc-text);font-size:14.5px;">Color Thresholds: Wi-Fi &amp; Stability</strong><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;">▼ Collapse</span></div>'
      + '<div style="font-size:12px;color:var(--cc-subtext);margin-top:2px;">Controls Green / Amber / Red highlights on <strong>Wi-Fi &amp; LAN Devices</strong> (<code>command-center.asp</code> &amp; <code>cc-stability.sh</code>).</div>' + btnsHtml + '</div>'
      + '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;">'
      + mkPair('Wi-Fi Stability (24h Drops)', 'Green below Amber; turns Red at Red count', 'sw', 'sr')
      + mkPair('Wi-Fi Signal RSSI (dBm)', 'More negative = weaker (e.g. Amber -67, Red -73)', 'rw', 'rr')
      + mkPair('Wi-Fi Signal SNR (dB)', 'Lower SNR = noisier (e.g. Amber &le;24, Red &lt;15)', 'nw', 'nr') + '</div>';
    var c2 = el('div', {id:'devColHltCard', style:'background:var(--cc-card);border:1px solid #566368;border-top:3px solid #2dd4bf;border-radius:8px;padding:14px;margin-bottom:12px;'});
    c2.innerHTML = '<div data-cc-sec="dev_col_hlt" data-mb="12px" onclick="toggleCcSec(\'dev_col_hlt\',event)" style="cursor:pointer;margin-bottom:12px;">'
      + '<div style="display:flex;justify-content:space-between;align-items:center;"><strong style="color:var(--cc-text);font-size:14.5px;">Color Thresholds: Hardware, Thermals &amp; Storage</strong><span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;">▼ Collapse</span></div>'
      + '<div style="font-size:12px;color:var(--cc-subtext);margin-top:2px;">Controls Green / Amber / Red pills &amp; bars on <strong>Health</strong> tab &amp; <strong>HTML Emails</strong> (<code>cc-health.sh</code> &amp; <code>cc-email.sh</code>).</div>' + btnsHtml + '</div>'
      + '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;">'
      + mkPair('CPU Temperature (&deg;C)', 'Thermal chip color on Router &amp; Node cards', 'cw', 'cr')
      + mkPair('Wi-Fi Radio Temp (&deg;C)', '2.4 / 5 / 6E radio chip colors on Health cards', 'dw', 'dr')
      + mkPair('RAM / JFFS / USB Usage (%)', 'Utilization bar colors on Health &amp; HTML Email', 'pw', 'pr')
      + mkPair('NVRAM Flash Usage (%)', 'NVRAM bar color on Router &amp; Node Health cards', 'vw', 'vr') + '</div>';
    devTab.appendChild(c1); devTab.appendChild(c2);
    window.buildMeterRow = function(lbl, valStr) {
      var pct = 0, m = String(valStr || '').match(/(\d+(?:\.\d+)?)\s*%/); if (m) pct = Math.min(100, Math.max(0, parseFloat(m[1])));
      var C = window.CC_COL, isNvr = /^NVRAM/i.test(lbl), wLim = isNvr ? C.vw : C.pw, rLim = isNvr ? C.vr : C.pr;
      var barCol = (pct >= rLim) ? '#f85149' : ((pct >= wLim) ? '#e3b341' : '#3fb950');
      return '<div style="margin-top:8px;"><div style="display:flex;justify-content:space-between;align-items:baseline;font-size:12.5px;margin-bottom:4px;"><span style="font-weight:700;color:#ffffff;letter-spacing:0.2px;">' + lbl + '</span><span style="color:var(--cc-subtext);font-size:12px;font-family:Consolas,monospace;">' + escHtml(String(valStr || 'N/A')) + '</span></div><div style="height:6px;width:100%;background:rgba(0,0,0,0.38);border:1px solid rgba(255,255,255,0.07);border-radius:999px;overflow:hidden;"><div style="height:100%;width:' + pct + '%;background:linear-gradient(90deg,' + barCol + 'cc,' + barCol + ');border-radius:999px;transition:width 0.35s ease;"></div></div></div>';
    };
    window.buildTempPills = function(tStr) {
      if (!tStr) return '';
      var parts = String(tStr).split('|'), chips = '', C = window.CC_COL;
      for (var i = 0; i < parts.length; i++) {
        var seg = parts[i].trim(); if (!seg) continue;
        var tm = seg.match(/(\d+)\s*°C/), deg = tm ? parseInt(tm[1], 10) : 0, isCpu = /^CPU/i.test(seg);
        var col = '#3fb950', bg = 'rgba(63,185,80,0.12)', bd = 'rgba(63,185,80,0.35)';
        if ((isCpu && deg >= C.cr) || (!isCpu && deg >= C.dr)) { col = '#ff7b72'; bg = 'rgba(248,81,73,0.16)'; bd = 'rgba(248,81,73,0.45)'; }
        else if ((isCpu && deg >= C.cw) || (!isCpu && deg >= C.dw)) { col = '#f0a85c'; bg = 'rgba(227,179,65,0.14)'; bd = 'rgba(227,179,65,0.38)'; }
        chips += '<span style="display:inline-flex;align-items:center;padding:2px 8px;border-radius:6px;font-size:11.5px;font-weight:600;background:' + bg + ';color:' + col + ';border:1px solid ' + bd + ';">' + escHtml(seg) + '</span>';
      }
      return '<div style="margin-top:10px;"><div style="font-size:12px;font-weight:700;color:#ffffff;margin-bottom:5px;">Thermals</div><div style="display:flex;flex-wrap:wrap;gap:5px;">' + chips + '</div></div>';
    };
    loadColCfg();
  }
  function setupSettingsCollapsible() {
    var tab = document.getElementById('tabSettings');
    if (!tab || tab.getAttribute('data-set-col')) return;
    tab.setAttribute('data-set-col', '1');
    var map = [
      ['Managed Nodes & Access Points', 'set_nodes'],
      ['Saved Custom Device Labels', 'set_tags'],
      ['Themes', 'set_theme'],
      ['Offline & Historical Device Cleanup', 'set_hist']
    ];
    for (var i = 0; i < tab.children.length; i++) {
      var card = tab.children[i];
      if (!card || card.tagName !== 'DIV') continue;
      if (card.querySelector('button[onclick*="uninstallCcMerlin"]')) continue;
      if (card.querySelector('#btnSetNtpMod')) continue;
      var st = card.querySelector('strong'), key = '';
      if (!st) continue;
      var txt = (st.textContent || '').trim();
      for (var m = 0; m < map.length; m++) {
        if (txt === map[m][0]) { key = map[m][1]; break; }
      }
      if (!key) continue;
      var hs = 'cursor:pointer;user-select:none;display:flex;'
        + 'justify-content:space-between;align-items:center;gap:8px;margin-bottom:10px;';
      var hdr = el('div', {'data-cc-sec':key, 'data-mb':'10px', style:hs});
      hdr.onclick = (function(k) {
        return function(ev) { if (typeof toggleCcSec === 'function') toggleCcSec(k, ev); };
      })(key);
      var oldP = st.parentNode;
      hdr.appendChild(st);
      var hintS = 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;flex-shrink:0;';
      hdr.appendChild(el('span', {className:'cc-sec-hint', style:hintS}, '\u25BC Collapse'));
      if (oldP && oldP !== card && oldP.children.length === 0) {
        if (!(oldP.textContent || '').trim()) oldP.parentNode.removeChild(oldP);
      }
      var body = el('div', {className:'cc-set-body'});
      while (card.firstChild) body.appendChild(card.firstChild);
      if (body.firstElementChild && body.firstElementChild.style) {
        if (body.firstElementChild.style.marginTop) body.firstElementChild.style.marginTop = '0px';
      }
      if (key === 'set_hist') {
        var sub = body.querySelector('div[style*="margin-top"]');
        if (sub) sub.style.marginTop = '0px';
      }
      card.appendChild(hdr);
      card.appendChild(body);
      var open = false;
      var sv = null;
      try { sv = localStorage.getItem("cc_sec2_" + key); } catch (e) {}
      if (sv === "1") open = true;
      hdr.setAttribute('data-open', open ? '1' : '0');
      if (!open && typeof applyCcSecState === 'function') applyCcSecState(hdr, false);
    }
    if (typeof window.initCcSections === "function" && !window._ccSetInitW) {
      window._ccSetInitW = true;
      var oInit = window.initCcSections;
      window.initCcSections = function() {
        oInit();
        var sh = document.querySelectorAll("#tabSettings [data-cc-sec]");
        for (var j = 0; j < sh.length; j++) {
          var h = sh[j], k = h.getAttribute("data-cc-sec"), sv = null;
          try { sv = localStorage.getItem("cc_sec2_" + k); } catch (e) {}
          var op = (sv === "1");
          h.setAttribute("data-open", op ? "1" : "0");
          if (typeof applyCcSecState === "function") applyCcSecState(h, op);
        }
      };
    }
  }
  function bootUiPlugins() {
    var fns = [["stab", initDevicesStabilityPlugin],
      ["devcol", setupDevColorCards],
      ["setcol", setupSettingsCollapsible]];
    for (var i = 0; i < fns.length; i++) {
      try { fns[i][1](); }
      catch (e) { if (window.console) console.error(fns[i][0], e); }
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', bootUiPlugins);
  else bootUiPlugins();
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  window.dlCcSettingsBak = function(btn) {
    if (btn) { lockBtnW(btn); btn.disabled = true; btn.textContent = 'Packing...'; }
    fetch('/user/cc_cfg_bak.js?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.text():'';}).catch(function(){return '';}).then(function(prev) {
      pokeRouter('cc_d_cfgbak');
      var tr = 0, tm = setInterval(function() {
        tr++; fetch('/user/cc_cfg_bak.js?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.text():'';}).then(function(txt) {
          if ((txt && txt.length > 40 && txt !== prev) || tr >= 22) {
            clearInterval(tm); if (btn) { btn.disabled = false; btn.textContent = 'Download Settings Backup (.tar.gz)'; }
            if (txt && txt.length > 40 && txt !== prev) {
              var raw = atob(txt.trim()), arr = new Uint8Array(raw.length);
              for (var i = 0; i < raw.length; i++) arr[i] = raw.charCodeAt(i);
              var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([arr], {type:'application/gzip'}));
              a.download = 'ccMerlin-settings-backup-' + ccExportStamp() + '.tar.gz'; a.click();
              pokeRouter('cc_d_clearcfgbak');
            }
          }
        }).catch(function(){});
      }, 600);
    });
  };
  window.restoreCcSettingsBak = function(inp) {
    var f = inp && inp.files && inp.files[0]; if (!f) return;
    if (!confirm('Restore ccMerlin settings from "' + f.name + '"?\nThis will overwrite current configs, profiles, and device settings.\n\nNote: SSH private keys are excluded from backups for security. Re-pair any AiMesh / AP nodes via CLI (ccmerlin / rcc) before or after restoring.')) { inp.value = ''; return; }
    var ov = document.getElementById('ccRestoreModal');
    if (!ov) {
      ov = el('div', {id:'ccRestoreModal', style:'position:fixed;inset:0;background:rgba(0,0,0,0.78);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;'});
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:420px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.75);color:#e6edf3;text-align:center;"><div style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;">Restoring ccMerlin Settings</div><div id="ccRstMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;">Preparing backup archive...</div><div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;"><div id="ccRstMdlBar" style="height:100%;width:5%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.2s;"></div></div><div style="font-size:11.5px;color:#94a3b8;margin-top:10px;">Please wait &mdash; do not close or refresh this page.</div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    var mTxt = document.getElementById('ccRstMdlTxt'), mBar = document.getElementById('ccRstMdlBar');
    var rd = new FileReader();
    rd.onload = function() {
      var u8 = new Uint8Array(rd.result), hex = '';
      for (var i = 0; i < u8.length; i++) hex += ('0' + u8[i].toString(16)).slice(-2);
      var rid = 'b' + (Date.now() % 10000), chks = [];
      for (var j = 0; j < hex.length; j += 96) chks.push(hex.slice(j, j + 96));
      (function snd(idx) {
        if (idx < chks.length) {
          var pct = Math.min(82, Math.round(((idx + 1) / chks.length) * 80));
          if (mTxt) mTxt.textContent = 'Uploading archive (' + (idx + 1) + ' / ' + chks.length + ')...';
          if (mBar) mBar.style.width = pct + '%';
          pokeRouter('start_cc_h_chunk_' + rid + '_' + idx + '_' + chks[idx]).finally(function(){ setTimeout(function(){ snd(idx + 1); }, 12); });
        } else {
          if (mTxt) mTxt.textContent = 'Applying settings & re-mounting modules...';
          if (mBar) mBar.style.width = '90%';
          setTimeout(function() {
            pokeRouter('start_cc_h_cfgrest_' + rid + '_' + chks.length);
            var tr = 0, tm = setInterval(function() {
              tr++; fetch('/user/cc_script_io.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(res) {
                if ((res && res.req === rid) || tr >= 30) {
                  clearInterval(tm); inp.value = '';
                  if (mBar) mBar.style.width = '100%';
                  if (mTxt) { mTxt.style.color = (res && res.ok) ? '#3fb950' : '#ff7b72'; mTxt.textContent = (res && res.msg) || 'Restore timed out.'; }
                  if (res && res.ok) setTimeout(function(){ location.reload(); }, 1600);
                  else setTimeout(function(){ ov.style.display = 'none'; }, 2500);
                }
              }).catch(function(){});
            }, 500);
          }, 250);
        }
      })(0);
    };
    rd.readAsArrayBuffer(f);
  };
  function mountCfgBakCard() {
    var tab = document.getElementById('tabSettings'); if (!tab || document.getElementById('ccCfgBakCard')) return;
    var uCard = tab.lastElementChild;
    var card = el('div', {id:'ccCfgBakCard', style:'background:var(--cc-card);border:1px solid #566368;border-radius:8px;padding:12px;margin-top:12px;'});
    var top = el('div', {style:'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;'});
    var lft = el('div', {style:'flex:1 1 260px;'});
    lft.appendChild(el('strong', {style:'color:var(--cc-text);font-size:15px;'}, 'Backup & Restore ccMerlin Settings'));
    lft.appendChild(el('div', {style:'font-size:13px;color:var(--cc-subtext);margin-top:4px;line-height:1.45;'}, 'Export or restore all ccMerlin configs, Pushover/Portal profiles, device labels, and WoL targets (.tar.gz). Keep backups private — contains your Pushover tokens & portal logins.'));
    var rgt = el('div', {style:'display:flex;gap:8px;flex-wrap:wrap;align-items:center;'});
    var bDl = el('button', {type:'button', className:'cc-btn refresh', style:'padding:5px 13px;font-size:12.5px;'}, 'Download Settings Backup (.tar.gz)');
    bDl.onclick = function(){ window.dlCcSettingsBak(bDl); };
    var lbRs = el('label', {className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;cursor:pointer;margin:0;'}, 'Restore Backup (.tar.gz)');
    var fIn = el('input', {type:'file', accept:'.gz,.tar.gz', style:'display:none;'});
    fIn.onchange = function(){ window.restoreCcSettingsBak(fIn); };
    lbRs.appendChild(fIn); rgt.appendChild(bDl); rgt.appendChild(lbRs);
    top.appendChild(lft); top.appendChild(rgt); card.appendChild(top);
    card.appendChild(el('div', {id:'ccCfgBakMsg', style:'font-size:12.5px;font-weight:600;margin-top:6px;'}));
    if (uCard) tab.insertBefore(card, uCard); else tab.appendChild(card);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', mountCfgBakCard);
  else mountCfgBakCard();
})();
(function(){
  if (window._ccOfflineDurationPlugin) return;
  window._ccOfflineDurationPlugin = true;
  window._ccResMacSet = window._ccResMacSet || {};
  function refreshReservedSet() {
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){
        if (!j || !Array.isArray(j.nvram_clients)) return;
        var m = {};
        j.nvram_clients.forEach(function(c){
          if (c.mac && c.ip) m[String(c.mac).toUpperCase()] = true;
        });
        window._ccResMacSet = m;
        if (typeof activeFilter !== 'undefined' && activeFilter === 'OFFLINE' && typeof renderTable === 'function') renderTable();
      }).catch(function(){});
  }
  function parseOffTs(ls) {
    if (!ls || ls === 'Unknown' || ls === 'Active Now' || ls.indexOf('Unknown') === 0) return 0;
    var ds = String(ls).replace(/^([A-Za-z]+\s+\d+)\s+(\d+:\d+),\s*(\d+)$/, '$1, $3 $2');
    var t = Date.parse(ds);
    return isNaN(t) ? 0 : t;
  }
  function fmtLastSeen12(ls, ts) {
    if (!ts || ts <= 0) return ls || 'Unknown';
    var d = new Date(ts);
    if (isNaN(d.getTime())) return ls || 'Unknown';
    var mos = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    var h = d.getHours(), m = d.getMinutes();
    var ap = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12; if (h12 === 0) h12 = 12;
    return mos[d.getMonth()] + ' ' + d.getDate() + ', ' + d.getFullYear() + ' ' + h12 + ':' + (m < 10 ? '0' : '') + m + ' ' + ap;
  }
  function fmtOffDur(ts) {
    if (!ts || ts <= 0) return 'Offline';
    var ms = Date.now() - ts;
    if (isNaN(ms) || ms <= 0) return 'Offline';
    var mins = Math.floor(ms / 60000), hrs = Math.floor(mins / 60), days = Math.floor(hrs / 24);
    if (days > 0) return days + 'd ' + (hrs % 24) + 'h';
    if (hrs > 0) return hrs + 'h ' + (mins % 60) + 'm';
    return Math.max(1, mins) + 'm';
  }
  function wireOfflineEnhance() {
    if (typeof window.renderTable !== 'function' || window.renderTable._ccOffWrapped) return;
    refreshReservedSet();
    var origRender = window.renderTable;
    var wrapped = function() {
      var isOff = (typeof activeFilter !== 'undefined' && activeFilter === 'OFFLINE');
      var th4 = document.getElementById('devTh4');
      var th4Sel = th4 ? th4.querySelector('select') : null;
      var th4Lbl = (th4 && th4.parentNode) ? th4.parentNode.querySelector('.cc-th-lbl') : null;
      if (th4Sel && !isOff && th4Sel.dataset.mode === 'off' && th4Sel.dataset.origOpts) {
        th4Sel.dataset.mode = 'std';
        th4Sel.innerHTML = th4Sel.dataset.origOpts;
        devSort = {col:3, key:'rssi', dir:'desc'};
        th4Sel.value = 'fail';
        if (th4Lbl) th4Lbl.textContent = 'Fails';
      }
      origRender();
      if (th4Sel) {
        if (isOff) {
          if (!th4Sel.dataset.origOpts) th4Sel.dataset.origOpts = th4Sel.innerHTML;
          if (th4Sel.dataset.mode !== 'off') {
            th4Sel.dataset.mode = 'off';
            th4Sel.innerHTML = '<option value="offtime">Offline Time</option><option value="flaps">24h Disconnects</option>';
            devSort = {col:4, key:'offtime', dir:'desc'};
          }
          th4Sel.value = (devSort.key === 'flaps') ? 'flaps' : 'offtime';
          if (typeof syncSortUI === 'function') syncSortUI('dev', 4, devSort);
        } else {
          if (typeof syncSortUI === 'function') syncSortUI('dev', 4, devSort);
          if (devSort.col !== 4) th4Sel.value = 'fail';
        }
      }
      if (th4Lbl) th4Lbl.textContent = isOff ? 'Offline / 24h' : 'Fails';
      if (!isOff) return;
      var C = window.CC_COL || {sr:10}, fMap = window._ccFlapMap || {}, rMap = window._ccResMacSet || {};
      var q = ((document.getElementById('searchBox') || {}).value || '').toLowerCase();
      var list = (window._ccOffList || []).slice();
      var dirMul = (devSort && devSort.dir === 'asc') ? 1 : -1;
      var modeKey = (devSort && devSort.key === 'flaps') ? 'flaps' : 'offtime';
      if (modeKey === 'flaps') {
        list.sort(function(a, b) {
          var fa = Number(fMap[(a.mac || '').toUpperCase()] || 0);
          var fb = Number(fMap[(b.mac || '').toUpperCase()] || 0);
          return (fa - fb) * dirMul;
        });
      } else {
        list.sort(function(a, b) {
          var ta = parseOffTs(a.last_seen), tb = parseOffTs(b.last_seen);
          var da = ta ? (Date.now() - ta) : 0, db = tb ? (Date.now() - tb) : 0;
          return (da - db) * dirMul;
        });
      }
      var tbody = document.getElementById('clientRows'), h = '';
      for (var j = 0; j < list.length; j++) {
        var d = list[j];
        var hay = ((d.name || '') + ' ' + (d.ip || '') + ' ' + (d.mac || '')).toLowerCase();
        if (q && hay.indexOf(q) === -1) continue;
        var uMac = (d.mac || '').toUpperCase();
        var fl2 = Number(fMap[uMac] || 0);
        var offTs = parseOffTs(d.last_seen);
        var durTxt = fmtOffDur(offTs);
        var ls12 = fmtLastSeen12(d.last_seen, offTs);
        var discShort = fl2 + 'x / 24h';
        var flCol = '';
        if (modeKey === 'flaps') {
          var topC = (fl2 >= C.sr) ? '#ff7b72' : '#79c0ff';
          flCol = '<span style="color:' + topC + ';font-weight:700;font-size:13px !important;">' + (fl2 >= C.sr ? '&#9888; ' : '') + discShort + '</span><br><span style="color:#c2ccd0;font-size:11.5px !important;">' + durTxt + '</span>';
        } else {
          var subDisc = (fl2 >= C.sr)
            ? ('<span style="color:#ff7b72;font-weight:700;font-size:11.5px !important;">&#9888; ' + discShort + '</span>')
            : ('<span style="color:#c2ccd0;font-size:11.5px !important;">' + discShort + '</span>');
          flCol = '<span style="color:#79c0ff;font-weight:700;font-size:13px !important;">' + durTxt + '</span><br>' + subDisc;
        }
        var linkInfo = d.wifi ? 'Wi-Fi Client' : 'LAN / Cached';
        var subInfo = d.rand ? 'Randomized MAC' : (rMap[uMac] ? 'DHCP Reserved' : (d.ip && d.ip !== 'No IP' ? 'DHCP Lease' : 'Historical Cache'));
        h += '<tr><td><strong>' + escHtml(d.name || 'Unknown') + '</strong><br><span style="color:#c2ccd0;font-size:11px;">' + escHtml(d.ip || 'No IP') + '<br>' + escHtml(d.mac || '') + '</span></td>'
          + '<td><span class="badge" style="background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid #64748b;">OFFLINE</span><br><span style="color:#c2ccd0;font-size:11px;">Last Seen: ' + escHtml(ls12) + '</span></td>'
          + '<td><span style="color:#c2ccd0;font-weight:700;font-size:13px;">' + linkInfo + '</span><br><span style="color:#8b949e;font-size:11px;">' + subInfo + '</span></td>'
          + '<td style="text-align:right;white-space:nowrap;">' + flCol + '</td></tr>';
      }
      if (tbody) tbody.innerHTML = h || '<tr><td colspan="4" style="text-align:center;color:#c2ccd0;padding:16px;">No offline devices found.</td></tr>';
    };
    wrapped._ccOffWrapped = true;
    window.renderTable = wrapped;
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function(){ setTimeout(wireOfflineEnhance, 50); });
  else setTimeout(wireOfflineEnhance, 50);
})();
(function(){
  var _oLhFlash = window.loadHealth;
  window.loadHealth = function() {
    if (window._ccRescanning && typeof currentEditPath !== 'undefined' && currentEditPath && document.getElementById('inlineScriptTr')) {
      window._ccDeferredHealth = true;
      return;
    }
    if (_oLhFlash) _oLhFlash();
  };
  var _oRescan = window.rescanScriptsNow;
  window.rescanScriptsNow = function(btn) {
    window._ccRescanning = true;
    window._ccDeferredHealth = false;
    if (_oRescan) _oRescan(btn);
    setTimeout(function() {
      window._ccRescanning = false;
      if (window._ccDeferredHealth && (!currentEditPath || !document.getElementById('inlineScriptTr'))) {
        window._ccDeferredHealth = false;
        if (typeof loadHealth === 'function') loadHealth();
      }
    }, 10500);
  };
  var _oClsEd = window.closeScriptEditor;
  window.closeScriptEditor = function() {
    if (_oClsEd) _oClsEd();
    if (window._ccDeferredHealth) {
      window._ccDeferredHealth = false;
      setTimeout(function(){ if (typeof loadHealth === 'function') loadHealth(); }, 60);
    }
  };
})();
(function(){
  var st = document.createElement('style');
  st.textContent = '#tabScripts .cc-sort-dir{width:24px !important;min-width:24px !important;max-width:24px !important;height:23px !important;padding:0 !important;line-height:1 !important;flex-shrink:0 !important;}'
    + '#tabScripts .cc-act-pill[data-locked="1"]{opacity:0.42 !important;filter:grayscale(0.5) !important;pointer-events:none !important;cursor:not-allowed !important;}';
  document.head.appendChild(st);

  function setScriptsLocked(busy) {
    var root = document.getElementById('tabScripts');
    if (!root) return;
    if (typeof window.ccLockScope === 'function') window.ccLockScope(root, !!busy);
    root.querySelectorAll('.cc-act-pill').forEach(function(p) {
      if (busy) p.setAttribute('data-locked', '1');
      else p.removeAttribute('data-locked');
    });
    root.querySelectorAll('tr[id^="scrRow_"], tr[id^="cfgRow_"], tr[id^="logRow_"]').forEach(function(tr) {
      tr.style.pointerEvents = busy ? 'none' : '';
    });
  }

  var _oLhLock = window.loadHealth;
  window.loadHealth = function() {
    if (_oLhLock) _oLhLock();
    if (window._ccRescanning) {
      setTimeout(function() { if (window._ccRescanning) setScriptsLocked(true); }, 30);
    }
  };

  window.rescanScriptsNow = function(btn) {
    if (window._ccRescanning) return;
    var b = btn || document.getElementById('btnRescanScripts');
    var orig = b ? b.innerText : 'Rescan Scripts';
    window._ccRescanning = true;
    window._ccDeferredHealth = false;
    if (b && typeof lockBtnW === 'function') lockBtnW(b);
    if (b) { b.disabled = true; b.innerText = 'Rescanning...'; }
    setScriptsLocked(true);
    var prevHltTs = window._hltUpdatedTs || '';
    pokeRouter('start_cc_h_refresh').finally(function() {
      var tries = 0;
      var tmr = setInterval(function() {
        tries++;
        loadHealth();
        if ((window._hltUpdatedTs && window._hltUpdatedTs !== prevHltTs) || tries >= 16) {
          clearInterval(tmr);
          window._ccRescanning = false;
          setScriptsLocked(false);
          if (b) {
            b.innerText = 'Updated!';
            setTimeout(function() {
              if (b) { b.disabled = false; b.innerText = orig; }
            }, 1400);
          }
          if (window._ccDeferredHealth && (!currentEditPath || !document.getElementById('inlineScriptTr'))) {
            window._ccDeferredHealth = false;
            if (typeof loadHealth === 'function') loadHealth();
          }
        }
      }, 600);
    });
  };
})();
(function(){
  var st = document.createElement('style');
  st.textContent = '#tabScripts.cc-rescan-busy button:not(.cc-sec-hint),'
    + '#tabScripts.cc-rescan-busy select,'
    + '#tabScripts.cc-rescan-busy .cc-act-pill {'
    + 'opacity:0.42 !important;filter:grayscale(0.5) !important;pointer-events:none !important;cursor:not-allowed !important;transition:none !important;}'
    + '#tabScripts.cc-rescan-busy tr[id^="scrRow_"],'
    + '#tabScripts.cc-rescan-busy tr[id^="cfgRow_"],'
    + '#tabScripts.cc-rescan-busy tr[id^="logRow_"] {pointer-events:none !important;}';
  document.head.appendChild(st);

  function toggleBusyClass(busy) {
    var root = document.getElementById('tabScripts');
    if (root) root.classList.toggle('cc-rescan-busy', !!busy);
  }

  var _oRescanNf = window.rescanScriptsNow;
  window.rescanScriptsNow = function(btn) {
    toggleBusyClass(true);
    if (_oRescanNf) _oRescanNf(btn);
    var chk = setInterval(function() {
      if (!window._ccRescanning) {
        clearInterval(chk);
        toggleBusyClass(false);
      }
    }, 150);
  };
})();
(function(){
  window.wolPickPcItem = function(mac, name) {
    var sel = document.getElementById('wolPcSelect'),
        lbl = document.getElementById('wolPcDdLbl'),
        menu = document.getElementById('wolPcDdMenu'),
        mIn = document.getElementById('wolInMac'),
        nIn = document.getElementById('wolInName');
    if (sel) sel.value = mac || '';
    if (lbl) lbl.textContent = mac ? ((name || mac) + ' (' + mac + ')') : 'Pick PC / Laptop...';
    if (menu) menu.style.display = 'none';
    if (mac && mIn) {
      mIn.value = mac;
      if (typeof wolSetNameLock === 'function') wolSetNameLock(false);
      if (nIn && name && name !== 'Unknown PC' && name.toUpperCase() !== mac.toUpperCase()) {
        nIn.value = name;
        nIn.dataset.autofilled = '1';
      } else if (typeof wolLookupMacName === 'function') {
        wolLookupMacName();
      }
    }
  };

  window.populateWolPcSelect = function() {
    var sel = document.getElementById('wolPcSelect');
    if (!sel) return;
    if (!window.lastHistKnown && !window._wolHistFetching && typeof loadHistData === 'function') {
      window._wolHistFetching = true;
      loadHistData();
      setTimeout(function(){ window._wolHistFetching = false; }, 3000);
    }
    var curVal = sel.value;
    var hwEl = document.getElementById('wolHideWifi');
    if (hwEl && !hwEl.dataset.init) {
      hwEl.dataset.init = '1';
      try { var svw = localStorage.getItem('cc_wol_hide_wifi'); if (svw === '0') hwEl.checked = false; } catch(e){}
    }
    var hideWifi = hwEl ? hwEl.checked : true;
    var savedSet = {};
    ((window.lastWolData && window.lastWolData.saved) || []).forEach(function(s){
      if (s.mac) savedSet[s.mac.toUpperCase()] = true;
    });

    var cfg = (typeof WOL_PC_DETECT_CONFIG !== 'undefined') ? WOL_PC_DETECT_CONFIG : {includeKeywords:[], includeBrands:[], excludeKeywords:[]};
    function classifyCand(d) {
      var nm = (d.name || d.hostname || '').toLowerCase();
      var ic = (d.dtype || d.icon || d.type || '').toLowerCase();
      var cat = (d.cat || '').toLowerCase();
      var bd = (d.band || '').toLowerCase();
      if (cat === 'iot') return 0;
      for (var i = 0; i < cfg.excludeKeywords.length; i++) {
        if (nm.indexOf(cfg.excludeKeywords[i]) !== -1 || ic.indexOf(cfg.excludeKeywords[i]) !== -1) return 0;
      }
      if (/pc|laptop|desktop|mac|workstation|computer|server/.test(ic)) return 2;
      for (var j = 0; j < cfg.includeKeywords.length; j++) {
        if (nm.indexOf(cfg.includeKeywords[j]) !== -1) return 2;
      }
      for (var k = 0; k < cfg.includeBrands.length; k++) {
        if (nm.indexOf(cfg.includeBrands[k]) !== -1) return 2;
      }
      if (bd === 'wired') return 2;
      if (!d.wifi && nm && nm !== 'unknown' && nm !== '*' && !/^unnamed\b/.test(nm)) return 1;
      return 0;
    }

    var kList = [];
    if (typeof allClients !== 'undefined' && Array.isArray(allClients)) kList = kList.concat(allClients);
    kList = kList.concat(window.lastHistKnown || []);
    if (window.lastWolData) kList = kList.concat(window.lastWolData.known || [], window.lastWolData.known_pcs || []);

    var seenM = {}, cands = [];
    kList.forEach(function(d) {
      var m = (d.mac || '').toUpperCase().trim();
      if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m) || savedSet[m] || seenM[m]) return;
      var isWifi = !!(d.wifi || (d.band && d.band !== 'Wired') || /wi-?fi|wlan|wireless/i.test(d.name || d.hostname || ''));
      if (hideWifi && isWifi) return;
      var score = classifyCand(d);
      if (score <= 0) return;
      seenM[m] = true;
      var isOn = (d.status === 'CONNECTED' || d.status === 'Online' || (!d.status && d.ip && d.ip !== 'N/A'));
      cands.push({
        mac: m,
        name: (d.name || d.hostname || 'Unknown PC'),
        ip: (d.ip && d.ip !== 'N/A' && d.ip !== 'No IP' && d.ip !== '-') ? d.ip : '',
        wifi: isWifi,
        online: isOn,
        score: score
      });
    });

    cands.sort(function(a, b) {
      return (b.score - a.score) || (a.online === b.online ? 0 : (a.online ? -1 : 1)) || a.name.localeCompare(b.name);
    });

    var qEl = document.getElementById('wolPcSearchInp');
    var q = (qEl && qEl.value || '').trim().toLowerCase();
    var filtered = cands.filter(function(c) {
      return !q || c.name.toLowerCase().indexOf(q) !== -1 || c.mac.toLowerCase().indexOf(q) !== -1 || c.ip.indexOf(q) !== -1;
    });

    var rowsHtml = filtered.map(function(c) {
      var stTxt = c.online ? 'Online' : 'Offline';
      var stCol = c.online ? '#56d364' : '#94a3b8';
      var wfTag = c.wifi ? ' [Wi-Fi]' : '';
      var escNm = c.name.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/"/g, '&quot;');
      var subLine = c.mac + (c.ip ? (' &bull; ' + c.ip) : '');
      return '<div onclick="wolPickPcItem(\'' + c.mac + '\',\'' + escNm + '\')" '
        + 'onmouseover="this.style.background=\'#2d333b\'" onmouseout="this.style.background=\'transparent\'" '
        + 'style="padding:7px 11px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.06);">'
        + '<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;">'
        + '<span style="font-size:12.5px;font-weight:700;color:#f0f6fc;">' + escHtml(c.name) + wfTag + '</span>'
        + '<span style="font-size:11px;font-weight:600;color:' + stCol + ';">' + stTxt + '</span></div>'
        + '<div style="font-family:monospace;font-size:11.5px;color:#94a3b8;margin-top:2px;">' + subLine + '</div></div>';
    }).join('');

    var menu = document.getElementById('wolPcDdMenu'),
        lblEl = document.getElementById('wolPcDdLbl');
    if (menu) {
      if (!document.getElementById('wolPcSearchWrap')) {
        menu.style.overflow = 'hidden';
        menu.innerHTML = '<div id="wolPcSearchWrap" style="padding:7px;background:#161b22;border-bottom:1px solid #30363d;position:sticky;top:0;z-index:2;" onclick="event.stopPropagation();">'
          + '<input type="text" id="wolPcSearchInp" class="wol-field" placeholder="Search name, IP, or MAC..." style="width:100%;box-sizing:border-box;padding:5px 9px;font-size:12px;" oninput="populateWolPcSelect()">'
          + '</div><div id="wolPcDdItems" style="max-height:215px;overflow-y:auto;"></div>';
      }
      var listBox = document.getElementById('wolPcDdItems');
      if (listBox) {
        listBox.innerHTML = rowsHtml || '<div style="padding:10px 12px;font-size:12px;color:#94a3b8;">No matching unsaved devices (uncheck "Hide Known Wi-Fi Devices" or enter MAC manually).</div>';
      }
    }
    if (!curVal || savedSet[curVal]) {
      sel.value = '';
      if (lblEl) lblEl.textContent = 'Pick PC / Laptop...';
    }
  };

  var ddBtn = document.getElementById('wolPcDdBtn');
  if (ddBtn) {
    ddBtn.onclick = function() {
      var m = document.getElementById('wolPcDdMenu');
      if (!m) return;
      var opening = (m.style.display !== 'block');
      m.style.display = opening ? 'block' : 'none';
      if (opening) {
        window.populateWolPcSelect();
        var s = document.getElementById('wolPcSearchInp');
        if (s) setTimeout(function(){ s.focus(); }, 30);
      }
    };
  }
})();
(function(){
  var _oPopWol = window.populateWolPcSelect;
  window.populateWolPcSelect = function() {
    var wiredNow = {}, wifiNow = {};
    if (typeof allClients !== 'undefined' && Array.isArray(allClients)) {
      allClients.forEach(function(c) {
        var m = (c.mac || '').toUpperCase().trim();
        if (!m) return;
        if (c.band === 'Wired') wiredNow[m] = true;
        else if (c.band) wifiNow[m] = true;
      });
    }
    var origHist = window.lastHistKnown;
    if (Array.isArray(origHist)) {
      origHist.forEach(function(d) {
        var m = (d.mac || '').toUpperCase().trim();
        if (!m) return;
        if (wiredNow[m]) { d.wifi = false; return; }
        if (wifiNow[m]) { d.wifi = true; return; }
        var nm = (d.name || d.hostname || '').toLowerCase();
        if (/\b(laptop|macbook|notebook|surface|thinkpad|ideapad|zenbook|vivobook|xps|inspiron|latitude|pavilion|envy|omen|strix|zephyrus)\b/.test(nm) && !/\b(wired|eth|lan|dock)\b/.test(nm)) {
          d.wifi = true;
        }
      });
    }
    if (_oPopWol) _oPopWol();
  };
})();
(function(){
  window.checkCcUpdate = function(btn) {
    if (btn && btn.dataset.ready === '1') {
      var rv = btn.dataset.rver || '';
      var boxCss = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;background:rgba(63,185,80,0.12);border:1px solid #3fb950;color:#56d364;overflow-wrap:anywhere;word-break:break-word;';
      var html = '<div style="' + boxCss + '"><strong>Ready to Install v' + escHtml(rv) + ':</strong> Downloads all core files from GitHub with full <code>SHA256SUMS</code> and <code>sh -n</code> syntax verification.</div>'
        + 'All saved settings, profiles, device labels, and SSH keys are preserved.';
      if (typeof window.ccShowStyledConfirm === 'function') {
        window.ccShowStyledConfirm({
          title: 'Install ccMerlin v' + rv + '?', borderColor: '#38bdf8', html: html,
          buttons: [{ text: 'Install v' + rv, refresh: true, onClick: function() {
            var ov = document.getElementById('ccUpdProgModal');
            if (typeof pokeRouter === 'function') pokeRouter('start_cc_d_amtmupdate');
            if (ov) ov.style.display = 'flex';
            setTimeout(function() { window.location.replace(window.location.pathname + '?v=' + Date.now()); }, 6500);
          }}]
        });
      }
      return;
    }

    if (window._ccManualUpdChk) return;
    window._ccManualUpdChk = true;
    var rid = 'm' + Date.now() + Math.floor(Math.random() * 900 + 100);
    if (btn) {
      if (typeof lockBtnW === 'function') lockBtnW(btn);
      btn.disabled = true;
      btn.innerText = 'Checking...';
    }
    var bForce = document.getElementById('btnForceUpd');
    if (bForce) bForce.disabled = true;

    pokeRouter('start_cc_d_chkupdate_' + rid);
    var tries = 0;
    var tm = setInterval(function() {
      tries++;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j) {
          if ((j && j.req === rid) || tries >= 28) {
            clearInterval(tm);
            window._ccManualUpdChk = false;
            if (bForce) bForce.disabled = false;
            var sub = document.getElementById('ccUpdSub');
            if (j && j.req === rid && j.avail) {
              if (btn) {
                btn.dataset.ready = '1';
                btn.dataset.rver = j.remote;
                btn.disabled = false;
                btn.style.borderColor = '#3fb950';
                btn.style.color = '#3fb950';
                btn.innerText = 'Install v' + j.remote;
              }
              if (sub) sub.innerHTML = 'New version <strong style="color:#3fb950;">v' + escHtml(j.remote) + '</strong> is available (current: v' + escHtml(j.cur) + ').';
            } else {
              if (btn) {
                btn.disabled = true;
                btn.innerText = 'Up to Date';
                setTimeout(function() {
                  if (btn && btn.dataset.ready !== '1') {
                    btn.disabled = false;
                    btn.innerText = 'Check for Update';
                  }
                }, 4000);
              }
              if (sub && j) sub.innerText = 'You are running the latest version (v' + j.cur + ').';
            }
          }
        }).catch(function(){});
    }, 300);
  };
})();
(function(){
  if (window.ccBlkPinDone) return;
  window.ccBlkPinDone = true;
  var PIN_KEY = 'cc_blk_pin_v1';

  function getBlkPins() {
    var out = {};
    try {
      var raw = JSON.parse(localStorage.getItem(PIN_KEY) || '{}');
      var now = Date.now();
      for (var m in raw) {
        if (raw[m] && raw[m].exp > now) out[m] = raw[m];
      }
      localStorage.setItem(PIN_KEY, JSON.stringify(out));
    } catch (e) {}
    return out;
  }

  function setBlkPin(mac, blocked, flags, meta) {
    if (!mac) return;
    var um = String(mac).toUpperCase();
    var pins = getBlkPins();
    pins[um] = { blocked: !!blocked, flags: flags || '', meta: meta || null, exp: Date.now() + 12000 };
    try { localStorage.setItem(PIN_KEY, JSON.stringify(pins)); } catch (e) {}
  }

  function applyBlkPins() {
    if (typeof allClients === 'undefined' || !Array.isArray(allClients)) return;
    var pins = getBlkPins();
    var keys = Object.keys(pins);
    if (!keys.length) return;
    var seen = {};
    for (var i = 0; i < allClients.length; i++) {
      var c = allClients[i];
      var um = String(c.mac || '').toUpperCase();
      seen[um] = true;
      if (pins[um]) {
        c.blocked = !!pins[um].blocked;
        if (pins[um].flags) c.flags = pins[um].flags;
      }
    }
    for (var j = 0; j < keys.length; j++) {
      var pm = keys[j];
      if (!seen[pm] && pins[pm].blocked && pins[pm].meta) {
        var copy = Object.assign({}, pins[pm].meta, { blocked: true, flags: pins[pm].flags || 'BLOCKED: All Access' });
        allClients.push(copy);
      }
    }
  }

  var _oToggleBlk = window.toggleBlock;
  window.toggleBlock = function(mode) {
    var tgt = (typeof selectedClient !== 'undefined' && selectedClient) ? Object.assign({}, selectedClient) : null;
    var wasBlk = !!(tgt && tgt.blocked);
    var act = wasBlk ? 'unblock' : (mode || 'block');
    var nextBlk = (act !== 'unblock');
    var nextFlg = !nextBlk ? '0x0'
      : ((act === 'blockwan') ? 'BLOCKED: WAN Only'
      : ((act === 'blocklan') ? 'BLOCKED: LAN Only'
      : ((act === 'blockwifi') ? 'BLOCKED: Wi-Fi Only' : 'BLOCKED: All Access')));
    if (tgt && window._ccSkipBlkConf) {
      setBlkPin(tgt.mac, nextBlk, nextFlg, tgt);
    }
    if (_oToggleBlk) _oToggleBlk(mode);
  };

  var _oRenderPin = window.renderTable;
  window.renderTable = function() {
    applyBlkPins();
    if (_oRenderPin) _oRenderPin();
  };
})();
(function(){
  if (window.ccRandBlkWarnDone) return;
  window.ccRandBlkWarnDone = true;
  var _oMdlRand = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (opts && opts.title === 'Block Device Access?' && opts.html && typeof selectedClient !== 'undefined' && selectedClient) {
      var mac = String(selectedClient.mac || '').toUpperCase().trim();
      var c2 = mac.charAt(1);
      if (c2 === '2' || c2 === '6' || c2 === 'A' || c2 === 'E') {
        opts.html += '<div style="margin-top:10px;padding:8px 10px;border-radius:7px;background:rgba(210,153,34,0.14);border:1px solid rgba(210,153,34,0.45);color:#e3b341;font-size:12.5px;line-height:1.45;">'
          + '<strong>&#9888; Randomized / Private MAC Detected (<code>' + mac + '</code>):</strong> '
          + 'This device uses a software-generated MAC address and may bypass MAC-based blocks by switching Wi-Fi networks or generating a new MAC.</div>';
      }
    }
    if (_oMdlRand) _oMdlRand(opts);
  };
})();
