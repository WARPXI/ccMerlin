(function() {
  function el(tag, attrs, html) {
    var e = document.createElement(tag);
    if (attrs) {
      for (var k in attrs) {
        if (k === 'style') e.style.cssText = attrs[k];
        else if (k === 'className') e.className = attrs[k];
        else e.setAttribute(k, attrs[k]);
      }
    }
    if (html != null) e.innerHTML = html;
    return e;
  }
  function locPill(txt) {
    return '<span style="display:inline-block;margin-left:8px;padding:2px 8px;border-radius:999px;'
      + 'font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:#79c0ff;'
      + 'border:1px solid rgba(88,166,255,0.32);vertical-align:middle;">' + txt + '</span>';
  }
  function makeChkPill(cls, val, title, sub, on) {
    var st = 'display:inline-flex;align-items:center;gap:6px;padding:5px 10px;border-radius:999px;border:1px solid '
      + (on ? '#38bdf8;background:rgba(56,189,248,0.14);' : '#484f58;background:rgba(0,0,0,0.28);') + 'cursor:pointer;';
    var lb = el('label', {style:st});
    var ip = el('input', {type:'checkbox', className:cls, value:val,
      style:'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;cursor:pointer;'});
    ip.checked = on;
    lb.appendChild(ip);
    lb.appendChild(el('strong', null, escHtml(title)));
    if (sub) lb.appendChild(document.createTextNode(' (' + sub + ')'));
    return lb;
  }
  window.ccToggleModCat = function(key) {
    var b = document.getElementById('modCatBody_' + key), p = document.getElementById('modCatBtn_' + key);
    if (!b) return;
    var open = (b.style.display === 'none');
    b.style.display = open ? 'block' : 'none';
    if (p) p.textContent = open ? '▼ Collapse' : '▶ Expand';
    try { localStorage.setItem('cc_mod_cat_' + key, open ? '1' : '0'); } catch (e) {}
  };
  window.ccToggleModCfg = function(id, btn) {
    var box = document.getElementById(id); if (!box) return;
    var open = (box.style.display === 'none' || !box.style.display);
    box.style.display = open ? 'block' : 'none';
    if (btn) btn.textContent = open ? '▼ Hide Config' : '▶ Configure';
  };
  window._ccTabModState = {wol_tab:false, sched_tab:false, scripts_tab:false, email_tab:false};
  window.ccLockModButtons = function(busy, activeBtn) {
    var ids = ['btnSetAdminLockMod','btnModSchedTab','btnModWolTab','btnSetNtpMod','btnHltNtpTog','btnModIpv6Dns','btnModScriptsTab','btnModEmailTab','btnModPushoverTab','btnEmAlrtToggle'];
    for (var i = 0; i < ids.length; i++) {
      var b = document.getElementById(ids[i]);
      if (!b) continue;
      b.disabled = !!busy;
      b.style.opacity = '';
    }
  };
  function styleToggleBtn(btn, lbl, on) {
    if (!btn) return;
    btn.innerText = lbl + ': ' + (on ? 'Enabled' : 'Disabled');
    btn.style.borderColor = on ? '#3fb950' : '#f85149';
    btn.style.color = on ? '#3fb950' : '#ff7b72';
  }
  function setElFlexVis(id, show) {
    var b = document.getElementById(id);
    if (b) b.style.setProperty('display', show ? 'inline-flex' : 'none', 'important');
  }
  function syncModuleVisibility() {
    var st = window._ccTabModState || {};
    var ntpB = document.getElementById('btnSetNtpMod');
    var ntpOn = !!(ntpB && ntpB.innerText.indexOf('Enabled') !== -1);
    setElFlexVis('mainTabWol', !!st.wol_tab);
    setElFlexVis('mainTabSched', !!st.sched_tab);
    setElFlexVis('mainTabScr', !!st.scripts_tab);
    setElFlexVis('mainTabAl', !!window._alEnabledState);
    setElFlexVis('mainTabEm', !!st.email_tab);
    setElFlexVis('jmpModAl', !!window._alEnabledState);
    setElFlexVis('jmpModSched', !!st.sched_tab);
    setElFlexVis('jmpModWol', !!st.wol_tab);
    setElFlexVis('mainTabNet', ntpOn || !!window._v6DnsState);
    setElFlexVis('jmpModNtp', ntpOn);
    setElFlexVis('jmpModV6', !!window._v6DnsState);
    setElFlexVis('jmpModScr', !!st.scripts_tab);
    setElFlexVis('jmpModEm', !!st.email_tab);
    var vc = document.getElementById('hltV6DnsCard');
    if (vc) vc.style.display = window._v6DnsState ? 'block' : 'none';
    var nc = document.getElementById('hltNtpCard');
    if (nc) nc.style.display = ntpOn ? 'block' : 'none';
    if (vc) vc.style.display = window._v6DnsState ? 'block' : 'none';
  }
  window._ccSyncMods = updateCatBadges;
  function updateCatBadges() {
    syncModuleVisibility();
    var st = window._ccTabModState || {};
    var secCnt = (window._alEnabledState ? 1 : 0) + (st.sched_tab ? 1 : 0);
    var sb = document.getElementById('modCatBadge_sec');
    if (sb) {
      sb.className = 'badge ' + (secCnt ? 'b-reg' : 'b-iot');
      sb.innerText = secCnt + ' / 2 Active';
    }
    var ntpB = document.getElementById('btnSetNtpMod');
    var ntpOn = !!(ntpB && ntpB.innerText.indexOf('Enabled') !== -1);
    var netCnt = (ntpOn ? 1 : 0) + (st.wol_tab ? 1 : 0) + (window._v6DnsState ? 1 : 0);
    var nb = document.getElementById('modCatBadge_net');
    if (nb) {
      nb.className = 'badge ' + (netCnt ? 'b-reg' : 'b-iot');
      nb.innerText = netCnt + ' / 3 Active';
    }
    var sysOn = !!st.scripts_tab;
    var syb = document.getElementById('modCatBadge_sys');
    if (syb) {
      syb.className = 'badge ' + (sysOn ? 'b-reg' : 'b-iot');
      syb.innerText = (sysOn ? '1' : '0') + ' / 1 Active';
    }
    var emOn = !!st.email_tab;
    var ab = document.getElementById('modCatBadge_alrt');
    if (ab) {
      var poOnB = !!(window._ccTabModState && window._ccTabModState.pushover_tab);
      var acCnt = (emOn ? 1 : 0) + (poOnB ? 1 : 0);
      ab.className = 'badge ' + (acCnt > 0 ? 'b-reg' : 'b-iot');
      ab.innerText = acCnt + ' / 2 Active';
    }
  }
  window.loadTabModsStatus = function() {
    fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
        if (!j) return;
        window._ccTabModState = j;
        styleToggleBtn(document.getElementById('btnModWolTab'), 'VPN WoL', !!j.wol_tab);
        styleToggleBtn(document.getElementById('btnModSchedTab'), 'Time Sched', !!j.sched_tab);
        styleToggleBtn(document.getElementById('btnModScriptsTab'), 'Scripts Tab', !!j.scripts_tab);
        styleToggleBtn(document.getElementById('btnModEmailTab'), 'Notifications', !!j.email_tab);
        window._modPoOn = !!j.pushover_tab;
        styleToggleBtn(document.getElementById('btnModPushoverTab'), 'Pushover', !!j.pushover_tab);
        var pOn = !!j.portal_tab;
        styleToggleBtn(document.getElementById('btnModPortalTab'), 'User Portal', pOn);
        setElFlexVis('mainTabPtl', pOn); setElFlexVis('jmpModPtl', pOn);
        var pc0 = document.getElementById('poProfilesCard'); if (pc0) pc0.style.display = j.pushover_tab ? 'block' : 'none';
        var nc0 = document.getElementById('netPortalMonCard'); if (nc0) nc0.style.display = j.pushover_tab ? 'block' : 'none';
        if (window._lastPoJson && typeof window.syncNetPortalCard === 'function') window.syncNetPortalCard(window._lastPoJson);
        if (typeof renderWolUI === 'function' && window.lastWolData) renderWolUI();
        updateCatBadges();
      }).catch(function(){});
  };
  window.toggleTabModule = function(key, btn) {
    var cur = !!window._ccTabModState[key + '_tab'], nxt = cur ? '0' : '1', want = (nxt === '1');
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    window.ccLockModButtons(true, btn);
    sendNodeCmd('set_tab_mod|' + key + '|' + nxt, function() {
      var t = 0, tm = setInterval(function() {
        t++; fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
          if ((j && !!j[key + '_tab'] === want) || t >= 18) {
            clearInterval(tm); window.ccLockModButtons(false); window.loadTabModsStatus();
            if (key === 'email') window.loadEmailModStatus();
      window.loadPoNotifyStatus();
          }
        }).catch(function(){});
      }, 500);
    });
  };
  window._ccAllDevIdx = null;
  window.ensureAllDevIndex = function(cb) {
    if (window.lastWolData && Array.isArray(window.lastWolData.saved)) {
      window.lastWolData.saved.forEach(function(w){ add(w.mac, w.name, w.ip, 2); });
    }
    if (window.lastWolData && Array.isArray(window.lastWolData.saved)) {
      window.lastWolData.saved.forEach(function(w){ add(w.mac, w.name, w.ip, 2); });
    }
    var map = {}, out = new Array();
    function add(m, nm, ip, prio) {
      m = String(m || '').toUpperCase().trim();
      if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)) return;
      if (!map[m]) { map[m] = {mac:m, name:nm||m, ip:ip||'', prio:prio||9}; out.push(map[m]); }
      else {
        if (nm && (map[m].name === m || prio < map[m].prio)) map[m].name = nm;
        if (ip && !map[m].ip) map[m].ip = ip;
        if (prio < map[m].prio) map[m].prio = prio;
      }
    }
    if (window.lastWolData) {
      (window.lastWolData.saved || new Array()).forEach(function(d){ add(d.mac, d.name, d.ip, 1); });
      (window.lastWolData.known || new Array()).forEach(function(d){ add(d.mac, d.name, d.ip, 2); });
    }
    if (typeof allClients !== 'undefined' && Array.isArray(allClients)) {
      allClients.forEach(function(c){ add(c.mac, c.name, c.ip, (typeof isLikelyPc==='function' && isLikelyPc(c)) ? 2 : 5); });
    }
    fetch('/user/cc_historic_devices.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; })
      .then(function(hj) {
        if (hj && Array.isArray(hj.devices)) hj.devices.forEach(function(d){ add(d.mac, d.name, d.ip, 6); });
        out.sort(function(a,b){ return (a.prio - b.prio) || String(a.name).localeCompare(String(b.name)); });
        window._ccAllDevIdx = out;
        if (cb) cb(out);
      });
  };
  window.renderMacSearchHits = function(q) {
    var dd = document.getElementById('poMacHits'); if (!dd) return;
    dd.innerHTML = '';
    var list = window._ccAllDevIdx || new Array(), needle = String(q || '').trim().toLowerCase();
    var hits = list.filter(function(d) {
      if (!needle) return d.prio <= 2;
      return d.name.toLowerCase().indexOf(needle) >= 0 || d.mac.toLowerCase().indexOf(needle) >= 0 || (d.ip && d.ip.indexOf(needle) >= 0);
    }).slice(0, 25);
    if (!hits.length) {
      dd.appendChild(el('div', {style:'padding:7px 10px;font-size:12px;color:var(--cc-subtext);'}, needle ? 'No matching devices (you can also type any MAC above).' : 'Type a name, IP, or MAC to search all devices...'));
      return;
    }
    hits.forEach(function(d) {
      var r = el('div', {style:'padding:6px 10px;font-size:12.5px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.05);display:flex;justify-content:space-between;align-items:center;gap:8px;'});
      r.onmouseenter = function(){ r.style.background = 'rgba(56,189,248,0.14)'; };
      r.onmouseleave = function(){ r.style.background = ''; };
      var l = el('span', {style:'color:#f0f6fc;font-weight:600;'}, '+ ' + d.name);
      var m = el('span', {style:'color:#94a3b8;font-family:monospace;font-size:11.5px;'}, (d.ip ? d.ip + ' • ' : '') + d.mac);
      r.appendChild(l); r.appendChild(m);
      r.onclick = function(){ window.appendQuickMac(d.mac); var s = document.getElementById('poMacSearch'); if (s) s.value = ''; window.renderMacSearchHits(''); };
      dd.appendChild(r);
    });
  };
  window.appendQuickMac = function(mac) {
    var ip = document.getElementById('poEditMacs'); if (!ip) return;
    var cur = ip.value.toUpperCase().split(/[,;\s]+/).filter(Boolean);
    if (cur.indexOf(mac.toUpperCase()) === -1) cur.push(mac.toUpperCase());
    ip.value = cur.join(', ');
  };
  window.populateQuickPcPills = function() {
    var s = document.getElementById('poMacSearch'); if (s) s.value = '';
    window.ensureAllDevIndex(function(){ window.renderMacSearchHits(''); });
  };
  window.mountSecPermsBox = function(frm, iS) {
    if (!frm || document.getElementById('poSecOnlyBox')) return;
    var wrap = el('div', {id:'poSecOnlyBox', style:'display:none;margin:10px 0;padding:10px 12px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;'});
    wrap.appendChild(el('div', {style:'font-size:13px;font-weight:700;color:#79c0ff;margin-bottom:6px;'}, 'Secondary Profile Allowed Notifications & Portal Permissions'));
    var row = el('div', {style:'display:flex;flex-wrap:wrap;gap:14px;margin-bottom:10px;font-size:13px;'});
    function mkP(id, txt, defOn) {
      var lb = el('label', {style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'});
      var cb = el('input', {type:'checkbox', id:id, style:'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;'});
      cb.checked = defOn; lb.appendChild(cb); lb.appendChild(document.createTextNode(txt)); return lb;
    }
    row.appendChild(mkP('poPermWol', 'Allow WoL Result Alerts (SUCCESS / FAILED)', true));
    row.appendChild(mkP('poPermMon', 'Allow Manual PC Power-On Monitor Alerts', true));
    row.appendChild(mkP('poPermWake', 'Allow Portal "Wake PC" Button', false));
    wrap.appendChild(row);
    wrap.appendChild(el('label', {style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:4px;'}, 'Assigned PC MAC Address(es) to Track (comma-separated)'));
    wrap.appendChild(el('input', {type:'text', id:'poEditMacs', autocomplete:'off', 'data-lpignore':'true', placeholder:'AA:BB:CC:DD:EE:FF, 11:22:33:44:55:66', style:iS}));
    var sInp = el('input', {type:'text', id:'poMacSearch', autocomplete:'off', 'data-lpignore':'true', placeholder:'Search network devices by Name, IP, or MAC to add...', style:iS + 'margin-top:7px;'});
    sInp.oninput = function(){ window.renderMacSearchHits(sInp.value); };
    sInp.onfocus = function(){ window.renderMacSearchHits(sInp.value); };
    wrap.appendChild(sInp);
    frm.insertBefore(wrap, frm.lastChild);
  };
  window.renderInlinePortalStats = function(j) {
    var bar = document.getElementById('poPtlBar'); if (!bar || !j) return;
    var rgt = document.getElementById('inpPoPtlPort') ? document.getElementById('inpPoPtlPort').parentNode : null;
    if (rgt && !document.getElementById('btnPoPtlWd')) {
      var bWd = el('button', {type:'button', id:'btnPoPtlWd', className:'cc-btn', style:'padding:4px 10px;font-size:12px;'}, 'Restart Watchdog');
      bWd.onclick = function(){ window.poWaitCmd('po_ptl_wd', bWd, 'Restarting...'); };
      rgt.insertBefore(bWd, document.getElementById('btnPoPtlTog'));
    }
    var st = document.getElementById('poInlinePtlStats');
    if (!st) {
      st = el('div', {id:'poInlinePtlStats', style:'width:100%;display:flex;flex-wrap:wrap;gap:6px;margin-top:6px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.07);'});
      bar.appendChild(st);
    }
    st.innerHTML = '';
    var bx = 'padding:5px 9px;border-radius:6px;background:rgba(0,0,0,0.28);border:1px solid #30363d;font-size:12px;';
    var dCol = j.portal_run ? '#3fb950' : (j.portal_en ? '#f85149' : '#94a3b8');
    var dTxt = j.portal_run ? ('Listening (TCP:' + (j.portal_port||8099) + ')') : (j.portal_en ? 'Stopped (Recovering)' : 'Stopped');
    var fCol = j.ptl_fw ? '#3fb950' : '#94a3b8', fTxt = j.ptl_fw ? 'Enforced (br0 / VPN Only)' : 'Inactive';
    var uH = 'http://' + (j.lan_ip||'192.168.50.1') + ':' + (j.portal_port||8099);
    st.appendChild(el('div', {style:bx}, '<div style="color:var(--cc-subtext);font-size:11px;">socat Listener</div><strong style="color:' + dCol + ';">' + dTxt + '</strong>'));
    st.appendChild(el('div', {style:bx}, '<div style="color:var(--cc-subtext);font-size:11px;">CC_PORTAL Firewall</div><strong style="color:' + fCol + ';">' + fTxt + '</strong>'));
    st.appendChild(el('div', {style:bx}, '<div style="color:var(--cc-subtext);font-size:11px;">Configured Logins</div><strong style="color:#f0f6fc;">' + (j.ptl_logins||0) + ' Non-Admin User(s)</strong>'));
    st.appendChild(el('div', {style:bx}, '<div style="color:var(--cc-subtext);font-size:11px;">Portal Endpoint</div>' + (j.portal_run ? ('<a href="' + uH + '" target="_blank" style="color:#79c0ff;font-weight:700;text-decoration:none;">' + uH + ' &rarr;</a>') : '<span style="color:#94a3b8;">Offline</span>')));
  };
  window.applyNotifCollapse = function() {
    var pane = document.getElementById('tabEmail'); if (!pane) return;
    Array.prototype.slice.call(pane.children).forEach(function(card, idx) {
      if (!card || card.tagName !== 'DIV' || card.dataset.ccColInit) return;
      var hdr = card.firstElementChild; if (!hdr) return;
      card.dataset.ccColInit = '1';
      card.style.padding = '0'; card.style.overflow = 'hidden';
      hdr.style.cssText = 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;margin:0;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;';
      var body = el('div', {style:'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);'});
      while (card.children.length > 1) body.appendChild(card.children[1]);
      card.appendChild(body);
      var key = 'cc_em_col_' + (card.id || ('c' + idx));
      var hint = el('span', {className:'cc-sec-hint', style:'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;'}, '▼ Collapse');
      var rCol = el('div', {style:'display:flex;flex-direction:column;align-items:flex-end;gap:8px;margin-left:auto;flex-shrink:0;'});
      rCol.appendChild(hint);
      var btnRow = el('div', {style:'display:flex;gap:8px;flex-wrap:wrap;justify-content:flex-end;align-items:center;'});
      while (hdr.children.length > 1) btnRow.appendChild(hdr.children[1]);
      if (btnRow.children.length) rCol.appendChild(btnRow);
      hdr.appendChild(rCol);
      function setCol(col) {
        body.style.display = col ? 'none' : 'block';
        hint.textContent = col ? '▶ Expand' : '▼ Collapse';
        try { localStorage.setItem(key, col ? '1' : '0'); } catch(e){}
      }
      hdr.onclick = function(ev) {
        var tg = ev && ev.target;
        if (tg && tg !== hint && tg.closest && tg.closest('button,a,input,select,label')) return;
        setCol(body.style.display !== 'none');
      };
      try { if (localStorage.getItem(key) === '1') setCol(true); } catch(e){}
    });
  };
  window._modPoOn = false;
  window.togglePushoverMod = function(btn) {
    var next = window._modPoOn ? '0' : '1';
    if (btn) { lockBtnW(btn); btn.disabled = true; btn.textContent = next === '1' ? 'Enabling...' : 'Disabling...'; }
    sendNodeCmd('tab_mod_set|pushover|' + next, function() {
      setTimeout(function() {
        if (btn) btn.disabled = false;
        window.loadTabModsStatus(); window.loadPoNotifyStatus();
      }, 900);
    });
  };
  window.mountNetPortalCard = function() {
    var pane = document.getElementById('tabNetwork');
    if (!pane || document.getElementById('netPortalMonCard')) return;
    var c = el('div', {id:'netPortalMonCard', style:'display:none;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;margin-top:12px;'});
    var top = el('div', {style:'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;'});
    var lft = el('div', {style:'flex:1;min-width:240px;'});
    lft.appendChild(el('strong', {style:'color:#fff;font-size:15.5px;'}, 'Self-Service Pushover User Portal'));
    lft.appendChild(el('div', {style:'font-size:13px;color:var(--cc-subtext);margin-top:4px;line-height:1.45;'}, 'Isolated LAN & VPN micro-listener allowing non-Admin family profiles to manage their own Pushover User Key and allowed PC notification switches (WAN & Guest/IoT blocked via CC_PORTAL).'));
    var rgt = el('div', {style:'display:flex;gap:8px;flex-wrap:wrap;align-items:center;'});
    var bTg = el('button', {type:'button', id:'btnNetPtlTog', className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;'}, 'User Portal: Disabled');
    bTg.onclick = function(){ window.togglePoPortal(bTg); };
    var bWd = el('button', {type:'button', className:'cc-btn', style:'padding:5px 12px;font-size:12.5px;'}, 'Restart Watchdog');
    bWd.onclick = function(){ window.poWaitCmd('po_ptl_wd', bWd, 'Restarting...'); };
    rgt.appendChild(bWd);
    var bGo = el('button', {type:'button', className:'cc-btn', style:'padding:5px 12px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;'}, 'Manage Profiles');
    bGo.onclick = function(){ if (typeof switchMainTab === 'function') switchMainTab('EMAIL'); };
    rgt.appendChild(bTg); rgt.appendChild(bGo); top.appendChild(lft); top.appendChild(rgt); c.appendChild(top);
    c.appendChild(el('div', {id:'netPtlStats', style:'display:grid;grid-template-columns:repeat(auto-fit,minmax(175px,1fr));gap:9px;margin-top:12px;'}));
    pane.appendChild(c);
  };
  window.syncNetPortalCard = function(j) {
    var old = document.getElementById('netPortalMonCard'); if (old && old.parentNode) old.parentNode.removeChild(old);
    var poOn = (window._ccTabModState && typeof window._ccTabModState.pushover_tab !== 'undefined') ? !!window._ccTabModState.pushover_tab : (j && j.mod_po !== false);
    var pc = document.getElementById('poProfilesCard'); if (pc) pc.style.display = poOn ? 'block' : 'none';
    if (j && typeof window.renderInlinePortalStats === 'function') window.renderInlinePortalStats(j);
    if (typeof window.applyNotifCollapse === 'function') window.applyNotifCollapse();
  };
  window._ccPtl = {en:false, run:false, port:8099, ip:'192.168.50.1'};
  window.syncPortalBar = function(j) {
    if (j) window._ccPtl = {en:!!j.portal_en, run:!!j.portal_run, port:j.portal_port||8099, ip:j.lan_ip||'192.168.50.1'};
    var b = document.getElementById('btnPoPtlTog'), p = document.getElementById('inpPoPtlPort'), u = document.getElementById('poPtlUrl');
    if (p && document.activeElement !== p) p.value = window._ccPtl.port;
    if (b) styleToggleBtn(b, 'User Portal', window._ccPtl.en);
    if (u) {
      var h = 'http://' + window._ccPtl.ip + ':' + window._ccPtl.port;
      u.innerHTML = window._ccPtl.en
        ? ('LAN / VPN Link: <a href="' + h + '" target="_blank" style="color:#79c0ff;font-weight:600;text-decoration:none;">' + h + ' &rarr;</a>')
        : 'Portal Stopped (Saved logins &amp; keys are preserved)';
    }
  };
  window.togglePoPortal = function(btn) {
    var pt = parseInt((document.getElementById('inpPoPtlPort')||{}).value, 10) || 8099;
    var next = window._ccPtl.en ? '0' : '1';
    window.poWaitCmd('po_ptl_tog|' + next + '|' + pt, btn, next === '1' ? 'Starting...' : 'Stopping...');
  };
  window.savePoPortalPort = function(btn) {
    var pt = parseInt((document.getElementById('inpPoPtlPort')||{}).value, 10) || 8099;
    window.poWaitCmd('po_ptl_tog|' + (window._ccPtl.en ? '1' : '0') + '|' + pt, btn, 'Saving...');
  };
  window.dockPoDrawer = function(formId, profId) {
    var f = document.getElementById(formId), list = document.getElementById('poProfilesList'), card = document.getElementById('poProfilesCard');
    if (!f || !card) return;
    var row = profId ? document.getElementById('poProfRow_' + profId) : null;
    if (row && row.parentNode) row.parentNode.insertBefore(f, row.nextSibling);
    else if (list && list.parentNode) list.parentNode.insertBefore(f, list);
  };
  window.closeAllPoDrawers = function(exceptId) {
    ['poEditForm', 'poAuthForm'].forEach(function(fid) {
      if (fid === exceptId) return;
      var elF = document.getElementById(fid); if (elF) elF.style.display = 'none';
    });
  };
  window.openPtlAuthForm = function(id, nm, curUsr, curPwd) {
    var f = document.getElementById('poAuthForm'); if (!f) return;
    var sameOpen = (f.style.display === 'block' && document.getElementById('poAuthId').value === id);
    window.closeAllPoDrawers('');
    if (sameOpen) return;
    window.dockPoDrawer('poAuthForm', id);
    f.style.display = 'block';
    document.getElementById('poAuthId').value = id;
    document.getElementById('poAuthTitle').textContent = 'Self-Service Portal Login: ' + nm;
    document.getElementById('poAuthUsr').value = curUsr || '';
    var pwEl = document.getElementById('poAuthPwd'); if (pwEl) { pwEl.style.webkitTextSecurity = 'none'; pwEl.value = curPwd || ''; pwEl.placeholder = 'Set Password / PIN (visible to Admin)'; }
  };
  window.savePtlAuthForm = function(btn, clr) {
    var id = (document.getElementById('poAuthId').value || '').trim();
    var u = clr ? 'CLEAR' : (document.getElementById('poAuthUsr').value || '').trim();
    var pw = clr ? '' : (document.getElementById('poAuthPwd').value || '').trim();
    if (!clr && !u) { alert('Enter a username for this profile.'); return; }
    window.poWaitCmd('po_ptl_auth|' + id + '|' + u + '|' + pw, btn, clr ? 'Clearing...' : 'Saving...');
    if (clr) { document.getElementById('poAuthUsr').value=''; document.getElementById('poAuthPwd').value=''; }
    if (clr) { document.getElementById('poAuthUsr').value=''; document.getElementById('poAuthPwd').value=''; }
  };
  window.mountPortalBar = function(card, iS) {
    if (!card || document.getElementById('poPtlBar')) return;
    var bar = el('div', {id:'poPtlBar', style:'margin:10px 0;padding:10px 12px;border-radius:8px;background:rgba(0,0,0,0.22);border:1px solid #3b434b;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;'});
    var lft = el('div');
    lft.appendChild(el('strong', {style:'color:#f0f6fc;font-size:13.5px;'}, 'Self-Service LAN / VPN Portal (Non-Admin Profiles)'));
    lft.appendChild(el('div', {id:'poPtlUrl', style:'font-size:12.5px;color:var(--cc-subtext);margin-top:3px;'}, 'Portal Stopped (Saved logins & keys are preserved)'));
    var rgt = el('div', {style:'display:flex;gap:7px;align-items:center;flex-wrap:wrap;'});
    rgt.appendChild(el('span', {style:'font-size:12px;color:var(--cc-subtext);'}, 'Port:'));
    var ip = el('input', {type:'text', id:'inpPoPtlPort', value:'8099', autocomplete:'off', 'data-lpignore':'true', style:'width:66px;background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:6px;padding:4px 8px;font-size:12.5px;text-align:center;'});
    var bPt = el('button', {type:'button', className:'cc-btn', style:'padding:4px 10px;font-size:12px;'}, 'Set Port');
    bPt.onclick = function(){ window.savePoPortalPort(bPt); };
    var bTg = el('button', {type:'button', id:'btnPoPtlTog', className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;'}, 'User Portal: Disabled');
    bTg.onclick = function(){ window.togglePoPortal(bTg); };
    rgt.appendChild(ip); rgt.appendChild(bPt); rgt.appendChild(bTg);
    bar.appendChild(lft); bar.appendChild(rgt);
    var anchor = document.getElementById('poProfilesList');
    var ph = document.getElementById('poPtlHolder');
    bar.style.cssText = 'margin:12px 0;padding:12px 14px;border-radius:9px;background:rgba(45,212,191,0.05);border:1px solid #3b434b;border-top:3px solid #2dd4bf;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;';
    if (ph) ph.appendChild(bar); else card.insertBefore(bar, anchor);
  };
  window._ccPoProfiles = [{id:'p1', name:'Primary', ready:false}];
  window._ccPoFlags = {sys:true, byp:true, cm:false};
  window.loadPoNotifyStatus = function() {
    fetch('/user/cc_notify.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
        if (!j) return;
        var sig = JSON.stringify(j); if (sig === window._lastPoSig) return; window._lastPoSig = sig;
        window._lastPoUpd = j.updated || '';
        window._lastPoJson = j;
        var dp = window._ccPoDelPin || {}, nowP = Date.now();
        window._ccPoProfiles = (j.profiles || new Array()).filter(function(x){ return !(dp[x.id] && dp[x.id] > nowP); });
        window._ccPoFlags = {sys:!!j.sys_alerts, byp:!!j.ts_bypass, cm:!!j.cm_avail};
        var cs = document.getElementById('poSysChk'); if (cs) cs.checked = !!j.sys_alerts;
        var cb = document.getElementById('poBypChk'); if (cb) cb.checked = !!j.ts_bypass;
        var ib = document.getElementById('btnPoImportCm');
        if (ib) ib.style.display = j.cm_avail ? 'inline-flex' : 'none';
        var st = document.getElementById('poStatusMsg');
        if (st) { if (window._ccPoShowToast && j.msg && j.msg !== 'Ready') { st.innerText = j.msg; clearTimeout(window._poToastClr); window._poToastClr = setTimeout(function(){ window._ccPoShowToast = false; st.innerText = ''; }, 5000); } else if (!window._ccPoShowToast) { st.innerText = ''; } }
        if (typeof window.syncPortalBar === 'function') window.syncPortalBar(j);
        if (typeof window.syncNetPortalCard === 'function') window.syncNetPortalCard(j);
        window.renderPoProfilesList();
        if (typeof renderWolUI === 'function' && window.lastWolData) renderWolUI();
      }).catch(function(){});
  };
  window.renderPoProfilesList = function() {
    var box = document.getElementById('poProfilesList'); if (!box) return;
    var card = document.getElementById('poProfilesCard');
    ['poEditForm', 'poAuthForm'].forEach(function(fid){ var ef = document.getElementById(fid); if (ef && card && ef.parentNode === box) card.insertBefore(ef, box); });
    var box = document.getElementById('poProfilesList'); if (!box) return;
    box.innerHTML = ''; var list = window._ccPoProfiles || new Array();
    if (!list.length) { box.appendChild(el('div', {style:'padding:10px 12px;border-radius:7px;background:rgba(0,0,0,0.22);border:1px dashed #3b434b;font-size:12.5px;color:var(--cc-subtext);'}, 'No Pushover profiles added yet. Click <strong>+ Add Profile</strong> (or <strong>Import Existing Keys</strong>) to add your phone.')); return; }
    list.forEach(function(p, idx) {
      var bCol = p.ready ? '#3fb950' : '#e3b341', bBg = p.ready ? 'rgba(63,185,80,0.15)' : 'rgba(210,153,34,0.16)';
      var row = el('div', {id:'poProfRow_' + p.id, style:'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;padding:10px 13px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;border-radius:7px;'});
      var left = el('div'), nm = el('strong', {style:'color:#f0f6fc;font-size:14.5px;'}); nm.textContent = p.name;
      var bd = el('span', {style:'margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:' + bBg + ';color:' + bCol + ';border:1px solid ' + bCol + ';'}); bd.textContent = p.ready ? 'Pushover: Ready' : ((idx === 0) ? 'Pushover: Needs Key/Token' : 'Pushover: Needs Key');
      var pSt = null;
      if (idx > 0 && p.puser) {
        var pOn = (p.pen !== false);
        var pCol = pOn ? '#2dd4bf' : '#e3b341', pBg = pOn ? 'rgba(45,212,191,0.14)' : 'rgba(210,153,34,0.16)';
        pSt = el('span', {style:'margin-left:6px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:' + pBg + ';color:' + pCol + ';border:1px solid ' + pCol + ';'}, pOn ? 'Portal: Enabled' : 'Portal: Disabled');
      }
      var pSt = null;
      if (idx > 0 && p.puser) {
        var pOn = (p.pen !== false);
        var pCol = pOn ? '#2dd4bf' : '#e3b341', pBg = pOn ? 'rgba(45,212,191,0.14)' : 'rgba(210,153,34,0.16)';
        pSt = el('span', {style:'margin-left:6px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:' + pBg + ';color:' + pCol + ';border:1px solid ' + pCol + ';'}, pOn ? 'Portal: Enabled' : 'Portal: Disabled');
      }
      var sub = el('div', {style:'font-size:12.5px;color:var(--cc-subtext);margin-top:6px;line-height:1.35;'});
      sub.textContent = (idx === 0) ? 'Router Health, Node/SSH, Bypass & Assigned PCs' : ('Allowed: ' + (p.perms || 'none') + (p.macs ? ' | Tracked MACs: ' + p.macs : ' | Selectable on VPN WoL'));
      left.appendChild(nm);
      if (idx === 0) left.appendChild(el('span', {style:'margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(56,189,248,0.16);color:#79c0ff;border:1px solid #38bdf8;'}, 'Admin'));
      if (pSt) left.appendChild(pSt);
      left.appendChild(bd); left.appendChild(sub);
      if (idx === 0) {
        var aChks = el('div', {style:'display:flex;flex-wrap:wrap;gap:14px;margin-top:8px;padding-top:7px;border-top:1px solid rgba(255,255,255,0.07);font-size:12.5px;color:#cbd5e1;'});
        function mkAdmC(cid, val, txt) {
          var lb = el('label', {style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'});
          var cb = el('input', {type:'checkbox', id:cid, style:'accent-color:#38bdf8;color-scheme:dark;width:14px;height:14px;margin:0;'});
          cb.checked = !!val; cb.onchange = function(){ window.savePoFlags(); };
          lb.appendChild(cb); lb.appendChild(document.createTextNode(txt)); return lb;
        }
        aChks.appendChild(mkAdmC('poSysChk', window._ccPoFlags.sys, 'Critical Health & Node/SSH Alerts'));
        aChks.appendChild(mkAdmC('poBypChk', window._ccPoFlags.byp, 'Time Scheduling Block Bypass Alerts'));
        left.appendChild(aChks);
      }
      var acts = el('div', {style:'display:flex;gap:6px;align-items:center;'});
      var bEd = el('button', {type:'button', className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;'}); bEd.textContent = (idx === 0) ? 'Edit' : 'Edit Profile'; bEd.onclick = function(){ window.editPoProfile(p.id, p.name); };
      var bTs = el('button', {type:'button', className:'cc-btn', style:'padding:5px 13px;min-width:88px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;'}); bTs.textContent = 'Test'; bTs.disabled = !p.ready; bTs.onclick = function(){ window.testPoProfile(p.id, bTs); };
      var bDl = el('button', {type:'button', className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;'}); bDl.textContent = 'Remove'; bDl.onclick = function(){ window.delPoProfile(p.id, p.name, bDl); };
      acts.appendChild(bEd); acts.appendChild(bTs); acts.appendChild(bDl); row.appendChild(left); row.appendChild(acts); box.appendChild(row);
      var ef = document.getElementById('poEditForm'), af = document.getElementById('poAuthForm');
      if (ef && ef.style.display === 'block' && (document.getElementById('poEditId')||{}).value === p.id) box.appendChild(ef);
      if (af && af.style.display === 'block' && (document.getElementById('poAuthId')||{}).value === p.id) box.appendChild(af);
    });
  };
  window.editPoProfile = function(id, nm) {
    var f = document.getElementById('poEditForm'); if (!f) return;
    var sameOpen = (f.style.display === 'block' && document.getElementById('poEditId').value === (id || ''));
    window.closeAllPoDrawers('');
    if (sameOpen) return;
    window.dockPoDrawer('poEditForm', id);
    f.style.display = 'block';
    var list = window._ccPoProfiles || new Array(), prof = null, idx = -1;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; idx = i; break; } }
    var isAdm = (idx === 0) || (!id && list.length === 0);
    document.getElementById('poEditId').value = id || ('p' + (Date.now() % 100000));
    document.getElementById('poEditName').value = nm || '';
    document.getElementById('poEditUser').value = (prof && prof.ukey) ? prof.ukey : '';
    document.getElementById('poEditTok').value = (isAdm && prof && prof.atok) ? prof.atok : '';
    var tl = document.getElementById('poTokHint');
    var tw = tl ? tl.parentNode : null;
    if (tw) tw.style.display = isAdm ? '' : 'none';
    if (tl) tl.textContent = 'App API Token (Required)';
    var np = document.getElementById('poEditName'), tp = document.getElementById('poEditTok');
    if (np) np.placeholder = isAdm ? 'Admin' : 'Secondary User';
    if (tp) tp.placeholder = 'Paste 30-char App API Token';
    document.getElementById('poFormTitle').textContent = !id ? (isAdm ? 'Create Admin Pushover Profile' : 'Add Secondary Pushover Profile') : ('Edit Profile: ' + (nm || id));
    var sb = document.getElementById('poSecOnlyBox'); if (sb) sb.style.display = isAdm ? 'none' : 'block';
    var ckB = document.getElementById('btnPoClrKey'); if (ckB) ckB.style.display = (prof && prof.ready) ? 'inline-flex' : 'none';
    if (!isAdm) {
      var pm = ',' + ((prof && prof.perms != null) ? prof.perms : 'wol,mon') + ',';
      var cw = document.getElementById('poPermWol'), cm = document.getElementById('poPermMon'), ck = document.getElementById('poPermWake'), mc = document.getElementById('poEditMacs');
      if (cw) cw.checked = pm.indexOf(',wol,') >= 0; if (cm) cm.checked = pm.indexOf(',mon,') >= 0; if (ck) ck.checked = pm.indexOf(',wake,') >= 0;
      if (mc) mc.value = (prof && prof.macs) ? prof.macs : ''; window.populateQuickPcPills();
    }
  };
  window.poWaitCmd = function(cmd, btn, doneLbl) {
    var prevU = window._lastPoUpd || '', orig = btn ? btn.textContent : '';
    if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabEmail', true, btn);
    if (btn) { btn.style.minWidth = '92px'; btn.disabled = true; btn.style.opacity = '1'; btn.textContent = doneLbl || 'Working...'; }
    sendNodeCmd(cmd, function() {
      var t = 0, tm = setInterval(function() {
        t++; fetch('/user/cc_notify.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
          if ((j && j.updated && j.updated !== prevU) || t >= 18) {
            clearInterval(tm); if (j) window._lastPoUpd = j.updated;
            if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabEmail', false); document.querySelectorAll('#tabEmail button').forEach(function(x){ x.disabled = false; });
            if (btn) { btn.disabled = false; btn.style.opacity = ''; if (btn.id !== 'btnPoPtlTog') btn.textContent = orig; }
            if (cmd.indexOf('|CLEAR|') !== -1) { var eu = document.getElementById('poEditUser'); if (eu) eu.value = ''; }
            window.loadPoNotifyStatus();
          }
        }).catch(function(){});
      }, 450);
    });
  };
  window.savePoProfileForm = function(btn) {
    var id = (document.getElementById('poEditId').value || 'p1').trim();
    var nm = (document.getElementById('poEditName').value || '').trim() || (id === 'p1' ? 'Admin' : 'User');
    var uk = (document.getElementById('poEditUser').value || '').trim();
    var tk = (document.getElementById('poEditTok').value || '').trim();
    var sb = document.getElementById('poSecOnlyBox'), prm = 'wol,mon', mcs = '';
    if (sb && sb.style.display !== 'none') {
      var pa = new Array();
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      prm = pa.length ? pa.join(',') : 'none';
      mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim();
    }
    window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '|' + tk + '|' + prm + '|' + mcs, btn, 'Saving...');
  };
  window.delPoProfile = function(id, nm, btn) {
    if (!confirm('Remove Pushover profile "' + nm + '"?')) return;
    if (typeof window.closeAllPoDrawers === 'function') window.closeAllPoDrawers('');
    window._ccPoDelPin = window._ccPoDelPin || {}; window._ccPoDelPin[id] = Date.now() + 12000;
    window._ccPoProfiles = (window._ccPoProfiles || []).filter(function(x){ return x.id !== id; });
    var rEl = document.getElementById('poProfRow_' + id); if (rEl && rEl.parentNode) rEl.parentNode.removeChild(rEl);
    window.poWaitCmd('po_prof_del|' + id, btn, 'Removing...');
  };
  window.testPoProfile = function(id, btn) { window.poWaitCmd('po_prof_test|' + id, btn, 'Sending...'); };
  window.importPoConnmon = function(btn) { window.poWaitCmd('po_prof_import', btn, 'Importing...'); };
  window.savePoFlags = function() {
    var sa = (document.getElementById('poSysChk') && document.getElementById('poSysChk').checked) ? '1' : '0';
    var tb = (document.getElementById('poBypChk') && document.getElementById('poBypChk').checked) ? '1' : '0';
    sendNodeCmd('po_prof_flags|' + sa + '|' + tb, function(){ setTimeout(window.loadPoNotifyStatus, 700); });
  };
  window.mountPoSetupCard = function(paneEm, iS) {
    if (!paneEm || document.getElementById('poProfilesCard')) return;
    var card = el('div', {id:'poProfilesCard', style:'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;margin-bottom:12px;'});
    var top = el('div', {style:'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;margin-bottom:10px;'});
    var tLeft = el('div', {style:'flex:1;min-width:240px;'}), ttl = el('strong', {style:'color:#fff;font-size:15.5px;'});
    ttl.textContent = 'Pushover Notification Profiles';
    var dsc = el('div', {style:'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;'});
    dsc.innerHTML = 'Configure one or more <a href="https://pushover.net" target="_blank" style="color:#79c0ff;text-decoration:none;">Pushover</a> recipients for instant router/node health alerts, Time Scheduling bypass alerts, per-PC Wake-on-LAN results, and manual PC Power-On monitoring. Stored privately (<code>chmod 600</code>) and scrubbed from exports.';
    var pNote = el('div', {style:'margin:0 0 10px 0;font-size:13px;color:#94a3b8;font-style:italic;line-height:1.45;width:100%;'}, 'Note: Pushover includes 10,000 free API messages/month per app token; the mobile/desktop receiver app offers a 30-day free trial followed by a one-time $4.99 lifetime license per platform (no monthly fee).');
    var aNote = el('div', {style:'margin:10px 0;padding:8px 12px;border-radius:7px;background:rgba(56,189,248,0.09);border-left:3px solid #38bdf8;font-size:13.5px;color:var(--cc-text);line-height:1.45;'}, '<strong style="color:#79c0ff;">Admin Profile:</strong> The <strong>first profile listed below</strong> is the <strong>Admin</strong> recipient and automatically receives router health, node/SSH, and Time Scheduling bypass alerts (additional profiles can be assigned per-PC on <strong>VPN Wake on LAN</strong>).');
    tLeft.appendChild(ttl); tLeft.appendChild(dsc);
    var tRight = el('div', {style:'display:flex;gap:8px;flex-wrap:wrap;'});
    var bImp = el('button', {type:'button', id:'btnPoImportCm', className:'cc-btn', style:'display:none;padding:6px 12px;font-size:12.5px;border-color:#2dd4bf;color:#5eead4;'});
    bImp.textContent = 'Import Existing Keys'; bImp.onclick = function(){ window.importPoConnmon(bImp); };
    var bAdd = el('button', {type:'button', className:'cc-btn refresh', style:'padding:6px 13px;font-size:12.5px;'});
    bAdd.textContent = '+ Add Profile'; bAdd.onclick = function(){ window.editPoProfile('', ''); };
    tRight.appendChild(bImp); tRight.appendChild(bAdd); top.appendChild(tLeft); top.appendChild(tRight); card.appendChild(top);
    pNote.style.cssText = 'margin:0 0 10px 0;font-size:13px;color:#94a3b8;font-style:italic;line-height:1.45;';
    card.appendChild(pNote);
    var admCard = el('div', {id:'poAdminSecBox', style:'margin:10px 0;padding:12px 14px;border-radius:9px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;border-top:3px solid #38bdf8;'});
    aNote.style.marginTop = '0'; admCard.appendChild(aNote);
    admCard.appendChild(el('div', {id:'poAdminList', style:'display:flex;flex-direction:column;gap:8px;'}));
    card.appendChild(admCard);
    var ptlHolder = el('div', {id:'poPtlHolder'}); card.appendChild(ptlHolder);
    var secCard = el('div', {id:'poSecSecBox', style:'margin:12px 0 6px 0;padding:12px 14px;border-radius:9px;background:rgba(167,139,250,0.05);border:1px solid #3b434b;border-top:3px solid #a78bfa;'});
    var sNote = el('div', {style:'margin:14px 0 8px 0;padding:8px 12px;border-radius:7px;background:rgba(56,189,248,0.09);border-left:3px solid #38bdf8;font-size:13px;color:var(--cc-text);line-height:1.45;'}, '<strong style="color:#79c0ff;">Secondary Profiles:</strong> Additional profiles only receive the specific notification types (WoL results &amp;/or Manual PC Power-On) and PC MAC addresses you authorize. Optional LAN/VPN Portal logins allow secondary users to manage only their own Pushover key and allowed switches (portal passwords are stored as salted hashes and can be reset anytime by Admin; Pushover User Keys remain stored on the router for alert delivery and are revocable anytime at pushover.net; all keys are scrubbed on export).');
    secCard.appendChild(sNote);
    secCard.appendChild(el('div', {id:'poProfilesList', style:'display:flex;flex-direction:column;gap:8px;'}));
    card.appendChild(secCard);
    var frm = el('div', {id:'poEditForm', style:'display:none;padding:11px 13px;margin-bottom:10px;background:rgba(56,189,248,0.07);border:1px solid rgba(56,189,248,0.35);border-radius:8px;'});
    var fTop = el('div', {style:'display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;'});
    var fTtl = el('strong', {id:'poFormTitle', style:'color:#79c0ff;font-size:13.5px;'}); fTtl.textContent = 'Configure Profile';
    var fCan = el('button', {type:'button', className:'cc-btn', style:'padding:3px 10px;font-size:11.5px;'});
    fCan.textContent = 'Close'; fCan.onclick = function(){ frm.style.display = 'none'; };
    fTop.appendChild(fTtl); fTop.appendChild(fCan); frm.appendChild(fTop);
    frm.appendChild(el('input', {type:'hidden', id:'poEditId', value:'p1'}));
    var grd = el('div', {style:'display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:9px;margin-bottom:9px;align-items:end;'});
    function mkFld(lid, ltx, iid, itp, ph) {
      var w = el('div'), l = el('label', {style:'display:block;font-size:13px;font-weight:700;margin-bottom:3px;'});
      if (lid) l.id = lid; l.textContent = ltx;
      var st2 = iS + (itp === 'secret' ? '-webkit-text-security:disc;' : '');
      var ip = el('input', {type:'text', id:iid, autocomplete:'off', 'data-lpignore':'true', 'data-form-type':'other', style:st2}); if (ph) ip.placeholder = ph;
      if (itp === 'secret') {
        l.style.display = 'flex'; l.style.justifyContent = 'space-between'; l.style.alignItems = 'center';
        var sh = el('span', {style:'font-size:11px;color:#79c0ff;cursor:pointer;font-weight:600;'}, 'Show');
        sh.onclick = function(){ var m = ip.style.webkitTextSecurity === 'disc'; ip.style.webkitTextSecurity = m ? 'none' : 'disc'; sh.textContent = m ? 'Hide' : 'Show'; };
        l.appendChild(sh);
      }
      w.appendChild(l); w.appendChild(ip); return w;
    }
    grd.appendChild(mkFld('', 'Profile Name', 'poEditName', 'text', 'Admin'));
    grd.appendChild(mkFld('', 'Pushover User Key', 'poEditUser', 'secret', 'Paste 30-char Pushover User Key'));
    grd.appendChild(mkFld('poTokHint', 'App API Token', 'poEditTok', 'secret', 'App API Token'));
    frm.appendChild(grd);
    var bRow = el('div', {style:'display:flex;gap:8px;flex-wrap:wrap;align-items:center;'});
    var bSv = el('button', {type:'button', className:'cc-btn refresh', style:'padding:5px 14px;font-size:12.5px;'});
    bSv.textContent = 'Save Profile'; bSv.onclick = function(){ window.savePoProfileForm(bSv); };
    var bCk = el('button', {type:'button', id:'btnPoClrKey', className:'cc-btn', style:'padding:5px 13px;font-size:12.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;'}, 'Clear User Key');
    bCk.onclick = function(){
      var id = (document.getElementById('poEditId').value || '').trim(), nm = (document.getElementById('poEditName').value || 'Profile').trim();
      if (!id || !confirm('Clear saved Pushover User Key for "' + nm + '"?')) return;
      document.getElementById('poEditUser').value = 'CLEAR'; window.savePoProfileForm(bCk);
    };
    bRow.appendChild(bSv); bRow.appendChild(bCk);
    frm.appendChild(bRow); if (typeof window.mountSecPermsBox === 'function') window.mountSecPermsBox(frm, iS); card.appendChild(frm);
    var ftr = el('div', {style:'display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:10px;padding-top:9px;border-top:1px solid rgba(255,255,255,0.08);font-size:13.5px;'});
    var chks = el('div', {style:'display:flex;flex-wrap:wrap;gap:14px;'});
    function mkTog(cid, txt) {
      var lb = el('label', {style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'});
      var cb = el('input', {type:'checkbox', id:cid, style:'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;'});
      cb.checked = true; cb.onchange = function(){ window.savePoFlags(); };
      lb.appendChild(cb); lb.appendChild(document.createTextNode(txt)); return lb;
    }
    ftr.appendChild(chks); ftr.appendChild(el('span', {id:'poStatusMsg', style:'font-size:12px;color:#79c0ff;'}));
    if (typeof window.mountPortalBar === 'function') window.mountPortalBar(card, iS);
    card.appendChild(ftr); paneEm.insertBefore(card, paneEm.firstChild);
  };
  window.buildWolPoSelect = function(mac, curVal, kind) {
    var pin = (window._wolPoPin || {})[(mac || '').toUpperCase()];
    if (pin && Date.now() < pin.until) curVal = (kind === 'mon') ? pin.mon : pin.wol;
    if (!window._modPoOn) return '';
    var v = (curVal || '0'), lbl = (kind === 'mon') ? 'Power-On Monitor:' : 'WoL:';
    var opts = '<option value="0"' + ((v==='0'||v==='off'||!v)?' selected':'') + '>Off</option><option value="admin"' + (v==='admin'?' selected':'') + '>All Admin</option>';
    (window._ccPoProfiles || new Array()).forEach(function(p) {
      opts += '<option value="' + p.id + '"' + (v===p.id?' selected':'') + '>' + escHtml(p.name) + '</option>';
    });
    if ((window._ccPoProfiles || new Array()).length > 1) {
      opts += '<option value="all"' + ((v==='all'||v==='ALL')?' selected':'') + '>All Profiles</option>';
    }
    var active = (v && v !== '0' && v !== 'off');
    var bCol = active ? 'rgba(56,189,248,0.45)' : '#3b434b';
    var lCol = active ? '#79c0ff' : '#94a3b8';
    return (kind === 'wol' ? '<strong style="font-size:13.5px;color:#e6edf3;margin-right:2px;">Pushover Notifications:</strong>' : '') + '<label style="display:inline-flex;align-items:center;gap:7px;padding:3px 9px;border-radius:7px;background:rgba(0,0,0,0.28);border:1px solid ' + bCol + ';font-size:12px;color:' + lCol + ';font-weight:600;">'
      + '<span style="white-space:nowrap;">' + lbl + '</span>'
      + "<select data-mac=\"" + mac + "\" data-kind=\"" + kind + "\" onchange=\"window.saveWolDevPo(this.getAttribute(&apos;data-mac&apos;),this)\" style=\"background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:5px;padding:2px 7px;font-size:12px;min-width:132px;cursor:pointer;\">"
      + opts + '</select></label>';
  };
  window._wolPoPin = window._wolPoPin || {}; window._wolPoBatch = window._wolPoBatch || {}; window._wolPoTmr = null;
  window._flushWolPoQ = function() {
    var keys = Object.keys(window._wolPoBatch); if (!keys.length) return;
    var items = keys.map(function(k){ var v = window._wolPoBatch[k]; return k + '|' + v.pw + '|' + v.pm; }).join(';');
    window._wolPoBatch = {};
    sendNodeCmd('wol_set_po|' + items, function() {
      if (typeof wolSetToast === 'function') wolSetToast('Saved Pushover settings (' + keys.length + ' device' + (keys.length>1?'s':'') + ')');
    });
  };
  window.saveWolDevPo = function(mac, selEl) {
    var row = selEl ? selEl.closest('tr') : null;
    var sels = row ? row.querySelectorAll('select[data-mac]') : new Array();
    var pw = '0', pm = '0';
    for (var i = 0; i < sels.length; i++) {
      if (sels[i].getAttribute('data-kind') === 'wol') pw = sels[i].value || '0';
      if (sels[i].getAttribute('data-kind') === 'mon') pm = sels[i].value || '0';
    }
    if (window.lastWolData && window.lastWolData.saved) {
      window.lastWolData.saved.forEach(function(s){
        if ((s.mac || '').toUpperCase() === mac.toUpperCase()) { s.po_wol = pw; s.po_mon = pm; }
        window._wolPoPin[mac.toUpperCase()] = {wol:pw, mon:pm, until:Date.now()+5000};
      });
    }
    window._wolPoBatch[mac.toUpperCase()] = {pw:pw, pm:pm};
    var lbl = selEl ? selEl.closest('label') : null;
    if (lbl) { var act = (selEl.value && selEl.value !== '0'); lbl.style.borderColor = act ? 'rgba(56,189,248,0.45)' : '#3b434b'; lbl.style.color = act ? '#79c0ff' : '#94a3b8'; }
    clearTimeout(window._wolPoTmr); window._wolPoTmr = setTimeout(window._flushWolPoQ, 400);
    if (typeof wolSetToast === 'function') wolSetToast('Saved Pushover preference for ' + mac);
  };
  window._emDigOn = false; window._emAlrtOn = false;
  window.syncEmDowState = function() {
    var m = document.getElementById('emDigestMode'), d = document.getElementById('emDigestDow'), w = document.getElementById('emDowWrap');
    var isOff = !m || m.value === 'off', isW = m && m.value === 'weekly';
    ['emDigestHour','emDigestMin'].forEach(function(id){ var el = document.getElementById(id); if (el) { el.disabled = isOff; if (el.parentNode) el.parentNode.style.opacity = isOff ? '0.42' : '1'; } });
    var sb = document.getElementById('emSecChecks'); if (sb) { sb.style.opacity = isOff ? '0.42' : '1'; sb.style.pointerEvents = isOff ? 'none' : 'auto'; }
    if (d) d.disabled = !isW; if (w) { w.style.opacity = isW ? '1' : '0.42'; w.style.pointerEvents = isW ? 'auto' : 'none'; }
    var aOn = !!window._emAlrtOn, ab = document.getElementById('emAlrtBody');
    if (ab) { ab.style.opacity = aOn ? '1' : '0.42'; ab.style.pointerEvents = aOn ? 'auto' : 'none'; }
  };
  window.toggleAlertsQuick = function(btn) { var cb = document.getElementById('emAlertsEn'); if (cb) { cb.checked = !window._emAlrtOn; window.saveEmailMod('alrt', btn); } };
  window.loadEmailModStatus = function() {
    fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
      if (!j) return;
      window._emDigOn = !!(j.amtm_ready && j.digest_mode !== 'off'); window._emAlrtOn = !!(j.amtm_ready && j.alerts_en);
      styleToggleBtn(document.getElementById('btnEmAlrtToggle'), 'Critical Alerts', window._emAlrtOn);
      updateCatBadges();
      var b = document.getElementById('emAmtmBanner');
      if (b) b.innerHTML = j.amtm_ready ? ('<b style="color:#3fb950;">amtm Mail: Ready</b> &nbsp;|&nbsp; <b>Recipient:</b> <code>' + escHtml(j.to || '') + '</code>') : '<b style="color:#e3b341;">amtm Mail Not Configured:</b> <code>amtm</code> and <code>amtm &rarr; em</code> (Email Settings) must be configured in SSH before sending reports or alerts.';
      var tBtn = document.getElementById('btnEmTest'); if (tBtn) tBtn.disabled = !j.amtm_ready;
      var dm = document.getElementById('emDigestMode'); if (dm) dm.value = j.digest_mode || 'off';
      var dh = document.getElementById('emDigestHour'); if (dh) dh.value = String(j.digest_hour || '8');
      var dmi = document.getElementById('emDigestMin'); if (dmi) dmi.value = String(j.digest_min || '0');
      var dw = document.getElementById('emDigestDow'); if (dw) dw.value = String(j.digest_dow || '0');
      if (window.syncEmDowState) window.syncEmDowState();
      var sMap = {}; String(j.sections || '').split(',').forEach(function(k){ if (k.trim()) sMap[k.trim()] = true; });
      var sBox = document.getElementById('emSecChecks');
      if (sBox) { sBox.innerHTML = ''; [['hw','Router & Node Hardware'],['wan','WAN & IPv6 Status'],['storage','Storage & USB Health'],['clients','Clients & Connected Devices'],['ccmerlin','ccMerlin Crons, Hooks & Services']].forEach(function(it){ sBox.appendChild(makeChkPill('em-sec-chk', it[0], it[1], '', !!sMap[it[0]])); }); }
      var ae = document.getElementById('emAlertsEn'); if (ae) ae.checked = !!j.alerts_en;
      var tm = document.getElementById('emTempMax'); if (tm) tm.value = j.temp_max || 85;
      var dkm = document.getElementById('emDiskMax'); if (dkm) dkm.value = j.disk_max || 85;
      var ao = document.getElementById('emAlertOff'); if (ao) { ao.checked = !!j.alert_offline; if (ao.parentNode && ao.parentNode.parentNode) ao.parentNode.parentNode.style.display = 'none'; }
      var cd = document.getElementById('emCdMin'); if (cd) cd.value = j.cooldown_min || 60;
      var ci = document.getElementById('emChkInt'); if (ci) ci.value = String(j.chk_int || '60');
      var svMap = {}; String(j.svc_alerts || 'crons,wol,ntp,lock,v6dns').split(',').forEach(function(k){ if (k.trim()) svMap[k.trim()] = true; });
      var ntpB = document.getElementById('btnSetNtpMod'), ntpOn = ntpB && ntpB.innerText.indexOf('Enabled') !== -1;
      var svBox = document.getElementById('emSvcAlertChecks');
      if (svBox) { if (svBox.previousSibling) svBox.previousSibling.textContent = 'Monitor Nodes, Services & Hooks:'; svBox.innerHTML = ''; [['node_off','Mesh / AP Node Offline'],['crons','Crons & Hooks'],['wol','WoL Relay (UDP:9)'],['ntp','NTP Relay (UDP:123)'],['lock','Admin Lock'],['v6dns','IPv6 DNS Sync'],['ssh','SSHD + Node SSH'],['portal','User Portal']].forEach(function(it){ var chk = (it[0] === 'node_off') ? !!j.alert_offline : !!svMap[it[0]]; svBox.appendChild(makeChkPill('em-svc-chk', it[0], it[1], '', chk)); }); }
      if (window.syncEmDowState) window.syncEmDowState();
      if (window.syncEmDowState) window.syncEmDowState();
    }).catch(function(){});
  };
  window.saveEmailMod = function(src, btn) {
    var origTxt = btn ? btn.innerText : '';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = (btn.id === 'btnEmAlrtToggle') ? 'Applying...' : 'Saving...'; }
    if (src === 'dig') {
      var dm = (document.getElementById('emDigestMode') && document.getElementById('emDigestMode').value) || 'off';
      var dh = (document.getElementById('emDigestHour') && document.getElementById('emDigestHour').value) || '8';
      var dmi = (document.getElementById('emDigestMin') && document.getElementById('emDigestMin').value) || '0';
      var dw = (document.getElementById('emDigestDow') && document.getElementById('emDigestDow').value) || '0';
      var cs = document.querySelectorAll('.em-sec-chk:checked'), sArr = new Array(); for (var i = 0; i < cs.length; i++) sArr.push(cs[i].value);
      sendNodeCmd('save_em_dig|' + dm + '|' + dh + '|' + dmi + '|' + dw + '|' + sArr.join(','), function() {
        setTimeout(function(){ window.loadEmailModStatus(); if (btn) { btn.disabled = false; btn.innerText = 'Saved!'; setTimeout(function(){ if (btn) btn.innerText = origTxt; }, 1200); } }, 900);
      });
    } else {
      var ae = (document.getElementById('emAlertsEn') && document.getElementById('emAlertsEn').checked) ? '1' : '0';
      var tm = (document.getElementById('emTempMax') && document.getElementById('emTempMax').value) || '85';
      var dkm = (document.getElementById('emDiskMax') && document.getElementById('emDiskMax').value) || '85';
      var ao = (document.getElementById('emAlertOff') && document.getElementById('emAlertOff').checked) ? '1' : '0';
      var cd = (document.getElementById('emCdMin') && document.getElementById('emCdMin').value) || '60';
      var ci = (document.getElementById('emChkInt') && document.getElementById('emChkInt').value) || '60';
      var svs = document.querySelectorAll('.em-svc-chk:checked'), svArr = new Array(); for (var i = 0; i < svs.length; i++) svArr.push(svs[i].value);
      sendNodeCmd('save_em_alrt|' + ae + '|' + tm + '|' + dkm + '|' + ao + '|' + cd + '|' + ci + '|' + svArr.join(','), function() {
        setTimeout(function(){ window._emAlrtOn = (ae === '1'); window.loadEmailModStatus(); if (btn) { btn.disabled = false; if (btn.id === 'btnEmAlrtToggle') { styleToggleBtn(btn, 'Critical Alerts', window._emAlrtOn); } else { btn.innerText = 'Saved!'; setTimeout(function(){ if (btn) btn.innerText = origTxt; }, 1200); } } }, 900);
      });
    }
  };
  window.testEmailMod = function(btn) {
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = 'Sending...'; }
    sendNodeCmd('test_email_mod', function() {
      setTimeout(function(){ window.loadEmailModStatus(); if (btn) { btn.disabled = false; btn.innerText = 'Sent!'; setTimeout(function(){ if (btn) btn.innerText = 'Send Test Email'; }, 2400); } }, 4200);
    });
  };
  window._v6DnsState = false;
  window.loadIpv6DnsStatus = function() {
    fetch('/user/cc_ipv6_dns.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
      if (!j) return; window._v6DnsState = !!j.enabled;
      styleToggleBtn(document.getElementById('btnModIpv6Dns'), 'IPv6 DNS Sync', !!j.enabled); updateCatBadges();
      var hC = (j.health || '').indexOf('Healthy') === 0 ? '#3fb950' : ((j.health || '').indexOf('Warn') === 0 ? '#f85149' : '#e3b341');
      var bx = document.getElementById('v6DnsMetaBox');
      if (bx) bx.innerHTML = '<b>Health Check:</b> <span style="color:' + hC + ';font-weight:700;">' + escHtml(j.health || 'Disabled') + '</span> &nbsp;|&nbsp; <b>Hooks:</b> <code>' + escHtml(j.hooks || 'Not Hooked') + '</code> &nbsp;|&nbsp; <b>WAN IPv6:</b> <code>' + escHtml(j.ipv6_service || 'disabled') + '</code><br><b>dnsmasq:</b> <code>' + escHtml(j.dnsmasq || 'N/A') + '</code> &nbsp;|&nbsp; <b>Unbound:</b> <code>' + escHtml(j.unbound || 'Not Installed') + '</code>';
    }).catch(function(){});
  };
  window.toggleIpv6DnsMod = function(btn) {
    var nxt = window._v6DnsState ? '0' : '1', want = (nxt === '1');
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    window.ccLockModButtons(true, btn);
    sendNodeCmd('toggle_ipv6_dns|' + nxt, function() {
      var t = 0, tm = setInterval(function() {
        t++; fetch('/user/cc_ipv6_dns.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
          if ((j && !!j.enabled === want) || t >= 20) {
            clearInterval(tm); window.ccLockModButtons(false); window._v6DnsState = want;
            if (btn) { btn.disabled = false; styleToggleBtn(btn, 'IPv6 DNS Sync', want); }
            window.loadIpv6DnsStatus(); window.loadEmailModStatus();
          }
        }).catch(function(){});
      }, 500);
    });
  };
  window._alEnabledState = false;
  window._alMacCatalog = new Array();
  window.alSyncMacPills = function() {
    var mi = document.getElementById('alBr0MacsIn');
    var pb = document.getElementById('alMacPillsBox');
    var lbl = document.getElementById('alMacDdLbl');
    if (!mi) return;
    var sel = {};
    String(mi.value || '').toUpperCase().split(',').forEach(function(m) {
      var k = m.trim();
      if (/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(k)) sel[k] = true;
    });
    var keys = Object.keys(sel), nMap = {};
    (window._alMacCatalog || new Array()).forEach(function(d) {
      nMap[d.mac] = d.name;
    });
    if (lbl) lbl.textContent = keys.length
      ? (keys.length + ' device MAC(s) selected — click to add/remove...')
      : 'Pick Online / Offline Devices to Block by MAC...';
    if (pb) {
      pb.innerHTML = '';
      keys.forEach(function(m) {
        var st = 'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;'
          + 'border-radius:999px;font-size:11.5px;background:rgba(56,189,248,0.14);'
          + 'border:1px solid #38bdf8;color:#f0f6fc;';
        var sp = el('span', {style:st}, '<strong>'
          + escHtml(nMap[m] || 'Custom MAC') + '</strong> '
          + '<code style="color:#7dd3fc;">' + m + '</code>');
        var xb = el('span', {style:'cursor:pointer;color:#ff7b72;font-weight:700;'}, '✕');
        xb.onclick = function(){ window.alToggleMacItem(m, false); };
        sp.appendChild(xb); pb.appendChild(sp);
      });
    }
    var cbs = document.querySelectorAll('.al-mac-dd-cb');
    for (var i = 0; i < cbs.length; i++) cbs[i].checked = !!sel[cbs[i].value];
  };
  window.alToggleMacItem = function(mac, on) {
    var mi = document.getElementById('alBr0MacsIn'); if (!mi) return;
    var map = {};
    String(mi.value || '').toUpperCase().split(',').forEach(function(m) {
      var k = m.trim();
      if (/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(k)) map[k] = true;
    });
    if (on) map[mac] = true; else delete map[mac];
    mi.value = Object.keys(map).join(','); window.alSyncMacPills();
  };
  window.alRenderMacMenu = function() {
    var lst = document.getElementById('alMacDdList');
    var sb = document.getElementById('alMacDdSearch');
    var q = ((sb && sb.value) || '').toLowerCase().trim();
    var mi = document.getElementById('alBr0MacsIn');
    if (!lst) return;
    var sel = {};
    String((mi && mi.value) || '').toUpperCase().split(',').forEach(function(m) {
      var k = m.trim(); if (k) sel[k] = true;
    });
    var items = (window._alMacCatalog || new Array()).filter(function(d) {
      return !q || (d.name + ' ' + d.mac + ' ' + d.ip + ' ' + d.st)
        .toLowerCase().indexOf(q) !== -1;
    });
    if (!items.length) {
      lst.innerHTML = '<div style="padding:10px 12px;color:#94a3b8;">No matches</div>';
      return;
    }
    lst.innerHTML = '';
    items.forEach(function(d) {
      var rs = 'display:flex;align-items:center;gap:9px;padding:7px 11px;'
        + 'cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.06);';
      var row = el('label', {style:rs});
      var cs = 'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;';
      var cb = el('input', {type:'checkbox', className:'al-mac-dd-cb', value:d.mac, style:cs});
      cb.checked = !!sel[d.mac];
      cb.onchange = function(){ window.alToggleMacItem(d.mac, this.checked); };
      var col = d.st === 'Online' ? '#3fb950' : '#94a3b8';
      var ih = '<div style="display:flex;justify-content:space-between;gap:8px;">'
        + '<strong style="font-size:12.5px;color:#f0f6fc;">' + escHtml(d.name) + '</strong>'
        + '<span style="font-size:11px;font-weight:700;color:' + col + ';">' + d.st + '</span></div>'
        + '<div style="font-family:Consolas,monospace;font-size:11.5px;color:#94a3b8;">'
        + d.mac + (d.ip ? (' • ' + escHtml(d.ip)) : '') + '</div>';
      row.appendChild(cb); row.appendChild(el('div', {style:'flex:1;min-width:0;'}, ih));
      lst.appendChild(row);
    });
  };
  window.alLoadMacCatalog = function() {
    var u1 = '/user/command_center_data.json?t=' + Date.now();
    var u2 = '/user/cc_historic_devices.json?t=' + Date.now();
    Promise.all([
      fetch(u1, {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; }),
      fetch(u2, {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; })
    ]).then(function(res) {
      var seen = {}, out = new Array();
      ((res[0] && res[0].clients) || new Array()).forEach(function(c) {
        var m = String(c.mac || '').toUpperCase();
        if (!m || seen[m]) return; seen[m] = true;
        out.push({mac:m, name:c.name || m, ip:c.ip || '', st:'Online'});
      });
      ((res[1] && res[1].known) || new Array()).forEach(function(k) {
        var m = String(k.mac || '').toUpperCase();
        if (!m || seen[m] || k.hidden || k.auto_hide) return; seen[m] = true;
        var st = (k.status === 'CONNECTED' ? 'Online' : 'Offline');
        out.push({mac:m, name:k.name || m, ip:k.ip || '', st:st});
      });
      out.sort(function(a, b) {
        if (a.st !== b.st) return a.st === 'Online' ? -1 : 1;
        return a.name.localeCompare(b.name);
      });
      window._alMacCatalog = out; window.alRenderMacMenu(); window.alSyncMacPills();
    });
  };
  window.alToggleMacMenu = function() {
    var m = document.getElementById('alMacDdMenu'); if (!m) return;
    m.style.display = (m.style.display === 'block' ? 'none' : 'block');
    if (m.style.display === 'block') window.alRenderMacMenu();
  };
  document.addEventListener('click', function(e) {
    var w = document.getElementById('alMacDdWrap'), m = document.getElementById('alMacDdMenu');
    if (m && w && !w.contains(e.target)) m.style.display = 'none';
  });
  window.toggleAdminLockQuick = function() { window.saveAdminLockSettings(window._alEnabledState ? '0' : '1'); };
  window.syncAdminLockDim = function() {
    var bd = document.getElementById('alCfgInner');
    var sb = document.getElementById('btnSaveAdminLock');
    if (bd) {
      bd.style.opacity = window._alEnabledState ? '1' : '0.42';
      bd.style.pointerEvents = window._alEnabledState ? 'auto' : 'none';
    }
    if (sb) {
      sb.disabled = !window._alEnabledState;
      sb.style.opacity = window._alEnabledState ? '1' : '0.45';
    }
  };
  window.loadAdminLockStatus = function() {
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
        if (!j) return;
        window._alEnabledState = !!j.enabled;
        styleToggleBtn(document.getElementById('btnSetAdminLockMod'), 'Admin Lock', !!j.enabled);
        var enf = document.getElementById('alEnfSub');
        if (enf) {
          enf.style.display = j.enabled ? 'inline-block' : 'none';
          enf.textContent = 'Enforcing Lockdown Rules: ' + (j.rules || 0);
        }
        window.syncAdminLockDim();
        updateCatBadges();
        var sV = {};
        String(j.ifaces || '').split(',').forEach(function(x){
          var k = x.trim(); if (k) sV[k] = true;
        });
        var vBox = document.getElementById('alVlanChecks'), vList = j.vlan_list || new Array();
        if (vBox) {
          vBox.innerHTML = '';
          if (!vList.length) vBox.textContent = 'No isolated VLAN bridges detected.';
          else vList.forEach(function(it) {
            var sub = it.ifc + (it.sub ? (' • ' + it.sub) : '');
            vBox.appendChild(makeChkPill('al-vlan-chk', it.ifc, it.ssid, sub, !!sV[it.ifc]));
          });
        }
        var knownV = {}; vList.forEach(function(v){ knownV[v.ifc] = true; });
        var extraIfs = String(j.ifaces || '').split(',').filter(function(x){
          return x && !knownV[x.trim()];
        }).join(',');
        var ii = document.getElementById('alIfacesIn'); if (ii) ii.value = extraIfs;
        var si = document.getElementById('alSubnetsIn'); if (si) si.value = j.subnets || '';
        var mi = document.getElementById('alBr0MacsIn'); if (mi) mi.value = j.br0_macs || '';
        window.alLoadMacCatalog();
        var sel = {};
        String(j.br0_ifaces || '').split(',').forEach(function(x){
          var k = x.trim(); if (k) sel[k] = true;
        });
        var box = document.getElementById('alBr0SsidChecks'), bl = j.br0_list || new Array();
        var mainSub = (bl[0] && bl[0].sub) ? bl[0].sub : '192.168.50.0/24';
        if (box) {
          box.innerHTML = '';
          if (!bl.length) box.textContent = 'No Wi-Fi VAPs detected on br0.';
          else bl.forEach(function(it) {
            var sub2 = it.ifc + (it.sub ? (' • ' + it.sub) : '');
            box.appendChild(makeChkPill('al-br0-chk', it.ifc, it.ssid, sub2, !!sel[it.ifc]));
          });
        }
        var apSel = {};
        String(j.ap_ifaces || '').split(',').forEach(function(x){
          var k = x.trim(); if (k) apSel[k] = true;
        });
        var apWrap = document.getElementById('alApWrap');
        var apBox = document.getElementById('alApChecks'), apl = j.ap_list || new Array();
        if (apWrap && apBox) {
          apBox.innerHTML = '';
          apWrap.style.opacity = apl.length ? '1' : '0.45';
          apWrap.style.pointerEvents = (apl.length && window._alEnabledState) ? 'auto' : 'none';
          if (!apl.length) {
            apBox.innerHTML = '<span style="color:var(--cc-subtext);font-style:italic;">'
              + 'No Standalone AP / Repeater nodes detected (AiMesh nodes are covered above).'
              + '</span>';
          } else {
            apl.forEach(function(it) {
              var sub3 = it.node.replace(/_/g, ' ') + ' • ' + it.ifc + ' • ' + mainSub;
              apBox.appendChild(makeChkPill('al-ap-chk', it.key, it.ssid, sub3, !!apSel[it.key]));
            });
          }
        }
        var pArr = String(j.ports || '80,8443,22').split(',').filter(Boolean);
        var guiP = (pArr.length >= 2) ? (pArr[0] + '/' + pArr[1]) : (pArr[0] || '80/8443');
        var sshP = (pArr.length >= 3) ? pArr.slice(2).join('/') : '22';
        ['1','2','3'].forEach(function(n){
          var g = document.getElementById('alGuiPorts' + n);
          var s = document.getElementById('alSshPorts' + n);
          if (g) g.innerText = '(' + guiP + ')';
          if (s) s.innerText = '(' + sshP + ')';
        });
        var tList = Array.isArray(j.target_list) ? j.target_list : new Array();
        var priNm = (tList[0] && tList[0].name) ? tList[0].name.replace(/_/g, ' ') : 'Primary Router';
        var priRows = new Array(), nodeRowsMap = {};
        vList.forEach(function(v){
          if (sV[v.ifc]) priRows.push({s:v.ssid, m:v.ifc + ' • ' + (v.sub || 'VLAN')});
        });
        bl.forEach(function(b){
          if (sel[b.ifc]) priRows.push({s:b.ssid, m:b.ifc + ' • ' + (b.sub || mainSub)});
        });
        apl.forEach(function(a){
          if (!apSel[a.key]) return;
          var nn = a.node.replace(/_/g, ' ');
          nodeRowsMap[a.ip] = nodeRowsMap[a.ip] || new Array();
          nodeRowsMap[a.ip].push({s:a.ssid, m:a.ifc + ' • ' + mainSub});
        });
        var macArr = String(j.br0_macs || '').split(',').map(function(x){ return x.trim(); }).filter(Boolean);
        var apStatMap = {};
        var apRuleTot = 0;
        String(j.ap_status || '').split(',').forEach(function(seg){
          var p = seg.trim().split(':');
          if (p.length >= 2) apStatMap[p[0].trim()] = p.slice(1).join(':').trim();
          var rm = seg.match(/(\d+)\s+rules/);
          if (rm) apRuleTot += parseInt(rm[1], 10);
        });
        var mt = document.getElementById('alMetaSummary');
        if (mt) {
          var cards = tList.map(function(t, idx) {
            var cleanNm = String(t.name || '').replace(/_/g, ' ');
            var isPri = (t.role === 'Primary Router' || idx === 0);
            var rCol = isPri ? '#58a6ff' : '#d2a8ff';
            var bdTop = isPri ? '#388bfd' : '#a371f7';
            var pts = String(t.ports || '').split(',');
            var wLine = (pts[0] || ('WebUI ' + guiP)).trim().replace(/^WebUI\s+/i, 'WebUI: ');
            var sLine = (pts[1] || ('SSH ' + sshP)).trim().replace(/^SSH\s+/i, 'SSH: ');
            var rList = isPri ? priRows : (nodeRowsMap[t.ip] || new Array());
            var bodyH = rList.length ? rList.map(function(r){
              return '<div style="display:flex;justify-content:space-between;align-items:center;'
                + 'gap:10px;padding:5px 0;border-bottom:1px dashed rgba(255,255,255,0.07);">'
                + '<strong style="color:#f0f6fc;font-size:14.5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">' + escHtml(r.s) + '</strong>'
                + '<span style="color:#c9d1d9;font-family:Consolas,monospace;font-size:12.5px;text-align:right;white-space:nowrap;flex-shrink:0;">'
                + escHtml(r.m) + '</span></div>';
            }).join('') : '<div style="color:#8b949e;font-size:13px;font-style:italic;padding:5px 0;">'
              + 'No Wi-Fi/VLAN interfaces selected on this unit</div>';
            if (macArr.length) {
              bodyH += '<div style="padding-top:5px;font-size:12px;color:#7dd3fc;">'
                + '<strong>Blocked MACs (' + macArr.length + '):</strong> '
                + '<span style="font-family:Consolas,monospace;">' + escHtml(macArr.join(', '))
                + '</span></div>';
            }
            var priRules = Math.max(0, (j.rules || 0) - apRuleTot);
            var footH = isPri
              ? (j.enabled ? '<div style="margin-top:auto;padding-top:6px;border-top:1px solid rgba(255,255,255,0.08);font-size:12px;color:#79c0ff;"><strong>Router Sync:</strong> ' + priRules + ' rules active</div>' : '')
              : (apStatMap[t.ip] ? '<div style="margin-top:auto;padding-top:6px;border-top:1px solid rgba(255,255,255,0.08);font-size:12px;color:#d2a8ff;"><strong>Node Sync:</strong> ' + escHtml(apStatMap[t.ip]) + '</div>' : '');
            return '<div style="background:rgba(255,255,255,0.03);border:1px solid #3b434b;'
              + 'border-top:2px solid ' + bdTop + ';border-radius:7px;padding:10px 12px;display:flex;flex-direction:column;'
              + 'opacity:' + (j.enabled ? '1' : '0.68') + ';">'
              + '<div style="display:flex;justify-content:space-between;align-items:flex-start;'
              + 'gap:10px;padding-bottom:8px;margin-bottom:6px;border-bottom:1px solid rgba(255,255,255,0.1);">'
              + '<div><div style="font-size:14.5px;font-weight:700;color:' + rCol + ';">'
              + escHtml(cleanNm) + '</div>'
              + '<div style="font-size:12.5px;color:#c9d1d9;font-family:Consolas,monospace;margin-top:2px;">'
              + escHtml(t.ip) + '</div></div>'
              + '<div style="text-align:right;font-family:Consolas,monospace;font-size:12.5px;'
              + 'color:#e6edf3;line-height:1.45;"><div>' + escHtml(wLine) + '</div>'
              + '<div style="color:#c9d1d9;">' + escHtml(sLine) + '</div></div></div>'
              + bodyH + footH + '</div>';
          }).join('');
          mt.innerHTML = '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(295px,1fr));'
            + 'gap:10px;">' + cards + '</div>';
        }
      }).catch(function(){});
  };
  window.saveAdminLockSettings = function(forceEn, sBtn) { window._alSaveBtn = sBtn || null;
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0'), want = (en === '1');
    var vChks = document.querySelectorAll('.al-vlan-chk:checked'), vArr = new Array();
    for (var vi = 0; vi < vChks.length; vi++) vArr.push(vChks[vi].value);
    var chks = document.querySelectorAll('.al-br0-chk:checked'), bIfcs = new Array();
    var apChks = document.querySelectorAll('.al-ap-chk:checked'), apIfcs = new Array();
    for (var ai = 0; ai < apChks.length; ai++) apIfcs.push(apChks[ai].value);
    for (var i = 0; i < chks.length; i++) bIfcs.push(chks[i].value);
    var bMacs = (document.getElementById('alBr0MacsIn') && document.getElementById('alBr0MacsIn').value || '').replace(/[|\r\n ]/g, '');
    var exIf = (document.getElementById('alIfacesIn') && document.getElementById('alIfacesIn').value || '').replace(/[|\r\n ]/g, '');
    var exSb = (document.getElementById('alSubnetsIn') && document.getElementById('alSubnetsIn').value || '').replace(/[|\r\n ]/g, '');
    var ifcs = vArr.concat(exIf ? exIf.split(',') : new Array()).join(',');
    var subs = exSb ? exSb.split(',').join(',') : '';
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn && (forceEn === '0' || forceEn === '1')) { if (typeof lockBtnW === 'function') lockBtnW(tBtn); tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    window.ccLockModButtons(true, tBtn);
    var origBtn = (window._alSaveBtn && window._alSaveBtn.innerText) || 'Save Lockdown Rules';
    if (window._alSaveBtn) { lockBtnW(window._alSaveBtn); window._alSaveBtn.disabled = true; window._alSaveBtn.innerText = 'Saving...'; }
    sendNodeCmd('save_admin_lock|' + en + '|custom|' + bIfcs.join(',') + '|' + bMacs + '|' + ifcs + '|' + subs + '|' + apIfcs.join(','), function() {
      var t = 0, tm = setInterval(function() {
        t++; fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
          if ((j && !!j.enabled === want && !window._alSaveBtn) || (j && window._alSaveBtn && t >= 4) || t >= 22) {
            clearInterval(tm); window.ccLockModButtons(false); window._alEnabledState = want;
            if (window._alSaveBtn) { window._alSaveBtn.disabled = false; window._alSaveBtn.innerText = 'Saved!'; setTimeout(function(){ if (window._alSaveBtn) window._alSaveBtn.innerText = origBtn; }, 1200); window._alSaveBtn = null; }
            if (tBtn) { tBtn.disabled = false; styleToggleBtn(tBtn, 'Admin Lock', want); }
            window.loadAdminLockStatus();
          }
        }).catch(function(){});
      }, 550);
    });
  };
  function mkCat(key, color, title, sub, badgeCls, badgeTxt, openDef) {
    var sv = null; try { sv = localStorage.getItem('cc_mod_cat_' + key); } catch (e) {}
    var isOpen = (sv === '1') ? true : ((sv === '0') ? false : !!openDef);
    var wrap = el('div', {style:'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid ' + color + ';border-radius:10px;margin-bottom:12px;overflow:hidden;'});
    var hdr = el('div', {style:'display:flex;justify-content:space-between;align-items:center;gap:10px;padding:11px 15px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;'});
    hdr.onclick = function() { window.ccToggleModCat(key); };
    var left = el('div', {style:'display:flex;align-items:center;gap:10px;flex-wrap:wrap;flex:1;'});
    left.appendChild(el('strong', {style:'color:#fff;font-size:15px;'}, title));
    left.appendChild(el('span', {id:'modCatBadge_' + key, className:'badge ' + badgeCls, style:'margin:0;'}, badgeTxt));
    left.appendChild(el('div', {style:'width:100%;font-size:12.5px;color:var(--cc-subtext);margin-top:2px;'}, sub));
    var rightBtn = el('span', {id:'modCatBtn_' + key, className:'cc-sec-hint', style:'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;flex-shrink:0;'}, isOpen ? '▼ Collapse' : '▶ Expand');
    hdr.appendChild(left); hdr.appendChild(rightBtn);
    var body = el('div', {id:'modCatBody_' + key, style:'display:' + (isOpen ? 'block' : 'none') + ';padding:14px 15px;border-top:1px solid rgba(255,255,255,0.08);'});
    wrap.appendChild(hdr); wrap.appendChild(body);
    return {wrap:wrap, body:body};
  }
  function jmpBtn(id, tab, lbl) {
    return '<button type="button" id="' + id + '" class="cc-btn" style="display:none;'
      + 'padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" '
      + 'onclick="switchMainTab(&quot;' + tab + '&quot;)">' + lbl + ' &rarr;</button>';
  }
  function setupModulesPlugin() {
    try {
      var setBtn = document.getElementById('mainTabSet');
      var nav = document.querySelector('.cc-nav-bar');
      if (!setBtn || !nav || document.getElementById('mainTabMod')) return;
      var scrBtn = document.getElementById('mainTabScr');
      if (scrBtn) scrBtn.innerHTML = 'Scripts &amp; Logs';
      var uBtn = document.querySelector('button[onclick*="uninstallCcMerlin"]');
      if (uBtn) {
        uBtn.style.marginLeft = 'auto';
        if (uBtn.previousElementSibling) uBtn.previousElementSibling.style.flex = '1 1 260px';
      }
      var mBtn = el('button', {type:'button', id:'mainTabMod', className:'cc-nav-tab',
        style:'height:28px;line-height:1;padding:0 14px !important;font-size:12.5px !important;'
          + 'display:inline-flex;align-items:center;justify-content:center;box-sizing:border-box;'},
        'Modules');
      mBtn.onclick = function() { switchMainTab('MODULES'); };
      setBtn.parentNode.insertBefore(mBtn, setBtn);

      var alNav = el('button', {type:'button', id:'mainTabAl', className:'cc-nav-tab',
        style:'display:none;padding:8px 14px !important;'}, 'Admin Lock');
      alNav.onclick = function() { switchMainTab('ADMINLOCK'); };
      var emNav = el('button', {type:'button', id:'mainTabEm', className:'cc-nav-tab',
        style:'display:none;padding:8px 14px !important;'}, 'Notifications');
      var netNav = el('button', {type:'button', id:'mainTabNet', className:'cc-nav-tab',
        style:'display:none;padding:8px 14px !important;'}, 'Network Services');
      netNav.onclick = function() { switchMainTab('NETWORK'); };
      emNav.onclick = function() { switchMainTab('EMAIL'); };
      var wolBtn = document.getElementById('mainTabWol');
      if (wolBtn && wolBtn.nextSibling) nav.insertBefore(alNav, wolBtn.nextSibling); else nav.appendChild(alNav);
      nav.appendChild(emNav);
      var devBtn = document.getElementById('mainTabDev');
      if (devBtn && devBtn.nextSibling) nav.insertBefore(netNav, devBtn.nextSibling); else nav.appendChild(netNav);

      var pane = el('div', {id:'tabModules', style:'display:none;padding-top:4px;'});
      var paneAl = el('div', {id:'tabAdminLock', style:'display:none;padding-top:4px;'});
      var paneEm = el('div', {id:'tabEmail', style:'display:none;padding-top:4px;'});
      var paneNet = el('div', {id:'tabNetwork', style:'display:none;padding-top:4px;'});
      nav.parentNode.insertBefore(paneEm, nav.nextSibling);
      nav.parentNode.insertBefore(paneNet, nav.nextSibling);
      nav.parentNode.insertBefore(paneAl, nav.nextSibling);
      nav.parentNode.insertBefore(pane, nav.nextSibling);

      var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;'
        + 'color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;'
        + 'padding:6px 10px;font-size:12.5px;outline:none;color-scheme:dark;';
      var mBox = 'background:rgba(26,32,40,0.72);border:1px solid #3b434b;'
        + 'border-radius:8px;padding:12px 14px;';
      var sDiv = 'padding-top:12px;margin-top:12px;border-top:1px solid rgba(255,255,255,0.09);';

      pane.appendChild(el('div', {style:'background:var(--cc-card);border:1px solid #3b434b;'
        + 'border-left:3px solid var(--cc-accent);border-radius:8px;padding:12px 15px;'
        + 'margin-bottom:12px;'},
        '<strong style="color:var(--cc-text);font-size:15.5px;">ccMerlin Modules</strong>'
        + '<div style="color:var(--cc-subtext);font-size:14px;margin-top:4px;line-height:1.5;">'
        + 'Enable or disable optional tabs, firewall protections, network relays, and email '
        + 'alerts. Enabled modules automatically populate their dedicated top tab or live Health '
        + 'card &mdash; disabling hides unused tabs and stops background daemons.</div>'));

      var cSec = mkCat('sec', '#38bdf8', 'Security & Access Control',
        'Firewall lockdown & Parental Controls session enforcement', 'b-iot', '1 / 2 Active', true);
      cSec.body.innerHTML = [
        '<div style="' + mBox + 'margin-bottom:10px;display:flex;justify-content:space-between;'
          + 'align-items:center;flex-wrap:wrap;gap:10px;">',
        '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">'
          + 'Guest / IoT Admin GUI &amp; SSH Lockdown</strong>',
        locPill('Adds Top Tab: Admin Lock'),
        '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
          + 'Blocks Guest/IoT VLANs, selected Wi-Fi SSIDs, and untrusted device MACs from '
          + 'Router &amp; Node Admin WebUI and SSH via an isolated <code>CC_ADMIN_LOCK</code> '
          + 'chain while keeping local LAN cross-talk open.</div></div>',
        '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
          + jmpBtn('jmpModAl', 'ADMINLOCK', 'Open Tab'),
        '<button type="button" id="btnSetAdminLockMod" class="cc-btn" '
          + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
          + 'onclick="toggleAdminLockQuick()">Admin Lock: Loading...</button></div></div>',
        '<div style="' + mBox + 'display:flex;justify-content:space-between;'
          + 'align-items:center;flex-wrap:wrap;gap:10px;">',
        '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">'
          + 'Dynamic Time Scheduling &amp; Active Session Flusher</strong>',
        locPill('Adds Top Tab: Time Scheduling + Parental Controls Link'),
        '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
          + 'Immediately severs active IPv4/IPv6 conntrack &amp; hardware-accelerated '
          + 'game/video/call flows when a Parental Controls block window starts.</div></div>',
        '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
          + jmpBtn('jmpModSched', 'SCHED', 'Open Tab'),
        '<button type="button" id="btnModSchedTab" class="cc-btn" '
          + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
          + 'onclick="toggleTabModule(&quot;sched&quot;,this)">Time Sched: Loading...</button>'
          + '</div></div>'
      ].join('');
      pane.appendChild(cSec.wrap);

      var cNet = mkCat('net', '#2dd4bf', 'Network, VPN & Time Services',
        'Wake-on-LAN relay, local NTP relay & DNS helpers', 'b-reg', '2 / 3 Active', true);
      cNet.body.innerHTML = [
        '<div style="' + mBox + 'margin-bottom:10px;display:flex;justify-content:space-between;'
          + 'align-items:center;flex-wrap:wrap;gap:10px;">',
        '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">'
          + 'VPN Wake-on-LAN Relay &amp; Watchdog (UDP:9)</strong>',
        locPill('Adds Top Tab: VPN Wake on LAN'),
        '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
          + 'Relays Layer-3 routed Wake-on-LAN magic packets across WireGuard, OpenVPN, IPsec, '
          + 'and LAN unicast via supervised <code>socat</code> listeners.</div></div>',
        '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
          + jmpBtn('jmpModWol', 'WOL', 'Open Tab'),
        '<button type="button" id="btnModWolTab" class="cc-btn" '
          + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
          + 'onclick="toggleTabModule(&quot;wol&quot;,this)">VPN WoL: Loading...</button>'
          + '</div></div>'
      ].join('');
      var ntpBtn = document.getElementById('btnSetNtpMod');
      if (ntpBtn) {
        var oldCard = ntpBtn.closest('div[style*="border-radius:8px"]');
        var row = el('div', {style:mBox + 'display:flex;justify-content:space-between;'
          + 'align-items:center;flex-wrap:wrap;gap:10px;'});
        row.appendChild(el('div', {style:'flex:1;min-width:240px;'},
          '<strong style="color:#fff;font-size:15px;">'
          + 'Guest / IoT Dual-Stack NTP Relay (UDP:123)</strong>'
          + locPill('Adds Top Tab: Network Services')
          + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
          + 'Runs lightweight IPv4 &amp; IPv6 <code>socat</code> relays on isolated '
          + 'Guest/IoT/VPN bridges so smart devices sync time locally without WAN NTP leaks.'
          + '</div>'));
        var rAct = el('div', {style:'display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;'},
          jmpBtn('jmpModNtp', 'NETWORK', 'Open Tab'));
        ntpBtn.style.minWidth = '176px'; rAct.appendChild(ntpBtn);
        row.appendChild(rAct); cNet.body.appendChild(row);
        if (oldCard) oldCard.style.display = 'none';
      }
      var v6Row = el('div', {style:mBox + 'margin-top:10px;display:flex;'
        + 'justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;'});
      v6Row.innerHTML = '<div style="flex:1;min-width:240px;"><strong style="color:#fff;'
        + 'font-size:15px;">IPv6 DNS Sync (dnsmasq &amp; Unbound)</strong>'
        + locPill('Adds Top Tab: Network Services')
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
        + 'Automatically keeps <code>dnsmasq</code> (<code>filter-AAAA</code> &amp; '
        + '<code>local=/ip6.arpa/</code>) and Unbound (<code>do-ip6</code> &amp; '
        + '<code>private-address: ::/0</code>) aligned with WAN IPv6 state.</div></div>'
        + '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
        + jmpBtn('jmpModV6', 'NETWORK', 'Open Tab')
        + '<button type="button" id="btnModIpv6Dns" class="cc-btn" '
        + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
        + 'onclick="toggleIpv6DnsMod(this)">IPv6 DNS Sync: Loading...</button></div>';
      cNet.body.appendChild(v6Row);
      pane.appendChild(cNet.wrap);
      var cSys = mkCat('sys', '#a371f7', 'System Files & Diagnostics',
        'Custom script editor, hook inspector, config backups & logs', 'b-reg', '1 / 1 Active', true);
      cSys.body.innerHTML = '<div style="' + mBox + 'display:flex;justify-content:space-between;'
        + 'align-items:center;flex-wrap:wrap;gap:10px;">'
        + '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">'
        + 'Scripts, Hooks &amp; Logs Manager</strong>'
        + locPill('Adds Top Tab: Scripts &amp; Logs')
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
        + 'Inspect Asuswrt-Merlin event hooks, edit custom scripts &amp; configs with '
        + 'automatic backups and <code>sh -n</code> validation, and view logs.</div></div>'
        + '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
        + jmpBtn('jmpModScr', 'SCRIPTS', 'Open Tab')
        + '<button type="button" id="btnModScriptsTab" class="cc-btn" '
        + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
        + 'onclick="toggleTabModule(&quot;scripts&quot;,this)">Scripts Tab: Loading...</button>'
        + '</div></div>';
      pane.appendChild(cSys.wrap);

      var cAlrt = mkCat('alrt', '#e3b341', 'Alerts & Health Reports',
        'Scheduled HTML health digests & critical threshold alerts via amtm Mail',
        'b-iot', '0 / 1 Active', true);
      cAlrt.body.innerHTML = '<div style="' + mBox + 'display:flex;justify-content:space-between;'
        + 'align-items:center;flex-wrap:wrap;gap:10px;">'
        + '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">'
        + 'Scheduled HTML Health Digests &amp; Critical Threshold Alerts</strong>'
        + locPill('Adds Top Tab: Notifications')
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
        + 'Send scheduled Daily/Weekly HTML router, node, &amp; USB health digests plus '
        + 'automatic critical CPU/RAM/Disk/Service alerts via <code>amtm</code> Mail.</div></div>'
        + '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
        + jmpBtn('jmpModEm', 'EMAIL', 'Open Tab')
        + '<button type="button" id="btnModEmailTab" class="cc-btn" '
        + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
        + 'onclick="toggleTabModule(&quot;email&quot;,this)">Notifications: Loading...</button>'
        + '</div></div>'
        + '<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:10px 12px;background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:8px;margin-top:10px;">'
        + '<div style="flex:1;min-width:240px;"><strong style="color:#f0f6fc;font-size:14.5px;">Pushover Instant Alerts &amp; Self-Service User Portal</strong>'
        + locPill('Enhances: Notifications, VPN WoL &amp; Network Services')
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Enable multi-profile Pushover notifications (router/node/SSH health, Time Schedule bypass, WoL results, &amp; manual PC Power-On monitoring) plus the optional LAN/VPN Self-Service Portal. Saved profiles &amp; keys are preserved when disabled.</div></div>'
        + '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
        + jmpBtn('jmpModPo', 'EMAIL', 'Configure')
        + '<button type="button" id="btnModPushoverTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;pushover&quot;,this)">Pushover: Loading...</button>'
        + '</div></div>';
      pane.appendChild(cAlrt.wrap);

      paneAl.innerHTML = [
        '<div style="background:var(--cc-card);border:1px solid #48545a;'
          + 'border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;">',
        '<div style="display:flex;justify-content:space-between;align-items:flex-start;'
          + 'flex-wrap:wrap;gap:12px;">',
        '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15.5px;">'
          + 'Guest / IoT Admin GUI &amp; SSH Lockdown</strong>',
        '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:6px;line-height:1.5;">'
          + 'Blocks Guest/IoT VLANs, selected Wi-Fi SSIDs, and untrusted device MACs from '
          + 'reaching Router &amp; Node Admin WebUI and SSH via an isolated '
          + '<code>CC_ADMIN_LOCK</code> chain while keeping local LAN cross-talk open '
          + '(AP Isolation: OFF, unless device cross-talk is not wanted).</div></div>',
        '<div style="display:flex;flex-direction:column;align-items:center;gap:8px;">',
        '<span id="alEnfSub" style="display:none;padding:4px 12px;border-radius:999px;'
          + 'font-size:12px;font-weight:700;letter-spacing:0.2px;text-align:center;'
          + 'background:rgba(63,185,80,0.14);border:1px solid rgba(63,185,80,0.45);'
          + 'color:#3fb950;"></span></div></div>',
        '<div style="display:flex;justify-content:space-between;align-items:flex-end;'
          + 'gap:10px;margin-top:10px;margin-bottom:6px;">',
        '<span style="font-size:12.5px;font-weight:700;color:#c9d1d9;letter-spacing:0.2px;">'
          + 'Protected Routers, Active Interfaces &amp; Blocked Ports</span></div>',
        '<div id="alMetaSummary" style="background:rgba(0,0,0,0.28);border:1px solid #3b434b;'
          + 'border-radius:8px;padding:10px;">Loading lockdown status...</div>',
        '<div id="alCfgBox" style="display:block;margin-top:14px;padding-top:13px;'
          + 'border-top:1px solid rgba(255,255,255,0.12);"><div id="alCfgInner">',
        '<div><div style="display:flex;justify-content:space-between;align-items:center;'
          + 'gap:10px;margin-bottom:4px;">',
        '<div style="font-size:14px;font-weight:700;color:#38bdf8;">'
          + '1. Same-Subnet (<code>br0</code>) Wi-Fi SSIDs &amp; Device MACs</div>',
        '<button type="button" id="btnSaveAdminLock" class="cc-btn refresh" '
          + 'style="padding:5px 14px;font-size:12.5px;flex-shrink:0;" '
          + 'onclick="saveAdminLockSettings(null,this)">Save Lockdown Rules</button></div>',
        '<div style="font-size:13px;color:var(--cc-subtext);line-height:1.5;margin-bottom:9px;">'
          + 'Blocks selected main-subnet IoT SSIDs or specific device MACs from Admin WebUI '
          + '<span id="alGuiPorts1">(80/8443)</span> and SSH '
          + '<span id="alSshPorts1">(22)</span> at Layer 2 while preserving mDNS/casting/speaker '
          + 'groups. <em style="color:#e3b341;">(Leave your personal admin SSIDs and wired VLANs '
          + 'unchecked.)</em></div>',
        '<div id="alBr0SsidChecks" style="display:flex;flex-wrap:wrap;gap:8px;'
          + 'margin-bottom:9px;font-size:13px;">Detecting SSIDs...</div>',
        '<div id="alMacDdWrap" style="position:relative;margin-bottom:7px;">',
        '<button type="button" style="' + iS + 'display:flex;justify-content:space-between;'
          + 'align-items:center;cursor:pointer;font-size:13px;" '
          + 'onclick="window.alToggleMacMenu()"><span id="alMacDdLbl">'
          + 'Pick Online / Offline Devices to Block by MAC...</span>'
          + '<span style="font-size:11px;color:#94a3b8;">&#9662;</span></button>',
        '<div id="alMacDdMenu" style="display:none;position:absolute;top:calc(100% + 4px);'
          + 'left:0;right:0;max-height:280px;background:#1c2128;border:1px solid #484f58;'
          + 'border-radius:8px;box-shadow:0 8px 24px rgba(0,0,0,0.7);z-index:99;overflow:hidden;">',
        '<div style="padding:8px;border-bottom:1px solid #30363d;background:#161b22;">'
          + '<input type="text" id="alMacDdSearch" '
          + 'placeholder="Search online &amp; offline device name, MAC, IP..." '
          + 'style="' + iS + 'font-size:13px;" oninput="window.alRenderMacMenu()"></div>',
        '<div id="alMacDdList" style="max-height:220px;overflow-y:auto;"></div></div></div>',
        '<div id="alMacPillsBox" style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:7px;"></div>',
        '<input type="text" id="alBr0MacsIn" '
          + 'placeholder="Or type/paste extra MACs (AA:BB:CC:DD:EE:FF,...)" '
          + 'style="' + iS + 'font-size:13px;" oninput="window.alSyncMacPills()"></div>',
        '<div style="' + sDiv + '"><div style="font-size:14px;font-weight:700;'
          + 'color:#2dd4bf;margin-bottom:4px;">2. Isolated Guest / IoT VLAN Bridges &amp; Subnets</div>',
        '<div style="font-size:13px;color:var(--cc-subtext);line-height:1.5;margin-bottom:9px;">'
          + 'Leave ASUS <em>AP Isolated</em> <strong>OFF</strong> so devices on that VLAN can '
          + 'cross-talk locally while blocking Admin WebUI <span id="alGuiPorts2">(80/8443)</span> '
          + 'and SSH <span id="alSshPorts2">(22)</span> at Layer 3:</div>',
        '<div id="alVlanChecks" style="display:flex;flex-wrap:wrap;gap:8px;'
          + 'margin-bottom:9px;font-size:13px;">Detecting VLANs...</div>',
        '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:10px;">',
        '<div><label style="display:block;font-size:12px;font-weight:700;color:#c9d1d9;'
          + 'margin-bottom:4px;">Extra Custom Interfaces</label><input type="text" '
          + 'id="alIfacesIn" placeholder="Optional extra interfaces" '
          + 'style="' + iS + 'font-size:13px;"></div>',
        '<div><label style="display:block;font-size:12px;font-weight:700;color:#c9d1d9;'
          + 'margin-bottom:4px;">Extra Custom Subnets</label><input type="text" '
          + 'id="alSubnetsIn" placeholder="Optional extra CIDRs" '
          + 'style="' + iS + 'font-size:13px;"></div></div></div>',
        '<div id="alApWrap" style="' + sDiv + '"><div style="font-size:14px;font-weight:700;'
          + 'color:#d2a8ff;margin-bottom:4px;">3. Managed Standalone AP / Repeater Wi-Fi</div>',
        '<div style="font-size:13px;color:var(--cc-subtext);line-height:1.5;margin-bottom:9px;">'
          + 'AiMesh nodes trunk VLANs automatically above. For Standalone APs or Repeaters, '
          + 'select any Wi-Fi SSIDs below to block Admin WebUI '
          + '<span id="alGuiPorts3">(80/8443)</span> and SSH '
          + '<span id="alSshPorts3">(22)</span> via SSH (automatically disables Flow Cache '
          + 'on that AP while active and restores it when disabled):</div>',
        '<div id="alApChecks" style="display:flex;flex-wrap:wrap;gap:8px;font-size:13px;"></div></div>',
        '</div></div></div>'
      ].join('');
      var hrs = '';
      for (var h = 0; h < 24; h++) {
        var ap = h === 0 ? '12 AM' : (h < 12 ? h + ' AM' : (h === 12 ? '12 PM' : (h - 12) + ' PM'));
        hrs += '<option value="' + h + '">' + ap + '</option>';
      }
      var mins = '';
      for (var m = 0; m < 60; m++) {
        var ms = (m < 10 ? '0' : '') + m;
        mins += '<option value="' + m + '">:' + ms + '</option>';
      }
      var emCard = 'background:var(--cc-card);border:1px solid #48545a;border-radius:10px;padding:14px 16px;';
      paneEm.innerHTML = '<div style="' + emCard + 'border-top:3px solid #e3b341;margin-bottom:12px;">'
        + '<div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;">'
        + '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15.5px;">'
        + 'Scheduled HTML Health Digest</strong>'
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
        + 'Sends a customizable HTML router, node, storage, and <code>ccMerlin</code> health '
        + 'report on your schedule. <em>Requires <code>amtm</code> Email Settings '
        + '(<code>amtm &rarr; em</code>) to be configured first.</em></div></div>'
        + '<button type="button" id="btnEmTest" class="cc-btn" '
        + 'style="padding:6px 14px;font-size:13px;min-width:166px;" '
        + 'onclick="testEmailMod(this)">Send Test Email</button></div>'
        + '<div id="emAmtmBanner" style="margin-top:10px;margin-bottom:10px;font-size:13.5px;'
        + 'color:var(--cc-subtext);background:rgba(0,0,0,0.22);border:1px solid #3b434b;'
        + 'border-radius:6px;padding:9px 12px;line-height:1.6;">Checking amtm Mail...</div>'
        + '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));'
        + 'gap:10px;margin-bottom:10px;">'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Schedule</label><select id="emDigestMode" class="cc-sel" style="' + iS + '" '
        + 'onchange="if(window.syncEmDowState)window.syncEmDowState()">'
        + '<option value="off">Disabled</option><option value="daily">Daily</option>'
        + '<option value="weekly">Weekly</option></select></div>'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Hour</label><select id="emDigestHour" class="cc-sel" style="' + iS + '">'
        + hrs + '</select></div>'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Minute</label><select id="emDigestMin" class="cc-sel" style="' + iS + '">'
        + mins + '</select></div>'
        + '<div id="emDowWrap"><label style="display:block;font-size:12px;font-weight:700;'
        + 'margin-bottom:4px;">Day</label><select id="emDigestDow" class="cc-sel" '
        + 'style="' + iS + '"><option value="0">Sunday</option><option value="1">Monday</option>'
        + '<option value="2">Tuesday</option><option value="3">Wednesday</option>'
        + '<option value="4">Thursday</option><option value="5">Friday</option>'
        + '<option value="6">Saturday</option></select></div></div>'
        + '<div style="font-size:12px;font-weight:700;margin-bottom:6px;">Included Health Sections:</div>'
        + '<div id="emSecChecks" style="display:flex;flex-wrap:wrap;gap:8px;font-size:12.5px;margin-bottom:10px;"></div>'
        + '<div style="display:flex;align-items:center;gap:10px;"><button type="button" '
        + 'class="cc-btn refresh" style="padding:6px 15px;font-size:12.5px;" '
        + 'onclick="saveEmailMod(&quot;dig&quot;,this)">Save Digest Settings</button></div></div>'
        + '<div style="' + emCard + 'border-top:3px solid #f85149;">'
        + '<div style="display:flex;justify-content:space-between;align-items:flex-start;'
        + 'flex-wrap:wrap;gap:10px;margin-bottom:10px;">'
        + '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15.5px;">'
        + 'Critical Threshold &amp; Service Alerts</strong>'
        + locPill('User-Scheduled Check')
        + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
        + 'Dispatches an immediate critical alert email whenever CPU temperature, RAM/storage '
        + 'usage, WAN availability, or <code>ccMerlin</code> module health crosses your thresholds.'
        + '</div></div>'
        + '<input type="checkbox" id="emAlertsEn" style="display:none;">'
        + '<button type="button" id="btnEmAlrtToggle" class="cc-btn" '
        + 'style="padding:6px 14px;font-size:13px;min-width:176px;" '
        + 'onclick="toggleAlertsQuick(this)">Critical Alerts: Loading...</button></div>'
        + '<div id="emAlrtBody"><div style="display:grid;'
        + 'grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:10px;margin-bottom:8px;">'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Max CPU Temp (&deg;C)</label><input type="number" id="emTempMax" min="50" max="115" '
        + 'style="' + iS + '"></div>'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Max RAM / Disk (%)</label><input type="number" id="emDiskMax" min="50" max="99" '
        + 'style="' + iS + '"></div>'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Check Interval</label><select id="emChkInt" class="cc-sel" style="' + iS + '">'
        + '<option value="15">Every 15 Min</option><option value="30">Every 30 Min</option>'
        + '<option value="60" selected>Every Hour</option><option value="360">Every 6 Hours</option>'
        + '</select></div>'
        + '<div><label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">'
        + 'Alert Cooldown (Min)</label><input type="number" id="emCdMin" min="5" max="1440" '
        + 'style="' + iS + '"></div></div>'
        + '<div style="display:flex;flex-wrap:wrap;align-items:center;gap:14px;font-size:13px;'
        + 'margin-bottom:8px;"><label style="display:inline-flex;align-items:center;gap:6px;'
        + 'cursor:pointer;"><input type="checkbox" id="emAlertOff" '
        + 'style="accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;">'
        + 'Alert on Managed Mesh / AP Node Offline</label></div>'
        + '<div style="font-size:12px;font-weight:700;margin-bottom:6px;">'
        + 'Monitor ccMerlin Services &amp; Hooks:</div>'
        + '<div id="emSvcAlertChecks" style="display:flex;flex-wrap:wrap;gap:8px;'
        + 'font-size:12.5px;margin-bottom:10px;"></div>'
        + '<div style="display:flex;align-items:center;gap:10px;"><button type="button" '
        + 'class="cc-btn refresh" style="padding:6px 15px;font-size:12.5px;" '
        + 'onclick="saveEmailMod(&quot;alrt&quot;,this)">Save Alert Rules</button></div></div></div>';

      if (typeof window.mountPoSetupCard === 'function') window.mountPoSetupCard(paneEm, iS);
      if (typeof window.applyNotifCollapse === 'function') setTimeout(window.applyNotifCollapse, 50);
      var ntpCard = document.getElementById('hltNtpCard');
      if (ntpCard) paneNet.appendChild(ntpCard);
      if (!document.getElementById('hltV6DnsCard')) {
        var v6Card = el('div', {id:'hltV6DnsCard',
          style:'display:none;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;padding:14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);'});
        v6Card.innerHTML = '<div data-cc-sec="net_v6" data-mb="8px" onclick="toggleCcSec(\x27net_v6\x27,event)" style="cursor:pointer;user-select:none;display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:8px;">'
          + '<strong style="color:#ffffff;font-size:14.5px;">IPv6 DNS Sync (dnsmasq &amp; Unbound)</strong>'
          + '<span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;">&#9660; Collapse</span></div>'
          + '<div id="v6DnsMetaBox" style="font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.24);border:1px solid #30363d;border-radius:7px;padding:10px 12px;line-height:1.6;">Loading IPv6 DNS sync health...</div>'
          + '<div style="margin-top:10px;padding:10px 12px;border-radius:8px;background:rgba(45,212,191,0.07);border:1px solid rgba(45,212,191,0.26);font-size:13px;color:var(--cc-subtext);line-height:1.55;">'
          + 'Unbound does not automatically track Asuswrt-Merlin WAN IPv6 toggles on its own, leaving stale AAAA or recursion settings when IPv6 changes. When enabled, <code>ccMerlin</code> reacts immediately to <code>ipv6_service</code>, <code>wan</code>, <code>dnsmasq</code>, and <code>unbound</code> events:'
          + '<ul style="margin:5px 0 0 18px;padding:0;">'
          + '<li><b style="color:var(--cc-text);">WAN IPv6 Disabled:</b> Enforces <code>filter-AAAA</code> <li><b style="color:var(--cc-text);">WAN IPv6 Disabled:</b> Enforces <code>filter-AAAA</code> &amp; <code>local=/ip6.arpa/</code> in <code>dnsmasq</code> and sets <code>do-ip6: no</code> + <code>private-address: ::/0</code> in Unbound to prevent AAAA timeouts and IPv6 leaks.</li>amp; <code>local=/ip6.arpa/</code> in native <code>dnsmasq</code> via <code>dnsmasq.postconf</code> to drop AAAA and reverse IPv6 queries at the front door without touching third-party addon files.</li>'
          + '<li><b style="color:var(--cc-text);">WAN IPv6 Enabled:</b> Removes <code>filter-AAAA</code> and <code>local=/ip6.arpa/</code> from <code>dnsmasq</code> and reports Unbound <code>do-ip6</code> state read-only.</li></ul></div>';
        paneNet.appendChild(v6Card);
      }

      var origSw = window.switchMainTab;
      window.switchMainTab = function(t) {
        origSw(t);
        pane.style.display = (t === 'MODULES') ? 'block' : 'none';
        paneAl.style.display = (t === 'ADMINLOCK') ? 'block' : 'none';
        paneEm.style.display = (t === 'EMAIL') ? 'block' : 'none';
        paneNet.style.display = (t === 'NETWORK') ? 'block' : 'none';
        mBtn.classList.toggle('active', t === 'MODULES');
        alNav.classList.toggle('active', t === 'ADMINLOCK');
        emNav.classList.toggle('active', t === 'EMAIL');
        netNav.classList.toggle('active', t === 'NETWORK');
        if (t === 'MODULES' || t === 'ADMINLOCK') window.loadAdminLockStatus();
        if (t === 'MODULES' || t === 'EMAIL' || t === 'WOL') { window.loadEmailModStatus(); window.loadPoNotifyStatus(); }
        if (t === 'MODULES' || t === 'NETWORK') { window.loadIpv6DnsStatus(); window.loadPoNotifyStatus(); if (typeof loadNtpStatus === 'function') loadNtpStatus(); }
        if (t === 'MODULES') {
          window.loadTabModsStatus();
          if (typeof loadNtpStatus === 'function') setTimeout(updateCatBadges, 400);
        }
      };
      window.loadTabModsStatus();
      window.loadAdminLockStatus();
      window.loadIpv6DnsStatus();
      window.loadEmailModStatus();
    } catch (err) { if (window.console) console.error('cc-modules:', err); }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', setupModulesPlugin);
  else setupModulesPlugin();
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  function escH(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');}
  window.ensureAllDevIndex=function(cb){
    var map={},out=[],onM={};
    function add(m,nm,ip,pr){m=String(m||'').toUpperCase().trim();if(!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m))return;if(!map[m]){map[m]={mac:m,name:nm||m,ip:ip||'',prio:pr||9};out.push(map[m]);}else{if(nm&&nm!==m&&(map[m].name===m||pr<map[m].prio))map[m].name=nm;if(ip&&!map[m].ip)map[m].ip=ip;if(pr<map[m].prio)map[m].prio=pr;}}
    if(typeof allClients!=='undefined'&&Array.isArray(allClients))allClients.forEach(function(c){var m=String(c.mac||'').toUpperCase().trim();if(m)onM[m]=true;add(c.mac,c.name,c.ip,1);});
    if(window.lastWolData){(window.lastWolData.saved||[]).forEach(function(d){add(d.mac,d.name,d.ip,2);});(window.lastWolData.known||[]).forEach(function(d){add(d.mac,d.name,d.ip,3);});}
    fetch('/user/cc_historic_devices.json?t='+Date.now(),{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;}).then(function(hj){
      if(hj&&Array.isArray(hj.devices))hj.devices.forEach(function(d){add(d.mac,d.name,d.ip,4);});
      out.forEach(function(x){x.online=!!onM[x.mac];});
      out.sort(function(a,b){return(a.online===b.online?0:(a.online?-1:1))||String(a.name).localeCompare(String(b.name));});
      window._ccAllDevIdx=out;if(cb)cb(out);
    });
  };
  window.renderAssignedDevPills=function(){
    var box=document.getElementById('poAssignedPills'),ip=document.getElementById('poEditMacs');if(!box||!ip)return;box.innerHTML='';
    var list=window._ccAllDevIdx||[],nM={};list.forEach(function(d){nM[(d.mac||'').toUpperCase()]=d.name;});
    var macs=String(ip.value||'').toUpperCase().split(/[,;\s]+/).filter(Boolean);
    if(!macs.length){box.appendChild(el('span',{style:'font-size:12px;color:var(--cc-subtext);font-style:italic;'},'No devices assigned yet.'));return;}
    macs.forEach(function(m){if(!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m))return;var nm=nM[m]||'Manual Device';
      var ch=el('span',{style:'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.14);border:1px solid #38bdf8;color:#f0f6fc;'},'<strong>'+escH(nm)+'</strong> <span style="color:#94a3b8;font-family:monospace;">('+m+')</span>');
      var xb=el('span',{style:'cursor:pointer;color:#ff7b72;font-weight:700;padding-left:2px;'},'&#10005;');
      xb.onclick=function(){ip.value=String(ip.value||'').toUpperCase().split(/[,;\s]+/).filter(function(x){return x&&x!==m;}).join(', ');window.renderAssignedDevPills();};
      ch.appendChild(xb);box.appendChild(ch);
    });
  };
  window.renderMacSearchHits=function(q){
    var dd=document.getElementById('poMacHits');if(!dd)return;dd.innerHTML='';
    var list=window._ccAllDevIdx||[],nd=String(q||'').trim().toLowerCase();
    var hits=list.filter(function(d){return !nd||d.name.toLowerCase().indexOf(nd)>=0||d.mac.toLowerCase().indexOf(nd)>=0||(d.ip&&d.ip.indexOf(nd)>=0);}).slice(0,80);
    if(!hits.length){dd.appendChild(el('div',{style:'padding:7px 10px;font-size:12px;color:var(--cc-subtext);'},'No matching devices.'));return;}
    hits.forEach(function(d){
      var r=el('div',{style:'padding:6px 10px;font-size:12.5px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.05);display:flex;justify-content:space-between;align-items:center;gap:8px;'});
      r.onmouseenter=function(){r.style.background='rgba(56,189,248,0.14)';};r.onmouseleave=function(){r.style.background='';};
      var tg=d.online?'<span style="color:#3fb950;font-size:11px;font-weight:700;margin-left:6px;">Online</span>':'<span style="color:#8b949e;font-size:11px;margin-left:6px;">Offline</span>';
      r.appendChild(el('span',{style:'color:#f0f6fc;font-weight:600;'},'+ '+escH(d.name)+tg));
      r.appendChild(el('span',{style:'color:#94a3b8;font-family:monospace;font-size:11.5px;'},(d.ip?d.ip+' &bull; ':'')+d.mac));
      r.onclick=function(){window.appendQuickMac(d.mac);var s=document.getElementById('poMacSearch');if(s)s.value='';window.renderMacSearchHits('');};
      dd.appendChild(r);
    });
  };
  window.appendQuickMac=function(mac){
    var ip=document.getElementById('poEditMacs');if(!ip)return;var cur=ip.value.toUpperCase().split(/[,;\s]+/).filter(Boolean);
    String(mac||'').toUpperCase().split(/[,;\s]+/).filter(Boolean).forEach(function(m){if(/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)&&cur.indexOf(m)===-1)cur.push(m);});
    ip.value=cur.join(', ');window.renderAssignedDevPills();
  };
  window.populateQuickPcPills=function(){
    var s=document.getElementById('poMacSearch');if(s)s.value='';var m=document.getElementById('poManualMacIn');if(m)m.value='';
    window.ensureAllDevIndex(function(){window.renderMacSearchHits('');window.renderAssignedDevPills();});
  };
  window.syncSecPortalToggle=function(fromUser){
    var cb=document.getElementById('poPtlAllowChk'),kn=document.getElementById('poPtlKnob'),tr=document.getElementById('poPtlTrack'),bd=document.getElementById('poSecPtlBody');if(!cb)return;
    var on=!!cb.checked;if(kn)kn.style.transform=on?'translateX(18px)':'translateX(0px)';if(tr)tr.style.background=on?'#488fad':'#484f58';
    if(bd){bd.style.opacity=on?'1':'0.42';bd.style.pointerEvents=on?'auto':'none';}
    if(fromUser){var id=((document.getElementById('poEditId')||{}).value||'').trim(),uEl=document.getElementById('poAuthUsr');if(id&&uEl&&uEl.value.trim())window.poWaitCmd('po_ptl_en|'+id+'|'+(on?'1':'0'),null,'Updating...');}
  };
  window.mountSecPermsBox=function(frm,iS){
    if(!frm)return;var old=document.getElementById('poSecOnlyBox');if(old&&old.parentNode)old.parentNode.removeChild(old);
    var wrap=el('div',{id:'poSecOnlyBox',style:'display:none;margin:10px 0;padding:10px 12px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;'});
    wrap.appendChild(el('div',{style:'font-size:13px;font-weight:700;color:#79c0ff;margin-bottom:6px;'},'Secondary Profile Allowed Notifications & Portal Permissions'));
    var row=el('div',{style:'display:flex;flex-wrap:wrap;gap:14px;margin-bottom:10px;font-size:13px;'});
    function mkP(id,txt,defOn){var lb=el('label',{style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'});var cb=el('input',{type:'checkbox',id:id,style:'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;'});cb.checked=defOn;lb.appendChild(cb);lb.appendChild(document.createTextNode(txt));return lb;}
    row.appendChild(mkP('poPermWol','Allow WoL Result Alerts (SUCCESS / FAILED)',true));row.appendChild(mkP('poPermMon','Allow Manual PC Power-On Monitor Alerts',true));
    row.appendChild(mkP('poPermWake','Allow Portal "Wake PC" Button',false));row.appendChild(mkP('poPermChpw','Allow User to Change Password/PIN',true));wrap.appendChild(row);
    wrap.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:5px;'},'Assigned Devices (can also enter manually by MAC address, comma separated)'));
    wrap.appendChild(el('div',{id:'poAssignedPills',style:'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:7px;'}));wrap.appendChild(el('input',{type:'hidden',id:'poEditMacs',value:''}));
    var mRow=el('div',{style:'display:flex;gap:7px;align-items:center;'});
    var mInp=el('input',{type:'text',id:'poManualMacIn',autocomplete:'off','data-lpignore':'true',placeholder:'Enter MAC manually (e.g. AA:BB:CC:DD:EE:FF, 11:22:33:44:55:66)...',style:iS+'flex:1;'});
    var mBtn=el('button',{type:'button',className:'cc-btn',style:'padding:6px 12px;font-size:12px;white-space:nowrap;'},'+ Add MAC');
    function addMan(){if(!mInp.value.trim())return;window.appendQuickMac(mInp.value);mInp.value='';}
    mBtn.onclick=addMan;mInp.onkeydown=function(e){if(e.key==='Enter'){e.preventDefault();addMan();}};mRow.appendChild(mInp);mRow.appendChild(mBtn);wrap.appendChild(mRow);
    var sInp=el('input',{type:'text',id:'poMacSearch',autocomplete:'off','data-lpignore':'true',placeholder:'Search network devices by Name, IP, or MAC to add...',style:iS+'margin-top:7px;'});
    sInp.oninput=function(){window.renderMacSearchHits(sInp.value);};sInp.onfocus=function(){window.renderMacSearchHits(sInp.value);};wrap.appendChild(sInp);
    wrap.appendChild(el('div',{id:'poMacHits',style:'margin-top:5px;max-height:155px;overflow-y:auto;border:1px solid #3b434b;border-radius:7px;background:#161b22;'}));
    var pBox=el('div',{style:'margin-top:11px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.09);'}),pHdr=el('div',{style:'display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;'});
    pHdr.appendChild(el('strong',{style:'font-size:13px;color:#5eead4;'},'Self-Service Portal Login'));
    var swLb=el('label',{style:'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:12.5px;font-weight:700;color:#e6edf3;'}),swCb=el('input',{type:'checkbox',id:'poPtlAllowChk',style:'display:none;'});
    swCb.onchange=function(){window.syncSecPortalToggle(true);};
    var swTr=el('span',{id:'poPtlTrack',style:'position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:#484f58;transition:background .2s;'});
    swTr.appendChild(el('span',{id:'poPtlKnob',style:'position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;'}));
    swLb.appendChild(swCb);swLb.appendChild(swTr);swLb.appendChild(document.createTextNode('Allow Portal'));pHdr.appendChild(swLb);pBox.appendChild(pHdr);
    var pBd=el('div',{id:'poSecPtlBody',style:'opacity:0.42;pointer-events:none;transition:opacity .2s;'}),ag=el('div',{style:'display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:9px;margin-bottom:9px;align-items:end;'});
    var w1=el('div');w1.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:3px;'},'Portal Username'));w1.appendChild(el('input',{type:'text',id:'poAuthUsr',autocomplete:'off','data-lpignore':'true',placeholder:'e.g. cody',style:iS}));
    var w2=el('div');w2.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:3px;'},'Password / PIN'));w2.appendChild(el('input',{type:'text',id:'poAuthPwd',autocomplete:'off','data-lpignore':'true',placeholder:'Set Password / PIN (visible to Admin)',style:iS}));
    ag.appendChild(w1);ag.appendChild(w2);pBd.appendChild(ag);
    var ab=el('div',{style:'display:flex;gap:8px;'}),bs=el('button',{type:'button',className:'cc-btn refresh',style:'padding:5px 14px;font-size:12.5px;'},'Save Login');bs.onclick=function(){window.savePtlAuthForm(bs,false);};
    var bc=el('button',{type:'button',className:'cc-btn',style:'padding:5px 12px;font-size:12px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;'},'Clear Login');bc.onclick=function(){window.savePtlAuthForm(bc,true);};
    ab.appendChild(bs);ab.appendChild(bc);pBd.appendChild(ab);pBox.appendChild(pBd);wrap.appendChild(pBox);frm.insertBefore(wrap,frm.lastChild);
  };
  var _oEd=window.editPoProfile;
  window.editPoProfile=function(id,nm){
    var frm=document.getElementById('poEditForm');
    if(frm&&!document.getElementById('poPtlAllowChk'))window.mountSecPermsBox(frm,'width:100%;box-sizing:border-box;background:#161b22;color:#f0f6fc;border:1px solid #484f58;padding:7px 10px;border-radius:6px;font-size:13px;');
    if(_oEd)_oEd(id,nm);
    var list=window._ccPoProfiles||[],prof=null;for(var i=0;i<list.length;i++){if(list[i].id===id){prof=list[i];break;}}
    var pm=','+((prof&&prof.perms!=null)?prof.perms:'wol,mon')+',',cc=document.getElementById('poPermChpw');if(cc)cc.checked=pm.indexOf(',chpw,')>=0;
    var au=document.getElementById('poAuthUsr'),ap=document.getElementById('poAuthPwd'),sw=document.getElementById('poPtlAllowChk');
    if(au)au.value=(prof&&prof.puser)?prof.puser:'';if(ap)ap.value=(prof&&prof.ppass)?prof.ppass:'';
    if(sw){sw.checked=!!(prof&&prof.puser&&prof.pen!==false);window.syncSecPortalToggle(false);}window.populateQuickPcPills();
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  function escH(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');}
  window.ensureAllDevIndex=function(cb){
    var map={},out=[],onM={},ts=Date.now();
    function add(m,nm,ip,pr){m=String(m||'').toUpperCase().trim();if(!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m))return;if(!map[m]){map[m]={mac:m,name:nm||m,ip:ip||'',prio:pr||9};out.push(map[m]);}else{if(nm&&nm!==m&&(map[m].name===m||pr<map[m].prio))map[m].name=nm;if(ip&&!map[m].ip)map[m].ip=ip;if(pr<map[m].prio)map[m].prio=pr;}}
    if(typeof allClients!=='undefined'&&Array.isArray(allClients))allClients.forEach(function(c){var m=String(c.mac||'').toUpperCase().trim();if(m)onM[m]=true;add(c.mac,c.name,c.ip,1);});
    Promise.all([
      fetch('/user/command_center_data.json?t='+ts,{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;}),
      fetch('/user/cc_vpn_wol_data.json?t='+ts,{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;}),
      fetch('/user/cc_historic_devices.json?t='+ts,{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;})
    ]).then(function(res){
      var cj=res[0],wj=res[1],hj=res[2];
      var cArr=cj?(Array.isArray(cj)?cj:(cj.clients||cj.devices||[])):[];
      cArr.forEach(function(c){var m=String(c.mac||'').toUpperCase().trim();if(m)onM[m]=true;add(c.mac,c.name,c.ip,1);});
      if(wj){(wj.saved||[]).forEach(function(d){add(d.mac,d.name,d.ip,2);});(wj.known||[]).forEach(function(d){add(d.mac,d.name,d.ip,3);});}
      var hArr=hj?(Array.isArray(hj)?hj:(hj.devices||[])):[];
      hArr.forEach(function(d){add(d.mac,d.name,d.ip,4);});
      out.forEach(function(x){x.online=!!onM[x.mac];});
      out.sort(function(a,b){return(a.online===b.online?0:(a.online?-1:1))||String(a.name).localeCompare(String(b.name));});
      window._ccAllDevIdx=out;if(cb)cb(out);
    });
  };
  window.renderAssignedDevPills=function(){
    var box=document.getElementById('poAssignedPills'),ip=document.getElementById('poEditMacs');if(!box||!ip)return;box.innerHTML='';
    var list=window._ccAllDevIdx||[],nM={};list.forEach(function(d){nM[(d.mac||'').toUpperCase()]=d.name;});
    var macs=String(ip.value||'').toUpperCase().split(/[,;\s]+/).filter(Boolean);
    if(!macs.length){box.appendChild(el('span',{style:'font-size:12px;color:var(--cc-subtext);font-style:italic;'},'No devices assigned yet.'));return;}
    macs.forEach(function(m){if(!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m))return;var nm=nM[m]||'Manual Device';
      var ch=el('span',{style:'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.14);border:1px solid #38bdf8;color:#f0f6fc;'},'<strong>'+escH(nm)+'</strong> <span style="color:#94a3b8;font-family:monospace;">('+m+')</span>');
      var xb=el('span',{style:'cursor:pointer;color:#ff7b72;font-weight:700;padding-left:2px;'},'&#10005;');
      xb.onclick=function(){ip.value=String(ip.value||'').toUpperCase().split(/[,;\s]+/).filter(function(x){return x&&x!==m;}).join(', ');window.renderAssignedDevPills();};
      ch.appendChild(xb);box.appendChild(ch);
    });
  };
  window.renderMacSearchHits=function(q){
    var dd=document.getElementById('poMacHits');if(!dd)return;dd.innerHTML='';
    var list=window._ccAllDevIdx||[],nd=String(q||'').trim().toLowerCase();
    var hits=list.filter(function(d){return !nd||d.name.toLowerCase().indexOf(nd)>=0||d.mac.toLowerCase().indexOf(nd)>=0||(d.ip&&d.ip.indexOf(nd)>=0);});
    if(!hits.length){dd.appendChild(el('div',{style:'padding:7px 10px;font-size:12px;color:var(--cc-subtext);'},'No matching device — enter full MAC (AA:BB:CC:DD:EE:FF) and click + Add MAC.'));return;}
    hits.forEach(function(d){
      var r=el('div',{style:'padding:6px 10px;font-size:12.5px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.05);display:flex;justify-content:space-between;align-items:center;gap:8px;'});
      r.onmouseenter=function(){r.style.background='rgba(56,189,248,0.14)';};r.onmouseleave=function(){r.style.background='';};
      var tg=d.online?'<span style="color:#3fb950;font-size:11px;font-weight:700;margin-left:6px;">Online</span>':'<span style="color:#8b949e;font-size:11px;margin-left:6px;">Offline</span>';
      r.appendChild(el('span',{style:'color:#f0f6fc;font-weight:600;'},'+ '+escH(d.name)+tg));
      r.appendChild(el('span',{style:'color:#94a3b8;font-family:monospace;font-size:11.5px;'},(d.ip?d.ip+' &bull; ':'')+d.mac));
      r.onclick=function(){window.appendQuickMac(d.mac);var s=document.getElementById('poMacSearch');if(s)s.value='';window.renderMacSearchHits('');};
      dd.appendChild(r);
    });
  };
  window.appendQuickMac=function(mac){
    var ip=document.getElementById('poEditMacs');if(!ip)return;var cur=ip.value.toUpperCase().split(/[,;\s]+/).filter(Boolean);
    String(mac||'').toUpperCase().split(/[,;\s]+/).filter(Boolean).forEach(function(m){if(/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)&&cur.indexOf(m)===-1)cur.push(m);});
    ip.value=cur.join(', ');window.renderAssignedDevPills();
  };
  window.populateQuickPcPills=function(){
    var s=document.getElementById('poMacSearch');if(s)s.value='';
    window.ensureAllDevIndex(function(){window.renderMacSearchHits('');window.renderAssignedDevPills();});
  };
  window.syncSecPortalToggle=function(fromUser){
    var cb=document.getElementById('poPtlAllowChk'),kn=document.getElementById('poPtlKnob'),tr=document.getElementById('poPtlTrack'),bd=document.getElementById('poSecPtlBody');if(!cb)return;
    var on=!!cb.checked;if(kn)kn.style.transform=on?'translateX(18px)':'translateX(0px)';if(tr)tr.style.background=on?'#488fad':'#484f58';
    if(bd){bd.style.opacity=on?'1':'0.42';bd.style.pointerEvents=on?'auto':'none';}
    if(fromUser){
      var id=((document.getElementById('poEditId')||{}).value||'').trim(),uEl=document.getElementById('poAuthUsr');
      (window._ccPoProfiles||[]).forEach(function(p){if(p.id===id)p.pen=on;});
      if(id&&uEl&&uEl.value.trim())window.poWaitCmd('po_ptl_en|'+id+'|'+(on?'1':'0'),null,'Updating...');
    }
  };
  window.mountSecPermsBox=function(frm,iS){
    if(!frm)return;var old=document.getElementById('poSecOnlyBox');if(old&&old.parentNode)old.parentNode.removeChild(old);
    var wrap=el('div',{id:'poSecOnlyBox',style:'display:none;margin:10px 0;padding:10px 12px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;'});
    wrap.appendChild(el('div',{style:'font-size:13px;font-weight:700;color:#79c0ff;margin-bottom:6px;'},'Secondary Profile Allowed Notifications & Portal Permissions'));
    var row=el('div',{style:'display:flex;flex-wrap:wrap;gap:14px;margin-bottom:10px;font-size:13px;'});
    function mkP(id,txt,defOn){var lb=el('label',{style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'});var cb=el('input',{type:'checkbox',id:id,style:'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;'});cb.checked=defOn;lb.appendChild(cb);lb.appendChild(document.createTextNode(txt));return lb;}
    row.appendChild(mkP('poPermWol','Allow WoL Result Alerts (SUCCESS / FAILED)',true));row.appendChild(mkP('poPermMon','Allow Manual PC Power-On Monitor Alerts',true));
    row.appendChild(mkP('poPermWake','Allow Portal "Wake PC" Button',false));row.appendChild(mkP('poPermChpw','Allow User to Change Password/PIN',true));wrap.appendChild(row);
    wrap.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:5px;'},'Assigned Devices (can also enter manually by MAC address, comma separated)'));
    wrap.appendChild(el('div',{id:'poAssignedPills',style:'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:7px;'}));wrap.appendChild(el('input',{type:'hidden',id:'poEditMacs',value:''}));
    var sRow=el('div',{style:'display:flex;gap:7px;align-items:center;'});
    var sInp=el('input',{type:'text',id:'poMacSearch',autocomplete:'off','data-lpignore':'true',placeholder:'Search devices by Name/IP/MAC or enter MAC manually...',style:iS+'flex:1;'});
    var sBtn=el('button',{type:'button',className:'cc-btn',style:'padding:6px 12px;font-size:12px;white-space:nowrap;'},'+ Add MAC');
    function addMan(){var v=sInp.value.trim();if(!v)return;window.appendQuickMac(v);sInp.value='';window.renderMacSearchHits('');}
    sBtn.onclick=addMan;sInp.onkeydown=function(e){if(e.key==='Enter'){e.preventDefault();addMan();}};
    sInp.oninput=function(){window.renderMacSearchHits(sInp.value);};sInp.onfocus=function(){window.renderMacSearchHits(sInp.value);};
    sRow.appendChild(sInp);sRow.appendChild(sBtn);wrap.appendChild(sRow);
    wrap.appendChild(el('div',{id:'poMacHits',style:'margin-top:5px;max-height:165px;overflow-y:auto;border:1px solid #3b434b;border-radius:7px;background:#161b22;'}));
    var pBox=el('div',{style:'margin-top:11px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.09);'}),pHdr=el('div',{style:'display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;'});
    pHdr.appendChild(el('strong',{style:'font-size:13px;color:#5eead4;'},'Self-Service Portal Login'));
    var swLb=el('label',{style:'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:12.5px;font-weight:700;color:#e6edf3;'}),swCb=el('input',{type:'checkbox',id:'poPtlAllowChk',style:'display:none;'});
    swCb.onchange=function(){window.syncSecPortalToggle(true);};
    var swTr=el('span',{id:'poPtlTrack',style:'position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:#484f58;transition:background .2s;'});
    swTr.appendChild(el('span',{id:'poPtlKnob',style:'position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;'}));
    swLb.appendChild(swCb);swLb.appendChild(swTr);swLb.appendChild(document.createTextNode('Allow Portal'));pHdr.appendChild(swLb);pBox.appendChild(pHdr);
    var pBd=el('div',{id:'poSecPtlBody',style:'opacity:0.42;pointer-events:none;transition:opacity .2s;'}),ag=el('div',{style:'display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:9px;margin-bottom:8px;align-items:end;'});
    var w1=el('div');w1.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:3px;'},'Portal Username'));w1.appendChild(el('input',{type:'text',id:'poAuthUsr',autocomplete:'off','data-lpignore':'true',placeholder:'e.g. cody',style:iS}));
    var w2=el('div');w2.appendChild(el('label',{style:'display:block;font-size:12.5px;font-weight:700;margin-bottom:3px;'},'Password / PIN'));w2.appendChild(el('input',{type:'text',id:'poAuthPwd',autocomplete:'off','data-lpignore':'true',placeholder:'Set Password / PIN (visible to Admin)',style:iS}));
    ag.appendChild(w1);ag.appendChild(w2);pBd.appendChild(ag);
    var bc=el('button',{type:'button',className:'cc-btn',style:'padding:4px 11px;font-size:11.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;'},'Clear Login');bc.onclick=function(){window.savePtlAuthForm(bc,true);};
    pBd.appendChild(bc);pBox.appendChild(pBd);wrap.appendChild(pBox);frm.insertBefore(wrap,frm.lastChild);
  };
  var _oEd=window.editPoProfile,_oSv=window.savePoProfileForm;
  window.editPoProfile=function(id,nm){
    var frm=document.getElementById('poEditForm');if(frm&&!document.getElementById('poPtlAllowChk'))window.mountSecPermsBox(frm,'width:100%;box-sizing:border-box;background:#161b22;color:#f0f6fc;border:1px solid #484f58;padding:7px 10px;border-radius:6px;font-size:13px;');
    if(_oEd)_oEd(id,nm);
    var list=window._ccPoProfiles||[],prof=null;for(var i=0;i<list.length;i++){if(list[i].id===id){prof=list[i];break;}}
    var pm=','+((prof&&prof.perms!=null)?prof.perms:'wol,mon')+',',cc=document.getElementById('poPermChpw');if(cc)cc.checked=pm.indexOf(',chpw,')>=0;
    var au=document.getElementById('poAuthUsr'),ap=document.getElementById('poAuthPwd'),sw=document.getElementById('poPtlAllowChk');
    if(au)au.value=(prof&&prof.puser)?prof.puser:'';if(ap)ap.value=(prof&&prof.ppass)?prof.ppass:'';
    if(sw){sw.checked=!!(prof&&prof.puser&&prof.pen!==false);window.syncSecPortalToggle(false);}window.populateQuickPcPills();
  };
  window.savePoProfileForm=function(btn){
    var sb=document.getElementById('poSecOnlyBox');
    if(sb&&sb.style.display!=='none'){
      var id=(document.getElementById('poEditId').value||'').trim(),u=(document.getElementById('poAuthUsr').value||'').trim(),pw=(document.getElementById('poAuthPwd').value||'').trim(),on=!!(document.getElementById('poPtlAllowChk')||{}).checked;
      if(on&&!u){alert('Enter a Portal Username or turn off Allow Portal.');return;}
      if(u)sendNodeCmd('po_ptl_auth|'+id+'|'+u+'|'+pw,function(){sendNodeCmd('po_ptl_en|'+id+'|'+(on?'1':'0'));});
    }
    if(_oSv)_oSv(btn);
  };
})();
(function(){
  var _oMnt = window.mountSecPermsBox;
  window.mountSecPermsBox = function(frm, iS) {
    if (_oMnt) _oMnt(frm, iS);
    var pBd = document.getElementById('poSecPtlBody');
    if (!pBd) return;
    var ag = pBd.firstChild, bc = pBd.lastChild;
    if (ag && bc && bc.tagName === 'BUTTON') {
      ag.style.gridTemplateColumns = '1fr 1fr auto';
      ag.style.marginBottom = '2px';
      bc.style.padding = '7px 12px';
      bc.style.fontSize = '12px';
      bc.style.whiteSpace = 'nowrap';
      ag.appendChild(bc);
    }
  };
})();
(function(){
  var _oMnt = window.mountSecPermsBox;
  window.mountSecPermsBox = function(frm, iS) {
    if (_oMnt) _oMnt(frm, iS);
    var pBd = document.getElementById('poSecPtlBody');
    if (!pBd) return;
    var ag = pBd.firstChild, bc = pBd.lastChild;
    if (ag && bc && bc.tagName === 'BUTTON') {
      ag.style.gridTemplateColumns = '1fr 1fr auto';
      ag.style.marginBottom = '2px';
      bc.style.padding = '7px 12px';
      bc.style.fontSize = '12px';
      bc.style.whiteSpace = 'nowrap';
      ag.appendChild(bc);
    }
  };
})();
(function(){
  var _oMnt=window.mountSecPermsBox,_oEd=window.editPoProfile,_oSv=window.savePoProfileForm;
  window.mountSecPermsBox=function(frm,iS){
    if(_oMnt)_oMnt(frm,iS);
    var bCk=document.getElementById('btnPoClrKey'),pBd=document.getElementById('poSecPtlBody');
    if(bCk){bCk.textContent='Clear Pushover User Key';if(pBd){bCk.style.marginLeft='8px';pBd.appendChild(bCk);}}
    if(frm&&!document.getElementById('btnPoBotClose')){
      var bs=frm.querySelector('button.refresh');
      if(bs&&bs.parentNode){
        var bCl=document.createElement('button');bCl.type='button';bCl.id='btnPoBotClose';bCl.className='cc-btn';
        bCl.style.cssText='padding:6px 14px;font-size:12.5px;';bCl.textContent='Close';
        bCl.onclick=function(){frm.style.display='none';};bs.parentNode.appendChild(bCl);
      }
    }
  };
  window.editPoProfile=function(id,nm){
    if(_oEd)_oEd(id,nm);
    var list=window._ccPoProfiles||[],prof=null;for(var i=0;i<list.length;i++){if(list[i].id===id){prof=list[i];break;}}
    window._poOrigAuth={u:(prof&&prof.puser)||'',p:(prof&&prof.ppass)||'',en:!!(prof&&prof.puser&&prof.pen!==false)};
    var bCk=document.getElementById('btnPoClrKey');if(bCk)bCk.style.display=(prof&&prof.ready)?'inline-flex':'none';
  };
  window.savePoProfileForm=function(btn){
    var sb=document.getElementById('poSecOnlyBox');
    if(sb&&sb.style.display!=='none'){
      var id=(document.getElementById('poEditId').value||'').trim(),u=(document.getElementById('poAuthUsr').value||'').trim(),pw=(document.getElementById('poAuthPwd').value||'').trim(),on=!!(document.getElementById('poPtlAllowChk')||{}).checked;
      if(on&&!u){alert('Enter a Portal Username or turn off Allow Portal.');return;}
      var o=window._poOrigAuth||{u:'',p:'',en:false},chg=(u!==o.u||pw!==o.p||on!==o.en);
      if(chg&&u){
        if(btn){btn.disabled=true;btn.textContent='Saving...';}
        sendNodeCmd('po_ptl_auth|'+id+'|'+u+'|'+pw,function(){sendNodeCmd('po_ptl_en|'+id+'|'+(on?'1':'0'),function(){window._poOrigAuth={u:u,p:pw,en:on};if(_oSv)_oSv(btn);});});
        return;
      }
    }
    if(_oSv)_oSv(btn);
  };
})();
(function(){
  var _oMnt=window.mountSecPermsBox,_oEd=window.editPoProfile;
  window.mountSecPermsBox=function(frm,iS){
    if(_oMnt)_oMnt(frm,iS);
    var bCk=document.getElementById('btnPoClrKey'),uInp=document.getElementById('poEditUser');
    if(bCk&&uInp&&uInp.parentNode){
      bCk.textContent='Clear User Key';
      bCk.style.marginLeft='0';
      bCk.style.marginTop='6px';
      uInp.parentNode.appendChild(bCk);
    }
  };
  window.editPoProfile=function(id,nm){
    if(_oEd)_oEd(id,nm);
    var list=window._ccPoProfiles||[],prof=null;for(var i=0;i<list.length;i++){if(list[i].id===id){prof=list[i];break;}}
    var bCk=document.getElementById('btnPoClrKey');if(bCk)bCk.style.display=(prof&&prof.ready)?'inline-flex':'none';
  };
})();
(function(){
  var _oEd=window.editPoProfile;
  window.editPoProfile=function(id,nm){
    if(_oEd)_oEd(id,nm);
    var bCk=document.getElementById('btnPoClrKey'),uInp=document.getElementById('poEditUser');
    if(bCk&&uInp&&uInp.parentNode&&bCk.parentNode!==uInp.parentNode){
      bCk.textContent='Clear User Key';
      bCk.style.marginLeft='0';
      bCk.style.marginTop='6px';
      uInp.parentNode.appendChild(bCk);
    }
  };
})();
(function(){
  var _oEd=window.editPoProfile;
  window.editPoProfile=function(id,nm){
    if(_oEd)_oEd(id,nm);
    var uInp=document.getElementById('poEditUser');
    if(uInp&&uInp.parentNode&&uInp.parentNode.parentNode)uInp.parentNode.parentNode.style.alignItems='start';
  };
})();
(function(){
  var _oRnd=window.renderPoProfilesList;
  window.renderPoProfilesList=function(){
    if(_oRnd)_oRnd();
    var admList=document.getElementById('poAdminList');
    if(!admList)return;
    admList.innerHTML='';
    var profs=window._ccPoProfiles||[];
    if(profs.length){
      var admRow=document.getElementById('poProfRow_'+profs[0].id);
      if(admRow)admList.appendChild(admRow);
      var ef=document.getElementById('poEditForm');
      if(ef&&ef.style.display==='block'&&document.getElementById('poEditId').value===profs[0].id)admList.appendChild(ef);
    }
  };
})();
(function(){
  var _oRnd3=window.renderPoProfilesList;
  function applyCleanPoLayout(){
    var admBox=document.getElementById('poAdminSecBox'),secBox=document.getElementById('poSecSecBox'),ptl=document.getElementById('poPtlBar'),list=document.getElementById('poProfilesList');
    if(admBox)admBox.style.cssText='margin:0;padding:0;border:none;background:transparent;';
    if(secBox)secBox.style.cssText='margin:0;padding:0;border:none;background:transparent;';
    if(secBox&&secBox.firstChild)secBox.firstChild.style.cssText='margin:14px 0 8px 0;padding:8px 12px;border-radius:7px;background:rgba(56,189,248,0.09);border-left:3px solid #38bdf8;font-size:13px;color:var(--cc-text);line-height:1.45;';
    if(ptl&&list&&list.parentNode){
      ptl.style.cssText='margin:10px 0 6px 16px;padding:11px 13px;border-radius:8px;background:rgba(45,212,191,0.05);border:1px solid #3b434b;border-left:3px solid #2dd4bf;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;';
      if(ptl.previousSibling!==list)list.parentNode.insertBefore(ptl,list.nextSibling);
    }
  }
  window.renderPoProfilesList=function(){if(_oRnd3)_oRnd3();applyCleanPoLayout();};
  setTimeout(applyCleanPoLayout,150);
})();
(function(){
  var _oRnd5=window.renderPoProfilesList;
  function tighten4Tiles(){
    var sg=document.getElementById('poPtlStatsGrid');
    if(!sg)return;
    sg.style.cssText='width:100%;display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:6px;margin-top:4px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);';
    var tiles=sg.children;
    for(var i=0;i<tiles.length;i++){
      tiles[i].style.padding='6px 8px';
      tiles[i].style.minWidth='0';
      var d2=tiles[i].children[1];
      if(d2)d2.style.fontSize='11.5px';
    }
  }
  window.renderPoProfilesList=function(){if(_oRnd5)_oRnd5();tighten4Tiles();};
  setTimeout(tighten4Tiles,180);
})();
(function(){
  var _oSyncP=window.syncPortalBar;
  function snug4Tiles(){
    var sg=document.getElementById('poPtlStatsGrid');
    if(!sg)return;
    sg.style.cssText='width:100%;display:grid;grid-template-columns:repeat(4,max-content);justify-content:start;gap:8px;margin-top:4px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);';
    var tiles=sg.children;
    for(var i=0;i<tiles.length;i++){
      tiles[i].style.padding='6px 10px';
      tiles[i].style.whiteSpace='nowrap';
    }
  }
  window.syncPortalBar=function(j){if(_oSyncP)_oSyncP(j);snug4Tiles();};
  setTimeout(snug4Tiles,250);
})();
(function(){
  var _oSyncP2=window.syncPortalBar;
  function wirePortalCollapse(){
    var bar=document.getElementById('poPtlBar'),st=document.getElementById('poInlinePtlStats');
    if(!bar)return;
    bar.style.marginLeft='0';
    bar.style.marginRight='0';
    if(!st)return;
    var rgt=document.getElementById('btnPoPtlTog')?document.getElementById('btnPoPtlTog').parentNode:null;
    var btn=document.getElementById('btnPoPtlCol');
    if(rgt&&!btn){
      btn=document.createElement('button');btn.type='button';btn.id='btnPoPtlCol';btn.className='cc-btn';
      btn.style.cssText='padding:4px 9px;font-size:11.5px;color:var(--cc-subtext);';
      btn.onclick=function(){
        var isCol=localStorage.getItem('cc_ptl_stats_col')==='1';
        localStorage.setItem('cc_ptl_stats_col',isCol?'0':'1');
        applyPtlCol();
      };
      rgt.appendChild(btn);
    }
    function applyPtlCol(){
      var col=localStorage.getItem('cc_ptl_stats_col')==='1';
      st.style.display=col?'none':'flex';
      if(btn)btn.innerHTML=col?'&#9654; Expand':'&#9660; Collapse';
    }
    applyPtlCol();
  }
  window.syncPortalBar=function(j){if(_oSyncP2)_oSyncP2(j);wirePortalCollapse();};
  setTimeout(wirePortalCollapse,200);
})();
(function(){
  var _oRndSt=window.renderInlinePortalStats;
  function unifyPoCardTheme(){
    var bar=document.getElementById('poPtlBar'),st=document.getElementById('poInlinePtlStats'),sec=document.getElementById('poSecSecBox');
    if(sec&&sec.firstChild){
      sec.firstChild.style.background='rgba(56,189,248,0.09)';
      sec.firstChild.style.borderLeft='3px solid #38bdf8';
      var bld=sec.firstChild.querySelector('strong');if(bld)bld.style.color='#79c0ff';
    }
    if(bar){
      bar.style.marginLeft='0';bar.style.marginRight='0';
      bar.style.borderTop='1px solid #3b434b';
      bar.style.borderLeft='3px solid #38bdf8';
      bar.style.background='rgba(56,189,248,0.05)';
      var hdr=bar.firstElementChild;
      if(hdr&&!document.getElementById('btnPoPtlCol')){
        hdr.style.width='100%';hdr.style.display='flex';hdr.style.justifyContent='space-between';hdr.style.alignItems='flex-start';hdr.style.gap='8px';
        var btn=document.createElement('button');btn.type='button';btn.id='btnPoPtlCol';btn.className='cc-btn';
        btn.style.cssText='padding:3px 9px;font-size:11.5px;color:var(--cc-subtext);flex-shrink:0;';
        btn.onclick=function(){
          var isCol=localStorage.getItem('cc_ptl_stats_col')==='1';
          localStorage.setItem('cc_ptl_stats_col',isCol?'0':'1');
          syncPtlCol();
        };
        hdr.appendChild(btn);
      }
    }
    function syncPtlCol(){
      var col=localStorage.getItem('cc_ptl_stats_col')==='1',b=document.getElementById('btnPoPtlCol'),s=document.getElementById('poInlinePtlStats');
      if(s)s.style.display=col?'none':'flex';
      if(b)b.innerHTML=col?'&#9654; Expand':'&#9660; Collapse';
    }
    syncPtlCol();
  }
  window.renderInlinePortalStats=function(j){if(_oRndSt)_oRndSt(j);unifyPoCardTheme();};
  setTimeout(unifyPoCardTheme,220);
})();
(function(){
  var _oRndSt2=window.renderInlinePortalStats;
  function stylePlainPtlToggle(){
    var btn=document.getElementById('btnPoPtlCol');
    if(!btn)return;
    btn.className='';
    btn.style.cssText='background:none;border:none;padding:0;font-size:12px;color:var(--cc-subtext);cursor:pointer;user-select:none;flex-shrink:0;';
  }
  window.renderInlinePortalStats=function(j){if(_oRndSt2)_oRndSt2(j);stylePlainPtlToggle();};
  setTimeout(stylePlainPtlToggle,250);
})();
(function(){
  var _oPoWait=window.poWaitCmd,poToastTmr=null;
  var st0=document.getElementById('poStatusMsg');if(st0)st0.innerText='';
  window.poWaitCmd=function(cmd,btn,doneLbl){
    window._ccPoShowToast=true;
    if(_oPoWait)_oPoWait(cmd,btn,doneLbl);
  };
  var obsSt=document.getElementById('poStatusMsg');
  if(obsSt&&typeof MutationObserver!=='undefined'){
    new MutationObserver(function(){
      if(!window._ccPoShowToast){if(obsSt.innerText)obsSt.innerText='';return;}
      if(poToastTmr)clearTimeout(poToastTmr);
      poToastTmr=setTimeout(function(){window._ccPoShowToast=false;obsSt.innerText='';},5000);
    }).observe(obsSt,{childList:true,characterData:true,subtree:true});
  }
})();
(function(){
  var _oRndSt3=window.renderInlinePortalStats;
  function swapPtlBtnToSpan(){
    var old=document.getElementById('btnPoPtlCol');
    if(!old||old.tagName==='SPAN')return;
    var sp=document.createElement('span');
    sp.id='btnPoPtlCol';
    sp.style.cssText='font-size:12px;color:var(--cc-subtext);cursor:pointer;user-select:none;flex-shrink:0;';
    sp.innerHTML=old.innerHTML;
    sp.onclick=old.onclick;
    if(old.parentNode)old.parentNode.replaceChild(sp,old);
  }
  window.renderInlinePortalStats=function(j){if(_oRndSt3)_oRndSt3(j);swapPtlBtnToSpan();};
  setTimeout(swapPtlBtnToSpan,260);
})();
(function(){
  var _oRndSt4=window.renderInlinePortalStats;
  function hideDupPtlUrl(){
    var u=document.getElementById('poPtlUrl');
    if(u&&u.parentNode)u.parentNode.removeChild(u);
  }
  window.renderInlinePortalStats=function(j){if(_oRndSt4)_oRndSt4(j);hideDupPtlUrl();};
  setTimeout(hideDupPtlUrl,260);
})();
(function(){
  function mergePoNoteIntoOverview(){}
  setTimeout(mergePoNoteIntoOverview,150);
  setTimeout(mergePoNoteIntoOverview,450);
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  function ensureNetPortalCard(){
    var pane=document.getElementById('tabNetwork');if(!pane||document.getElementById('netPortalCard'))return;
    var ob=document.getElementById('poPtlBar');if(ob)if (ob.parentNode) ob.parentNode.removeChild(ob);
    var oh=document.getElementById('poPtlHolder');if(oh)oh.style.display='none';
    var c=el('div',{id:'netPortalCard',style:'display:none;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;padding:14px 16px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);'});
    var hdr=el('div',{style:'display:flex;justify-content:space-between;align-items:flex-start;gap:10px;margin-bottom:10px;'});
    var lft=el('div',{style:'flex:1;min-width:220px;'}),tRow=el('div',{style:'display:flex;align-items:center;gap:8px;flex-wrap:wrap;'});
    tRow.appendChild(el('strong',{style:'color:#fff;font-size:15px;'},'ccMerlin User Portal'));
    tRow.appendChild(el('span',{id:'netPtlPill',style:'display:inline-flex;align-items:center;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid #64748b;'},'Checking...'));
    lft.appendChild(tRow);lft.appendChild(el('div',{style:'font-size:13px;color:var(--cc-subtext);margin-top:4px;line-height:1.45;'},'Isolated LAN &amp; VPN self-service portal for non-Admin family profiles (WAN &amp; Guest/IoT blocked via <code>CC_PORTAL</code>).'));
    var spCol=el('span',{id:'btnNetPtlCol',style:'font-size:12px;color:var(--cc-subtext);cursor:pointer;user-select:none;flex-shrink:0;'},'&#9660; Collapse');
    spCol.onclick=function(){var col=localStorage.getItem('cc_net_ptl_col')==='1';localStorage.setItem('cc_net_ptl_col',col?'0':'1');syncNetPtlCol();};
    hdr.appendChild(lft);hdr.appendChild(spCol);c.appendChild(hdr);
    var ctrls=el('div',{style:'display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:10px;'});
    ctrls.appendChild(el('span',{style:'font-size:12px;color:var(--cc-subtext);'},'Port:'));
    var pIn=el('input',{type:'text',id:'inpNetPtlPort',value:'8099',autocomplete:'off','data-lpignore':'true',style:'width:66px;background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:6px;padding:4px 8px;font-size:12.5px;text-align:center;'});
    var bPt=el('button',{type:'button',className:'cc-btn',style:'padding:5px 11px;font-size:12px;'},'Set Port');
    bPt.onclick=function(){var pt=parseInt(pIn.value,10)||8099;var i2=document.getElementById('inpPoPtlPort');if(i2)i2.value=pt;window.poWaitCmd('po_ptl_tog|'+(window._ccPtl&&window._ccPtl.en?'1':'0')+'|'+pt,bPt,'Saving...');};
    var bWd=el('button',{type:'button',className:'cc-btn',style:'padding:5px 11px;font-size:12px;'},'Restart Watchdog');
    bWd.onclick=function(){window.poWaitCmd('po_ptl_wd',bWd,'Restarting...');};
    var bPs=el('button',{type:'button',id:'btnNetPtlPause',className:'cc-btn',style:'padding:5px 11px;font-size:12px;background:rgba(210,153,34,0.16);border-color:#d29922;color:#e3b341;'},'Pause Watchdog');
    bPs.onclick=function(){window.poWaitCmd('po_ptl_pause',bPs,'Pausing...');};
    var bTg=el('button',{type:'button',id:'btnNetPtlEn',className:'cc-btn',style:'padding:5px 13px;font-size:12.5px;'},'User Portal: Disabled');
    bTg.onclick=function(){var pt=parseInt(pIn.value,10)||8099;var nxt=(window._ccPtl&&window._ccPtl.en)?'0':'1';window.poWaitCmd('po_ptl_tog|'+nxt+'|'+pt,bTg,nxt==='1'?'Starting...':'Stopping...');};
    var bPr=el('button',{type:'button',className:'cc-btn',style:'padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;'},'Manage Profiles &rarr;');
    bPr.onclick=function(){if(typeof switchMainTab==='function')switchMainTab('EMAIL');};
    ctrls.appendChild(pIn);ctrls.appendChild(bPt);ctrls.appendChild(bWd);ctrls.appendChild(bPs);ctrls.appendChild(bPr);c.appendChild(ctrls);
    var optRow=el('div',{style:'display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:8px;font-size:12.5px;color:#cbd5e1;'});
    var gwLb=el('label',{style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'}),gwCb=el('input',{type:'checkbox',id:'chkNetPtlGwifi',style:'accent-color:#2dd4bf;color-scheme:dark;width:14px;height:14px;margin:0;'});
    gwCb.onchange=function(){window.poWaitCmd('po_ptl_gwifi|'+(gwCb.checked?'1':'0'),null,'Updating...');};
    gwLb.appendChild(gwCb);gwLb.appendChild(document.createTextNode('Show Wi-Fi Card in User Portal'));optRow.appendChild(gwLb);c.appendChild(optRow);
    c.appendChild(el('div',{id:'netPtlStatsGrid',style:'width:100%;display:flex;flex-wrap:wrap;gap:6px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);'}));if (pane.firstChild) pane.insertBefore(c, pane.firstChild); else pane.appendChild(c);
  }
  function syncNetPtlCol(){var col=localStorage.getItem('cc_net_ptl_col')==='1',g=document.getElementById('netPtlStatsGrid'),b=document.getElementById('btnNetPtlCol');if(g)g.style.display=col?'none':'flex';if(b)b.innerHTML=col?'&#9654; Expand':'&#9660; Collapse';}
  var _oSyncNet=window.syncNetPortalCard,_oLoadMods=window.loadTabModsStatus;
  window.syncNetPortalCard=function(j){
    if(_oSyncNet)_oSyncNet(j);ensureNetPortalCard();var ob=document.getElementById('poPtlBar');if(ob)if (ob.parentNode) ob.parentNode.removeChild(ob);
    var card=document.getElementById('netPortalCard');if(!card||!j)return;
    var poOn=(window._ccTabModState&&typeof window._ccTabModState.pushover_tab!=='undefined')?!!window._ccTabModState.pushover_tab:(j.mod_po!==false);
    card.style.display=poOn?'block':'none';var nn=document.getElementById('mainTabNet');if(nn&&poOn)nn.style.setProperty('display','inline-flex','important');
    var pIn=document.getElementById('inpNetPtlPort');if(pIn&&document.activeElement!==pIn)pIn.value=j.portal_port||8099;
    var gwCb=document.getElementById('chkNetPtlGwifi');if(gwCb)gwCb.checked=!!j.portal_gwifi;
    var bTg=document.getElementById('btnNetPtlEn');if(bTg){var on=!!j.portal_en;bTg.innerText='User Portal: '+(on?'Enabled':'Disabled');bTg.style.borderColor=on?'#3fb950':'#f85149';bTg.style.color=on?'#3fb950':'#ff7b72';}
    var bPs=document.getElementById('btnNetPtlPause');if(bPs)bPs.style.display=(j.portal_en&&!j.portal_paused)?'inline-flex':'none';
    var pill=document.getElementById('netPtlPill');
    if(pill){
      if(!j.portal_en){pill.innerText='DISABLED';pill.style.cssText='display:inline-flex;align-items:center;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(148,163,184,0.16);color:#94a3b8;border:1px solid #64748b;';}
      else if(j.portal_paused){pill.innerText='WATCHDOG PAUSED';pill.style.cssText='display:inline-flex;align-items:center;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(210,153,34,0.18);color:#e3b341;border:1px solid #d29922;';}
      else if(j.portal_run){pill.innerText='ACTIVE (TCP:'+(j.portal_port||8099)+')';pill.style.cssText='display:inline-flex;align-items:center;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(63,185,80,0.16);color:#56d364;border:1px solid rgba(63,185,80,0.4);';}
      else{pill.innerText='RECOVERING';pill.style.cssText='display:inline-flex;align-items:center;padding:2px 10px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(248,81,73,0.18);color:#ff7b72;border:1px solid #f85149;';}
    }
    var sg=document.getElementById('netPtlStatsGrid');
    if(sg){
      var bx='padding:5px 9px;border-radius:6px;background:rgba(0,0,0,0.28);border:1px solid #30363d;font-size:12px;';
      var dCol=j.portal_run?'#3fb950':(j.portal_paused?'#e3b341':(j.portal_en?'#f85149':'#94a3b8'));
      var dTxt=j.portal_run?('Listening (TCP:'+(j.portal_port||8099)+')'):(j.portal_paused?'Paused':(j.portal_en?'Stopped (Recovering)':'Stopped'));
      var fCol=j.ptl_fw?'#3fb950':'#94a3b8',fTxt=j.ptl_fw?'Enforced (br0 / VPN Only)':'Inactive';
      var uH='http://'+(j.lan_ip||'192.168.50.1')+':'+(j.portal_port||8099);
      sg.innerHTML='<div style="'+bx+'"><div style="color:var(--cc-subtext);font-size:11px;">socat Listener</div><strong style="color:'+dCol+';">'+dTxt+'</strong></div>'
        +'<div style="'+bx+'"><div style="color:var(--cc-subtext);font-size:11px;">CC_PORTAL Firewall</div><strong style="color:'+fCol+';">'+fTxt+'</strong></div>'
        +'<div style="'+bx+'"><div style="color:var(--cc-subtext);font-size:11px;">Configured Logins</div><strong style="color:#f0f6fc;">'+(j.ptl_logins||0)+' Non-Admin User(s)</strong></div>'
        +'<div style="'+bx+'"><div style="color:var(--cc-subtext);font-size:11px;">Portal Endpoint</div>'+(j.portal_run?('<a href="'+uH+'" target="_blank" style="color:#79c0ff;font-weight:700;text-decoration:none;">'+uH+' &rarr;</a>'):'<span style="color:#94a3b8;">Offline</span>')+'</div>';
    }
    syncNetPtlCol();
  };
  window.loadTabModsStatus=function(){if(_oLoadMods)_oLoadMods();setTimeout(function(){var nn=document.getElementById('mainTabNet');if(nn&&window._modPoOn)nn.style.setProperty('display','inline-flex','important');},250);};
})();
(function(){
  var _oSyncN2=window.syncNetPortalCard;
  window.syncNetPortalCard=function(j){
    if(_oSyncN2)_oSyncN2(j);
    var gwCb=document.getElementById('chkNetPtlGwifi');if(!gwCb||!j)return;
    var sel=document.getElementById('selNetPtlGwifi');
    if(!sel){
      sel=document.createElement('select');sel.id='selNetPtlGwifi';
      sel.style.cssText='background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:6px;padding:4px 9px;font-size:12px;min-width:170px;';
      sel.onchange=function(){window.poWaitCmd('po_ptl_gwifi|'+(gwCb.checked?'1':'0')+'|'+sel.value,null,'Updating...');};
      gwCb.onchange=function(){sel.disabled=!gwCb.checked;sel.style.opacity=gwCb.checked?'1':'0.42';window.poWaitCmd('po_ptl_gwifi|'+(gwCb.checked?'1':'0')+'|'+(sel.value||''),null,'Updating...');};
      gwCb.parentNode.parentNode.appendChild(sel);
    }
    var list=j.gwifi_list||[];
    sel.innerHTML=list.length?list.map(function(g){return '<option value="'+g.id+'">'+g.ssid+' ('+g.id+')</option>';}).join(''):'<option value="">No active Guest Wi-Fi detected</option>';
    if(j.portal_gwifi_id)sel.value=j.portal_gwifi_id;
    sel.disabled=!gwCb.checked||!list.length;
    sel.style.opacity=(gwCb.checked&&list.length)?'1':'0.42';
  };
})();
(function(){
  var _oEdExpand=window.editPoProfile;
  window.editPoProfile=function(id,nm){
    var card=document.getElementById('poProfilesCard');
    if(card){
      var hdr=card.firstElementChild,body=card.children[1];
      var hint=hdr?hdr.querySelector('.cc-sec-hint'):null;
      if(body&&body.style.display==='none'){
        body.style.display='block';
        if(hint)hint.textContent='▼ Collapse';
        try{localStorage.setItem('cc_em_col_poProfilesCard','0');}catch(e){}
      }
    }
    if(_oEdExpand)_oEdExpand(id,nm);
  };
})();
(function(){
  var _oSyncN3=window.syncNetPortalCard;
  window.syncNetPortalCard=function(j){
    if(_oSyncN3)_oSyncN3(j);
    var gwCb=document.getElementById('chkNetPtlGwifi');if(!gwCb||!j)return;
    var oldSel=document.getElementById('selNetPtlGwifi');if(oldSel&&oldSel.parentNode)oldSel.parentNode.removeChild(oldSel);
    var box=document.getElementById('netPtlGwifiBox');
    if(!box){box=document.createElement('div');box.id='netPtlGwifiBox';box.style.cssText='display:flex;flex-wrap:wrap;gap:6px;align-items:center;';gwCb.parentNode.parentNode.appendChild(box);}
    var list=j.gwifi_list||[],picked=String(j.portal_gwifi_id||'').split(',').filter(Boolean);
    function saveGw(){
      var ids=[];box.querySelectorAll('input:checked').forEach(function(c){ids.push(c.value);});
      window.poWaitCmd('po_ptl_gwifi|'+(gwCb.checked?'1':'0')+'|'+ids.join(','),null,'Updating...');
    }
    gwCb.onchange=function(){box.style.opacity=gwCb.checked?'1':'0.42';box.style.pointerEvents=gwCb.checked?'auto':'none';saveGw();};
    box.innerHTML='';
    list.forEach(function(g){
      var lb=document.createElement('label');lb.style.cssText='display:inline-flex;align-items:center;gap:5px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(45,212,191,0.10);border:1px solid #2dd4bf;color:#f0f6fc;cursor:pointer;';
      var cb=document.createElement('input');cb.type='checkbox';cb.value=g.id;cb.checked=picked.indexOf(g.id)!==-1;cb.style.cssText='accent-color:#2dd4bf;color-scheme:dark;margin:0;';
      cb.onchange=saveGw;lb.appendChild(cb);lb.appendChild(document.createTextNode(g.ssid));box.appendChild(lb);
    });
    box.style.opacity=(gwCb.checked&&list.length)?'1':'0.42';box.style.pointerEvents=(gwCb.checked&&list.length)?'auto':'none';
  };
})();
(function(){
  var _oSyncN4=window.syncNetPortalCard;
  window.syncNetPortalCard=function(j){
    if(_oSyncN4)_oSyncN4(j);
    var gwCb=document.getElementById('chkNetPtlGwifi');if(!gwCb||!j)return;
    var row=gwCb.parentNode.parentNode,box=document.getElementById('netPtlGwifiBox');
    if(!document.getElementById('netPtlGwTrack')){
      gwCb.style.display='none';
      var tr=document.createElement('span');tr.id='netPtlGwTrack';tr.style.cssText='position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:#484f58;transition:background .2s;';
      var kn=document.createElement('span');kn.id='netPtlGwKnob';kn.style.cssText='position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;';
      tr.appendChild(kn);gwCb.parentNode.insertBefore(tr,gwCb.nextSibling);
    }
    function paintGw(){
      var on=!!gwCb.checked,tr=document.getElementById('netPtlGwTrack'),kn=document.getElementById('netPtlGwKnob'),bx=document.getElementById('netPtlGwifiBox');
      if(tr)tr.style.background=on?'#2dd4bf':'#484f58';
      if(kn)kn.style.transform=on?'translateX(18px)':'translateX(0px)';
      if(bx){bx.style.opacity=on?'1':'0.42';bx.style.pointerEvents=on?'auto':'none';}
    }
    gwCb.onchange=function(){window._gwDirty=true;paintGw();};
    if(box){
      box.querySelectorAll('input').forEach(function(c){c.onchange=function(){window._gwDirty=true;};});
    }
    var bSv=document.getElementById('btnNetPtlGwSave');
    if(!bSv&&row){
      bSv=document.createElement('button');bSv.type='button';bSv.id='btnNetPtlGwSave';bSv.className='cc-btn refresh';
      bSv.style.cssText='padding:4px 12px;font-size:12px;';bSv.textContent='Save WiFi Settings';
      bSv.onclick=function(){
        var ids=[],bx=document.getElementById('netPtlGwifiBox');
        if(bx)bx.querySelectorAll('input:checked').forEach(function(c){ids.push(c.value);});
        window._gwDirty=false;
        window.poWaitCmd('po_ptl_gwifi|'+(gwCb.checked?'1':'0')+'|'+ids.join(','),bSv,'Saving...');
      };
      row.appendChild(bSv);
    }
    if(window._gwDirty)paintGw(); else paintGw();
  };
})();
(function(){
  var _oSyncN5=window.syncNetPortalCard;
  function mkSlide(id,checked,onChg){
    var lb=document.createElement('label');lb.style.cssText='display:inline-flex;align-items:center;gap:7px;cursor:pointer;';
    var cb=document.createElement('input');cb.type='checkbox';if(id)cb.id=id;cb.checked=!!checked;cb.style.display='none';
    var tr=document.createElement('span');tr.style.cssText='position:relative;display:inline-block;width:34px;height:18px;border-radius:999px;background:'+(cb.checked?'#38bdf8':'#484f58')+';transition:background .2s;flex-shrink:0;';
    var kn=document.createElement('span');kn.style.cssText='position:absolute;top:2px;left:2px;width:14px;height:14px;border-radius:50%;background:#fff;transition:transform .2s;transform:'+(cb.checked?'translateX(16px)':'translateX(0px)')+';';
    tr.appendChild(kn);lb.appendChild(cb);lb.appendChild(tr);
    cb.syncUI=function(){tr.style.background=cb.checked?'#488fad':'#484f58';kn.style.transform=cb.checked?'translateX(16px)':'translateX(0px)';};
    cb.onchange=function(){cb.syncUI();if(onChg)onChg(cb);};
    return {lb:lb,cb:cb};
  }
  window.syncNetPortalCard=function(j){
    if(_oSyncN5)_oSyncN5(j);
    var gwCb=document.getElementById('chkNetPtlGwifi');if(!gwCb||!j)return;
    var tr0=document.getElementById('netPtlGwTrack');if(tr0)tr0.style.background=gwCb.checked?'#38bdf8':'#484f58';
    var box=document.getElementById('netPtlGwifiBox');if(!box)return;
    if(window._gwDirty)return;
    var list=j.gwifi_list||[],picked=String(j.portal_gwifi_id||'').split(',').filter(Boolean);
    box.innerHTML='';
    list.forEach(function(g){
      var pill=document.createElement('div');pill.style.cssText='display:inline-flex;align-items:center;gap:6px;padding:4px 10px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.09);border:1px solid #3b434b;color:#f0f6fc;';
      var sl=mkSlide('',picked.indexOf(g.id)!==-1,function(){window._gwDirty=true;});
      var _tags=[];if(g.guest)_tags.push('Guest');if(g.node)_tags.push(g.node);sl.cb.value=g.id;sl.lb.appendChild(document.createTextNode(g.ssid + (_tags.length ? ' ('+_tags.join(' • ')+')' : '')));pill.appendChild(sl.lb);box.appendChild(pill);
    });
    box.style.opacity=(gwCb.checked&&list.length)?'1':'0.42';box.style.pointerEvents=(gwCb.checked&&list.length)?'auto':'none';
  };
  var _oSpt=window.syncSecPortalToggle;
  window.syncSecPortalToggle=function(f){if(_oSpt)_oSpt(f);var tr=document.getElementById('poPtlTrack'),cb=document.getElementById('poPtlAllowChk');if(tr&&cb)tr.style.background=cb.checked?'#38bdf8':'#484f58';};
})();
(function(){
  var _oSyncN6=window.syncNetPortalCard;
  window.syncNetPortalCard=function(j){
    if(_oSyncN6)_oSyncN6(j);
    var gwCb=document.getElementById('chkNetPtlGwifi');if(!gwCb)return;
    var oldTr=document.getElementById('netPtlGwTrack');if(oldTr&&oldTr.parentNode)oldTr.parentNode.removeChild(oldTr);
    gwCb.style.cssText='display:inline-block;accent-color:#2f81f7;color-scheme:dark;width:15px;height:15px;margin:0;cursor:pointer;';
    var box=document.getElementById('netPtlGwifiBox');
    if(box){
      box.querySelectorAll('span').forEach(function(sp){
        if(sp.style.width==='34px'&&sp.previousSibling&&sp.previousSibling.type==='checkbox'){
          var cb=sp.previousSibling;
          sp.style.background=cb.checked?'#488fad':'#484f58';
          cb.syncUI=function(){sp.style.background=cb.checked?'#488fad':'#484f58';if(sp.firstChild)sp.firstChild.style.transform=cb.checked?'translateX(16px)':'translateX(0px)';};
        }
      });
    }
  };
  var _oSpt2=window.syncSecPortalToggle;
  window.syncSecPortalToggle=function(f){if(_oSpt2)_oSpt2(f);var tr=document.getElementById('poPtlTrack'),cb=document.getElementById('poPtlAllowChk');if(tr&&cb)tr.style.background=cb.checked?'#488fad':'#484f58';};
})();
(function(){
  function mkSl(id,chk){
    var lb=document.createElement('label');lb.style.cssText='display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:13px;font-weight:700;color:#e6edf3;';
    var cb=document.createElement('input');cb.type='checkbox';cb.id=id;cb.checked=!!chk;cb.style.display='none';
    var tr=document.createElement('span');tr.style.cssText='position:relative;display:inline-block;width:36px;height:19px;border-radius:999px;background:'+(cb.checked?'#488fad':'#484f58')+';transition:background .2s;';
    var kn=document.createElement('span');kn.style.cssText='position:absolute;top:2px;left:2px;width:15px;height:15px;border-radius:50%;background:#fff;transition:transform .2s;transform:'+(cb.checked?'translateX(17px)':'translateX(0px)')+';';
    tr.appendChild(kn);lb.appendChild(cb);lb.appendChild(tr);
    cb.syncUI=function(){tr.style.background=cb.checked?'#488fad':'#484f58';kn.style.transform=cb.checked?'translateX(17px)':'translateX(0px)';};
    cb.onchange=cb.syncUI;return lb;
  }
  var _oLoadEm=window.loadEmailModStatus,_oSaveEm=window.saveEmailMod,_oMnt=window.mountSecPermsBox,_oEd=window.editPoProfile,_oSv=window.savePoProfileForm;
  window.loadEmailModStatus=function(){
    if(_oLoadEm)_oLoadEm();
    var body=document.getElementById('emAlrtBody');if(!body)return;
    var dIn=document.getElementById('emDiskMax');
    if(dIn&&!document.getElementById('emRamMax')){
      dIn.previousSibling.textContent='Max Disk / JFFS (%)';
      var rDiv=document.createElement('div');rDiv.innerHTML='<label style="display:block;font-size:12px;font-weight:700;margin-bottom:4px;">Max RAM (%)</label><input type="number" id="emRamMax" min="50" max="99" style="width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:6px 10px;font-size:12.5px;">';
      dIn.parentNode.parentNode.insertBefore(rDiv,dIn.parentNode);
    }
    fetch('/user/cc_email.json?t='+Date.now(),{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
      if(!j)return;
      var rm=document.getElementById('emRamMax');if(rm)rm.value=j.ram_max||j.disk_max||85;
      var ve=document.getElementById('emViaEmail'),vp=document.getElementById('emViaPo');
      if(ve&&typeof j.via_email==='boolean'){ve.checked=j.via_email;ve.syncUI();}
      if(vp&&typeof j.via_po==='boolean'){vp.checked=j.via_po;vp.syncUI();}
    }).catch(function(){});
  };
  window.saveEmailMod=function(src,btn){
    if(src!=='alrt'){if(_oSaveEm)_oSaveEm(src,btn);return;}
    var orig=btn?btn.innerText:'';if(btn){if(typeof lockBtnW==='function')lockBtnW(btn);btn.disabled=true;btn.innerText=(btn.id==='btnEmAlrtToggle')?'Applying...':'Saving...';}
    var ae=(document.getElementById('emAlertsEn')&&document.getElementById('emAlertsEn').checked)?'1':'0';
    var tm=(document.getElementById('emTempMax')||{}).value||'85',rm=(document.getElementById('emRamMax')||{}).value||'85',dkm=(document.getElementById('emDiskMax')||{}).value||'85';
    var ao=(document.getElementById('emAlertOff')&&document.getElementById('emAlertOff').checked)?'1':'0';
    var cd=(document.getElementById('emCdMin')||{}).value||'60',ci=(document.getElementById('emChkInt')||{}).value||'60';
    var ve=(document.getElementById('emViaEmail')&&document.getElementById('emViaEmail').checked)?'1':'0';
    var vp=(document.getElementById('emViaPo')&&document.getElementById('emViaPo').checked)?'1':'0';
    var svs=document.querySelectorAll('.em-svc-chk:checked'),svArr=[];for(var i=0;i<svs.length;i++)svArr.push(svs[i].value);
    sendNodeCmd('save_em_alrt|'+ae+'|'+tm+'|'+rm+'|'+dkm+'|'+ao+'|'+cd+'|'+ci+'|'+svArr.join(',')+'|'+ve+'|'+vp,function(){
      sendNodeCmd('po_prof_flags|'+vp+'|'+(window._ccPoFlags&&window._ccPoFlags.byp?'1':'0'),function(){
        setTimeout(function(){window._emAlrtOn=(ae==='1');window.loadEmailModStatus();if(btn){btn.disabled=false;if(btn.id==='btnEmAlrtToggle'){btn.innerText='Critical Alerts: '+(window._emAlrtOn?'Enabled':'Disabled');}else{btn.innerText='Saved!';setTimeout(function(){if(btn)btn.innerText=orig;},1200);}}},900);
      });
    });
  };
  window.mountSecPermsBox=function(frm,iS){
    if(_oMnt)_oMnt(frm,iS);
    var row=document.querySelector('#poSecOnlyBox div');
    if(row&&!document.getElementById('poPermSys')){
      var lb=document.createElement('label');lb.style.cssText='display:inline-flex;align-items:center;gap:6px;cursor:pointer;';
      var cb=document.createElement('input');cb.type='checkbox';cb.id='poPermSys';cb.style.cssText='accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;';
      lb.appendChild(cb);lb.appendChild(document.createTextNode('Allow Critical Health & Node/SSH Alerts'));row.appendChild(lb);
    }
  };
  window.editPoProfile=function(id,nm){
    if(_oEd)_oEd(id,nm);
    var list=window._ccPoProfiles||[],prof=null;for(var i=0;i<list.length;i++){if(list[i].id===id){prof=list[i];break;}}
    var pm=','+((prof&&prof.perms!=null)?prof.perms:'wol,mon')+',',cs=document.getElementById('poPermSys');if(cs)cs.checked=pm.indexOf(',sys,')>=0;
  };
  window.savePoProfileForm=function(btn){
    var cs=document.getElementById('poPermSys'),cw=document.getElementById('poPermWol');
    if(cs&&cs.checked&&cw&&!cw.dataset.sysHook){
      var id=(document.getElementById('poEditId').value||'p1').trim(),nm=(document.getElementById('poEditName').value||'').trim()||'User',uk=(document.getElementById('poEditUser').value||'').trim(),tk=(document.getElementById('poEditTok').value||'').trim();
      var pa=[];if(cw.checked)pa.push('wol');if((document.getElementById('poPermMon')||{}).checked)pa.push('mon');if((document.getElementById('poPermWake')||{}).checked)pa.push('wake');if((document.getElementById('poPermChpw')||{}).checked)pa.push('chpw');pa.push('sys');
      var mcs=((document.getElementById('poEditMacs')||{}).value||'').trim();
      window.poWaitCmd('po_prof_save|'+id+'|'+nm+'|'+uk+'|'+tk+'|'+pa.join(',')+'|'+mcs,btn,'Saving...');return;
    }
    if(_oSv)_oSv(btn);
  };
  var _oRndA=window.renderPoProfilesList;
  window.renderPoProfilesList=function(){if(_oRndA)_oRndA();var sc=document.getElementById('poSysChk');if(sc&&sc.parentNode)sc.parentNode.style.display='none';};
})();
(function(){
  var _oLd=window.loadEmailModStatus,_oSv=window.saveEmailMod;
  window.loadEmailModStatus=function(){
    if(_oLd)_oLd();
    setTimeout(function(){var ci=document.getElementById('emChkInt');if(ci&&!ci.value)ci.value='60';},150);
  };
  window.saveEmailMod=function(src,btn){
    if(_oSv)_oSv(src,btn);
    if(src==='alrt'){
      setTimeout(function(){
        if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);
        var ci=document.getElementById('emChkInt');if(ci&&!ci.value)ci.value='60';
      },1300);
    }
  };
})();
(function(){
  var _oSv2=window.saveEmailMod;
  window.saveEmailMod=function(src,btn){
    if(_oSv2)_oSv2(src,btn);
    if(src==='alrt'){
      setTimeout(function(){
        if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',true,btn);
        if(btn)btn.disabled=true;
      },950);
      setTimeout(function(){
        if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);
        if(btn)btn.disabled=false;
      },2150);
    }
  };
})();
(function(){
  var _oLdD=window.loadEmailModStatus;
  window.loadEmailModStatus=function(){
    if(_oLdD)_oLdD();
    var body=document.getElementById('emAlrtBody');
    if(body&&!document.getElementById('emAlrtGuide')){
      var g=document.createElement('div');g.id='emAlrtGuide';
      g.style.cssText='margin:6px 0 10px 0;padding:9px 12px;border-radius:7px;background:rgba(248,81,73,0.06);border-left:3px solid #f85149;font-size:12.5px;color:var(--cc-subtext);line-height:1.5;';
      g.innerHTML='<strong style="color:#f0f6fc;">What Each Alert Monitors:</strong><ul style="margin:4px 0 0 18px;padding:0;">'
        +'<li><strong style="color:#e6edf3;">Hardware &amp; Storage Thresholds:</strong> Alerts when CPU temp, RAM, <code>/jffs</code>, or USB drive usage exceeds your limits (also flags read-only USB mounts, Ext4 errors, &amp; USB 3.0 downgrades).</li>'
        +'<li><strong style="color:#e6edf3;">Mesh / AP Node Offline:</strong> Alerts when any configured AiMesh node or Standalone AP goes unreachable.</li>'
        +'<li><strong style="color:#e6edf3;">Crons &amp; Hooks:</strong> Alerts if <code>ccMerlin</code> cron schedules or boot/firewall hooks are missing.</li>'
        +'<li><strong style="color:#e6edf3;">WoL Relay (UDP:9) &amp; NTP Relay (UDP:123):</strong> Alerts if active <code>socat</code> listeners stop unexpectedly while unpaused.</li>'
        +'<li><strong style="color:#e6edf3;">Admin Lock &amp; IPv6 DNS Sync:</strong> Alerts if <code>CC_ADMIN_LOCK</code> rules are cleared or <code>dnsmasq</code>/Unbound IPv6 settings drift.</li>'
        +'<li><strong style="color:#e6edf3;">SSHD + Node SSH:</strong> Alerts if the router SSH daemon stops or managed node SSH key auth fails.</li>'
        +'<li><strong style="color:#e6edf3;">User Portal:</strong> Alerts if the <code>:8099</code> portal listener or <code>CC_PORTAL</code> firewall drops while unpaused, plus alerts immediately on 5-attempt login lockouts.</li></ul>';
      body.insertBefore(g,body.lastChild);
    }
  };
})();
(function(){
  var _oLdN=window.loadEmailModStatus,_oSvN=window.saveEmailMod;
  window.loadEmailModStatus=function(){
    if(_oLdN)_oLdN();
    setTimeout(function(){
      var ao=document.getElementById('emAlertOff'),svBox=document.getElementById('emSvcAlertChecks');
      if(!ao||!svBox)return;
      if(ao.parentNode&&ao.parentNode.parentNode)ao.parentNode.parentNode.style.display='none';
      if(svBox.previousSibling)svBox.previousSibling.textContent='Monitor Nodes, Services & Hooks:';
    },180);
  };
  window.saveEmailMod=function(src,btn){
    var np=document.getElementById('emNodeOffPill'),ao=document.getElementById('emAlertOff');
    if(np&&ao){var c=np.querySelector('input');if(c)ao.checked=c.checked;}
    if(_oSvN)_oSvN(src,btn);
  };
})();
(function(){
  var _oSv3=window.saveEmailMod;
  window.saveEmailMod=function(src,btn){
    var noCb=document.querySelector('.em-svc-chk[value="node_off"]'),ao=document.getElementById('emAlertOff');
    if(noCb&&ao)ao.checked=noCb.checked;
    if(_oSv3)_oSv3(src,btn);
  };
})();
(function(){
  window.saveEmailMod=function(src,btn){
    var orig=btn?btn.innerText:'';
    if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',true,btn);
    if(btn){if(typeof lockBtnW==='function')lockBtnW(btn);btn.disabled=true;btn.innerText=(btn.id==='btnEmAlrtToggle')?'Applying...':'Saving...';}
    if(src==='dig'){
      var dm=(document.getElementById('emDigestMode')||{}).value||'off',dh=(document.getElementById('emDigestHour')||{}).value||'8',dmi=(document.getElementById('emDigestMin')||{}).value||'0',dw=(document.getElementById('emDigestDow')||{}).value||'0';
      var cs=document.querySelectorAll('.em-sec-chk:checked'),sArr=[];for(var i=0;i<cs.length;i++)sArr.push(cs[i].value);
      sendNodeCmd('save_em_dig|'+dm+'|'+dh+'|'+dmi+'|'+dw+'|'+sArr.join(','),function(){
        setTimeout(function(){window.loadEmailModStatus();if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);if(btn){btn.disabled=false;btn.innerText='Saved!';setTimeout(function(){if(btn)btn.innerText=orig;},1200);}},500);
      });
    }else{
      var ae=(document.getElementById('emAlertsEn')&&document.getElementById('emAlertsEn').checked)?'1':'0';
      var tm=(document.getElementById('emTempMax')||{}).value||'85',rm=(document.getElementById('emRamMax')||{}).value||'85',dkm=(document.getElementById('emDiskMax')||{}).value||'85';
      var noCb=document.querySelector('.em-svc-chk[value="node_off"]'),aoEl=document.getElementById('emAlertOff');if(noCb&&aoEl)aoEl.checked=noCb.checked;
      var ao=(aoEl&&aoEl.checked)?'1':'0',cd=(document.getElementById('emCdMin')||{}).value||'60',ci=(document.getElementById('emChkInt')||{}).value||'60';
      var ve=(document.getElementById('emViaEmail')&&document.getElementById('emViaEmail').checked)?'1':'0',vp=(document.getElementById('emViaPo')&&document.getElementById('emViaPo').checked)?'1':'0';
      var svs=document.querySelectorAll('.em-svc-chk:checked'),svArr=[];for(var j=0;j<svs.length;j++)if(svs[j].value!=='node_off')svArr.push(svs[j].value);
      sendNodeCmd('save_em_alrt|'+ae+'|'+tm+'|'+rm+'|'+dkm+'|'+ao+'|'+cd+'|'+ci+'|'+svArr.join(',')+'|'+ve+'|'+vp,function(){
        sendNodeCmd('po_prof_flags|'+vp+'|'+(window._ccPoFlags&&window._ccPoFlags.byp?'1':'0'),function(){
          setTimeout(function(){window._emAlrtOn=(ae==='1');window.loadEmailModStatus();if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);if(btn){btn.disabled=false;if(btn.id==='btnEmAlrtToggle'){btn.innerText='Critical Alerts: '+(window._emAlrtOn?'Enabled':'Disabled');}else{btn.innerText='Saved!';setTimeout(function(){if(btn)btn.innerText=orig;},1200);}}},500);
        });
      });
    }
  };
})();
(function(){
  function waitEmJson(prevU, done){
    var t=0,tm=setInterval(function(){
      t++;fetch('/user/cc_email.json?t='+Date.now(),{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(j){
        if((j&&j.updated&&j.updated!==prevU)||t>=18){clearInterval(tm);if(done)done(j);}
      }).catch(function(){});
    },350);
  }
  window.saveEmailMod=function(src,btn){
    var orig=btn?btn.innerText:'';
    if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',true,btn);
    if(btn){if(typeof lockBtnW==='function')lockBtnW(btn);btn.disabled=true;btn.innerText=(btn.id==='btnEmAlrtToggle')?'Applying...':'Saving...';}
    fetch('/user/cc_email.json?t='+Date.now(),{cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;}).then(function(curJ){
      var prevU=(curJ&&curJ.updated)||'';
      if(src==='dig'){
        var dm=(document.getElementById('emDigestMode')||{}).value||'off',dh=(document.getElementById('emDigestHour')||{}).value||'8',dmi=(document.getElementById('emDigestMin')||{}).value||'0',dw=(document.getElementById('emDigestDow')||{}).value||'0';
        var cs=document.querySelectorAll('.em-sec-chk:checked'),sArr=[];for(var i=0;i<cs.length;i++)sArr.push(cs[i].value);
        sendNodeCmd('save_em_dig|'+dm+'|'+dh+'|'+dmi+'|'+dw+'|'+sArr.join(','),function(){
          waitEmJson(prevU,function(){window.loadEmailModStatus();if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);if(btn){btn.disabled=false;btn.innerText='Saved!';setTimeout(function(){if(btn)btn.innerText=orig;},1200);}});
        });
      }else{
        var ae=(document.getElementById('emAlertsEn')&&document.getElementById('emAlertsEn').checked)?'1':'0';
        var tm=(document.getElementById('emTempMax')||{}).value||'85',rm=(document.getElementById('emRamMax')||{}).value||'85',dkm=(document.getElementById('emDiskMax')||{}).value||'85';
        var noCb=document.querySelector('.em-svc-chk[value="node_off"]'),ao=(noCb&&noCb.checked)?'1':'0';
        var aoEl=document.getElementById('emAlertOff');if(aoEl)aoEl.checked=(ao==='1');
        var cd=(document.getElementById('emCdMin')||{}).value||'60',ci=(document.getElementById('emChkInt')||{}).value||'60';
        var ve=(document.getElementById('emViaEmail')&&document.getElementById('emViaEmail').checked)?'1':'0',vp=(document.getElementById('emViaPo')&&document.getElementById('emViaPo').checked)?'1':'0';
        var svs=document.querySelectorAll('.em-svc-chk:checked'),svArr=[];for(var j=0;j<svs.length;j++)if(svs[j].value!=='node_off')svArr.push(svs[j].value);
        sendNodeCmd('save_em_alrt|'+ae+'|'+tm+'|'+rm+'|'+dkm+'|'+ao+'|'+cd+'|'+ci+'|'+svArr.join(',')+'|'+ve+'|'+vp,function(){
          sendNodeCmd('po_prof_flags|'+vp+'|'+(window._ccPoFlags&&window._ccPoFlags.byp?'1':'0'),function(){
            waitEmJson(prevU,function(){window._emAlrtOn=(ae==='1');window.loadEmailModStatus();if(typeof window.ccLockScope==='function')window.ccLockScope('#tabEmail',false);if(btn){btn.disabled=false;if(btn.id==='btnEmAlrtToggle'){btn.innerText='Critical Alerts: '+(window._emAlrtOn?'Enabled':'Disabled');}else{btn.innerText='Saved!';setTimeout(function(){if(btn)btn.innerText=orig;},1200);}}});
          });
        });
      }
    });
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oSw=window.switchMainTab,_oLm=window.loadTabModsStatus,_oSyncN=window.syncNetPortalCard;
  function ensurePtlTab(){
    var nav=document.querySelector('.cc-nav-bar');if(!nav||document.getElementById('mainTabPtl'))return;
    var pBtn=el('button',{type:'button',id:'mainTabPtl',className:'cc-nav-tab',style:'display:none;padding:8px 14px !important;'},'User Portal');
    pBtn.onclick=function(){window.switchMainTab('PORTAL');};
    var emNav=document.getElementById('mainTabEm');if(emNav)nav.insertBefore(pBtn,emNav);else nav.appendChild(pBtn);
    var pane=el('div',{id:'tabPortal',style:'display:none;padding-top:4px;'});nav.parentNode.insertBefore(pane,nav.nextSibling);
    var secBody=document.getElementById('modCatBody_sec');
    if(secBody&&!document.getElementById('btnModPortalTab')){
      var r=el('div',{style:'background:rgba(26,32,40,0.72);border:1px solid #3b434b;border-radius:8px;padding:12px 14px;margin-top:10px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;'});
      r.innerHTML='<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">ccMerlin User Portal (LAN / VPN)</strong><span style="display:inline-block;margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:#79c0ff;border:1px solid rgba(88,166,255,0.32);">Adds Top Tab: User Portal</span><div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Isolated LAN &amp; VPN self-service portal for family/secondary user profiles, per-user Pushover &amp; Email alert preferences, device Wake PC buttons, and Guest Wi-Fi sharing.</div></div>'
        +'<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;"><button type="button" id="jmpModPtl" class="cc-btn" style="display:none;padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="switchMainTab(&quot;PORTAL&quot;)">Open Tab &rarr;</button><button type="button" id="btnModPortalTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;portal&quot;,this)">User Portal: Loading...</button></div>';
      secBody.appendChild(r);
    }
  }
  window.switchMainTab=function(t){
    ensurePtlTab();if(_oSw)_oSw(t);
    var p=document.getElementById('tabPortal'),b=document.getElementById('mainTabPtl');
    if(p)p.style.display=(t==='PORTAL')?'block':'none';if(b)b.classList.toggle('active',t==='PORTAL');
    if(t==='PORTAL')window.loadPoNotifyStatus();
  };
  window.loadTabModsStatus=function(){
    ensurePtlTab();if(_oLm)_oLm();
    var st=window._ccTabModState||{},on=!!st.portal_tab;
    var b=document.getElementById('btnModPortalTab');if(b){b.innerText='User Portal: '+(on?'Enabled':'Disabled');b.style.borderColor=on?'#3fb950':'#f85149';b.style.color=on?'#3fb950':'#ff7b72';}
    var nb=document.getElementById('mainTabPtl');if(nb)nb.style.setProperty('display',on?'inline-flex':'none','important');
    var jb=document.getElementById('jmpModPtl');if(jb)jb.style.setProperty('display',on?'inline-flex':'none','important');
    var sb=document.getElementById('modCatBadge_sec');if(sb){var cnt=(window._alEnabledState?1:0)+(st.sched_tab?1:0)+(on?1:0);sb.className='badge '+(cnt?'b-reg':'b-iot');sb.innerText=cnt+' / 3 Active';}
  };
  window.syncNetPortalCard=function(j){
    ensurePtlTab();if(_oSyncN)_oSyncN(j);
    var paneP=document.getElementById('tabPortal'),nc=document.getElementById('netPortalCard');
    if(paneP&&nc&&nc.parentNode!==paneP)paneP.insertBefore(nc,paneP.firstChild);
    var st=window._ccTabModState||{},on=!!st.portal_tab;if(nc)nc.style.display=on?'block':'none';
    var prBtn=nc?nc.querySelector('button[onclick*="EMAIL"]'):null;if(prBtn)prBtn.innerHTML='Pushover Setup &rarr;';
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oSw=window.switchMainTab,_oLm=window.loadTabModsStatus,_oSyncN=window.syncNetPortalCard;
  function ensurePtlTab(){
    var nav=document.querySelector('.cc-nav-bar');if(!nav||document.getElementById('mainTabPtl'))return;
    var pBtn=el('button',{type:'button',id:'mainTabPtl',className:'cc-nav-tab',style:'display:none;padding:8px 14px !important;'},'User Portal');
    pBtn.onclick=function(){window.switchMainTab('PORTAL');};
    nav.appendChild(pBtn);
    var pane=el('div',{id:'tabPortal',style:'display:none;padding-top:4px;'});nav.parentNode.insertBefore(pane,nav.nextSibling);
    var secBody=document.getElementById('modCatBody_sec');
    if(secBody&&!document.getElementById('btnModPortalTab')){
      var r=el('div',{style:'background:rgba(26,32,40,0.72);border:1px solid #3b434b;border-radius:8px;padding:12px 14px;margin-top:10px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;'});
      r.innerHTML='<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">ccMerlin User Portal (LAN / VPN)</strong><span style="display:inline-block;margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:#79c0ff;border:1px solid rgba(88,166,255,0.32);">Adds Top Tab: User Portal</span><div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Isolated LAN &amp; VPN self-service portal for family/secondary user profiles, per-user Pushover &amp; Email alert preferences, device Wake PC buttons, and Guest Wi-Fi sharing.</div></div>'
        +'<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;"><button type="button" id="jmpModPtl" class="cc-btn" style="display:none;padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="switchMainTab(&quot;PORTAL&quot;)">Open Tab &rarr;</button><button type="button" id="btnModPortalTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;portal&quot;,this)">User Portal: Loading...</button></div>';
      secBody.appendChild(r);
    }
  }
  window.switchMainTab=function(t){
    ensurePtlTab();if(_oSw)_oSw(t);
    var p=document.getElementById('tabPortal'),b=document.getElementById('mainTabPtl');
    if(p)p.style.display=(t==='PORTAL')?'block':'none';if(b)b.classList.toggle('active',t==='PORTAL');
    if(t==='PORTAL')window.loadPoNotifyStatus();
  };
  window.loadTabModsStatus=function(){
    ensurePtlTab();if(_oLm)_oLm();
    var st=window._ccTabModState||{},on=!!st.portal_tab;
    var b=document.getElementById('btnModPortalTab');if(b){b.innerText='User Portal: '+(on?'Enabled':'Disabled');b.style.borderColor=on?'#3fb950':'#f85149';b.style.color=on?'#3fb950':'#ff7b72';}
    var nb=document.getElementById('mainTabPtl');if(nb)nb.style.setProperty('display',on?'inline-flex':'none','important');
    var jb=document.getElementById('jmpModPtl');if(jb)jb.style.setProperty('display',on?'inline-flex':'none','important');
    var sb=document.getElementById('modCatBadge_sec');if(sb){var cnt=(window._alEnabledState?1:0)+(st.sched_tab?1:0)+(on?1:0);sb.className='badge '+(cnt?'b-reg':'b-iot');sb.innerText=cnt+' / 3 Active';}
  };
  window.syncNetPortalCard=function(j){
    ensurePtlTab();if(_oSyncN)_oSyncN(j);
    var paneP=document.getElementById('tabPortal'),nc=document.getElementById('netPortalCard');
    if(paneP&&nc&&nc.parentNode!==paneP)paneP.insertBefore(nc,paneP.firstChild);
    var st=window._ccTabModState||{},on=!!st.portal_tab;if(nc)nc.style.display=on?'block':'none';
    var prBtn=nc?nc.querySelector('button[onclick*="EMAIL"]'):null;if(prBtn)prBtn.innerHTML='Pushover Setup &rarr;';
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oSyncN2=window.syncNetPortalCard,_oRnd2=window.renderPoProfilesList,_oEd2=window.editPoProfile,_oSv2=window.savePoProfileForm;
  window.syncNetPortalCard=function(j){
    if(_oSyncN2)_oSyncN2(j);
    var paneP=document.getElementById('tabPortal'),secBox=document.getElementById('poSecSecBox');
    if(paneP&&secBox&&!document.getElementById('ptlUsersCard')){
      var uCard=el('div',{id:'ptlUsersCard',style:'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;margin-bottom:12px;'});
      var uTop=el('div',{style:'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;margin-bottom:10px;'});
      uTop.innerHTML='<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15.5px;">User Portal Profiles &amp; Notification Recipients</strong><div style="font-size:13px;color:var(--cc-subtext);margin-top:4px;line-height:1.45;">Manage family/secondary user logins, assigned devices, and per-user Pushover or Email alert routing. <em>Note: In order to use Pushover, an Admin profile &amp; App API Token must be set up on <strong>Notifications</strong>.</em></div></div>';
      var uBtns=el('div',{style:'display:flex;gap:8px;flex-wrap:wrap;'});
      var bPo=el('button',{type:'button',className:'cc-btn',style:'padding:6px 12px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;'},'Pushover Setup &rarr;');bPo.onclick=function(){window.switchMainTab('EMAIL');};
      var bAd=el('button',{type:'button',className:'cc-btn refresh',style:'padding:6px 13px;font-size:12.5px;'},'+ Add User');bAd.onclick=function(){window.editPoProfile('','');};
      uBtns.appendChild(bPo);uBtns.appendChild(bAd);uTop.appendChild(uBtns);uCard.appendChild(uTop);
      uCard.appendChild(secBox);paneP.appendChild(uCard);
    }
    var admBox=document.getElementById('poAdminSecBox');
    if(admBox&&!document.getElementById('poNotifUsersLink')){
      var lk=el('div',{id:'poNotifUsersLink',style:'margin-top:10px;padding:9px 12px;border-radius:7px;background:rgba(56,189,248,0.08);border-left:3px solid #38bdf8;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;font-size:13px;'});
      lk.innerHTML='<span><strong style="color:#79c0ff;">Secondary User Profiles:</strong> Configure secondary user logins, Pushover keys &amp; emails on <strong>User Portal</strong> (all configured recipients appear automatically in WoL &amp; alert dropdowns).</span>';
      var bGo=el('button',{type:'button',className:'cc-btn',style:'padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;'},'Manage Users &rarr;');bGo.onclick=function(){window.switchMainTab('PORTAL');};
      lk.appendChild(bGo);admBox.appendChild(lk);
    }
  };
  window.renderPoProfilesList=function(){
    if(_oRnd2)_oRnd2();
    var profs=window._ccPoProfiles||[],admList=document.getElementById('poAdminList');
    if(admList&&profs.length){
      admList.innerHTML='';
      var admRow=document.getElementById('poProfRow_'+profs[0].id);if(admRow)admList.appendChild(admRow);
      var ef=document.getElementById('poEditForm');if(ef&&ef.style.display==='block'&&document.getElementById('poEditId').value===profs[0].id)admList.appendChild(ef);
    }
    profs.forEach(function(p,idx){
      if(idx===0||!p.email)return;var row=document.getElementById('poProfRow_'+p.id);if(!row||row.querySelector('.cc-em-pill'))return;
      var bd=el('span',{className:'cc-em-pill',style:'margin-left:6px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(56,189,248,0.14);color:#79c0ff;border:1px solid #38bdf8;'},'Email: Ready');
      row.firstElementChild.insertBefore(bd,row.firstElementChild.children[2]||null);
    });
    var pCard=document.getElementById('poProfilesCard');
    if(pCard){var addB=pCard.querySelector('button.refresh');if(addB&&addB.textContent.indexOf('Add Profile')!==-1&&profs.length>0)addB.style.display='none';}
  };
  window.editPoProfile=function(id,nm){
    if(_oEd2)_oEd2(id,nm);
    var uInp=document.getElementById('poEditUser');
    if(uInp&&uInp.parentNode&&uInp.parentNode.parentNode&&!document.getElementById('poEditEmail')){
      var ew=el('div');ew.innerHTML='<label style="display:block;font-size:13px;font-weight:700;margin-bottom:3px;">Email Address (Optional)</label><input type="text" id="poEditEmail" autocomplete="off" data-lpignore="true" placeholder="user@example.com" style="width:100%;box-sizing:border-box;background:#161b22;color:#f0f6fc;border:1px solid #484f58;padding:7px 10px;border-radius:6px;font-size:13px;">';
      uInp.parentNode.parentNode.appendChild(ew);
    }
    var profs=window._ccPoProfiles||[],prof=null;for(var i=0;i<profs.length;i++){if(profs[i].id===id){prof=profs[i];break;}}
    var isAdm=(profs.length&&id===profs[0].id)||(!id&&!profs.length);
    var emEl=document.getElementById('poEditEmail');if(emEl){emEl.parentNode.style.display=isAdm?'none':'';emEl.value=(prof&&prof.email)?prof.email:'';}
    var ef=document.getElementById('poEditForm');
    if(ef&&ef.style.display==='block'){
      if(isAdm){var admList=document.getElementById('poAdminList');if(admList)admList.appendChild(ef);}
      else{var row=id?document.getElementById('poProfRow_'+id):null,list=document.getElementById('poProfilesList');if(row&&row.parentNode)row.parentNode.insertBefore(ef,row.nextSibling);else if(list&&list.parentNode)list.parentNode.insertBefore(ef,list);}
    }
  };
  window.savePoProfileForm=function(btn){
    var sb=document.getElementById('poSecOnlyBox');
    if(sb&&sb.style.display!=='none'){
      var id=(document.getElementById('poEditId').value||'p1').trim(),nm=(document.getElementById('poEditName').value||'').trim()||'User',uk=(document.getElementById('poEditUser').value||'').trim();
      var pa=[];if((document.getElementById('poPermWol')||{}).checked)pa.push('wol');if((document.getElementById('poPermMon')||{}).checked)pa.push('mon');if((document.getElementById('poPermWake')||{}).checked)pa.push('wake');if((document.getElementById('poPermChpw')||{}).checked)pa.push('chpw');if((document.getElementById('poPermSys')||{}).checked)pa.push('sys');
      var mcs=((document.getElementById('poEditMacs')||{}).value||'').trim(),em=((document.getElementById('poEditEmail')||{}).value||'').trim()||'CLEAR';
      var u=(document.getElementById('poAuthUsr')||{}).value||'',pw=(document.getElementById('poAuthPwd')||{}).value||'',on=!!(document.getElementById('poPtlAllowChk')||{}).checked;
      if(on&&!u.trim()){alert('Enter a Portal Username or turn off Allow Portal.');return;}
      if(u.trim())sendNodeCmd('po_ptl_auth|'+id+'|'+u.trim()+'|'+pw.trim(),function(){sendNodeCmd('po_ptl_en|'+id+'|'+(on?'1':'0'));});
      window.poWaitCmd('po_prof_save|'+id+'|'+nm+'|'+uk+'||'+(pa.length?pa.join(','):'none')+'|'+mcs+'|'+em,btn,'Saving...');return;
    }
    if(_oSv2)_oSv2(btn);
  };
})();
(function(){
  var _oRndS3=window.renderPoProfilesList;
  window.renderPoProfilesList=function(){
    if(_oRndS3)_oRndS3();
    var lk=document.getElementById('poNotifUsersLink');if(!lk)return;
    var box=document.getElementById('poNotifSecPills');
    if(!box){box=document.createElement('div');box.id='poNotifSecPills';box.style.cssText='width:100%;display:flex;flex-wrap:wrap;gap:6px;align-items:center;margin-top:4px;padding-top:6px;border-top:1px solid rgba(255,255,255,0.08);';lk.appendChild(box);}
    var secs=(window._ccPoProfiles||[]).slice(1);
    box.innerHTML=secs.length?secs.map(function(u){
      var pBadge=u.ready?'<span style="color:#3fb950;">Pushover: Ready</span>':'<span style="color:#e3b341;">Pushover: Needs Key</span>';
      var eBadge=u.email?(' &bull; <span style="color:#79c0ff;">Email: Ready</span>'):'';
      return '<span style="display:inline-flex;align-items:center;gap:6px;padding:3px 10px;border-radius:999px;font-size:12px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;color:#f0f6fc;"><strong>'+escHtml(u.name)+'</strong> <span style="font-size:11px;font-weight:700;">('+pBadge+eBadge+')</span></span>';
    }).join(''):'<span style="font-size:12px;color:var(--cc-subtext);font-style:italic;">No secondary profiles created yet &mdash; click Manage Users &rarr; to add one.</span>';
  };
})();
(function(){
  function bootPortalTabNow(){
    if(typeof window.loadTabModsStatus==='function')window.loadTabModsStatus();
    if(typeof window.loadPoNotifyStatus==='function'){window._lastPoSig='';window.loadPoNotifyStatus();}
  }
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',bootPortalTabNow);
  else setTimeout(bootPortalTabNow,120);
})();
(function(){
  var _oRnd82=window.renderPoProfilesList,_oSync82=window.syncNetPortalCard;
  window.renderPoProfilesList=function(){
    if(_oRnd82)_oRnd82();
    var profs=window._ccPoProfiles||[],admList=document.getElementById('poAdminList');
    if(admList&&profs.length){
      admList.innerHTML='';
      var admRow=document.getElementById('poProfRow_'+profs[0].id);
      if(admRow)admList.appendChild(admRow);
      var ef=document.getElementById('poEditForm');
      if(ef&&ef.style.display==='block'&&document.getElementById('poEditId').value===profs[0].id)admList.appendChild(ef);
    }
    var pCard=document.getElementById('poProfilesCard');
    if(pCard&&profs.length){
      pCard.querySelectorAll('button').forEach(function(b){if(b.textContent.indexOf('Add Profile')!==-1)b.style.display='none';});
    }
  };
  window.syncNetPortalCard=function(j){
    if(_oSync82)_oSync82(j);
    var nc=document.getElementById('netPortalCard');
    if(nc){nc.querySelectorAll('button').forEach(function(b){if(b.textContent.indexOf('Manage Profiles')!==-1||b.textContent.indexOf('Pushover Setup')!==-1)b.style.display='none';});}
  };
})();
(function(){
  var _oRnd83=window.renderPoProfilesList,_oSync83=window.syncNetPortalCard;
  window.renderPoProfilesList=function(){
    if(_oRnd83)_oRnd83();
    var profs=window._ccPoProfiles||[],admList=document.getElementById('poAdminList');
    if(admList&&profs.length&&!admList.children.length){
      var p=profs[0],bCol=p.ready?'#3fb950':'#e3b341',bBg=p.ready?'rgba(63,185,80,0.15)':'rgba(210,153,34,0.16)';
      var row=document.createElement('div');row.id='poProfRow_'+p.id;
      row.style.cssText='display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;padding:10px 13px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;border-radius:7px;';
      row.innerHTML='<div><strong style="color:#f0f6fc;font-size:14.5px;">'+escHtml(p.name)+'</strong><span style="margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(56,189,248,0.16);color:#79c0ff;border:1px solid #38bdf8;">Admin</span><span style="margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:'+bBg+';color:'+bCol+';border:1px solid '+bCol+';">'+(p.ready?'Pushover: Ready':'Pushover: Needs Key/Token')+'</span><div style="font-size:12.5px;color:var(--cc-subtext);margin-top:6px;">Router Health, Node/SSH, Bypass &amp; Assigned PCs</div></div>';
      var acts=document.createElement('div');acts.style.cssText='display:flex;gap:6px;align-items:center;';
      var bEd=document.createElement('button');bEd.type='button';bEd.className='cc-btn';bEd.style.cssText='padding:5px 13px;font-size:12.5px;';bEd.textContent='Edit';bEd.onclick=function(){window.editPoProfile(p.id,p.name);};
      var bTs=document.createElement('button');bTs.type='button';bTs.className='cc-btn';bTs.style.cssText='padding:5px 13px;min-width:88px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;';bTs.textContent='Test';bTs.disabled=!p.ready;bTs.onclick=function(){window.testPoProfile(p.id,bTs);};
      var bDl=document.createElement('button');bDl.type='button';bDl.className='cc-btn';bDl.style.cssText='padding:5px 13px;font-size:12.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;';bDl.textContent='Remove';bDl.onclick=function(){window.delPoProfile(p.id,p.name,bDl);};
      acts.appendChild(bEd);acts.appendChild(bTs);acts.appendChild(bDl);row.appendChild(acts);admList.appendChild(row);
    }
    var pCard=document.getElementById('poProfilesCard');
    if(pCard&&profs.length)pCard.querySelectorAll('button').forEach(function(b){if((b.textContent||'').indexOf('Add Profile')!==-1)b.style.display='none';});
    var nc=document.getElementById('netPortalCard');
    if(nc)nc.querySelectorAll('button').forEach(function(b){if((b.textContent||'').indexOf('Manage Profiles')!==-1||(b.textContent||'').indexOf('Pushover Setup')!==-1)b.style.display='none';});
  };
  window.syncNetPortalCard=function(j){if(_oSync83)_oSync83(j);window.renderPoProfilesList();};
})();
(function(){
  function isAdmP(p,idx){return idx===0||(p&&String(p.perms||'').indexOf('admin')!==-1);}
  var _oRnd84=window.renderPoProfilesList,_oEd84=window.editPoProfile,_oSv84=window.savePoProfileForm;
  window.renderPoProfilesList=function(){
    if(_oRnd84)_oRnd84();
    var profs=window._ccPoProfiles||[],admList=document.getElementById('poAdminList'),secList=document.getElementById('poProfilesList');
    var pCard=document.getElementById('poProfilesCard');
    if(pCard)pCard.querySelectorAll('button').forEach(function(b){if((b.textContent||'').indexOf('Add Profile')!==-1||(b.textContent||'').indexOf('Add Admin Profile')!==-1){b.style.display='inline-flex';b.textContent='+ Add Admin Profile';b.onclick=function(){window.editPoProfile('__NEW_ADM__','');};}});
    if(admList){
      admList.innerHTML='';
      profs.forEach(function(p,idx){
        if(!isAdmP(p,idx))return;
        var bCol=p.ready?'#3fb950':'#e3b341',bBg=p.ready?'rgba(63,185,80,0.15)':'rgba(210,153,34,0.16)';
        var row=document.createElement('div');row.id='poProfRow_'+p.id;
        row.style.cssText='display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;padding:10px 13px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;border-radius:7px;';
        row.innerHTML='<div><strong style="color:#f0f6fc;font-size:14.5px;">'+escHtml(p.name)+'</strong><span style="margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(56,189,248,0.16);color:#79c0ff;border:1px solid #38bdf8;">Admin</span><span style="margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:'+bBg+';color:'+bCol+';border:1px solid '+bCol+';">'+(p.ready?'Pushover: Ready':'Pushover: Needs Key/Token')+'</span><div style="font-size:12.5px;color:var(--cc-subtext);margin-top:6px;">Router Health, Node/SSH, Bypass &amp; Assigned PCs</div></div>';
        var acts=document.createElement('div');acts.style.cssText='display:flex;gap:6px;align-items:center;';
        var bEd=document.createElement('button');bEd.type='button';bEd.className='cc-btn';bEd.style.cssText='padding:5px 13px;font-size:12.5px;';bEd.textContent='Edit';bEd.onclick=function(){window.editPoProfile(p.id,p.name);};
        var bTs=document.createElement('button');bTs.type='button';bTs.className='cc-btn';bTs.style.cssText='padding:5px 13px;min-width:88px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;';bTs.textContent='Test';bTs.disabled=!p.ready;bTs.onclick=function(){window.testPoProfile(p.id,bTs);};
        var bDl=document.createElement('button');bDl.type='button';bDl.className='cc-btn';bDl.style.cssText='padding:5px 13px;font-size:12.5px;background:rgba(248,81,73,0.18);border-color:#f85149;color:#ff7b72;';bDl.textContent='Remove';bDl.onclick=function(){window.delPoProfile(p.id,p.name,bDl);};
        acts.appendChild(bEd);acts.appendChild(bTs);acts.appendChild(bDl);row.appendChild(acts);admList.appendChild(row);
        var ef=document.getElementById('poEditForm');if(ef&&ef.style.display==='block'&&document.getElementById('poEditId').value===p.id)admList.appendChild(ef);
      });
      var ef2=document.getElementById('poEditForm');if(ef2&&ef2.style.display==='block'&&ef2.dataset.newAdm==='1')admList.appendChild(ef2);
    }
    if(secList){
      profs.forEach(function(p,idx){if(isAdmP(p,idx)){var sr=secList.querySelector('#poProfRow_'+p.id);if(sr&&sr.parentNode)sr.parentNode.removeChild(sr);}});
      var secs=profs.filter(function(p,idx){return !isAdmP(p,idx);});
      var box=document.getElementById('poNotifSecPills');
      if(box)box.innerHTML=secs.length?secs.map(function(u){var pb=u.ready?'<span style="color:#3fb950;">Pushover: Ready</span>':'<span style="color:#e3b341;">Pushover: Needs Key</span>',eb=u.email?(' &bull; <span style="color:#79c0ff;">Email: Ready</span>'):'';return '<span style="display:inline-flex;align-items:center;gap:6px;padding:3px 10px;border-radius:999px;font-size:12px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;color:#f0f6fc;"><strong>'+escHtml(u.name)+'</strong> <span style="font-size:11px;font-weight:700;">('+pb+eb+')</span></span>';}).join(''):'<span style="font-size:12px;color:var(--cc-subtext);font-style:italic;">No secondary profiles created yet &mdash; click Manage Users &rarr; to add one.</span>';
    }
  };
  window.editPoProfile=function(id,nm){
    var isNewAdm=(id==='__NEW_ADM__');
    if(_oEd84)_oEd84(isNewAdm?'':id,nm);
    var ef=document.getElementById('poEditForm'),profs=window._ccPoProfiles||[];
    if(!ef)return;
    ef.dataset.newAdm=isNewAdm?'1':'0';
    var idx=profs.findIndex(function(x){return x.id===id;});
    var isAdm=isNewAdm||(idx>=0&&isAdmP(profs[idx],idx))||(!id&&!profs.length);
    if(isAdm){
      var sb=document.getElementById('poSecOnlyBox');if(sb)sb.style.display='none';
      var emEl=document.getElementById('poEditEmail');if(emEl)emEl.parentNode.style.display='none';
      var tl=document.getElementById('poTokHint');if(tl&&tl.parentNode)tl.parentNode.style.display='';
      var tkEl=document.getElementById('poEditTok');if(tkEl&&!tkEl.value&&profs[0]&&profs[0].atok)tkEl.value=profs[0].atok;
      document.getElementById('poFormTitle').textContent=isNewAdm?'Add Admin Pushover Profile':('Edit Admin Profile: '+(nm||id));
      var admList=document.getElementById('poAdminList');if(admList)admList.appendChild(ef);
    }
  };
  window.savePoProfileForm=function(btn){
    var ef=document.getElementById('poEditForm'),sb=document.getElementById('poSecOnlyBox');
    if(ef&&(ef.dataset.newAdm==='1'||(sb&&sb.style.display==='none'))){
      var id=(document.getElementById('poEditId').value||'p1').trim(),nm=(document.getElementById('poEditName').value||'').trim()||'Admin';
      var uk=(document.getElementById('poEditUser').value||'').trim(),tk=(document.getElementById('poEditTok').value||'').trim();
      ef.dataset.newAdm='0';
      window.poWaitCmd('po_prof_save|'+id+'|'+nm+'|'+uk+'|'+tk+'|admin|',btn,'Saving...');return;
    }
    if(_oSv84)_oSv84(btn);
  };
})();
(function(){
  window.ccUI = window.ccUI || {
    el: function(t, a, h) {
      var e = document.createElement(t);
      if (a) for (var k in a) { if (k === 'style') e.style.cssText = a[k]; else if (k === 'className') e.className = a[k]; else e.setAttribute(k, a[k]); }
      if (h != null) e.innerHTML = h;
      return e;
    },
    slide: function(id, checked, onChg) {
      var lb = this.el('label', {style:'display:inline-flex;align-items:center;gap:7px;cursor:pointer;font-size:var(--cc-fs-body);font-weight:700;color:#e6edf3;'});
      var cb = this.el('input', {type:'checkbox', style:'display:none;'});
      if (id) cb.id = id;
      cb.checked = !!checked;
      var tr = this.el('span', {className:'cc-slide-track' + (cb.checked ? ' on' : '')});
      tr.appendChild(this.el('span', {className:'cc-slide-knob'}));
      lb.appendChild(cb); lb.appendChild(tr);
      cb.syncUI = function() { tr.classList.toggle('on', !!cb.checked); };
      cb.onchange = function() { cb.syncUI(); if (onChg) onChg(cb); };
      return {label: lb, input: cb, track: tr};
    },
    waitJson: function(url, prevUpd, done) {
      var t = 0, tm = setInterval(function() {
        t++; fetch(url + (url.indexOf('?') === -1 ? '?t=' : '&t=') + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j){ if ((j && j.updated && j.updated !== prevUpd) || t >= 18) { clearInterval(tm); if (done) done(j); } })
          .catch(function(){});
      }, 350);
    }
  };
})();
window.renderWolHistRow = function(h) {
  var st = (h.status || h.result || ''), src = (h.source || '').replace('Local LAN (255.255.255.255 - ', 'LAN Broadcast (').replace('Local LAN (255.255.255.255)', 'LAN Broadcast');
  var srcH = src.replace(' (', '<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(').replace(/\)$/, ')</span>') + (h.peer && h.peer !== '-' ? '<br><span style="font-family:monospace;font-size:11.5px !important;color:var(--cc-subtext);">' + h.peer + '</span>' : '');
  var mth = (st === 'LOCAL' || src.indexOf('255.255.255.255') > -1 || src.indexOf('LAN Broadcast') > -1) ? 'Direct LAN<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(Broadcast)</span>'
    : (src === 'User Portal' ? 'Portal Direct<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(ether-wake)</span>'
    : (src === 'Stock ASUS WebUI' ? 'Stock ASUS<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(ether-wake)</span>'
    : ((src === 'ccMerlin WebUI' || src === 'WebUI') ? 'WebUI Direct<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(ether-wake)</span>'
    : 'socat Relay<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">(Unicast)</span>')));
  var tmH = (h.time || '').replace(/^([A-Za-z]+ [0-9]+, [0-9]{4}) /, '$1<br><span style="font-size:11.5px !important;color:var(--cc-subtext);">') + ((h.time || '').match(/^[A-Za-z]+ [0-9]+, [0-9]{4} /) ? '</span>' : '');
  var elH = (h.elapsed || '').replace(/^Packet Sent\b/, 'Packet<br>Sent').replace(/^No IP \/ No Response/, 'No IP<br>No Response').replace(' (', '<br><span style="font-size:11.5px !important;line-height:1.45;color:var(--cc-subtext);">(').replace(/\)$/, ')</span>');
  return '<tr class="wol-main"><td style="font-size:12.5px !important;">' + tmH + '</td><td style="font-size:13px !important;"><b style="font-size:13px !important;">' + escHtml(h.name) + '</b><br><span style="font-size:11.5px !important;line-height:1.45;color:var(--cc-subtext);">' + h.ip + '<br>' + h.mac + '</span></td><td style="font-size:12.5px !important;white-space:normal;line-height:1.4;">' + srcH + '</td><td style="font-size:12.5px !important;white-space:normal;line-height:1.4;">' + mth + '</td><td style="font-size:12.5px !important;">' + elH + '</td><td>' + wolBadge(h.status) + '</td></tr>';
};
(function(){
  window._tsPoPin = window._tsPoPin || {}; window._tsPoBatch = window._tsPoBatch || {}; window._tsPoTmr = null;
  window.buildTsPoSelect = function(mac, curVal) {
    var um = (mac || '').toUpperCase(), pin = window._tsPoPin[um];
    if (pin && Date.now() < pin.until) curVal = pin.val;
    var profs = window._ccPoProfiles || [];
    if (!profs.length) return '';
    var v = curVal || 'admin';
    var opts = '<option value="0"' + ((v==='0'||v==='off')?' selected':'') + '>Off</option><option value="admin"' + (v==='admin'?' selected':'') + '>All Admin</option>';
    opts += '<option value="admin"' + (v==='admin'?' selected':'') + '>Admin</option>';
    profs.slice(1).forEach(function(p) {
      opts += '<option value="' + p.id + '"' + (v===p.id?' selected':'') + '>' + escHtml(p.name) + '</option>';
    });
    if (profs.length > 1) opts += '<option value="all"' + ((v==='all'||v==='ALL')?' selected':'') + '>All Profiles</option>';
    var act = (v && v !== '0' && v !== 'off');
    return '<div style="margin-top:6px;"><label style="display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:7px;background:rgba(0,0,0,0.28);border:1px solid ' + (act?'rgba(56,189,248,0.45)':'#3b434b') + ';font-size:11.5px;color:' + (act?'#79c0ff':'#94a3b8') + ';font-weight:600;">'
      + '<span>Bypass Alert:</span>'
      + '<select data-tsmac="' + um + '" onchange="window.saveTsDevPo(this.getAttribute(\'data-tsmac\'),this)" style="background:#161b22;color:#f0f6fc;border:1px solid #485458;border-radius:5px;padding:2px 6px;font-size:11.5px;cursor:pointer;">'
      + opts + '</select></label></div>';
  };
  window.saveTsDevPo = function(mac, selEl) {
    var um = (mac || '').toUpperCase(), val = (selEl && selEl.value) || '0';
    window._tsPoPin[um] = {val: val, until: Date.now() + 6000};
    window._tsPoBatch[um] = val;
    if (window.tsLastData && window.tsLastData.devices) {
      window.tsLastData.devices.forEach(function(x){ if ((x.mac||'').toUpperCase() === um) x.po_byp = val; });
    }
    var lbl = selEl ? selEl.closest('label') : null;
    if (lbl) { var act = (val !== '0'); lbl.style.borderColor = act ? 'rgba(56,189,248,0.45)' : '#3b434b'; lbl.style.color = act ? '#79c0ff' : '#94a3b8'; }
    clearTimeout(window._tsPoTmr);
    window._tsPoTmr = setTimeout(function() {
      var keys = Object.keys(window._tsPoBatch); if (!keys.length) return;
      var pay = keys.map(function(k){ return k + '|' + window._tsPoBatch[k]; }).join(';');
      window._tsPoBatch = {};
      sendNodeCmd('ts_set_po|' + pay);
    }, 400);
  };
  var _oRndTs = window.renderTimeSchedData, _oRndPo = window.renderPoProfilesList;
  window.renderTimeSchedData = function(d) {
    if (_oRndTs) _oRndTs(d);
    var tb = document.getElementById('tsDevTbody'), list = (d && d.devices) || [];
    if (!tb || !list.length) return;
    var rows = tb.querySelectorAll('tr');
    for (var i = 0; i < list.length && i < rows.length; i++) {
      var td1 = rows[i].children[0];
      if (td1 && !td1.querySelector('select[data-tsmac]')) {
        var h = window.buildTsPoSelect(list[i].mac, list[i].po_byp);
        if (h) td1.insertAdjacentHTML('beforeend', h);
      }
    }
  };
  window.renderPoProfilesList = function() {
    if (_oRndPo) _oRndPo();
    var bc = document.getElementById('poBypChk');
    if (bc && bc.parentNode) bc.parentNode.style.display = 'none';
  };
})();
(function(){
  window.buildTsPoSelect = function(mac, curVal) {
    var um = (mac || '').toUpperCase(), pin = (window._tsPoPin || {})[um];
    if (pin && Date.now() < pin.until) curVal = pin.val;
    var profs = window._ccPoProfiles || [];
    if (!profs.length) return '';
    var v = curVal || 'admin';
    var opts = '<option value="0"' + ((v==='0'||v==='off')?' selected':'') + '>Off</option><option value="admin"' + (v==='admin'?' selected':'') + '>All Admin</option>';
    opts += '<option value="admin"' + (v==='admin'?' selected':'') + '>Admin</option>';
    profs.slice(1).forEach(function(p) { opts += '<option value="' + p.id + '"' + (v===p.id?' selected':'') + '>' + escHtml(p.name) + '</option>'; });
    if (profs.length > 1) opts += '<option value="all"' + ((v==='all'||v==='ALL')?' selected':'') + '>All Profiles</option>';
    var act = (v && v !== '0' && v !== 'off');
    return '<label style="display:inline-flex;align-items:center;gap:7px;padding:3px 10px;border-radius:7px;background:rgba(0,0,0,0.28);border:1px solid ' + (act?'rgba(56,189,248,0.45)':'#3b434b') + ';font-size:12px;color:' + (act?'#79c0ff':'#94a3b8') + ';font-weight:600;white-space:nowrap;">'
      + '<span>Bypass Alert:</span>'
      + '<select data-tsmac="' + um + '" onchange="window.saveTsDevPo(this.getAttribute(\'data-tsmac\'),this)" style="background:#161b22;color:#f0f6fc;border:1px solid #485458;border-radius:5px;padding:2px 7px;font-size:12px;min-width:120px;cursor:pointer;">'
      + opts + '</select></label>';
  };
  window.renderTimeSchedData = function(d) {
    if (typeof updateTsFmtBtn === 'function') updateTsFmtBtn();
    if (!d) return;
    window.tsFlusherOn = d.flusher_enabled ? 1 : 0;
    var bt = document.getElementById('btnTsToggle');
    if (bt) { bt.innerText = window.tsFlusherOn ? 'Flusher: Enabled' : 'Flusher: Disabled'; bt.style.borderColor = window.tsFlusherOn ? '#3fb950' : '#f85149'; bt.style.color = window.tsFlusherOn ? '#3fb950' : '#ff7b72'; }
    var km = document.getElementById('tsKpiMaster'); if (km) { km.innerText = d.master_enabled ? 'ON (Active)' : 'OFF'; km.style.color = d.master_enabled ? '#3fb950' : '#d29922'; }
    var s = d.summary || {};
    var kt = document.getElementById('tsKpiTotal'); if (kt) kt.innerText = s.total || 0;
    var kb = document.getElementById('tsKpiBlocked'); if (kb) kb.innerText = s.blocked || 0;
    var ka = document.getElementById('tsKpiAllowed'); if (ka) ka.innerText = s.allowed || 0;
    var ul = document.getElementById('tsUpdatedLbl'); if (ul && d.updated) ul.innerText = 'Last Checked: ' + d.updated;
    var tb = document.getElementById('tsDevTbody');
    if (tb) {
      var list = d.devices || [];
      if (!list.length) { tb.innerHTML = '<tr><td colspan="6" style="padding:16px;text-align:center;color:var(--cc-subtext);">No devices configured in Parental Controls &rarr; Time Scheduling yet.</td></tr>'; }
      else {
        tb.innerHTML = list.map(function(x) {
          var badgeBg = x.status === 'BLOCKED' ? 'rgba(248,81,73,0.18)' : (x.status === 'ALLOWED' ? 'rgba(63,185,80,0.18)' : 'rgba(139,148,158,0.18)');
          var badgeCol = x.status === 'BLOCKED' ? '#ff7b72' : (x.status === 'ALLOWED' ? '#3fb950' : '#8b949e');
          var togTxt = (d.master_enabled && x.enabled) ? '<span style="color:#3fb950;font-weight:bold;">Enabled</span>' : '<span style="color:#8b949e;">Off</span>';
          var safeMac = (x.mac || '').replace(/:/g, '_');
          var onBadge = x.online
            ? '<span style="display:inline-flex;align-items:center;gap:5px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(63,185,80,0.16);color:#56d364;border:1px solid rgba(63,185,80,0.38);"><span style="width:6px;height:6px;border-radius:50%;background:#3fb950;"></span>CONNECTED</span>'
            : '<span style="display:inline-flex;align-items:center;gap:5px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid rgba(148,163,184,0.3);"><span style="width:6px;height:6px;border-radius:50%;background:#64748b;"></span>OFFLINE</span>';
          return '<tr>'
            + '<td style="padding:10px 8px 4px;font-weight:bold;color:var(--cc-text);"><div>' + escHtml(x.name) + '</div><div style="margin-top:4px;">' + onBadge + '</div></td>'
            + '<td style="padding:10px 8px 4px;color:var(--cc-subtext);font-family:Consolas,monospace;font-size:12px;line-height:1.45;">' + escHtml(x.ip) + '<br>' + escHtml(x.mac) + '</td>'
            + '<td style="padding:10px 8px 4px;color:var(--cc-text);font-size:12.5px;">' + (typeof fmtTsSched === 'function' ? fmtTsSched(x.schedule) : escHtml(x.schedule)) + '</td>'
            + '<td style="padding:10px 8px 4px;">' + togTxt + '</td>'
            + '<td style="padding:10px 8px 4px;"><span style="background:' + badgeBg + ';color:' + badgeCol + ';border:1px solid ' + badgeCol + ';padding:3px 10px;border-radius:999px;font-weight:bold;font-size:12px;white-space:nowrap;">' + escHtml(x.status) + '</span></td>'
            + '<td style="padding:10px 8px 4px;text-align:right;"><button type="button" class="cc-btn cc-ts-kick-btn" style="padding:5px 12px;font-size:12px;" onclick="kickTimeSchedDev(\'' + safeMac + '\', this)">Kick Now</button></td>'
            + '</tr>'
            + '<tr style="border-bottom:2px solid #48545a;"><td colspan="6" style="padding:4px 8px 10px;">'
            + '<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">'
            + '<span style="font-size:12px;color:var(--cc-subtext);"><strong style="color:#e6edf3;">Last Enforcement:</strong> ' + escHtml(x.last_result || 'Monitoring') + '</span>'
            + window.buildTsPoSelect(x.mac, x.po_byp)
            + '</div></td></tr>';
        }).join('');
      }
    }
    var lb = document.getElementById('tsLogBox');
    if (lb) { var logs = d.logs || []; lb.innerText = logs.length ? logs.map(typeof fmtTsLogLine === 'function' ? fmtTsLogLine : function(x){return x;}).join('\n') : 'No kick or block transitions logged yet.'; }
  };
})();
(function(){
  var _oRnd92 = window.renderPoProfilesList;
  window.renderPoProfilesList = function() {
    if (_oRnd92) _oRnd92();
    (window._ccPoProfiles || []).forEach(function(p, idx) {
      if (idx === 0) return;
      var row = document.getElementById('poProfRow_' + p.id);
      if (!row || !row.firstElementChild) return;
      var left = row.firstElementChild;
      var oldEm = left.querySelector('.cc-em-pill');
      if (oldEm && oldEm.parentNode) oldEm.parentNode.removeChild(oldEm);
      var nmEl = left.querySelector('strong'), subEl = left.querySelector('div');
      var spans = Array.prototype.slice.call(left.querySelectorAll(':scope > span'));
      var pRow = left.querySelector('.cc-prof-pills');
      if (!pRow) {
        pRow = document.createElement('div');
        pRow.className = 'cc-prof-pills';
        pRow.style.cssText = 'display:flex;flex-wrap:wrap;gap:6px;align-items:center;margin-top:6px;';
        if (subEl) left.insertBefore(pRow, subEl); else left.appendChild(pRow);
      }
      pRow.innerHTML = '';
      spans.forEach(function(sp) { sp.style.marginLeft = '0'; pRow.appendChild(sp); });
      var eCol = p.email ? '#79c0ff' : '#e3b341', eBg = p.email ? 'rgba(56,189,248,0.14)' : 'rgba(210,153,34,0.16)';
      var eBd = document.createElement('span');
      eBd.className = 'cc-em-pill';
      eBd.style.cssText = 'padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:' + eBg + ';color:' + eCol + ';border:1px solid ' + eCol + ';';
      eBd.textContent = p.email ? 'Email: Ready' : 'Email: Not Set';
      pRow.appendChild(eBd);
    });
  };
})();
(function(){
  var _oSw93 = window.switchMainTab, _oRnd93 = window.renderPoProfilesList, _oMnt93 = window.mountSecPermsBox, _oEd93 = window.editPoProfile, _oSv93 = window.savePoProfileForm;
  window.switchMainTab = function(t) {
    if (_oSw93) _oSw93(t);
    try {
      var u = new URL(window.location.href);
      u.searchParams.set('tab', t);
      window.history.replaceState(null, '', u.toString());
    } catch (e) {}
  };
  window.renderPoProfilesList = function() {
    if (_oRnd93) _oRnd93();
    var profs = window._ccPoProfiles || [];
    if (profs.length) {
      var admRow = document.getElementById('poProfRow_' + profs[0].id);
      var chkWrap = admRow ? admRow.querySelector('div div') : null;
      if (admRow && !document.getElementById('poReqTimeChk')) {
        var box = admRow.firstElementChild ? admRow.firstElementChild.lastElementChild : null;
        if (box && box.tagName === 'DIV') {
          var lb = document.createElement('label');
          lb.style.cssText = 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;';
          var cb = document.createElement('input'); cb.type = 'checkbox'; cb.id = 'poReqTimeChk';
          cb.style.cssText = 'accent-color:#38bdf8;color-scheme:dark;width:14px;height:14px;margin:0;';
          cb.checked = (window._ccPoFlags && window._ccPoFlags.req_time !== false);
          cb.onchange = function() {
            var vp = (document.getElementById('emViaPo') && document.getElementById('emViaPo').checked) ? '1' : '0';
            sendNodeCmd('po_prof_flags|' + vp + '|' + (cb.checked ? '1' : '0'));
          };
          lb.appendChild(cb); lb.appendChild(document.createTextNode('Time Extension Requests'));
          box.appendChild(lb);
        }
      }
    }
  };
  window.mountSecPermsBox = function(frm, iS) {
    if (_oMnt93) _oMnt93(frm, iS);
    var row = document.querySelector('#poSecOnlyBox div');
    if (row && !document.getElementById('poPermReq')) {
      var lb = document.createElement('label'); lb.style.cssText = 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;';
      var cb = document.createElement('input'); cb.type = 'checkbox'; cb.id = 'poPermReq'; cb.checked = true;
      cb.style.cssText = 'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;';
      lb.appendChild(cb); lb.appendChild(document.createTextNode('Allow "Request More Time" Button'));
      row.appendChild(lb);
    }
    var mLbl = document.querySelector('#poSecOnlyBox label');
    if (mLbl && mLbl.textContent.indexOf('Assigned Devices') !== -1 && !mLbl.dataset.tsHint) {
      mLbl.dataset.tsHint = '1';
      mLbl.innerHTML = 'Assigned Devices <span style="font-weight:400;color:var(--cc-subtext);">(Controls Portal Wake PC &amp; Time Scheduling status)</span>';
    }
  };
  window.editPoProfile = function(id, nm) {
    if (_oEd93) _oEd93(id, nm);
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var pm = ',' + ((prof && prof.perms != null) ? prof.perms : 'wol,mon,req') + ',';
    var cr = document.getElementById('poPermReq'); if (cr) cr.checked = (pm.indexOf(',req,') >= 0 || prof == null);
  };
  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim(), nm = (document.getElementById('poEditName').value || '').trim() || 'User', uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim(), em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '', pw = (document.getElementById('poAuthPwd')||{}).value || '', on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      if (u.trim()) sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function(){ sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0')); });
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em, btn, 'Saving...');
      return;
    }
    if (_oSv93) _oSv93(btn);
  };
})();
(function(){
  window.grantTsDevTime = function(mac, selEl) {
    var mins = (selEl && selEl.value) || '';
    if (!mins) return;
    selEl.disabled = true;
    if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', true, selEl);
    sendNodeCmd('ts_grant|' + mac + '|' + mins, function() {
      setTimeout(function() {
        if (typeof loadTimeSched === 'function') loadTimeSched();
        if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabSched', false);
        selEl.disabled = false;
      }, 1200);
    });
  };
  var _oRndTs94 = window.renderTimeSchedData;
  window.renderTimeSchedData = function(d) {
    if (_oRndTs94) _oRndTs94(d);
    var tb = document.getElementById('tsDevTbody'), list = (d && d.devices) || [];
    if (!tb || !list.length) return;
    var rows = tb.querySelectorAll('tr');
    for (var i = 0; i < list.length && (i * 2 + 1) < rows.length; i++) {
      var x = list[i], mainTr = rows[i * 2], subTr = rows[i * 2 + 1];
      if (x.status === 'GRANTED' && mainTr && mainTr.children[4]) {
        mainTr.children[4].innerHTML = '<span style="background:rgba(56,189,248,0.16);color:#79c0ff;border:1px solid #38bdf8;padding:3px 10px;border-radius:999px;font-weight:bold;font-size:12px;white-space:nowrap;">TEMP UNLOCKED (' + escHtml(x.grant_rem || '') + ')</span>';
      }
      var flexBox = subTr ? subTr.querySelector('div') : null;
      if (flexBox && !flexBox.querySelector('select[data-tsgrant]')) {
        var isG = (x.status === 'GRANTED');
        var gWrap = document.createElement('div');
        gWrap.style.cssText = 'display:inline-flex;align-items:center;gap:8px;flex-wrap:wrap;margin-left:auto;';
        var clrOpt = isG ? '<option value="0">Clear Override</option>' : '';
        gWrap.innerHTML = '<label style="display:inline-flex;align-items:center;gap:6px;padding:3px 10px;border-radius:7px;background:rgba(56,189,248,0.08);border:1px solid ' + (isG ? '#38bdf8' : '#3b434b') + ';font-size:12px;color:#79c0ff;font-weight:600;white-space:nowrap;">'
          + '<span>+ Grant Time:</span>'
          + '<select data-tsgrant="' + escHtml(x.mac) + '" onchange="window.grantTsDevTime(this.getAttribute(\'data-tsgrant\'),this)" style="background:#161b22;color:#f0f6fc;border:1px solid #485458;border-radius:5px;padding:2px 7px;font-size:12px;cursor:pointer;">'
          + '<option value="">Select...</option><option value="15">+15 Min</option><option value="30">+30 Min</option><option value="60">+1 Hour</option><option value="120">+2 Hours</option>' + clrOpt + '</select></label>';
        var bypEl = flexBox.querySelector('label');
        if (bypEl) { gWrap.appendChild(bypEl); flexBox.appendChild(gWrap); }
        else flexBox.appendChild(gWrap);
      }
    }
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  window.syncSecTsToggle = function() {
    var cb = document.getElementById('poTsAllowChk'), kn = document.getElementById('poTsKnob'), tr = document.getElementById('poTsTrack'), bd = document.getElementById('poSecTsBody');
    if (!cb) return;
    var on = !!cb.checked;
    if (kn) kn.style.transform = on ? 'translateX(18px)' : 'translateX(0px)';
    if (tr) tr.style.background = on ? '#488fad' : '#484f58';
    if (bd) bd.style.display = on ? 'block' : 'none';
    if (!on) { var ip = document.getElementById('poEditTsMacs'); if (ip) ip.value = ''; }
  };
  window.renderSecTsPicker = function() {
    var pills = document.getElementById('poTsAssignedPills'), hits = document.getElementById('poTsHits'), ip = document.getElementById('poEditTsMacs');
    if (!pills || !hits || !ip) return;
    pills.innerHTML = ''; hits.innerHTML = '';
    var tsD = window.tsLastData || {}, mOn = !!(tsD.master_enabled), devs = Array.isArray(tsD.devices) ? tsD.devices : [];
    var nM = {}; devs.forEach(function(d){ nM[(d.mac||'').toUpperCase()] = d.name || d.mac; });
    var cur = String(ip.value || '').toUpperCase().split(/[,;\s]+/).filter(Boolean);
    if (!cur.length) pills.appendChild(el('span', {style:'font-size:12px;color:var(--cc-subtext);font-style:italic;'}, 'No Time Scheduling devices assigned yet.'));
    cur.forEach(function(m) {
      var ch = el('span', {style:'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(45,212,191,0.14);border:1px solid #2dd4bf;color:#f0f6fc;'});
      ch.appendChild(el('strong', null, nM[m] || m));
      ch.appendChild(el('span', {style:'color:#94a3b8;font-family:monospace;'}, '(' + m + ')'));
      var xb = el('span', {style:'cursor:pointer;color:#ff7b72;font-weight:700;padding-left:2px;'}, '✕');
      xb.onclick = function() { ip.value = cur.filter(function(x){ return x !== m; }).join(', '); window.renderSecTsPicker(); };
      ch.appendChild(xb); pills.appendChild(ch);
    });
    if (!mOn || !devs.length) {
      hits.appendChild(el('div', {style:'padding:7px 10px;font-size:12px;color:#e3b341;'}, !mOn ? 'Stock ASUS Parental Controls → Time Scheduling is currently OFF.' : 'No devices found in Parental Controls → Time Scheduling.'));
      return;
    }
    devs.forEach(function(d) {
      var dm = (d.mac || '').toUpperCase();
      if (!dm || cur.indexOf(dm) !== -1) return;
      var r = el('div', {style:'padding:6px 10px;font-size:12.5px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.05);display:flex;justify-content:space-between;align-items:center;gap:8px;'});
      r.onmouseenter = function(){ r.style.background = 'rgba(45,212,191,0.14)'; }; r.onmouseleave = function(){ r.style.background = ''; };
      r.appendChild(el('span', {style:'color:#f0f6fc;font-weight:600;'}, '+ ' + (d.name || dm)));
      r.appendChild(el('span', {style:'color:#94a3b8;font-family:monospace;font-size:11.5px;'}, dm));
      r.onclick = function() { cur.push(dm); ip.value = cur.join(', '); window.renderSecTsPicker(); };
      hits.appendChild(r);
    });
    if (!hits.children.length) hits.appendChild(el('div', {style:'padding:7px 10px;font-size:12px;color:var(--cc-subtext);'}, 'All Time Scheduling devices are already assigned.'));
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oMnt = window.mountSecPermsBox, _oEd = window.editPoProfile, _oSv = window.savePoProfileForm, _oRndTs = window.renderTimeSchedData;
  window.mountSecPermsBox = function(frm, iS) {
    if (_oMnt) _oMnt(frm, iS);
    var wrap = document.getElementById('poSecOnlyBox');
    if (wrap && !document.getElementById('poTsAllowChk')) {
      var mLbl = wrap.querySelector('label');
      if (mLbl && mLbl.textContent.indexOf('Assigned Devices') !== -1) mLbl.innerHTML = 'Assigned Wake-on-LAN PCs <span style="font-weight:400;color:var(--cc-subtext);">(Wakeable computers for Portal Wake PC button)</span>';
      var tBox = el('div', {style:'margin-top:11px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.09);'});
      var tHdr = el('div', {style:'display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;'});
      tHdr.appendChild(el('strong', {style:'font-size:13px;color:#5eead4;'}, 'Time Scheduling Portal Visibility'));
      var swLb = el('label', {style:'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:12.5px;font-weight:700;color:#e6edf3;'});
      var swCb = el('input', {type:'checkbox', id:'poTsAllowChk', style:'display:none;'});
      swCb.onchange = window.syncSecTsToggle;
      var swTr = el('span', {id:'poTsTrack', style:'position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:#484f58;transition:background .2s;'});
      swTr.appendChild(el('span', {id:'poTsKnob', style:'position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;'}));
      swLb.appendChild(swCb); swLb.appendChild(swTr); swLb.appendChild(document.createTextNode('Enable Time Scheduling'));
      tHdr.appendChild(swLb); tBox.appendChild(tHdr);
      var tBd = el('div', {id:'poSecTsBody', style:'display:none;'});
      tBd.appendChild(el('div', {style:'font-size:12.5px;color:var(--cc-subtext);margin-bottom:7px;line-height:1.45;'}, 'Shows selected devices live Parental Controls block schedule on this user portal and lets them request extra time when blocked. Only lists devices actively configured in stock ASUS Parental Controls Time Scheduling.'));
      tBd.appendChild(el('div', {id:'poTsAssignedPills', style:'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:6px;'}));
      tBd.appendChild(el('input', {type:'hidden', id:'poEditTsMacs', value:''}));
      tBd.appendChild(el('div', {id:'poTsHits', style:'max-height:130px;overflow-y:auto;border:1px solid #3b434b;border-radius:7px;background:#161b22;'}));
      tBox.appendChild(tBd); wrap.insertBefore(tBox, wrap.lastElementChild);
    }
  };
  window.editPoProfile = function(id, nm) {
    if (_oEd) _oEd(id, nm);
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var tsm = (prof && prof.tsmacs) ? prof.tsmacs : '';
    var ip = document.getElementById('poEditTsMacs'); if (ip) ip.value = tsm;
    var sw = document.getElementById('poTsAllowChk'); if (sw) { sw.checked = !!tsm; window.syncSecTsToggle(); }
    if (!window.tsLastData) { fetch('/user/cc_timesched_data.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(d){if(d)window.tsLastData=d;window.renderSecTsPicker();}); }
    else window.renderSecTsPicker();
  };
  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim(), nm = (document.getElementById('poEditName').value || '').trim() || 'User', uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim(), em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var tsm = ((document.getElementById('poTsAllowChk')||{}).checked ? ((document.getElementById('poEditTsMacs')||{}).value || '').trim() : '') || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '', pw = (document.getElementById('poAuthPwd')||{}).value || '', on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      if (u.trim()) sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function(){ sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0')); });
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em + '|' + tsm, btn, 'Saving...');
      return;
    }
    if (_oSv) _oSv(btn);
  };
  window.saveTsDevPtl = function(mac, selEl) {
    var um = (mac || '').toUpperCase(), tg = (selEl && selEl.value) || 'none';
    (window._ccPoProfiles || []).slice(1).forEach(function(p) {
      var arr = String(p.tsmacs || '').toUpperCase().split(',').filter(function(x){ return x && x !== um; });
      if (tg === 'all' || p.id === tg) arr.push(um);
      p.tsmacs = arr.join(',');
    });
    sendNodeCmd('ts_set_ptl|' + um + '|' + tg, function(){ if (typeof window.loadPoNotifyStatus === 'function') window.loadPoNotifyStatus(); });
  };
  window.renderTimeSchedData = function(d) {
    if (_oRndTs) _oRndTs(d);
    var tb = document.getElementById('tsDevTbody'), list = (d && d.devices) || [], secs = (window._ccPoProfiles || []).slice(1);
    if (!tb || !list.length || !secs.length) return;
    var rows = tb.querySelectorAll('tr');
    list.forEach(function(dev, idx) {
      var subTr = rows[idx * 2 + 1], gWrap = subTr ? subTr.querySelector('div div') : null;
      if (!gWrap || gWrap.querySelector('select[data-tsptl]')) return;
      var um = (dev.mac || '').toUpperCase();
      var matched = secs.filter(function(p){ return (',' + String(p.tsmacs||'').toUpperCase() + ',').indexOf(',' + um + ',') !== -1; });
      var cur = (matched.length === secs.length && secs.length > 1) ? 'all' : (matched.length ? matched[0].id : 'none');
      var act = cur !== 'none';
      var lb = el('label', {style:'display:inline-flex;align-items:center;gap:6px;padding:3px 10px;border-radius:7px;background:rgba(45,212,191,0.08);border:1px solid ' + (act?'#2dd4bf':'#3b434b') + ';font-size:12px;color:' + (act?'#5eead4':'#94a3b8') + ';font-weight:600;white-space:nowrap;'});
      lb.appendChild(el('span', null, 'Portal User:'));
      var sel = el('select', {'data-tsptl':um, style:'background:#161b22;color:#f0f6fc;border:1px solid #485458;border-radius:5px;padding:2px 7px;font-size:12px;cursor:pointer;'});
      sel.appendChild(el('option', {value:'none'}, 'None'));
      secs.forEach(function(p){ sel.appendChild(el('option', {value:p.id}, p.name)); });
      if (secs.length > 1) sel.appendChild(el('option', {value:'all'}, 'All Users'));
      sel.value = cur;
      sel.onchange = function(){ window.saveTsDevPtl(um, sel); };
      lb.appendChild(sel);
      gWrap.insertBefore(lb, gWrap.firstChild);
    });
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oEd98 = window.editPoProfile;
  window.editPoProfile = function(id, nm) {
    if (_oEd98) _oEd98(id, nm);
    var wrap = document.getElementById('poSecOnlyBox');
    if (wrap && !document.getElementById('poTsAllowChk')) {
      var mLbl = wrap.querySelector('label');
      if (mLbl && mLbl.textContent.indexOf('Assigned Devices') !== -1) mLbl.innerHTML = 'Assigned Wake-on-LAN PCs <span style="font-weight:400;color:var(--cc-subtext);">(Wakeable computers for Portal Wake PC button)</span>';
      var tBox = el('div', {style:'margin-top:11px;padding-top:10px;border-top:1px solid rgba(255,255,255,0.09);'});
      var tHdr = el('div', {style:'display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;'});
      tHdr.appendChild(el('strong', {style:'font-size:13px;color:#5eead4;'}, 'Time Scheduling Portal Visibility'));
      var swLb = el('label', {style:'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:12.5px;font-weight:700;color:#e6edf3;'});
      var swCb = el('input', {type:'checkbox', id:'poTsAllowChk', style:'display:none;'});
      swCb.onchange = window.syncSecTsToggle;
      var swTr = el('span', {id:'poTsTrack', style:'position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:#484f58;transition:background .2s;'});
      swTr.appendChild(el('span', {id:'poTsKnob', style:'position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;'}));
      swLb.appendChild(swCb); swLb.appendChild(swTr); swLb.appendChild(document.createTextNode('Enable Time Scheduling'));
      tHdr.appendChild(swLb); tBox.appendChild(tHdr);
      var tBd = el('div', {id:'poSecTsBody', style:'display:none;'});
      tBd.appendChild(el('div', {style:'font-size:12.5px;color:var(--cc-subtext);margin-bottom:7px;line-height:1.45;'}, 'Shows selected devices live Parental Controls block schedule on this user portal and lets them request extra time when blocked. Only lists devices actively configured in stock ASUS Parental Controls Time Scheduling.'));
      tBd.appendChild(el('div', {id:'poTsAssignedPills', style:'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:6px;'}));
      tBd.appendChild(el('input', {type:'hidden', id:'poEditTsMacs', value:''}));
      tBd.appendChild(el('div', {id:'poTsHits', style:'max-height:130px;overflow-y:auto;border:1px solid #3b434b;border-radius:7px;background:#161b22;'}));
      tBox.appendChild(tBd); wrap.insertBefore(tBox, wrap.lastElementChild);
    }
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var tsm = (prof && prof.tsmacs) ? prof.tsmacs : '';
    var ip = document.getElementById('poEditTsMacs'); if (ip) ip.value = tsm;
    var sw = document.getElementById('poTsAllowChk'); if (sw) { sw.checked = !!tsm; if (window.syncSecTsToggle) window.syncSecTsToggle(); }
    if (!window.tsLastData) { fetch('/user/cc_timesched_data.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(d){if(d)window.tsLastData=d;if(window.renderSecTsPicker)window.renderSecTsPicker();}); }
    else if (window.renderSecTsPicker) window.renderSecTsPicker();
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  var _oEd99 = window.editPoProfile;
  window.editPoProfile = function(id, nm) {
    if (_oEd99) _oEd99(id, nm);
    var wrap = document.getElementById('poSecOnlyBox');
    if (!wrap) return;
    var pSw = document.getElementById('poPtlAllowChk'), pBox = pSw ? pSw.closest('div').parentNode : null;
    var tSw = document.getElementById('poTsAllowChk'), tBox = tSw ? tSw.closest('div').parentNode : null;
    if (pBox && !pBox.dataset.reordered) {
      pBox.dataset.reordered = '1';
      pBox.style.cssText = 'margin:0 0 11px 0;padding:10px 12px;border-radius:7px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;';
      var pH = pBox.querySelector('strong');
      if (pH) { pH.textContent = 'Portal Login'; pH.style.color = '#79c0ff'; }
      var pNote = el('div', {style:'font-size:12px;color:var(--cc-subtext);margin:0 0 9px 0;line-height:1.45;'},
        'Disabling only prevents this user from signing into the portal (they still receive any Pushover or Email alerts enabled below). Normally left <strong>On</strong> &mdash; only turn Off for receive-only alert profiles (e.g., a wall display, a family member who shouldn\'t wake PCs or edit keys, or temporarily suspending portal login).');
      pBox.insertBefore(pNote, pBox.children[1] || null);
      wrap.insertBefore(pBox, wrap.firstChild);
    }
    if (tBox) {
      var tH = tBox.querySelector('strong');
      if (tH) tH.style.color = '#79c0ff';
      wrap.appendChild(tBox);
    }
    var mLbl = Array.prototype.slice.call(wrap.querySelectorAll('label')).filter(function(l){ return l.textContent.indexOf('Assigned') !== -1; })[0];
    if (mLbl) mLbl.innerHTML = 'Assigned Wake-on-LAN PCs <span style="font-weight:400;color:var(--cc-subtext);">(Wakeable computers for Portal Wake PC button &amp; per-PC alerts)</span>';
    if (!id && pSw) { pSw.checked = true; if (typeof window.syncSecPortalToggle === 'function') window.syncSecPortalToggle(false); }
  };
})();
(function(){
  var _oRndTs100 = window.renderTimeSchedData, _oEd100 = window.editPoProfile, _oSv100 = window.savePoProfileForm;
  window.renderTimeSchedData = function(d) {
    if (_oRndTs100) _oRndTs100(d);
    document.querySelectorAll('select[data-tsptl]').forEach(function(s) {
      var lb = s.closest('label');
      if (lb && lb.parentNode) lb.parentNode.removeChild(lb);
    });
  };
  window.editPoProfile = function(id, nm) {
    if (_oEd100) _oEd100(id, nm);
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var pm = ',' + ((prof && prof.perms != null) ? prof.perms : '') + ',';
    var hasTs = (pm.indexOf(',ts,') >= 0) || !!(prof && prof.tsmacs);
    var sw = document.getElementById('poTsAllowChk');
    if (sw) { sw.checked = hasTs; if (window.syncSecTsToggle) window.syncSecTsToggle(); }
    var bd = document.getElementById('poSecTsBody');
    if (bd) {
      bd.innerHTML = '<div style="font-size:12.5px;color:var(--cc-subtext);line-height:1.45;">When enabled, all active devices in stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong> automatically appear on this user\'s portal (hidden when Time Scheduling is Off).</div>';
    }
  };
  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim(), nm = (document.getElementById('poEditName').value || '').trim() || 'User', uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      if ((document.getElementById('poTsAllowChk')||{}).checked) pa.push('ts');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim(), em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '', pw = (document.getElementById('poAuthPwd')||{}).value || '', on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      if (u.trim()) sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function(){ sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0')); });
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em + '|CLEAR', btn, 'Saving...');
      return;
    }
    if (_oSv100) _oSv100(btn);
  };
})();
(function(){
  var _oBldTs = window.buildTsPoSelect;
  window.buildTsPoSelect = function(mac, curVal) {
    if (!window._modPoOn) return '';
    return _oBldTs ? _oBldTs(mac, curVal) : '';
  };
})();
(function(){
  var PRESETS = {
    slate: {lbl:'Merlin Slate (Default)', t:{'--cc-card':'#262d31','--cc-header':'#262d31','--cc-input':'#1d2428','--cc-console':'#1a2024','--cc-accent':'#58a6ff','--cc-active':'#1d6370','--cc-btn':'#143d45','--cc-band':'#282544','--cc-pri':'#58a6ff','--cc-et8':'#d2a8ff','--cc-reg':'#2ea043','--cc-iot':'#d29922','--cc-ok':'#3fb950','--cc-attn':'#d29922','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#e6edf3','--cc-subtext':'#c2ccd0'}},
    midnight: {lbl:'Midnight GitHub', t:{'--cc-card':'#161b22','--cc-header':'#0d1117','--cc-input':'#0d1117','--cc-console':'#090d13','--cc-accent':'#58a6ff','--cc-active':'#1f6feb','--cc-btn':'#21262d','--cc-band':'#1e1b4b','--cc-pri':'#58a6ff','--cc-et8':'#a371f7','--cc-reg':'#3fb950','--cc-iot':'#e3b341','--cc-ok':'#3fb950','--cc-attn':'#e3b341','--cc-warn':'#f85149','--cc-refresh':'#238636','--cc-text':'#f0f6fc','--cc-subtext':'#8b949e'}},
    rog: {lbl:'ROG Crimson', t:{'--cc-card':'#1d1719','--cc-header':'#141012','--cc-input':'#141012','--cc-console':'#100c0e','--cc-accent':'#ff4d5a','--cc-active':'#c92a37','--cc-btn':'#2d2125','--cc-band':'#241b1e','--cc-pri':'#ff4d5a','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#ff6b6b','--cc-refresh':'#1e5631','--cc-text':'#f5f0f1','--cc-subtext':'#b8a6ab'}},
    nord: {lbl:'Nord Frost', t:{'--cc-card':'#242933','--cc-header':'#1c2029','--cc-input':'#1c2029','--cc-console':'#171b22','--cc-accent':'#88c0d0','--cc-active':'#4c7899','--cc-btn':'#2e3440','--cc-band':'#272c36','--cc-pri':'#88c0d0','--cc-et8':'#b48ead','--cc-reg':'#a3be8c','--cc-iot':'#ebcb8b','--cc-ok':'#a3be8c','--cc-attn':'#ebcb8b','--cc-warn':'#bf616a','--cc-refresh':'#2d6a4f','--cc-text':'#eceff4','--cc-subtext':'#aeb7c4'}},
    nebula: {lbl:'Violet Nebula', t:{'--cc-card':'#1e1a2e','--cc-header':'#141120','--cc-input':'#141120','--cc-console':'#100d1a','--cc-accent':'#a371f7','--cc-active':'#794bc4','--cc-btn':'#2b2442','--cc-band':'#231d36','--cc-pri':'#a371f7','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#f0ecfc','--cc-subtext':'#a99ec7'}},
    teal: {lbl:'Carbon Teal', t:{'--cc-card':'#172328','--cc-header':'#10191d','--cc-input':'#10191d','--cc-console':'#0c1417','--cc-accent':'#2dd4bf','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#2dd4bf','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'}},
    emerald: {lbl:'Emerald Matrix', t:{'--cc-card':'#182622','--cc-header':'#111c19','--cc-input':'#111c19','--cc-console':'#0d1613','--cc-accent':'#34d399','--cc-active':'#059669','--cc-btn':'#203630','--cc-band':'#1a2e28','--cc-pri':'#38bdf8','--cc-et8':'#a78bfa','--cc-reg':'#10b981','--cc-iot':'#f59e0b','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#047857','--cc-text':'#ecfdf5','--cc-subtext':'#a7f3d0'}},
    amber: {lbl:'Cyber Amber', t:{'--cc-card':'#26211b','--cc-header':'#1c1813','--cc-input':'#1c1813','--cc-console':'#16130f','--cc-accent':'#fbbf24','--cc-active':'#b45309','--cc-btn':'#332b22','--cc-band':'#2b2319','--cc-pri':'#60a5fa','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#f97316','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#15803d','--cc-text':'#fef3c7','--cc-subtext':'#e5cfa5'}},
    cobalt: {lbl:'Oceanic Cobalt', t:{'--cc-card':'#182232','--cc-header':'#111824','--cc-input':'#111824','--cc-console':'#0d131d','--cc-accent':'#60a5fa','--cc-active':'#2563eb','--cc-btn':'#1e2d42','--cc-band':'#1c2740','--cc-pri':'#60a5fa','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#15803d','--cc-text':'#eff6ff','--cc-subtext':'#93c5fd'}},
    solar: {lbl:'Solarized Dusk', t:{'--cc-card':'#073642','--cc-header':'#002b36','--cc-input':'#002b36','--cc-console':'#00212b','--cc-accent':'#2aa198','--cc-active':'#268bd2','--cc-btn':'#0d4554','--cc-band':'#123c52','--cc-pri':'#268bd2','--cc-et8':'#6c71c4','--cc-reg':'#859900','--cc-iot':'#b58900','--cc-ok':'#859900','--cc-attn':'#b58900','--cc-warn':'#dc322f','--cc-refresh':'#2aa198','--cc-text':'#eee8d5','--cc-subtext':'#93a1a1'}},
    graphite: {lbl:'Monochrome Graphite', t:{'--cc-card':'#232528','--cc-header':'#181a1c','--cc-input':'#181a1c','--cc-console':'#131416','--cc-accent':'#e2e8f0','--cc-active':'#475569','--cc-btn':'#2e3136','--cc-band':'#282a2e','--cc-pri':'#cbd5e1','--cc-et8':'#94a3b8','--cc-reg':'#4ade80','--cc-iot':'#facc15','--cc-ok':'#4ade80','--cc-attn':'#facc15','--cc-warn':'#f87171','--cc-refresh':'#166534','--cc-text':'#f8fafc','--cc-subtext':'#94a3b8'}},
    rosewood: {lbl:'Rosewood Dark', t:{'--cc-card':'#271b22','--cc-header':'#1c1318','--cc-input':'#1c1318','--cc-console':'#150e12','--cc-accent':'#f472b6','--cc-active':'#be185d','--cc-btn':'#36242f','--cc-band':'#2e1e29','--cc-pri':'#f472b6','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#15803d','--cc-text':'#fdf2f8','--cc-subtext':'#d8b4c8'}}
  };
  window.applyCcThemeKey = function(k) {
    var p = PRESETS[k] || PRESETS.slate;
    try { localStorage.setItem('cc_theme_preset', k); localStorage.setItem('cc_theme_DEVICES', JSON.stringify(p.t)); localStorage.setItem('cc_theme_HEALTH', JSON.stringify(p.t)); } catch(e){}
    if (typeof applyCcTheme === 'function') applyCcTheme(p.t, false);
    window.buildColorPickerGrid();
  };
  window.buildColorPickerGrid = function() {
    var m = document.getElementById('ccColorModal'); if (!m) return;
    var cur = 'slate'; try { cur = localStorage.getItem('cc_theme_preset') || 'slate'; } catch(e){}
    m.innerHTML = '<div style="font-size:12.5px;color:var(--cc-subtext);margin-bottom:10px;">Select a curated color theme for the entire <strong>ccMerlin</strong> WebUI:</div>'
      + '<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(168px,1fr));gap:8px;">'
      + Object.keys(PRESETS).map(function(k) {
        var p = PRESETS[k], act = (k === cur);
        return '<button type="button" onclick="window.applyCcThemeKey(\'' + k + '\')" style="display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 11px;border-radius:8px;background:' + p.t['--cc-card'] + ';border:2px solid ' + (act ? p.t['--cc-accent'] : '#484f58') + ';color:' + p.t['--cc-text'] + ';font-size:12.5px;font-weight:' + (act ? '700' : '600') + ';cursor:pointer;text-align:left;">'
          + '<span>' + p.lbl + '</span>'
          + '<span style="display:inline-flex;gap:3px;flex-shrink:0;"><span style="width:10px;height:10px;border-radius:50%;background:' + p.t['--cc-accent'] + ';"></span><span style="width:10px;height:10px;border-radius:50%;background:' + p.t['--cc-active'] + ';"></span><span style="width:10px;height:10px;border-radius:50%;background:' + p.t['--cc-reg'] + ';"></span></span></button>';
      }).join('') + '</div>';
  };
  try { var sv = localStorage.getItem('cc_theme_preset'); if (sv && PRESETS[sv] && typeof applyCcTheme === 'function') applyCcTheme(PRESETS[sv].t, false); } catch(e){}
})();
(function(){
  var PRESETS = {
    slate: {lbl:'Merlin Slate (Default)', t:{'--cc-card':'#262d31','--cc-header':'#262d31','--cc-input':'#1d2428','--cc-console':'#1a2024','--cc-accent':'#58a6ff','--cc-active':'#1d6370','--cc-btn':'#143d45','--cc-band':'#282544','--cc-pri':'#58a6ff','--cc-et8':'#d2a8ff','--cc-reg':'#2ea043','--cc-iot':'#d29922','--cc-ok':'#3fb950','--cc-attn':'#d29922','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#e6edf3','--cc-subtext':'#c2ccd0'}},
    midnight: {lbl:'Midnight GitHub', t:{'--cc-card':'#161b22','--cc-header':'#0d1117','--cc-input':'#0d1117','--cc-console':'#090d13','--cc-accent':'#58a6ff','--cc-active':'#1f6feb','--cc-btn':'#21262d','--cc-band':'#1e1b4b','--cc-pri':'#58a6ff','--cc-et8':'#a371f7','--cc-reg':'#3fb950','--cc-iot':'#e3b341','--cc-ok':'#3fb950','--cc-attn':'#e3b341','--cc-warn':'#f85149','--cc-refresh':'#238636','--cc-text':'#f0f6fc','--cc-subtext':'#8b949e'}},
    rog: {lbl:'ROG Crimson', t:{'--cc-card':'#1d1719','--cc-header':'#141012','--cc-input':'#141012','--cc-console':'#100c0e','--cc-accent':'#ff4d5a','--cc-active':'#c92a37','--cc-btn':'#2d2125','--cc-band':'#241b1e','--cc-pri':'#ff4d5a','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#ff6b6b','--cc-refresh':'#1e5631','--cc-text':'#f5f0f1','--cc-subtext':'#b8a6ab'}},
    nord: {lbl:'Nord Frost', t:{'--cc-card':'#242933','--cc-header':'#1c2029','--cc-input':'#1c2029','--cc-console':'#171b22','--cc-accent':'#88c0d0','--cc-active':'#4c7899','--cc-btn':'#2e3440','--cc-band':'#272c36','--cc-pri':'#88c0d0','--cc-et8':'#b48ead','--cc-reg':'#a3be8c','--cc-iot':'#ebcb8b','--cc-ok':'#a3be8c','--cc-attn':'#ebcb8b','--cc-warn':'#bf616a','--cc-refresh':'#2d6a4f','--cc-text':'#eceff4','--cc-subtext':'#aeb7c4'}},
    nebula: {lbl:'Violet Nebula', t:{'--cc-card':'#1e1a2e','--cc-header':'#141120','--cc-input':'#141120','--cc-console':'#100d1a','--cc-accent':'#a371f7','--cc-active':'#794bc4','--cc-btn':'#2b2442','--cc-band':'#231d36','--cc-pri':'#a371f7','--cc-et8':'#38bdf8','--cc-reg':'#3fb950','--cc-iot':'#f59e0b','--cc-ok':'#3fb950','--cc-attn':'#fbbf24','--cc-warn':'#f85149','--cc-refresh':'#1e5631','--cc-text':'#f0ecfc','--cc-subtext':'#a99ec7'}},
    teal: {lbl:'Carbon Teal', t:{'--cc-card':'#172328','--cc-header':'#10191d','--cc-input':'#10191d','--cc-console':'#0c1417','--cc-accent':'#2dd4bf','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#2dd4bf','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'}},
    emerald: {lbl:'Emerald Matrix', t:{'--cc-card':'#182622','--cc-header':'#111c19','--cc-input':'#111c19','--cc-console':'#0d1613','--cc-accent':'#34d399','--cc-active':'#059669','--cc-btn':'#203630','--cc-band':'#1a2e28','--cc-pri':'#38bdf8','--cc-et8':'#a78bfa','--cc-reg':'#10b981','--cc-iot':'#f59e0b','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#047857','--cc-text':'#ecfdf5','--cc-subtext':'#a7f3d0'}},
    amber: {lbl:'Cyber Amber', t:{'--cc-card':'#26211b','--cc-header':'#1c1813','--cc-input':'#1c1813','--cc-console':'#16130f','--cc-accent':'#fbbf24','--cc-active':'#b45309','--cc-btn':'#332b22','--cc-band':'#2b2319','--cc-pri':'#60a5fa','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#f97316','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#15803d','--cc-text':'#fef3c7','--cc-subtext':'#e5cfa5'}},
    cobalt: {lbl:'Oceanic Cobalt', t:{'--cc-card':'#182232','--cc-header':'#111824','--cc-input':'#111824','--cc-console':'#0d131d','--cc-accent':'#60a5fa','--cc-active':'#2563eb','--cc-btn':'#1e2d42','--cc-band':'#1c2740','--cc-pri':'#60a5fa','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#15803d','--cc-text':'#eff6ff','--cc-subtext':'#93c5fd'}},
    solar: {lbl:'Solarized Dusk', t:{'--cc-card':'#073642','--cc-header':'#002b36','--cc-input':'#002b36','--cc-console':'#00212b','--cc-accent':'#2aa198','--cc-active':'#268bd2','--cc-btn':'#0d4554','--cc-band':'#123c52','--cc-pri':'#268bd2','--cc-et8':'#6c71c4','--cc-reg':'#859900','--cc-iot':'#b58900','--cc-ok':'#859900','--cc-attn':'#b58900','--cc-warn':'#dc322f','--cc-refresh':'#2aa198','--cc-text':'#eee8d5','--cc-subtext':'#93a1a1'}},
    graphite: {lbl:'Monochrome Graphite', t:{'--cc-card':'#232528','--cc-header':'#181a1c','--cc-input':'#181a1c','--cc-console':'#131416','--cc-accent':'#e2e8f0','--cc-active':'#475569','--cc-btn':'#2e3136','--cc-band':'#282a2e','--cc-pri':'#cbd5e1','--cc-et8':'#94a3b8','--cc-reg':'#4ade80','--cc-iot':'#facc15','--cc-ok':'#4ade80','--cc-attn':'#facc15','--cc-warn':'#f87171','--cc-refresh':'#166534','--cc-text':'#f8fafc','--cc-subtext':'#94a3b8'}},
    rosewood: {lbl:'Rosewood Dark', t:{'--cc-card':'#271b22','--cc-header':'#1c1318','--cc-input':'#1c1318','--cc-console':'#150e12','--cc-accent':'#f472b6','--cc-active':'#be185d','--cc-btn':'#36242f','--cc-band':'#2e1e29','--cc-pri':'#f472b6','--cc-et8':'#c084fc','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#15803d','--cc-text':'#fdf2f8','--cc-subtext':'#d8b4c8'}},
    dracula: {lbl:'Dracula Neon', t:{'--cc-card':'#282a36','--cc-header':'#1e1f29','--cc-input':'#1e1f29','--cc-console':'#191a21','--cc-accent':'#bd93f9','--cc-active':'#6272a4','--cc-btn':'#343746','--cc-band':'#2f3241','--cc-pri':'#8be9fd','--cc-et8':'#ff79c6','--cc-reg':'#50fa7b','--cc-iot':'#ffb86c','--cc-ok':'#50fa7b','--cc-attn':'#f1fa8c','--cc-warn':'#ff5555','--cc-refresh':'#2b8a3e','--cc-text':'#f8f8f2','--cc-subtext':'#bcc2cd'}},
    catppuccin: {lbl:'Catppuccin Mocha', t:{'--cc-card':'#1e1e2e','--cc-header':'#181825','--cc-input':'#181825','--cc-console':'#11111b','--cc-accent':'#89b4fa','--cc-active':'#45475a','--cc-btn':'#2a2b3d','--cc-band':'#242436','--cc-pri':'#89b4fa','--cc-et8':'#cba6f7','--cc-reg':'#a6e3a1','--cc-iot':'#f9e2af','--cc-ok':'#a6e3a1','--cc-attn':'#f9e2af','--cc-warn':'#f38ba8','--cc-refresh':'#2d6a4f','--cc-text':'#cdd6f4','--cc-subtext':'#a6adc8'}},
    tokyo: {lbl:'Tokyo Night', t:{'--cc-card':'#1a1b26','--cc-header':'#13141c','--cc-input':'#13141c','--cc-console':'#0f1017','--cc-accent':'#7aa2f7','--cc-active':'#3d59a1','--cc-btn':'#24283b','--cc-band':'#1f2335','--cc-pri':'#7aa2f7','--cc-et8':'#bb9af7','--cc-reg':'#9ece6a','--cc-iot':'#e0af68','--cc-ok':'#9ece6a','--cc-attn':'#e0af68','--cc-warn':'#f7768e','--cc-refresh':'#236b43','--cc-text':'#c0caf5','--cc-subtext':'#9aa5ce'}},
    gruvbox: {lbl:'Gruvbox Warm', t:{'--cc-card':'#282828','--cc-header':'#1d2021','--cc-input':'#1d2021','--cc-console':'#17191a','--cc-accent':'#fabd2f','--cc-active':'#b57614','--cc-btn':'#3c3836','--cc-band':'#32302f','--cc-pri':'#83a598','--cc-et8':'#d3869b','--cc-reg':'#b8bb26','--cc-iot':'#fe8019','--cc-ok':'#b8bb26','--cc-attn':'#fabd2f','--cc-warn':'#fb4934','--cc-refresh':'#79740e','--cc-text':'#ebdbb2','--cc-subtext':'#bdae93'}},
    synthwave: {lbl:'Synthwave Dusk', t:{'--cc-card':'#241b35','--cc-header':'#1a1326','--cc-input':'#1a1326','--cc-console':'#130d1c','--cc-accent':'#ff7edb','--cc-active':'#9d4edd','--cc-btn':'#322449','--cc-band':'#2b1e40','--cc-pri':'#36f9f6','--cc-et8':'#ff7edb','--cc-reg':'#72f1b8','--cc-iot':'#fede5d','--cc-ok':'#72f1b8','--cc-attn':'#fede5d','--cc-warn':'#fe4450','--cc-refresh':'#1e6f50','--cc-text':'#f8f0ff','--cc-subtext':'#c4b0db'}},
    arctic: {lbl:'Arctic Ice', t:{'--cc-card':'#1b2631','--cc-header':'#141d26','--cc-input':'#141d26','--cc-console':'#0f161d','--cc-accent':'#38bdf8','--cc-active':'#0284c7','--cc-btn':'#243342','--cc-band':'#1f2d3b','--cc-pri':'#38bdf8','--cc-et8':'#818cf8','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#0f766e','--cc-text':'#f0f9ff','--cc-subtext':'#bae6fd'}},
    forest: {lbl:'Forest Pine', t:{'--cc-card':'#1a241e','--cc-header':'#121a15','--cc-input':'#121a15','--cc-console':'#0d1410','--cc-accent':'#4ade80','--cc-active':'#15803d','--cc-btn':'#24322a','--cc-band':'#1f2b24','--cc-pri':'#4ade80','--cc-et8':'#38bdf8','--cc-reg':'#22c55e','--cc-iot':'#eab308','--cc-ok':'#4ade80','--cc-attn':'#facc15','--cc-warn':'#f87171','--cc-refresh':'#166534','--cc-text':'#f0fdf4','--cc-subtext':'#bbf7d0'}},
    obsidian: {lbl:'Volcanic Obsidian', t:{'--cc-card':'#18181b','--cc-header':'#09090b','--cc-input':'#09090b','--cc-console':'#050507','--cc-accent':'#f97316','--cc-active':'#c2410c','--cc-btn':'#27272a','--cc-band':'#202024','--cc-pri':'#fb923c','--cc-et8':'#38bdf8','--cc-reg':'#4ade80','--cc-iot':'#facc15','--cc-ok':'#4ade80','--cc-attn':'#facc15','--cc-warn':'#ef4444','--cc-refresh':'#15803d','--cc-text':'#fafafa','--cc-subtext':'#a1a1aa'}}
  };
  window.applyCcThemeKey = function(k) {
    var p = PRESETS[k] || PRESETS.slate;
    try { localStorage.setItem('cc_theme_preset', k); localStorage.setItem('cc_theme_DEVICES', JSON.stringify(p.t)); localStorage.setItem('cc_theme_HEALTH', JSON.stringify(p.t)); } catch(e){}
    if (typeof applyCcTheme === 'function') applyCcTheme(p.t, false);
    window.buildColorPickerGrid();
  };
  window.buildColorPickerGrid = function() {
    var m = document.getElementById('ccColorModal'); if (!m) return;
    var cur = 'slate'; try { cur = localStorage.getItem('cc_theme_preset') || 'slate'; } catch(e){}
    m.innerHTML = '';
    var sub = document.createElement('div');
    sub.style.cssText = 'font-size:12.5px;color:var(--cc-subtext);margin-bottom:10px;';
    sub.textContent = 'Select a curated theme for the entire ccMerlin WebUI:';
    var grid = document.createElement('div');
    grid.style.cssText = 'display:grid;grid-template-columns:repeat(auto-fit,minmax(215px,1fr));gap:8px;';
    Object.keys(PRESETS).forEach(function(k) {
      var p = PRESETS[k], act = (k === cur);
      var btn = document.createElement('button');
      btn.type = 'button';
      btn.style.cssText = 'display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 12px;border-radius:8px;background:' + p.t['--cc-card'] + ';border:2px solid ' + (act ? p.t['--cc-accent'] : '#484f58') + ';color:' + p.t['--cc-text'] + ';font-size:12.5px;font-weight:' + (act ? '700' : '600') + ';cursor:pointer;';
      var spL = document.createElement('span'); spL.textContent = p.lbl;
      var spD = document.createElement('span'); spD.style.cssText = 'display:inline-flex;gap:4px;flex-shrink:0;';
      ['--cc-accent','--cc-active','--cc-reg'].forEach(function(vk){ var d = document.createElement('span'); d.style.cssText = 'width:10px;height:10px;border-radius:50%;background:' + p.t[vk] + ';'; spD.appendChild(d); });
      btn.appendChild(spL); btn.appendChild(spD);
      btn.onclick = function(){ window.applyCcThemeKey(k); };
      grid.appendChild(btn);
    });
    m.appendChild(sub); m.appendChild(grid);
  };
  try { var sv = localStorage.getItem('cc_theme_preset'); if (sv && PRESETS[sv] && typeof applyCcTheme === 'function') applyCcTheme(PRESETS[sv].t, false); } catch(e){}
})();
(function(){
  var _oBld = window.buildColorPickerGrid;
  var EXTRA = {
    onedark: {lbl:'One Dark Pro', t:{'--cc-card':'#21252b','--cc-header':'#181a1f','--cc-input':'#181a1f','--cc-console':'#121417','--cc-accent':'#61afef','--cc-active':'#3b78a8','--cc-btn':'#2c313a','--cc-band':'#282c34','--cc-pri':'#61afef','--cc-et8':'#c678dd','--cc-reg':'#98c379','--cc-iot':'#e5c07b','--cc-ok':'#98c379','--cc-attn':'#e5c07b','--cc-warn':'#e06c75','--cc-refresh':'#2d6a4f','--cc-text':'#abb2bf','--cc-subtext':'#828997'}},
    monokai: {lbl:'Monokai Classic', t:{'--cc-card':'#272822','--cc-header':'#1e1f1c','--cc-input':'#1e1f1c','--cc-console':'#171814','--cc-accent':'#a6e22e','--cc-active':'#669919','--cc-btn':'#36372f','--cc-band':'#2f3029','--cc-pri':'#66d9ef','--cc-et8':'#ae81ff','--cc-reg':'#a6e22e','--cc-iot':'#e6db74','--cc-ok':'#a6e22e','--cc-attn':'#e6db74','--cc-warn':'#f92672','--cc-refresh':'#2d6a4f','--cc-text':'#f8f8f2','--cc-subtext':'#a6a69c'}},
    ayu: {lbl:'Ayu Mirage', t:{'--cc-card':'#1f2430','--cc-header':'#171b24','--cc-input':'#171b24','--cc-console':'#12151c','--cc-accent':'#ffcc66','--cc-active':'#b88b2e','--cc-btn':'#2a3040','--cc-band':'#242936','--cc-pri':'#73d0ff','--cc-et8':'#dfbfff','--cc-reg':'#bae67e','--cc-iot':'#ffa759','--cc-ok':'#bae67e','--cc-attn':'#ffd580','--cc-warn':'#f28779','--cc-refresh':'#2d6a4f','--cc-text':'#cbccc6','--cc-subtext':'#8a9199'}},
    indigo: {lbl:'Deep Indigo', t:{'--cc-card':'#1b1f3b','--cc-header':'#12152b','--cc-input':'#12152b','--cc-console':'#0d0f20','--cc-accent':'#818cf8','--cc-active':'#4f46e5','--cc-btn':'#262b4d','--cc-band':'#202442','--cc-pri':'#818cf8','--cc-et8':'#e879f9','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#fb7185','--cc-refresh':'#15803d','--cc-text':'#eef2ff','--cc-subtext':'#a5b4fc'}}
  };
  var _oKey = window.applyCcThemeKey;
  window.applyCcThemeKey = function(k) {
    if (EXTRA[k]) {
      var p = EXTRA[k];
      try { localStorage.setItem('cc_theme_preset', k); localStorage.setItem('cc_theme_DEVICES', JSON.stringify(p.t)); localStorage.setItem('cc_theme_HEALTH', JSON.stringify(p.t)); } catch(e){}
      if (typeof applyCcTheme === 'function') applyCcTheme(p.t, false);
      window.buildColorPickerGrid();
      return;
    }
    if (_oKey) _oKey(k);
  };
  window.buildColorPickerGrid = function() {
    if (_oBld) _oBld();
    var m = document.getElementById('ccColorModal'), grid = m ? m.querySelector('div[style*="grid"]') : null;
    if (!grid) return;
    var cur = 'slate'; try { cur = localStorage.getItem('cc_theme_preset') || 'slate'; } catch(e){}
    Object.keys(EXTRA).forEach(function(k) {
      var p = EXTRA[k], act = (k === cur);
      var btn = document.createElement('button');
      btn.type = 'button';
      btn.style.cssText = 'display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 12px;border-radius:8px;background:' + p.t['--cc-card'] + ';border:2px solid ' + (act ? p.t['--cc-accent'] : '#484f58') + ';color:' + p.t['--cc-text'] + ';font-size:12.5px;font-weight:' + (act ? '700' : '600') + ';cursor:pointer;';
      var spL = document.createElement('span'); spL.textContent = p.lbl;
      var spD = document.createElement('span'); spD.style.cssText = 'display:inline-flex;gap:4px;flex-shrink:0;';
      ['--cc-accent','--cc-active','--cc-reg'].forEach(function(vk){ var d = document.createElement('span'); d.style.cssText = 'width:10px;height:10px;border-radius:50%;background:' + p.t[vk] + ';'; spD.appendChild(d); });
      btn.appendChild(spL); btn.appendChild(spD);
      btn.onclick = function(){ window.applyCcThemeKey(k); };
      grid.appendChild(btn);
    });
  };
  try { var sv = localStorage.getItem('cc_theme_preset'); if (sv && EXTRA[sv] && typeof applyCcTheme === 'function') applyCcTheme(EXTRA[sv].t, false); } catch(e){}
})();
(function(){
  function renderTsPreviewList() {
    var box = document.getElementById('poTsPreviewList');
    if (!box) return;
    var tsD = window.tsLastData || {}, mOn = !!(tsD.master_enabled), devs = Array.isArray(tsD.devices) ? tsD.devices : [];
    var actDevs = devs.filter(function(d){ return d.status !== 'DISABLED'; });
    if (!mOn) {
      box.innerHTML = '<div style="padding:7px 10px;border-radius:6px;background:rgba(210,153,34,0.12);border:1px solid rgba(210,153,34,0.4);color:#e3b341;font-size:12px;">Stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong> is currently OFF (card remains hidden on portal until turned On).</div>';
      return;
    }
    if (!actDevs.length) {
      box.innerHTML = '<div style="padding:7px 10px;border-radius:6px;background:rgba(0,0,0,0.22);border:1px solid #3b434b;color:var(--cc-subtext);font-size:12px;">No enabled devices found in stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong>.</div>';
      return;
    }
    box.innerHTML = '<div style="font-size:11.5px;font-weight:700;color:#cbd5e1;margin-bottom:5px;">Active Time Scheduling Devices Shown on Portal (' + actDevs.length + '):</div>'
      + '<div style="display:flex;flex-wrap:wrap;gap:6px;">'
      + actDevs.map(function(d) {
        var col = d.status === 'BLOCKED' ? '#ff7b72' : (d.status === 'GRANTED' ? '#79c0ff' : '#3fb950');
        return '<span style="display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.10);border:1px solid #3b434b;color:#f0f6fc;">'
          + '<strong>' + escHtml(d.name || d.mac) + '</strong>'
          + '<span style="color:#94a3b8;font-family:monospace;font-size:11px;">(' + escHtml(d.mac) + ')</span>'
          + '<span style="color:' + col + ';font-weight:700;font-size:11px;">' + escHtml(d.status) + '</span></span>';
      }).join('') + '</div>';
  }
  var _oEd105 = window.editPoProfile, _oSync105 = window.syncSecTsToggle;
  window.syncSecTsToggle = function() {
    if (_oSync105) _oSync105();
    var cb = document.getElementById('poTsAllowChk'), bd = document.getElementById('poSecTsBody');
    if (cb && bd) bd.style.display = cb.checked ? 'block' : 'none';
    if (cb && cb.checked) renderTsPreviewList();
  };
  window.editPoProfile = function(id, nm) {
    if (_oEd105) _oEd105(id, nm);
    var bd = document.getElementById('poSecTsBody');
    if (bd && !document.getElementById('poTsPreviewList')) {
      bd.innerHTML = '<div style="font-size:12.5px;color:var(--cc-subtext);margin-bottom:8px;line-height:1.45;">When enabled, all active devices in stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong> automatically appear on this user\'s portal (hidden when Time Scheduling is Off).</div>'
        + '<div id="poTsPreviewList"></div>';
    }
    if (!window.tsLastData) {
      fetch('/user/cc_timesched_data.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(d){ if (d) window.tsLastData = d; renderTsPreviewList(); }).catch(function(){});
    } else {
      renderTsPreviewList();
    }
  };
})();
(function(){
  function renderTsEditablePills() {
    var box = document.getElementById('poTsPreviewList'), ip = document.getElementById('poEditTsMacs');
    if (!box || !ip) return;
    var tsD = window.tsLastData || {}, mOn = !!(tsD.master_enabled), devs = Array.isArray(tsD.devices) ? tsD.devices : [];
    var actDevs = devs.filter(function(d){ return d.status !== 'DISABLED'; });
    if (!mOn) {
      box.innerHTML = '<div style="padding:7px 10px;border-radius:6px;background:rgba(210,153,34,0.12);border:1px solid rgba(210,153,34,0.4);color:#e3b341;font-size:12px;">Stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong> is currently OFF (card remains hidden on portal until turned On).</div>';
      return;
    }
    if (!actDevs.length) {
      box.innerHTML = '<div style="padding:7px 10px;border-radius:6px;background:rgba(0,0,0,0.22);border:1px solid #3b434b;color:var(--cc-subtext);font-size:12px;">No enabled devices found in stock ASUS <strong>Parental Controls &rarr; Time Scheduling</strong>.</div>';
      return;
    }
    var cur = String(ip.value || '').toUpperCase().split(/[,;\s]+/).filter(Boolean);
    var inc = actDevs.filter(function(d){ return cur.indexOf((d.mac||'').toUpperCase()) !== -1; });
    var exc = actDevs.filter(function(d){ return cur.indexOf((d.mac||'').toUpperCase()) === -1; });
    box.innerHTML = '';
    var h1 = document.createElement('div');
    h1.style.cssText = 'font-size:11.5px;font-weight:700;color:#cbd5e1;margin-bottom:5px;';
    h1.textContent = 'Shown on User Portal (' + inc.length + ' of ' + actDevs.length + '):';
    box.appendChild(h1);
    var r1 = document.createElement('div');
    r1.style.cssText = 'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:6px;';
    if (!inc.length) {
      r1.innerHTML = '<span style="font-size:12px;color:var(--cc-subtext);font-style:italic;">None selected (click + below to add, or toggle off).</span>';
    } else {
      inc.forEach(function(d) {
        var dm = (d.mac || '').toUpperCase();
        var col = d.status === 'BLOCKED' ? '#ff7b72' : (d.status === 'GRANTED' ? '#79c0ff' : '#3fb950');
        var ch = document.createElement('span');
        ch.style.cssText = 'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.12);border:1px solid #38bdf8;color:#f0f6fc;';
        ch.innerHTML = '<strong>' + escHtml(d.name || dm) + '</strong> <span style="color:#94a3b8;font-family:monospace;font-size:11px;">(' + dm + ')</span> <span style="color:' + col + ';font-weight:700;font-size:11px;">' + escHtml(d.status) + '</span>';
        var xb = document.createElement('span');
        xb.style.cssText = 'cursor:pointer;color:#ff7b72;font-weight:700;padding-left:3px;';
        xb.textContent = '✕';
        xb.title = 'Remove from this user\'s portal';
        xb.onclick = function() {
          ip.value = cur.filter(function(x){ return x !== dm; }).join(', ');
          renderTsEditablePills();
        };
        ch.appendChild(xb); r1.appendChild(ch);
      });
    }
    box.appendChild(r1);
    if (exc.length) {
      var h2 = document.createElement('div');
      h2.style.cssText = 'font-size:11.5px;color:var(--cc-subtext);margin:4px 0;';
      h2.textContent = 'Available to add back:';
      box.appendChild(h2);
      var r2 = document.createElement('div');
      r2.style.cssText = 'display:flex;flex-wrap:wrap;gap:6px;';
      exc.forEach(function(d) {
        var dm = (d.mac || '').toUpperCase();
        var ab = document.createElement('button');
        ab.type = 'button'; ab.className = 'cc-btn';
        ab.style.cssText = 'padding:2px 9px;font-size:11.5px;border-color:#485458;color:#cbd5e1;';
        ab.textContent = '+ ' + (d.name || dm);
        ab.onclick = function() {
          cur.push(dm); ip.value = cur.join(', ');
          renderTsEditablePills();
        };
        r2.appendChild(ab);
      });
      box.appendChild(r2);
    }
  }
  var _oEd106 = window.editPoProfile, _oSync106 = window.syncSecTsToggle, _oSv106 = window.savePoProfileForm;
  window.syncSecTsToggle = function() {
    if (_oSync106) _oSync106();
    var cb = document.getElementById('poTsAllowChk'), ip = document.getElementById('poEditTsMacs');
    if (cb && cb.checked && ip && !ip.value.trim()) {
      var devs = (window.tsLastData && window.tsLastData.devices) || [];
      ip.value = devs.filter(function(d){ return d.status !== 'DISABLED'; }).map(function(d){ return (d.mac||'').toUpperCase(); }).join(', ');
    }
    if (cb && cb.checked) renderTsEditablePills();
  };
  window.editPoProfile = function(id, nm) {
    if (_oEd106) _oEd106(id, nm);
    var bd = document.getElementById('poSecTsBody');
    if (bd && !document.getElementById('poEditTsMacs')) {
      var hIn = document.createElement('input'); hIn.type = 'hidden'; hIn.id = 'poEditTsMacs';
      bd.appendChild(hIn);
    }
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var ip = document.getElementById('poEditTsMacs');
    var sw = document.getElementById('poTsAllowChk');
    function initVals() {
      var devs = (window.tsLastData && window.tsLastData.devices) || [];
      var allMacs = devs.filter(function(d){ return d.status !== 'DISABLED'; }).map(function(d){ return (d.mac||'').toUpperCase(); }).join(', ');
      if (ip) ip.value = (prof && prof.tsmacs) ? prof.tsmacs : ((sw && sw.checked) ? allMacs : '');
      renderTsEditablePills();
    }
    if (!window.tsLastData) {
      fetch('/user/cc_timesched_data.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(d){ if (d) window.tsLastData = d; initVals(); }).catch(function(){});
    } else initVals();
  };
  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim(), nm = (document.getElementById('poEditName').value || '').trim() || 'User', uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      var tsOn = !!(document.getElementById('poTsAllowChk')||{}).checked;
      var tsm = (tsOn ? ((document.getElementById('poEditTsMacs')||{}).value || '').trim() : '') || 'CLEAR';
      if (tsOn && tsm !== 'CLEAR') pa.push('ts');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim(), em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '', pw = (document.getElementById('poAuthPwd')||{}).value || '', on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      if (u.trim()) sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function(){ sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0')); });
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em + '|' + tsm, btn, 'Saving...');
      return;
    }
    if (_oSv106) _oSv106(btn);
  };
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
    if (!confirm('Restore ccMerlin settings from "' + f.name + '"?\nThis will overwrite current configs, profiles, and SSH keys.')) { inp.value = ''; return; }
    var st = document.getElementById('ccCfgBakMsg'); if (st) { st.style.color = '#e3b341'; st.textContent = 'Reading archive...'; }
    var rd = new FileReader();
    rd.onload = function() {
      var u8 = new Uint8Array(rd.result), hex = '';
      for (var i = 0; i < u8.length; i++) hex += ('0' + u8[i].toString(16)).slice(-2);
      var rid = 'b' + (Date.now() % 10000), chks = [];
      for (var j = 0; j < hex.length; j += 32) chks.push(hex.slice(j, j + 32));
      (function snd(idx) {
        if (idx < chks.length) {
          if (st) st.textContent = 'Uploading (' + (idx + 1) + '/' + chks.length + ')...';
          pokeRouter('start_cc_h_chunk_' + rid + '_' + idx + '_' + chks[idx]).finally(function(){ setTimeout(function(){ snd(idx + 1); }, 65); });
        } else {
          setTimeout(function() {
            pokeRouter('start_cc_h_cfgrest_' + rid + '_' + chks.length);
            var tr = 0, tm = setInterval(function() {
              tr++; fetch('/user/cc_script_io.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).then(function(res) {
                if ((res && res.req === rid) || tr >= 30) {
                  clearInterval(tm); inp.value = '';
                  if (st) { st.style.color = (res && res.ok) ? '#3fb950' : '#ff7b72'; st.textContent = (res && res.msg) || 'Restore timed out.'; }
                  if (res && res.ok) setTimeout(function(){ location.reload(); }, 1800);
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
    lft.appendChild(el('div', {style:'font-size:13px;color:var(--cc-subtext);margin-top:4px;line-height:1.45;'}, 'Export or restore all ccMerlin configs, Pushover/Portal profiles, device labels, WoL targets, and SSH keys (.tar.gz). Keep backups private — contains your API keys & SSH key.'));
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
  window.ccLockModButtons = function(busy) {
    var root = document.getElementById('tabModules');
    if (!root) return;
    if (root._modLockTmr) { clearTimeout(root._modLockTmr); root._modLockTmr = null; }
    root.querySelectorAll('button').forEach(function(b) {
      if (b.id && b.id.indexOf('jmpMod') === 0) return;
      b.disabled = !!busy;
      b.style.opacity = '';
      b.style.pointerEvents = busy ? 'none' : '';
    });
    if (busy) {
      root._modLockTmr = setTimeout(function() { window.ccLockModButtons(false); }, 9500);
    }
  };
  var _oTog110 = window.toggleTabModule;
  window.toggleTabModule = function(key, btn) {
    if (_oTog110) _oTog110(key, btn);
    setTimeout(function() {
      var anyBusy = false;
      var root = document.getElementById('tabModules');
      if (root) root.querySelectorAll('button').forEach(function(b){ if (b.disabled) anyBusy = true; });
      if (anyBusy && (!window._ccNodeBusy)) window.ccLockModButtons(false);
    }, 3200);
  };
})();
(function(){
  var _oAlLoad = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){ if (j && j.updated) window._lastAlUpd = j.updated; })
      .catch(function(){});
    if (_oAlLoad) _oAlLoad();
  };
  var _oAlSave = window.saveAdminLockSettings;
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var prevU = window._lastAlUpd || '';
    if (_oAlSave) _oAlSave(forceEn, sBtn);
    if (sBtn) {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && j.updated && j.updated !== prevU) || t >= 24) {
              clearInterval(tm);
              if (j && j.updated) window._lastAlUpd = j.updated;
              if (typeof window.loadAdminLockStatus === 'function') window.loadAdminLockStatus();
            }
          }).catch(function(){});
      }, 500);
    }
  };
})();
(function(){
  var _oAlLoad112 = window.loadAdminLockStatus, _oAlSave112 = window.saveAdminLockSettings;
  window.loadAdminLockStatus = function() {
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){ if (j) { window._lastAlJson = j; window._lastAlUpd = j.updated || ''; } })
      .catch(function(){});
    if (_oAlLoad112) _oAlLoad112();
  };
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0');
    var vArr = []; document.querySelectorAll('.al-vlan-chk:checked').forEach(function(c){ vArr.push(c.value); });
    var bIfcs = []; document.querySelectorAll('.al-br0-chk:checked').forEach(function(c){ bIfcs.push(c.value); });
    var apIfcs = []; document.querySelectorAll('.al-ap-chk:checked').forEach(function(c){ apIfcs.push(c.value); });
    var bMacs = ((document.getElementById('alBr0MacsIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    var exIf = ((document.getElementById('alIfacesIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    var exSb = ((document.getElementById('alSubnetsIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    if (window._lastAlJson && sBtn) {
      var opt = Object.assign({}, window._lastAlJson, {
        enabled: (en === '1'),
        br0_ifaces: bIfcs.join(','),
        br0_macs: bMacs,
        ifaces: vArr.concat(exIf ? exIf.split(',') : []).join(','),
        subnets: exSb,
        ap_ifaces: apIfcs.join(',')
      });
      var origFetch = window.fetch;
      window.fetch = function(u, o) {
        if (String(u).indexOf('/user/cc_admin_lock.json') === 0) {
          window.fetch = origFetch;
          return Promise.resolve({ ok: true, json: function(){ return Promise.resolve(opt); } });
        }
        return origFetch.apply(this, arguments);
      };
      if (_oAlLoad112) _oAlLoad112();
      setTimeout(function(){ window.fetch = origFetch; }, 100);
    }
    if (_oAlSave112) _oAlSave112(forceEn, sBtn);
  };
})();
(function(){
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0'), want = (en === '1');
    var vArr = []; document.querySelectorAll('.al-vlan-chk:checked').forEach(function(c){ vArr.push(c.value); });
    var bIfcs = []; document.querySelectorAll('.al-br0-chk:checked').forEach(function(c){ bIfcs.push(c.value); });
    var apIfcs = []; document.querySelectorAll('.al-ap-chk:checked').forEach(function(c){ apIfcs.push(c.value); });
    var bMacs = ((document.getElementById('alBr0MacsIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    var exIf = ((document.getElementById('alIfacesIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    var exSb = ((document.getElementById('alSubnetsIn')||{}).value || '').replace(/[|\r\n ]/g, '');
    var ifcs = vArr.concat(exIf ? exIf.split(',') : []).join(',');
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn && (forceEn === '0' || forceEn === '1')) { if (typeof lockBtnW === 'function') lockBtnW(tBtn); tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(true, tBtn);
    if (sBtn) { if (typeof lockBtnW === 'function') lockBtnW(sBtn); sBtn.disabled = true; sBtn.innerText = 'Saving...'; }
    var prevU = window._lastAlUpd || '';
    sendNodeCmd('save_admin_lock|' + en + '|custom|' + bIfcs.join(',') + '|' + bMacs + '|' + ifcs + '|' + exSb + '|' + apIfcs.join(','), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && j.updated && j.updated !== prevU) || t >= 24) {
              clearInterval(tm);
              if (j && j.updated) window._lastAlUpd = j.updated;
              if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(false);
              window._alEnabledState = want;
              if (tBtn) { tBtn.disabled = false; tBtn.innerText = 'Admin Lock: ' + (want ? 'Enabled' : 'Disabled'); tBtn.style.borderColor = want ? '#3fb950' : '#f85149'; tBtn.style.color = want ? '#3fb950' : '#ff7b72'; }
              if (sBtn) {
                sBtn.disabled = false;
                sBtn.innerText = 'Saved!';
                setTimeout(function() { var b = document.getElementById('btnSaveAdminLock'); if (b) { b.disabled = false; b.innerText = 'Save Lockdown Rules'; } }, 1200);
              }
              if (typeof window.loadAdminLockStatus === 'function') window.loadAdminLockStatus();
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  var _oEdSec = window.editPoProfile, _oSvSec = window.savePoProfileForm;
  window.editPoProfile = function(id, nm) {
    if (_oEdSec) _oEdSec(id, nm);
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var uIn = document.getElementById('poEditUser'), tIn = document.getElementById('poEditTok'), pIn = document.getElementById('poAuthPwd');
    if (uIn) { uIn.value = ''; uIn.placeholder = (prof && prof.has_ukey) ? 'Saved (leave blank to keep, or paste new key)' : 'Paste 30-char Pushover User Key'; }
    if (tIn) { tIn.value = ''; tIn.placeholder = (prof && prof.has_atok) ? 'Saved (leave blank to keep, or paste new token)' : 'Paste 30-char App API Token'; }
    if (pIn) { pIn.value = ''; pIn.placeholder = (prof && prof.has_pass) ? 'Saved (leave blank to keep, or enter new PIN)' : 'Set Password / PIN'; }
    var ckB = document.getElementById('btnPoClrKey');
    if (ckB) ckB.style.display = (prof && (prof.ready || prof.has_ukey)) ? 'inline-flex' : 'none';
  };
  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim(), nm = (document.getElementById('poEditName').value || '').trim() || 'User', uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      var tsOn = !!(document.getElementById('poTsAllowChk')||{}).checked;
      var tsm = (tsOn ? ((document.getElementById('poEditTsMacs')||{}).value || '').trim() : '') || 'CLEAR';
      if (tsOn && tsm !== 'CLEAR') pa.push('ts');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim(), em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '', pw = (document.getElementById('poAuthPwd')||{}).value || '', on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      var prof = (window._ccPoProfiles || []).filter(function(x){ return x.id === id; })[0];
      if (on && u.trim() && !pw.trim() && !(prof && prof.has_pass)) { alert('Enter a Password / PIN for this new portal login.'); return; }
      if (u.trim()) sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function(){ sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0')); });
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em + '|' + tsm, btn, 'Saving...');
      return;
    }
    if (_oSvSec) _oSvSec(btn);
  };
})();
(function(){
  var _oEd117 = window.editPoProfile;
  function attachShowBtn(inpId, btnId) {
    var ip = document.getElementById(inpId);
    if (!ip || !ip.parentNode) return;
    ip.style.webkitTextSecurity = 'disc';
    var lbl = ip.parentNode.querySelector('label');
    if (lbl && !document.getElementById(btnId)) {
      lbl.style.display = 'flex';
      lbl.style.justifyContent = 'space-between';
      lbl.style.alignItems = 'center';
      var sh = document.createElement('span');
      sh.id = btnId;
      sh.style.cssText = 'font-size:11px;color:#79c0ff;cursor:pointer;font-weight:600;';
      sh.textContent = 'Show';
      sh.onclick = function() {
        var masked = (ip.style.webkitTextSecurity !== 'none');
        ip.style.webkitTextSecurity = masked ? 'none' : 'disc';
        sh.textContent = masked ? 'Hide' : 'Show';
      };
      lbl.appendChild(sh);
    } else if (document.getElementById(btnId)) {
      document.getElementById(btnId).textContent = 'Show';
    }
  }
  window.editPoProfile = function(id, nm) {
    if (_oEd117) _oEd117(id, nm);
    attachShowBtn('poEditUser', 'btnShPoUser');
    attachShowBtn('poEditTok', 'btnShPoTok');
    attachShowBtn('poAuthPwd', 'btnShPoPwd');
  };
})();
(function(){
  var _oEd118 = window.editPoProfile;
  function wireNativeMask(inpId) {
    var ip = document.getElementById(inpId);
    if (!ip || !ip.parentNode) return;
    ip.style.webkitTextSecurity = '';
    ip.type = 'password';
    ip.setAttribute('autocomplete', 'new-password');
    var lbl = ip.parentNode.querySelector('label');
    if (!lbl) return;
    var oldSpans = Array.prototype.slice.call(lbl.querySelectorAll('span'));
    for (var i = 1; i < oldSpans.length; i++) oldSpans[i].parentNode.removeChild(oldSpans[i]);
    var sh = lbl.querySelector('span');
    if (!sh) {
      lbl.style.display = 'flex';
      lbl.style.justifyContent = 'space-between';
      lbl.style.alignItems = 'center';
      sh = document.createElement('span');
      sh.style.cssText = 'font-size:11px;color:#79c0ff;cursor:pointer;font-weight:600;';
      lbl.appendChild(sh);
    }
    sh.textContent = 'Show';
    sh.onclick = function() {
      var isPwd = (ip.type === 'password');
      ip.type = isPwd ? 'text' : 'password';
      sh.textContent = isPwd ? 'Hide' : 'Show';
    };
  }
  window.editPoProfile = function(id, nm) {
    if (_oEd118) _oEd118(id, nm);
    wireNativeMask('poEditUser');
    wireNativeMask('poEditTok');
    wireNativeMask('poAuthPwd');
  };
})();
(function(){
  function revealNav(){ var n=document.querySelector('.cc-nav-bar'); if(n) n.style.visibility='visible'; }
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', function(){ setTimeout(revealNav, 30); });
  else setTimeout(revealNav, 30);
})();
(function(){
  var _oLm120 = window.loadTabModsStatus;
  function showNav120(){
    var s = document.getElementById('ccPreNavHide'); if (s && s.parentNode) s.parentNode.removeChild(s);
    var n = document.querySelector('.cc-nav-bar'); if (n) { n.style.visibility = 'visible'; n.style.minHeight = '44px'; }
  }
  window.loadTabModsStatus = function(){
    if (_oLm120) _oLm120();
    setTimeout(showNav120, 80);
  };
  setTimeout(showNav120, 450);
})();
(function(){
  var _oRnd121 = window.renderPoProfilesList;
  window.renderPoProfilesList = function() {
    if (_oRnd121) _oRnd121();
    var profs = window._ccPoProfiles || [];
    if (!profs.length) return;
    var admRow = document.getElementById('poProfRow_' + profs[0].id);
    if (!admRow || !admRow.firstElementChild) return;
    var left = admRow.firstElementChild;
    var chk = document.getElementById('poReqTimeChk');
    var lbl = chk ? chk.closest('label') : null;
    if (lbl) {
      var wrap = document.getElementById('poAdmChksStack');
      if (!wrap) {
        wrap = document.createElement('div');
        wrap.id = 'poAdmChksStack';
        wrap.style.cssText = 'display:flex;flex-direction:column;gap:7px;margin-top:8px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);font-size:12.5px;color:#cbd5e1;';
        left.appendChild(wrap);
      }
      wrap.appendChild(lbl);
    }
  };
})();
(function(){
  function mkEl(t, css, txt) {
    var e = document.createElement(t);
    if (css) e.style.cssText = css;
    if (txt != null) e.textContent = txt;
    return e;
  }
  function mkSl(id, chk, lblTxt) {
    var lb = mkEl('label', 'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:13px;font-weight:700;color:#e6edf3;');
    var cb = mkEl('input'); cb.type = 'checkbox'; cb.id = id; cb.checked = !!chk; cb.style.display = 'none';
    var tr = mkEl('span', 'position:relative;display:inline-block;width:36px;height:19px;border-radius:999px;background:' + (cb.checked ? '#488fad' : '#484f58') + ';transition:background .2s;');
    var kn = mkEl('span', 'position:absolute;top:2px;left:2px;width:15px;height:15px;border-radius:50%;background:#fff;transition:transform .2s;transform:' + (cb.checked ? 'translateX(17px)' : 'translateX(0px)') + ';');
    tr.appendChild(kn); lb.appendChild(cb); lb.appendChild(tr);
    lb.appendChild(document.createTextNode(lblTxt));
    cb.syncUI = function(){ tr.style.background = cb.checked ? '#488fad' : '#484f58'; kn.style.transform = cb.checked ? 'translateX(17px)' : 'translateX(0px)'; };
    cb.onchange = cb.syncUI; return lb;
  }
  function mkPill(cls, val, lbl, on) {
    var lb = mkEl('label', 'display:inline-flex;align-items:center;gap:6px;padding:5px 10px;border-radius:999px;border:1px solid ' + (on ? '#38bdf8;background:rgba(56,189,248,0.14);' : '#484f58;background:rgba(0,0,0,0.28);') + 'cursor:pointer;');
    var ip = mkEl('input', 'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;cursor:pointer;');
    ip.type = 'checkbox'; ip.className = cls; ip.value = val; ip.checked = !!on;
    lb.appendChild(ip); lb.appendChild(mkEl('strong', '', lbl)); return lb;
  }
  function wireCol(hdr, body, key) {
    var hint = hdr.querySelector('.cc-sec-hint');
    function setC(col) {
      body.style.display = col ? 'none' : 'block';
      if (hint) hint.textContent = col ? '▶ Expand' : '▼ Collapse';
      try { localStorage.setItem(key, col ? '1' : '0'); } catch(e){}
    }
    hdr.onclick = function(ev) {
      if (ev && ev.target && ev.target.closest && ev.target.closest('button,input,select,label,a')) return;
      setC(body.style.display !== 'none');
    };
    try { if (localStorage.getItem(key) === '1') setC(true); } catch(e){}
  }
  window._ccMkEl = mkEl; window._ccMkSl = mkSl; window._ccMkPill = mkPill; window._ccWireCol = wireCol;
})();
(function(){
  var mkEl = window._ccMkEl, mkSl = window._ccMkSl, wireCol = window._ccWireCol;
  window.renderCleanNotifTab = function() {
    var pane = document.getElementById('tabEmail');
    if (!pane || document.getElementById('ccUnifiedNotifCard')) return;
    var poCard = document.getElementById('poProfilesCard');
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:6px 10px;font-size:12.5px;outline:none;color-scheme:dark;';
    Array.prototype.slice.call(pane.children).forEach(function(ch){ if (ch !== poCard) pane.removeChild(ch); });

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    emCard.id = 'ccEmailSetupCard'; emCard.dataset.ccColInit = '1';
    var eHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var eLft = mkEl('div', 'flex:1;min-width:240px;');
    eLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;vertical-align:middle;', 'Email Notification Setup (amtm Mail)'));
    var ePill = mkEl('span', 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;', 'Checking...');
    ePill.id = 'emAmtmHdrPill'; eLft.appendChild(ePill);
    eLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'ccMerlin uses your router amtm SMTP mail settings to send HTML health summaries and critical alerts. If not set up yet, configure it in SSH via amtm -> em.'));
    var eHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); eHint.className = 'cc-sec-hint';
    eHdr.appendChild(eLft); eHdr.appendChild(eHint);
    var eBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    var ban = mkEl('div', 'margin-bottom:10px;font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:6px;padding:9px 12px;line-height:1.6;', 'Checking amtm Mail...');
    ban.id = 'emAmtmBanner'; eBody.appendChild(ban);
    var bTst = mkEl('button', 'padding:6px 14px;font-size:13px;', 'Send Test Email');
    bTst.type = 'button'; bTst.id = 'btnEmTest'; bTst.className = 'cc-btn'; bTst.onclick = function(){ testEmailMod(bTst); };
    eBody.appendChild(bTst); emCard.appendChild(eHdr); emCard.appendChild(eBody);
    wireCol(eHdr, eBody, 'cc_em_col_setup'); pane.appendChild(emCard);

    var uCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #e3b341;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    uCard.id = 'ccUnifiedNotifCard'; uCard.dataset.ccColInit = '1';
    var uHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var uLft = mkEl('div', 'flex:1;min-width:240px;');
    uLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;', 'Notifications & Critical Alerts'));
    uLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'Configure scheduled router/node health summaries and real-time critical threshold & service alerts across Email, Pushover, or Both.'));
    var uRgt = mkEl('div', 'display:flex;flex-direction:column;align-items:flex-end;gap:8px;margin-left:auto;');
    var uHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); uHint.className = 'cc-sec-hint';
    var enCb = mkEl('input'); enCb.type = 'checkbox'; enCb.id = 'emAlertsEn'; enCb.style.display = 'none';
    var bAl = mkEl('button', 'padding:6px 14px;font-size:13px;min-width:176px;', 'Critical Alerts: Loading...');
    bAl.type = 'button'; bAl.id = 'btnEmAlrtToggle'; bAl.className = 'cc-btn'; bAl.onclick = function(){ toggleAlertsQuick(bAl); };
    uRgt.appendChild(uHint); uRgt.appendChild(enCb); uRgt.appendChild(bAl);
    uHdr.appendChild(uLft); uHdr.appendChild(uRgt);
    var uBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    uBody.id = 'ccUnifiedNotifBody'; uCard.appendChild(uHdr); uCard.appendChild(uBody);
    wireCol(uHdr, uBody, 'cc_em_col_unified'); pane.appendChild(uCard);
    window._ccBuildNotifSubsections(uBody, iS);
  };
})();
(function(){
  var mkEl = window._ccMkEl, mkSl = window._ccMkSl, wireCol = window._ccWireCol;
  window.renderCleanNotifTab = function() {
    var pane = document.getElementById('tabEmail');
    if (!pane || document.getElementById('ccUnifiedNotifCard')) return;
    var poCard = document.getElementById('poProfilesCard');
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:6px 10px;font-size:12.5px;outline:none;color-scheme:dark;';
    Array.prototype.slice.call(pane.children).forEach(function(ch){ if (ch !== poCard) pane.removeChild(ch); });

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    emCard.id = 'ccEmailSetupCard'; emCard.dataset.ccColInit = '1';
    var eHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var eLft = mkEl('div', 'flex:1;min-width:240px;');
    eLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;vertical-align:middle;', 'Email Notification Setup (amtm Mail)'));
    var ePill = mkEl('span', 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;', 'Checking...');
    ePill.id = 'emAmtmHdrPill'; eLft.appendChild(ePill);
    eLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'ccMerlin uses your router amtm SMTP mail settings to send HTML health summaries and critical alerts. If not set up yet, configure it in SSH via amtm -> em.'));
    var eHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); eHint.className = 'cc-sec-hint';
    eHdr.appendChild(eLft); eHdr.appendChild(eHint);
    var eBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    var ban = mkEl('div', 'margin-bottom:10px;font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:6px;padding:9px 12px;line-height:1.6;', 'Checking amtm Mail...');
    ban.id = 'emAmtmBanner'; eBody.appendChild(ban);
    var bTst = mkEl('button', 'padding:6px 14px;font-size:13px;', 'Send Test Email');
    bTst.type = 'button'; bTst.id = 'btnEmTest'; bTst.className = 'cc-btn'; bTst.onclick = function(){ testEmailMod(bTst); };
    eBody.appendChild(bTst); emCard.appendChild(eHdr); emCard.appendChild(eBody);
    wireCol(eHdr, eBody, 'cc_em_col_setup'); pane.appendChild(emCard);

    var uCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #e3b341;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    uCard.id = 'ccUnifiedNotifCard'; uCard.dataset.ccColInit = '1';
    var uHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var uLft = mkEl('div', 'flex:1;min-width:240px;');
    uLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;', 'Notifications & Critical Alerts'));
    uLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'Configure scheduled router/node health summaries and real-time critical threshold & service alerts across Email, Pushover, or Both.'));
    var uRgt = mkEl('div', 'display:flex;flex-direction:column;align-items:flex-end;gap:8px;margin-left:auto;');
    var uHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); uHint.className = 'cc-sec-hint';
    var enCb = mkEl('input'); enCb.type = 'checkbox'; enCb.id = 'emAlertsEn'; enCb.style.display = 'none';
    var bAl = mkEl('button', 'padding:6px 14px;font-size:13px;min-width:176px;', 'Critical Alerts: Loading...');
    bAl.type = 'button'; bAl.id = 'btnEmAlrtToggle'; bAl.className = 'cc-btn'; bAl.onclick = function(){ toggleAlertsQuick(bAl); };
    uRgt.appendChild(uHint); uRgt.appendChild(enCb); uRgt.appendChild(bAl);
    uHdr.appendChild(uLft); uHdr.appendChild(uRgt);
    var uBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    uBody.id = 'ccUnifiedNotifBody'; uCard.appendChild(uHdr); uCard.appendChild(uBody);
    wireCol(uHdr, uBody, 'cc_em_col_unified'); pane.appendChild(uCard);
    window._ccBuildNotifSubsections(uBody, iS);
  };
})();
(function(){
  function mkEl(t, css, txt) {
    var e = document.createElement(t);
    if (css) e.style.cssText = css;
    if (txt != null) e.textContent = txt;
    return e;
  }
  function mkSl(id, chk, lblTxt) {
    var lb = mkEl('label', 'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:13px;font-weight:700;color:#e6edf3;');
    var cb = mkEl('input'); cb.type = 'checkbox'; cb.id = id; cb.checked = !!chk; cb.style.display = 'none';
    var tr = mkEl('span', 'position:relative;display:inline-block;width:36px;height:19px;border-radius:999px;background:' + (cb.checked ? '#488fad' : '#484f58') + ';transition:background .2s;');
    var kn = mkEl('span', 'position:absolute;top:2px;left:2px;width:15px;height:15px;border-radius:50%;background:#fff;transition:transform .2s;transform:' + (cb.checked ? 'translateX(17px)' : 'translateX(0px)') + ';');
    tr.appendChild(kn); lb.appendChild(cb); lb.appendChild(tr); lb.appendChild(document.createTextNode(lblTxt));
    cb.syncUI = function(){ tr.style.background = cb.checked ? '#488fad' : '#484f58'; kn.style.transform = cb.checked ? 'translateX(17px)' : 'translateX(0px)'; };
    cb.onchange = cb.syncUI; return lb;
  }
  function mkPill(cls, val, lbl, on) {
    var lb = mkEl('label', 'display:inline-flex;align-items:center;gap:6px;padding:5px 10px;border-radius:999px;border:1px solid ' + (on ? '#38bdf8;background:rgba(56,189,248,0.14);' : '#484f58;background:rgba(0,0,0,0.28);') + 'cursor:pointer;');
    var ip = mkEl('input', 'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;cursor:pointer;');
    ip.type = 'checkbox'; ip.className = cls; ip.value = val; ip.checked = !!on;
    lb.appendChild(ip); lb.appendChild(mkEl('strong', '', lbl)); return lb;
  }
  function wireCol(hdr, body, key) {
    var hint = hdr.querySelector('.cc-sec-hint');
    function setC(col) { body.style.display = col ? 'none' : 'block'; if (hint) hint.textContent = col ? '▶ Expand' : '▼ Collapse'; try { localStorage.setItem(key, col ? '1' : '0'); } catch(e){} }
    hdr.onclick = function(ev) { if (ev && ev.target && ev.target.closest && ev.target.closest('button,input,select,label,a')) return; setC(body.style.display !== 'none'); };
    try { if (localStorage.getItem(key) === '1') setC(true); } catch(e){}
  }
  window._cc135 = { mkEl: mkEl, mkSl: mkSl, mkPill: mkPill, wireCol: wireCol };
})();
(function(){
  var mkEl = window._cc135.mkEl, mkSl = window._cc135.mkSl, wireCol = window._cc135.wireCol;
  window.buildAllNotifCards = function() {
    var pane = document.getElementById('tabEmail');
    if (!pane || document.getElementById('ccUnifiedNotifCard')) return;
    var poCard = document.getElementById('poProfilesCard');
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:6px 10px;font-size:12.5px;outline:none;color-scheme:dark;';
    Array.prototype.slice.call(pane.children).forEach(function(ch){ if (ch !== poCard) pane.removeChild(ch); });

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    emCard.id = 'ccEmailSetupCard'; emCard.dataset.ccColInit = '1';
    var eHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var eLft = mkEl('div', 'flex:1;min-width:240px;');
    eLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;vertical-align:middle;', 'Email Notification Setup (amtm Mail)'));
    var ePill = mkEl('span', 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;', 'Checking...');
    ePill.id = 'emAmtmHdrPill'; eLft.appendChild(ePill);
    eLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'ccMerlin uses your router amtm SMTP mail settings to send HTML health summaries and critical alerts. If not set up yet, configure it in SSH via amtm -> em.'));
    var eHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); eHint.className = 'cc-sec-hint';
    eHdr.appendChild(eLft); eHdr.appendChild(eHint);
    var eBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    var ban = mkEl('div', 'margin-bottom:10px;font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:6px;padding:9px 12px;line-height:1.6;', 'Checking amtm Mail...');
    ban.id = 'emAmtmBanner'; eBody.appendChild(ban);
    var bTst = mkEl('button', 'padding:6px 14px;font-size:13px;', 'Send Test Email');
    bTst.type = 'button'; bTst.id = 'btnEmTest'; bTst.className = 'cc-btn'; bTst.onclick = function(){ testEmailMod(bTst); };
    eBody.appendChild(bTst); emCard.appendChild(eHdr); emCard.appendChild(eBody);
    wireCol(eHdr, eBody, 'cc_em_col_setup'); pane.appendChild(emCard);

    var uCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #e3b341;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    uCard.id = 'ccUnifiedNotifCard'; uCard.dataset.ccColInit = '1';
    var uHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var uLft = mkEl('div', 'flex:1;min-width:240px;');
    uLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;', 'Notifications & Critical Alerts'));
    uLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'Configure scheduled router/node health summaries and real-time critical threshold & service alerts across Email, Pushover, or Both.'));
    var uRgt = mkEl('div', 'display:flex;flex-direction:column;align-items:flex-end;gap:8px;margin-left:auto;');
    var uHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); uHint.className = 'cc-sec-hint';
    var enCb = mkEl('input'); enCb.type = 'checkbox'; enCb.id = 'emAlertsEn'; enCb.style.display = 'none';
    var bAl = mkEl('button', 'padding:6px 14px;font-size:13px;min-width:176px;', 'Critical Alerts: Loading...');
    bAl.type = 'button'; bAl.id = 'btnEmAlrtToggle'; bAl.className = 'cc-btn'; bAl.onclick = function(){ toggleAlertsQuick(bAl); };
    uRgt.appendChild(uHint); uRgt.appendChild(enCb); uRgt.appendChild(bAl);
    uHdr.appendChild(uLft); uHdr.appendChild(uRgt);
    var uBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    uCard.appendChild(uHdr); uCard.appendChild(uBody);
    wireCol(uHdr, uBody, 'cc_em_col_unified'); pane.appendChild(uCard);
    window._cc135Sub(uBody, iS);
  };
})();
(function(){
  var mkEl = window._cc135.mkEl, mkSl = window._cc135.mkSl, wireCol = window._cc135.wireCol;
  window.buildAllNotifCards = function() {
    var pane = document.getElementById('tabEmail');
    if (!pane || document.getElementById('ccUnifiedNotifCard')) return;
    var poCard = document.getElementById('poProfilesCard');
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b !important;color:#f0f6fc !important;border:1px solid #484f58 !important;border-radius:6px;padding:6px 10px;font-size:12.5px;outline:none;color-scheme:dark;';
    Array.prototype.slice.call(pane.children).forEach(function(ch){ if (ch !== poCard) pane.removeChild(ch); });

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    emCard.id = 'ccEmailSetupCard'; emCard.dataset.ccColInit = '1';
    var eHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var eLft = mkEl('div', 'flex:1;min-width:240px;');
    eLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;vertical-align:middle;', 'Email Notification Setup (amtm Mail)'));
    var ePill = mkEl('span', 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;', 'Checking...');
    ePill.id = 'emAmtmHdrPill'; eLft.appendChild(ePill);
    eLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'ccMerlin uses your router amtm SMTP mail settings to send HTML health summaries and critical alerts. If not set up yet, configure it in SSH via amtm -> em.'));
    var eHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); eHint.className = 'cc-sec-hint';
    eHdr.appendChild(eLft); eHdr.appendChild(eHint);
    var eBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    var ban = mkEl('div', 'margin-bottom:10px;font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.22);border:1px solid #3b434b;border-radius:6px;padding:9px 12px;line-height:1.6;', 'Checking amtm Mail...');
    ban.id = 'emAmtmBanner'; eBody.appendChild(ban);
    var bTst = mkEl('button', 'padding:6px 14px;font-size:13px;', 'Send Test Email');
    bTst.type = 'button'; bTst.id = 'btnEmTest'; bTst.className = 'cc-btn'; bTst.onclick = function(){ testEmailMod(bTst); };
    eBody.appendChild(bTst); emCard.appendChild(eHdr); emCard.appendChild(eBody);
    wireCol(eHdr, eBody, 'cc_em_col_setup'); pane.appendChild(emCard);

    var uCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #e3b341;border-radius:10px;overflow:hidden;margin-bottom:12px;');
    uCard.id = 'ccUnifiedNotifCard'; uCard.dataset.ccColInit = '1';
    var uHdr = mkEl('div', 'display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;padding:12px 16px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;');
    var uLft = mkEl('div', 'flex:1;min-width:240px;');
    uLft.appendChild(mkEl('strong', 'color:#fff;font-size:15.5px;', 'Notifications & Critical Alerts'));
    uLft.appendChild(mkEl('div', 'font-size:13.5px;color:var(--cc-subtext);margin-top:4px;line-height:1.5;', 'Configure scheduled router/node health summaries and real-time critical threshold & service alerts across Email, Pushover, or Both.'));
    var uRgt = mkEl('div', 'display:flex;flex-direction:column;align-items:flex-end;gap:8px;margin-left:auto;');
    var uHint = mkEl('span', 'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;', '▼ Collapse'); uHint.className = 'cc-sec-hint';
    var enCb = mkEl('input'); enCb.type = 'checkbox'; enCb.id = 'emAlertsEn'; enCb.style.display = 'none';
    var bAl = mkEl('button', 'padding:6px 14px;font-size:13px;min-width:176px;', 'Critical Alerts: Loading...');
    bAl.type = 'button'; bAl.id = 'btnEmAlrtToggle'; bAl.className = 'cc-btn'; bAl.onclick = function(){ toggleAlertsQuick(bAl); };
    uRgt.appendChild(uHint); uRgt.appendChild(enCb); uRgt.appendChild(bAl);
    uHdr.appendChild(uLft); uHdr.appendChild(uRgt);
    var uBody = mkEl('div', 'padding:14px 16px;border-top:1px solid rgba(255,255,255,0.08);');
    uCard.appendChild(uHdr); uCard.appendChild(uBody);
    wireCol(uHdr, uBody, 'cc_em_col_unified'); pane.appendChild(uCard);
    window._cc135Sub(uBody, iS);
  };
})();
(function(){
  var mkEl = window._cc135.mkEl, mkSl = window._cc135.mkSl;
  window._cc135Sub = function(uBody, iS) {
    function mkSel(lbl, id, pairs, wId) {
      var w = mkEl('div'); if (wId) w.id = wId;
      w.appendChild(mkEl('label', 'display:block;font-size:12px;font-weight:700;margin-bottom:4px;', lbl));
      var s = mkEl('select', iS); s.id = id; s.className = 'cc-sel';
      pairs.split(';').forEach(function(p){ var op = mkEl('option', '', p.split('|').pop()); op.value = p.split('|').shift(); s.appendChild(op); });
      w.appendChild(s); return {w:w, s:s};
    }
    function mkNum(lbl, id, mn, mx) {
      var w = mkEl('div'); w.appendChild(mkEl('label', 'display:block;font-size:12px;font-weight:700;margin-bottom:4px;', lbl));
      var ip = mkEl('input', iS); ip.type = 'number'; ip.id = id; ip.min = mn; ip.max = mx; w.appendChild(ip); return w;
    }
    var s1 = mkEl('div', 'padding:12px 14px;border-radius:8px;background:rgba(56,189,248,0.04);border:1px solid #3b434b;border-left:3px solid #38bdf8;margin-bottom:14px;');
    s1.appendChild(mkEl('strong', 'color:#79c0ff;font-size:14.5px;display:block;', '1. Scheduled Health Summary'));
    s1.appendChild(mkEl('div', 'font-size:13px;color:var(--cc-subtext);margin:4px 0 8px 0;line-height:1.45;', 'Sends a scheduled router, node, storage, and ccMerlin status summary via Email, Pushover, or Both.'));
    var dRow = mkEl('div', 'display:flex;flex-wrap:wrap;align-items:center;gap:16px;padding:8px 11px;margin-bottom:10px;border-radius:7px;background:rgba(56,189,248,0.07);border:1px solid rgba(56,189,248,0.28);');
    dRow.appendChild(mkEl('strong', 'font-size:12.5px;color:#79c0ff;', 'Summary Delivery:'));
    dRow.appendChild(mkSl('digViaEmail', true, 'Send via Email'));
    dRow.appendChild(mkSl('digViaPo', false, 'Send via Pushover'));
    s1.appendChild(dRow);

    var g1 = mkEl('div', 'display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:10px;margin-bottom:10px;');
    var mB = mkSel('Schedule', 'emDigestMode', 'off|Disabled;daily|Daily;weekly|Weekly');
    mB.s.onchange = function(){ if (window.syncEmDowState) window.syncEmDowState(); };
    var hStr = '', mStr = '';
    for (var h = 0; h < 24; h++) hStr += (h ? ';' : '') + h + '|' + (h === 0 ? '12 AM' : (h < 12 ? h + ' AM' : (h === 12 ? '12 PM' : (h - 12) + ' PM')));
    for (var m = 0; m < 60; m++) mStr += (m ? ';' : '') + m + '|:' + (m < 10 ? '0' : '') + m;
    g1.appendChild(mB.w); g1.appendChild(mkSel('Hour', 'emDigestHour', hStr).w); g1.appendChild(mkSel('Minute', 'emDigestMin', mStr).w);
    g1.appendChild(mkSel('Day', 'emDigestDow', '0|Sunday;1|Monday;2|Tuesday;3|Wednesday;4|Thursday;5|Friday;6|Saturday', 'emDowWrap').w);
    s1.appendChild(g1);
    s1.appendChild(mkEl('div', 'font-size:12px;font-weight:700;margin-bottom:6px;', 'Included Health Sections:'));
    var scBox = mkEl('div', 'display:flex;flex-wrap:wrap;gap:8px;font-size:12.5px;margin-bottom:10px;'); scBox.id = 'emSecChecks'; s1.appendChild(scBox);
    var bS1 = mkEl('button', 'padding:6px 15px;font-size:12.5px;', 'Save Summary Settings');
    bS1.type = 'button'; bS1.className = 'cc-btn refresh'; bS1.onclick = function(){ saveEmailMod('dig', bS1); };
    s1.appendChild(bS1); uBody.appendChild(s1);

    var s2 = mkEl('div', 'padding:12px 14px;border-radius:8px;background:rgba(248,81,73,0.04);border:1px solid #3b434b;border-left:3px solid #f85149;');
    s2.appendChild(mkEl('strong', 'color:#ff7b72;font-size:14.5px;display:block;', '2. Critical Thresholds & Monitored Agents'));
    s2.appendChild(mkEl('div', 'font-size:13px;color:var(--cc-subtext);margin:4px 0 10px 0;line-height:1.45;', 'Evaluates hardware limits and every ccMerlin / router agent independently, dispatching instant alerts via Email, Pushover, or Both with per-agent cooldowns.'));
    var aBd = mkEl('div'); aBd.id = 'emAlrtBody';
    var aRow = mkEl('div', 'display:flex;flex-wrap:wrap;align-items:center;gap:16px;padding:8px 11px;margin-bottom:10px;border-radius:7px;background:rgba(248,81,73,0.07);border:1px solid rgba(248,81,73,0.28);');
    aRow.appendChild(mkEl('strong', 'font-size:12.5px;color:#ff7b72;', 'Alert Delivery:'));
    aRow.appendChild(mkSl('emViaEmail', true, 'Send via Email'));
    aRow.appendChild(mkSl('emViaPo', true, 'Send via Pushover'));
    aBd.appendChild(aRow);

    var g2 = mkEl('div', 'display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:10px;margin-bottom:10px;');
    g2.appendChild(mkNum('Max CPU Temp (C)', 'emTempMax', 50, 115));
    g2.appendChild(mkNum('Max RAM (%)', 'emRamMax', 50, 99));
    g2.appendChild(mkNum('Max Disk / JFFS (%)', 'emDiskMax', 50, 99));
    g2.appendChild(mkSel('Check Interval', 'emChkInt', '15|Every 15 Min;30|Every 30 Min;60|Every Hour;360|Every 6 Hours').w);
    g2.appendChild(mkNum('Alert Cooldown (Min)', 'emCdMin', 5, 1440));
    aBd.appendChild(g2);

    aBd.appendChild(mkEl('div', 'font-size:12px;font-weight:700;margin-bottom:6px;', 'Monitored Agents (Nodes, Storage, Services & Hooks):'));
    var svBox = mkEl('div', 'display:flex;flex-wrap:wrap;gap:8px;font-size:12.5px;margin-bottom:10px;'); svBox.id = 'emSvcAlertChecks'; aBd.appendChild(svBox);

    var gd = mkEl('div', 'margin:8px 0 12px 0;padding:9px 12px;border-radius:7px;background:rgba(248,81,73,0.06);border:1px solid rgba(248,81,73,0.28);font-size:12.5px;color:var(--cc-subtext);line-height:1.5;');
    gd.id = 'emAlrtGuide'; gd.appendChild(mkEl('strong', 'color:#f0f6fc;', 'What Each Alert Monitors:'));
    var ul = mkEl('ul', 'margin:4px 0 0 18px;padding:0;');
    var notes = 'Hardware & Storage Thresholds: |Alerts when CPU temp, RAM, /jffs, or USB drive usage exceeds limits (also flags read-only USB mounts, Ext4 errors, & USB 3.0 downgrades).;Mesh / AP Node Offline: |Alerts when any configured AiMesh node or Standalone AP goes unreachable.;Crons & Hooks: |Alerts if ccMerlin cron schedules or boot/firewall hooks are missing.;WoL Relay (UDP:9) & NTP Relay (UDP:123): |Alerts if active socat listeners stop unexpectedly while unpaused.;Admin Lock & IPv6 DNS Sync: |Alerts if CC_ADMIN_LOCK rules are cleared or dnsmasq/Unbound IPv6 settings drift.;SSHD + Node SSH: |Alerts if the router SSH daemon stops or managed node SSH key auth fails.;User Portal: |Alerts if the :8099 portal listener or CC_PORTAL firewall drops while unpaused, plus alerts immediately on 5-attempt login lockouts.';
    notes.split(';').forEach(function(r){ var li = mkEl('li'); li.appendChild(mkEl('strong', 'color:#e6edf3;', r.split('|').shift())); li.appendChild(document.createTextNode(r.split('|').pop())); ul.appendChild(li); });
    gd.appendChild(ul); aBd.appendChild(gd);

    var bS2 = mkEl('button', 'padding:6px 15px;font-size:12.5px;', 'Save Threshold & Agent Rules');
    bS2.type = 'button'; bS2.className = 'cc-btn refresh'; bS2.onclick = function(){ saveEmailMod('alrt', bS2); };
    aBd.appendChild(bS2); s2.appendChild(aBd); uBody.appendChild(s2);
  };
})();
(function(){
  var _oLd135 = window.loadEmailModStatus, _oSv135 = window.saveEmailMod, _oSw135 = window.switchMainTab;
  window.loadEmailModStatus = function() {
    if (window.buildAllNotifCards) window.buildAllNotifCards();
    if (_oLd135) _oLd135();
    fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j) {
        if (!j) return;
        var pill = document.getElementById('emAmtmHdrPill');
        if (pill) {
          pill.style.cssText = j.amtm_ready
            ? 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(63,185,80,0.15);color:#3fb950;border:1px solid #3fb950;'
            : 'margin-left:9px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;';
          pill.textContent = j.amtm_ready ? 'amtm Mail: Ready' : 'Needs Setup (amtm -> em)';
        }
        var de = document.getElementById('digViaEmail'), dp = document.getElementById('digViaPo');
        if (de && typeof j.dig_email === 'boolean') { de.checked = j.dig_email; de.syncUI(); }
        if (dp && typeof j.dig_po === 'boolean') { dp.checked = j.dig_po; dp.syncUI(); }
      }).catch(function(){});
  };
  window.saveEmailMod = function(src, btn) {
    if (src === 'dig') {
      var orig = btn ? btn.innerText : '';
      if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = 'Saving...'; }
      var dm = (document.getElementById('emDigestMode')||{}).value || 'off', dh = (document.getElementById('emDigestHour')||{}).value || '8', dmi = (document.getElementById('emDigestMin')||{}).value || '0', dw = (document.getElementById('emDigestDow')||{}).value || '0';
      var dve = (document.getElementById('digViaEmail') && document.getElementById('digViaEmail').checked) ? '1' : '0';
      var dvp = (document.getElementById('digViaPo') && document.getElementById('digViaPo').checked) ? '1' : '0';
      var cs = document.querySelectorAll('.em-sec-chk:checked'), sArr = new Array();
      for (var i = 0; i < cs.length; i++) sArr.push(cs.item(i).value);
      sendNodeCmd('save_em_dig|' + dm + '|' + dh + '|' + dmi + '|' + dw + '|' + sArr.join(',') + '|' + dve + '|' + dvp, function(){
        setTimeout(function(){ window.loadEmailModStatus(); if (btn) { btn.disabled = false; btn.innerText = 'Saved!'; setTimeout(function(){ if (btn) btn.innerText = orig; }, 1200); } }, 650);
      });
      return;
    }
    if (_oSv135) _oSv135(src, btn);
  };
  window.switchMainTab = function(t) {
    if (_oSw135) _oSw135(t);
    if (t === 'EMAIL') { if (window.buildAllNotifCards) window.buildAllNotifCards(); window.loadEmailModStatus(); if (window.loadPoNotifyStatus) window.loadPoNotifyStatus(); }
  };
  setTimeout(function(){ if (window.buildAllNotifCards) window.buildAllNotifCards(); if (window.loadEmailModStatus) window.loadEmailModStatus(); }, 180);
})();
(function(){
  var _oSv136 = window.saveEmailMod;
  window.saveEmailMod = function(src, btn) {
    if (src === 'dig') {
      var orig = btn ? btn.innerText : '';
      if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabEmail', true, btn);
      if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = 'Saving...'; }
      var dm = (document.getElementById('emDigestMode')||{}).value || 'off';
      var dh = (document.getElementById('emDigestHour')||{}).value || '8';
      var dmi = (document.getElementById('emDigestMin')||{}).value || '0';
      var dw = (document.getElementById('emDigestDow')||{}).value || '0';
      var dve = (document.getElementById('digViaEmail') && document.getElementById('digViaEmail').checked) ? '1' : '0';
      var dvp = (document.getElementById('digViaPo') && document.getElementById('digViaPo').checked) ? '1' : '0';
      var cs = document.querySelectorAll('.em-sec-chk:checked'), sArr = new Array();
      for (var i = 0; i < cs.length; i++) sArr.push(cs.item(i).value);
      fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; }).then(function(curJ) {
        var prevU = (curJ && curJ.updated) || '';
        sendNodeCmd('save_em_dig|' + dm + '|' + dh + '|' + dmi + '|' + dw + '|' + sArr.join(',') + '|' + dve + '|' + dvp, function() {
          var t = 0, tm = setInterval(function() {
            t++;
            fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
              if ((j && j.updated && j.updated !== prevU) || t >= 18) {
                clearInterval(tm);
                if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabEmail', false); document.querySelectorAll('#tabEmail button').forEach(function(x){ x.disabled = false; });
                window.loadEmailModStatus();
                if (btn) { btn.disabled = false; btn.innerText = 'Saved!'; setTimeout(function(){ if (btn) btn.innerText = orig; }, 1200); }
              }
            }).catch(function(){});
          }, 350);
        });
      });
      return;
    }
    if (_oSv136) _oSv136(src, btn);
  };
})();
(function(){
  var _oBld137 = window.buildAllNotifCards, _oLd137 = window.loadEmailModStatus;
  window.buildAllNotifCards = function() {
    if (_oBld137) _oBld137();
    var sv = null;
    try { sv = JSON.parse(localStorage.getItem('cc_last_dig_chan') || 'null'); } catch(e){}
    if (sv) {
      var de = document.getElementById('digViaEmail'), dp = document.getElementById('digViaPo');
      if (de && typeof sv.de === 'boolean') { de.checked = sv.de; de.syncUI(); }
      if (dp && typeof sv.dp === 'boolean') { dp.checked = sv.dp; dp.syncUI(); }
    }
  };
  window.loadEmailModStatus = function() {
    if (_oLd137) _oLd137();
    fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j) {
        if (!j || typeof j.dig_email !== 'boolean') return;
        try { localStorage.setItem('cc_last_dig_chan', JSON.stringify({de:j.dig_email, dp:j.dig_po})); } catch(e){}
      }).catch(function(){});
  };
})();
(function(){
  window.restoreCcSettingsBak = function(inp) {
    var f = inp && inp.files && inp.files[0]; if (!f) return;
    if (!/\.tar\.gz$|\.tgz$/i.test(f.name) || f.size < 60 || f.size > 131072) {
      inp.value = '';
      alert('Invalid file: Please select a valid ccMerlin settings backup (.tar.gz).');
      return;
    }
    var rd = new FileReader();
    rd.onload = function() {
      var u8 = new Uint8Array(rd.result);
      if (u8.length < 4 || u8[0] !== 0x1f || u8[1] !== 0x8b) {
        inp.value = '';
        alert('Invalid backup file: Not a valid GZIP (.tar.gz) archive.');
        return;
      }
      var ov = document.getElementById('ccRestoreModal');
      if (!ov) {
        ov = document.createElement('div');
        ov.id = 'ccRestoreModal';
        ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.78);'
          + 'z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
        ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;'
          + 'border-radius:12px;max-width:440px;width:100%;padding:20px 22px;'
          + 'box-shadow:0 12px 32px rgba(0,0,0,0.75);color:#e6edf3;text-align:center;">'
          + '<div id="ccRstMdlTitle" style="font-size:16px;font-weight:700;color:#fff;'
          + 'margin-bottom:6px;">Verifying &amp; Restoring Settings</div>'
          + '<div id="ccRstMdlTxt" style="font-size:13.5px;color:#cbd5e1;'
          + 'margin-bottom:14px;">Inspecting backup archive...</div>'
          + '<div id="ccRstMdlWarnBox" style="display:none;text-align:left;'
          + 'background:rgba(210,153,34,0.12);border:1px solid #d29922;border-radius:8px;'
          + 'padding:10px 12px;margin-bottom:14px;font-size:12.5px;color:#e3b341;'
          + 'line-height:1.45;"></div>'
          + '<div id="ccRstMdlBarWrap" style="height:8px;width:100%;'
          + 'background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;'
          + 'border:1px solid #30363d;">'
          + '<div id="ccRstMdlBar" style="height:100%;width:5%;'
          + 'background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.2s;"></div>'
          + '</div>'
          + '<div id="ccRstMdlSub" style="font-size:11.5px;color:#94a3b8;margin-top:10px;">'
          + 'Please wait &mdash; do not close or refresh this page.</div>'
          + '<div id="ccRstMdlBtns" style="display:none;gap:10px;justify-content:center;'
          + 'margin-top:14px;">'
          + '<button id="ccRstMdlProceed" type="button" class="cc-btn" '
          + 'style="padding:6px 16px;font-size:13px;border-color:#3fb950;color:#3fb950;">'
          + 'Proceed Anyway</button>'
          + '<button id="ccRstMdlCancel" type="button" class="cc-btn" '
          + 'style="padding:6px 16px;font-size:13px;">Cancel</button></div>'
          + '<button id="ccRstMdlClose" type="button" class="cc-btn" '
          + 'style="display:none;margin:14px auto 0;padding:6px 18px;font-size:13px;">'
          + 'Close</button></div>';
        document.body.appendChild(ov);
      }
      ov.style.display = 'flex';
      var mTit = document.getElementById('ccRstMdlTitle');
      var mTxt = document.getElementById('ccRstMdlTxt');
      var mWrn = document.getElementById('ccRstMdlWarnBox');
      var mBarW = document.getElementById('ccRstMdlBarWrap');
      var mBar = document.getElementById('ccRstMdlBar');
      var mSub = document.getElementById('ccRstMdlSub');
      var mBtns = document.getElementById('ccRstMdlBtns');
      var mProc = document.getElementById('ccRstMdlProceed');
      var mCanc = document.getElementById('ccRstMdlCancel');
      var mCls = document.getElementById('ccRstMdlClose');
      if (mTit) mTit.textContent = 'Verifying & Restoring Settings';
      if (mTxt) { mTxt.style.color = '#cbd5e1'; mTxt.textContent = 'Uploading & verifying backup archive...'; }
      if (mWrn) mWrn.style.setProperty('display', 'none', 'important');
      if (mBarW) mBarW.style.display = '';
      if (mBar) { mBar.style.width = '5%'; mBar.style.background = 'linear-gradient(90deg,#38bdf8,#3fb950)'; }
      if (mSub) mSub.style.display = '';
      if (mBtns) mBtns.style.setProperty('display', 'none', 'important');
      if (mCls) { mCls.style.setProperty('display', 'none', 'important'); mCls.onclick = function() { ov.style.display = 'none'; }; }
      function showErr(msg) {
        inp.value = '';
        if (mBarW) mBarW.style.display = '';
        if (mBar) { mBar.style.width = '100%'; mBar.style.background = '#da3633'; }
        if (mTxt) { mTxt.style.color = '#ff7b72'; mTxt.textContent = msg; }
        if (mSub) mSub.style.display = 'none';
        if (mBtns) mBtns.style.setProperty('display', 'none', 'important');
        if (mCls) mCls.style.setProperty('display', 'inline-block', 'important');
      }
      var hex = '';
      for (var i = 0; i < u8.length; i++) hex += ('0' + u8[i].toString(16)).slice(-2);
      var rid = 'b' + (Date.now() % 10000), chks = [];
      for (var j = 0; j < hex.length; j += 96) chks.push(hex.slice(j, j + 96));
      function applyStaged() {
        if (mTit) mTit.textContent = 'Restoring ccMerlin Settings';
        if (mWrn) mWrn.style.setProperty('display', 'none', 'important');
        if (mBtns) mBtns.style.setProperty('display', 'none', 'important');
        if (mBarW) mBarW.style.display = '';
        if (mSub) mSub.style.display = '';
        if (mTxt) { mTxt.style.color = '#cbd5e1'; mTxt.textContent = 'Applying settings & re-mounting modules...'; }
        if (mBar) mBar.style.width = '92%';
        pokeRouter('start_cc_h_cfgapply_' + rid);
        var tr2 = 0, tm2 = setInterval(function() {
          tr2++;
          fetch('/user/cc_script_io.json?t=' + Date.now(), {cache:'no-store'})
            .then(function(r){ return r.ok ? r.json() : null; })
            .then(function(res2) {
              if ((res2 && res2.req === rid && res2.stage !== 'checked') || tr2 >= 30) {
                clearInterval(tm2); inp.value = '';
                if (res2 && res2.ok) {
                  if (mBar) mBar.style.width = '100%';
                  if (mTxt) { mTxt.style.color = '#3fb950'; mTxt.textContent = res2.msg || 'Settings restored! Reloading...'; }
                  setTimeout(function(){ location.reload(); }, 1000);
                } else {
                  showErr((res2 && res2.msg) || 'Restore timed out.');
                }
              }
            }).catch(function(){});
        }, 450);
      }
      (function snd(idx) {
        if (idx < chks.length) {
          var pct = Math.min(80, Math.round(((idx + 1) / chks.length) * 78));
          if (mTxt) mTxt.textContent = 'Verifying backup (' + (idx + 1) + ' / ' + chks.length + ')...';
          if (mBar) mBar.style.width = pct + '%';
          pokeRouter('start_cc_h_chunk_' + rid + '_' + idx + '_' + chks[idx])
            .finally(function(){ setTimeout(function(){ snd(idx + 1); }, 12); });
        } else {
          if (mTxt) mTxt.textContent = 'Checking backup metadata & router dependencies...';
          if (mBar) mBar.style.width = '85%';
          setTimeout(function() {
            pokeRouter('start_cc_h_cfgchk_' + rid + '_' + chks.length);
            var tr = 0, tm = setInterval(function() {
              tr++;
              fetch('/user/cc_script_io.json?t=' + Date.now(), {cache:'no-store'})
                .then(function(r){ return r.ok ? r.json() : null; })
                .then(function(res) {
                  if ((res && res.req === rid) || tr >= 25) {
                    clearInterval(tm);
                    if (!res || !res.ok) { showErr((res && res.msg) || 'Backup validation failed.'); return; }
                    if (res.warn) {
                      var items = res.warn.split('|').filter(Boolean);
                      if (mTit) mTit.textContent = 'Backup Verified With Warnings';
                      if (mTxt) mTxt.textContent = 'The following items will be skipped if you proceed:';
                      if (mWrn) {
                        mWrn.innerHTML = items.map(function(w){
                          return '<div style="margin-bottom:4px;">&bull; ' + w.replace(/</g,'&lt;') + '</div>';
                        }).join('');
                        mWrn.style.setProperty('display', 'block', 'important');
                      }
                      if (mBarW) mBarW.style.display = 'none';
                      if (mSub) mSub.style.display = 'none';
                      if (mBtns) mBtns.style.setProperty('display', 'flex', 'important');
                      if (mProc) mProc.onclick = function() { applyStaged(); };
                      if (mCanc) mCanc.onclick = function() {
                        inp.value = ''; ov.style.display = 'none';
                        pokeRouter('start_cc_h_cfgcancel_' + rid);
                      };
                      return;
                    }
                    applyStaged();
                  }
                }).catch(function(){});
            }, 450);
          }, 220);
        }
      })(0);
    };
    rd.readAsArrayBuffer(f);
  };
})();
(function(){
  function syncAllNotifTestBtns() {
    var bS1 = null;
    document.querySelectorAll('#ccUnifiedNotifCard button').forEach(function(b){
      if ((b.textContent||'').indexOf('Save Summary Settings') !== -1) bS1 = b;
    });
    if (bS1 && bS1.parentNode && !document.getElementById('btnTestEmSum')) {
      var row = document.createElement('div');
      row.style.cssText = 'display:flex;flex-wrap:wrap;gap:8px;align-items:center;';
      bS1.parentNode.insertBefore(row, bS1);
      row.appendChild(bS1);
      var bTe = document.createElement('button'); bTe.type = 'button'; bTe.id = 'btnTestEmSum'; bTe.className = 'cc-btn';
      bTe.style.cssText = 'padding:6px 13px;font-size:12.5px;border-color:#2dd4bf;color:#5eead4;';
      bTe.textContent = 'Test Email Summary'; bTe.onclick = function(){ window.testEmailMod(bTe); };
      var bTp = document.createElement('button'); bTp.type = 'button'; bTp.id = 'btnTestPoSum'; bTp.className = 'cc-btn';
      bTp.style.cssText = 'padding:6px 13px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;';
      bTp.textContent = 'Test Pushover Summary'; bTp.onclick = function(){ window.testPoSumMod(bTp); };
      row.appendChild(bTe); row.appendChild(bTp);
    }
    var pane = document.getElementById('tabEmail');
    if (pane && pane.dataset.busy === '1') return;
    var t0 = document.getElementById('btnEmTest'), t1 = document.getElementById('btnTestEmSum'), t2 = document.getElementById('btnTestPoSum');
    if (!t0 && !t1 && !t2) return;
    Promise.all([
      fetch('/user/cc_email.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;}),
      fetch('/user/cc_notify.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){return r.ok?r.json():null;}).catch(function(){return null;})
    ]).then(function(res){
      if (pane && pane.dataset.busy === '1') return;
      var em = res[0], po = res[1];
      var emOk = !!(em && em.amtm_ready);
      var poOk = !!(po && po.mod_po && po.po_ready);
      window._lastEmReady = emOk;
      if (t0) { t0.disabled = !emOk; t0.title = emOk ? '' : 'Configure amtm Mail (amtm -> em) first'; }
      if (t1) { t1.disabled = !emOk; t1.title = emOk ? '' : 'Configure amtm Mail (amtm -> em) first'; }
      if (t2) { t2.disabled = !poOk; t2.title = poOk ? '' : 'Enable Pushover & configure Admin User Key + App Token first'; }
    });
  }
  function lockNotifScope(busy, activeBtn) {
    var pane = document.getElementById('tabEmail');
    if (!pane) return;
    pane.dataset.busy = busy ? '1' : '';
    pane.querySelectorAll('button, select, input').forEach(function(el){
      if (el.classList.contains('cc-nav-tab')) return;
      el.disabled = !!busy;
      el.style.pointerEvents = busy ? 'none' : '';
    });
    if (!busy) syncAllNotifTestBtns();
  }
  window.testPoSumMod = function(btn) {
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.innerText = 'Sending...'; }
    lockNotifScope(true, btn);
    sendNodeCmd('test_po_sum', function() {
      setTimeout(function(){
        if (btn) btn.innerText = 'Sent!';
        lockNotifScope(false);
        setTimeout(function(){ if (btn) btn.innerText = 'Test Pushover Summary'; }, 2000);
      }, 1500);
    });
  };
  window.testEmailMod = function(btn) {
    var orig = btn ? btn.innerText : 'Send Test Email';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.innerText = 'Sending...'; }
    lockNotifScope(true, btn);
    sendNodeCmd('test_email_mod', function() {
      setTimeout(function(){
        if (btn) btn.innerText = 'Sent!';
        lockNotifScope(false);
        window.loadEmailModStatus();
        setTimeout(function(){ if (btn) btn.innerText = orig; }, 2000);
      }, 2800);
    });
  };
  var _oSw155 = window.switchMainTab, _oLd155 = window.loadEmailModStatus;
  window.switchMainTab = function(t) { if (_oSw155) _oSw155(t); if (t === 'EMAIL') syncAllNotifTestBtns(); };
  window.loadEmailModStatus = function() { if (_oLd155) _oLd155(); syncAllNotifTestBtns(); };
  setTimeout(syncAllNotifTestBtns, 200);
  setTimeout(syncAllNotifTestBtns, 800);
})();
