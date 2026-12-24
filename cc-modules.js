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
    bar.style.cssText = 'margin:12px 0;padding:12px 14px;border-radius:9px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;border-top:3px solid #38bdf8;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;';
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
        var pCol = pOn ? '#38bdf8' : '#e3b341', pBg = pOn ? 'rgba(56,189,248,0.14)' : 'rgba(210,153,34,0.16)';
        pSt = el('span', {style:'margin-left:6px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:700;background:' + pBg + ';color:' + pCol + ';border:1px solid ' + pCol + ';'}, pOn ? 'Portal: Enabled' : 'Portal: Disabled');
      }
      var pSt = null;
      if (idx > 0 && p.puser) {
        var pOn = (p.pen !== false);
        var pCol = pOn ? '#38bdf8' : '#e3b341', pBg = pOn ? 'rgba(56,189,248,0.14)' : 'rgba(210,153,34,0.16)';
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
    var bImp = el('button', {type:'button', id:'btnPoImportCm', className:'cc-btn', style:'display:none;padding:6px 12px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;'});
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
          + 'Admin Lock: WebUI &amp; SSH Access Control</strong>',
        locPill('Adds Top Tab: Admin Lock'),
        '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">'
          + 'Protects Router &amp; Managed Node(s) Admin WebUI and SSH ports across local networks (regular and VLAN) via a Trusted Admin MAC Whitelist and across VPN tunnels via a per-client Blacklist.</div></div>',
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

      var cNet = mkCat('net', '#38bdf8', 'Network, VPN & Time Services',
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
        + jmpBtn('jmpModPo', 'EMAIL', 'Open Tab')
        + '<button type="button" id="btnModPushoverTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;pushover&quot;,this)">Pushover: Loading...</button>'
        + '</div></div>';
      pane.appendChild(cAlrt.wrap);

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
          style:'display:none;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);'});
        v6Card.innerHTML = '<div data-cc-sec="net_v6" data-mb="8px" onclick="toggleCcSec(\x27net_v6\x27,event)" style="cursor:pointer;user-select:none;display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:8px;">'
          + '<strong style="color:#ffffff;font-size:14.5px;">IPv6 DNS Sync (dnsmasq &amp; Unbound)</strong>'
          + '<span class="cc-sec-hint" style="font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;">&#9660; Collapse</span></div>'
          + '<div id="v6DnsMetaBox" style="font-size:13.5px;color:var(--cc-subtext);background:rgba(0,0,0,0.24);border:1px solid #30363d;border-radius:7px;padding:10px 12px;line-height:1.6;">Loading IPv6 DNS sync health...</div>'
          + '<div style="margin-top:10px;padding:10px 12px;border-radius:8px;background:rgba(56,189,248,0.07);border:1px solid rgba(56,189,248,0.26);font-size:13px;color:var(--cc-subtext);line-height:1.55;">'
          + 'Unbound does not automatically track Asuswrt-Merlin WAN IPv6 toggles on its own, leaving stale AAAA or recursion settings when IPv6 changes. When enabled, <code>ccMerlin</code> reacts immediately to <code>ipv6_service</code>, <code>wan</code>, <code>dnsmasq</code>, and <code>unbound</code> events:'
          + '<ul style="margin:5px 0 0 18px;padding:0;">'
          + '<li><b style="color:var(--cc-text);">WAN IPv6 Disabled:</b> Enforces <code>filter-AAAA</code> &amp; <code>local=/ip6.arpa/</code> in native <code>dnsmasq</code> via <code>dnsmasq.postconf</code> and sets <code>do-ip6: no</code> + <code>private-address: ::/0</code> in Unbound to prevent AAAA timeouts and IPv6 leaks.</li>'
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
    pHdr.appendChild(el('strong',{style:'font-size:13px;color:#79c0ff;'},'Self-Service Portal Login'));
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
    pHdr.appendChild(el('strong',{style:'font-size:13px;color:#79c0ff;'},'Self-Service Portal Login'));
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
      ptl.style.cssText='margin:10px 0 6px 16px;padding:11px 13px;border-radius:8px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;border-left:3px solid #38bdf8;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;';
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
    var c=el('div',{id:'netPortalCard',style:'display:none;background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;margin-bottom:12px;box-shadow:0 4px 12px rgba(0,0,0,0.25);'});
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
    
    
    var bPr=el('button',{type:'button',className:'cc-btn',style:'padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;'},'Manage Profiles &rarr;');
    bPr.onclick=function(){if(typeof switchMainTab==='function')switchMainTab('EMAIL');};
    ctrls.appendChild(pIn);ctrls.appendChild(bPt);ctrls.appendChild(bWd);ctrls.appendChild(bPs);ctrls.appendChild(bPr);c.appendChild(ctrls);
    var optRow=el('div',{style:'display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:8px;font-size:12.5px;color:#cbd5e1;'});
    var gwLb=el('label',{style:'display:inline-flex;align-items:center;gap:6px;cursor:pointer;'}),gwCb=el('input',{type:'checkbox',id:'chkNetPtlGwifi',style:'accent-color:#38bdf8;color-scheme:dark;width:14px;height:14px;margin:0;'});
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
      var lb=document.createElement('label');lb.style.cssText='display:inline-flex;align-items:center;gap:5px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.10);border:1px solid #38bdf8;color:#f0f6fc;cursor:pointer;';
      var cb=document.createElement('input');cb.type='checkbox';cb.value=g.id;cb.checked=picked.indexOf(g.id)!==-1;cb.style.cssText='accent-color:#38bdf8;color-scheme:dark;margin:0;';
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
      if(tr)tr.style.background=on?'#38bdf8':'#484f58';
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
      u.searchParams.delete('tab');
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
      var ch = el('span', {style:'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:12px;background:rgba(56,189,248,0.14);border:1px solid #38bdf8;color:#f0f6fc;'});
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
      r.onmouseenter = function(){ r.style.background = 'rgba(56,189,248,0.14)'; }; r.onmouseleave = function(){ r.style.background = ''; };
      r.appendChild(el('span', {style:'color:#f0f6fc;font-weight:600;'}, '+ ' + escHtml(d.name || dm)));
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
      tHdr.appendChild(el('strong', {style:'font-size:13px;color:#79c0ff;'}, 'Time Scheduling Portal Visibility'));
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
      var lb = el('label', {style:'display:inline-flex;align-items:center;gap:6px;padding:3px 10px;border-radius:7px;background:rgba(56,189,248,0.08);border:1px solid ' + (act?'#38bdf8':'#3b434b') + ';font-size:12px;color:' + (act?'#79c0ff':'#94a3b8') + ';font-weight:600;white-space:nowrap;'});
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
      tHdr.appendChild(el('strong', {style:'font-size:13px;color:#79c0ff;'}, 'Time Scheduling Portal Visibility'));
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
    teal: {lbl:'Carbon Teal', t:{'--cc-card':'#172328','--cc-header':'#10191d','--cc-input':'#10191d','--cc-console':'#0c1417','--cc-accent':'#38bdf8','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#38bdf8','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'}},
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
    teal: {lbl:'Carbon Teal', t:{'--cc-card':'#172328','--cc-header':'#10191d','--cc-input':'#10191d','--cc-console':'#0c1417','--cc-accent':'#38bdf8','--cc-active':'#0f766e','--cc-btn':'#203138','--cc-band':'#1a282e','--cc-pri':'#38bdf8','--cc-et8':'#60a5fa','--cc-reg':'#34d399','--cc-iot':'#fbbf24','--cc-ok':'#34d399','--cc-attn':'#fbbf24','--cc-warn':'#f87171','--cc-refresh':'#059669','--cc-text':'#ecfeff','--cc-subtext':'#94b8c2'}},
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
        ab.textContent = '+ ' + escHtml(d.name || dm);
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
              a.download = 'ccMerlin-settings-backup-' + ccExportStamp() + '.tar.gz'; document.body.appendChild(a); a.click(); setTimeout(function(){ document.body.removeChild(a); }, 1000);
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

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;overflow:hidden;margin-bottom:12px;');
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

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;overflow:hidden;margin-bottom:12px;');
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

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;overflow:hidden;margin-bottom:12px;');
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

    var emCard = mkEl('div', 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;overflow:hidden;margin-bottom:12px;');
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
                  setTimeout(function(){ location.reload(); }, 2000);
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
      bTe.style.cssText = 'padding:6px 13px;font-size:12.5px;border-color:#38bdf8;color:#79c0ff;';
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
(function(){
  window._alEnabledState = false; window._alWlEn = false; window._alVpnEn = false;
  window._alMacCatalog = []; window._alVpnClients = []; window._alVpnDenyMap = {}; window._alClientMac = '';
  function alCurMac() {
    var ip = (typeof login_ip_str !== 'undefined' && login_ip_str) ? login_ip_str : '';
    if (!ip && window.httpApi && typeof httpApi.nvramGet === 'function') {
      try { ip = httpApi.nvramGet(['login_ip_str']).login_ip_str || ''; } catch(e){}
    }
    var c = window._alMacCatalog || [];
    if (ip) {
      for (var i = 0; i < c.length; i++) if (c[i].ip === ip && c[i].mac) return c[i].mac.toUpperCase();
    }
    return window._alClientMac || '';
  }
  function mkAlSlide(id, on, onChg) {
    var lb = document.createElement('label');
    lb.style.cssText = 'display:inline-flex;align-items:center;gap:8px;cursor:pointer;font-size:12.5px;font-weight:700;color:#f0f6fc;user-select:none;';
    var cb = document.createElement('input'); cb.type = 'checkbox'; cb.id = id; cb.checked = !!on; cb.style.display = 'none';
    var tr = document.createElement('span');
    tr.style.cssText = 'position:relative;display:inline-block;width:38px;height:20px;border-radius:999px;background:' + (on ? '#488fad' : '#484f58') + ';transition:background .2s;';
    var kn = document.createElement('span');
    kn.style.cssText = 'position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .2s;transform:' + (on ? 'translateX(18px)' : 'translateX(0px)') + ';';
    tr.appendChild(kn); lb.appendChild(cb); lb.appendChild(tr);
    var st = document.createElement('span'); st.textContent = on ? 'Enabled' : 'Disabled'; st.style.color = on ? '#79c0ff' : '#94a3b8';
    lb.appendChild(st);
    cb.syncUI = function(v) {
      cb.checked = !!v; tr.style.background = cb.checked ? '#488fad' : '#484f58';
      kn.style.transform = cb.checked ? 'translateX(18px)' : 'translateX(0px)';
      st.textContent = cb.checked ? 'Enabled' : 'Disabled'; st.style.color = cb.checked ? '#79c0ff' : '#94a3b8';
    };
    lb.onclick = function(e) { e.preventDefault(); onChg(!cb.checked); };
    return {lb:lb, cb:cb};
  }
  function showAlConfirm(title, body, okTxt, okCol, onOk) { if (typeof window.ccShowStyledConfirm === "function") { window.ccShowStyledConfirm({title:title,borderColor:"#38bdf8",body:body,buttons:[{text:okTxt,color:okCol,onClick:onOk}]}); return; }
    var ov = document.getElementById('ccAlConfirmModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccAlConfirmModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.75);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      document.body.appendChild(ov);
    }
    ov.innerHTML = ''; ov.style.display = 'flex';
    var box = document.createElement('div');
    box.style.cssText = 'background:#1c2430;border:1px solid #38bdf8;border-radius:10px;max-width:450px;width:100%;padding:18px 20px;color:#e6edf3;';
    var h = document.createElement('div'); h.style.cssText = 'font-size:16px;font-weight:700;color:#fff;margin-bottom:8px;'; h.textContent = title;
    var p = document.createElement('div'); p.style.cssText = 'font-size:13.5px;color:#cbd5e1;line-height:1.5;margin-bottom:16px;'; p.textContent = body;
    var row = document.createElement('div'); row.style.cssText = 'display:flex;justify-content:flex-end;gap:10px;';
    var bNo = document.createElement('button'); bNo.type = 'button'; bNo.className = 'cc-btn'; bNo.textContent = 'Cancel';
    bNo.onclick = function() { ov.style.display = 'none'; };
    var bYes = document.createElement('button'); bYes.type = 'button'; bYes.className = 'cc-btn';
    bYes.style.cssText = 'padding:6px 15px;font-weight:700;border-color:' + okCol + ';color:' + okCol + ';';
    bYes.textContent = okTxt;
    bYes.onclick = function() { ov.style.display = 'none'; onOk(); };
    row.appendChild(bNo); row.appendChild(bYes); box.appendChild(h); box.appendChild(p); box.appendChild(row); ov.appendChild(box);
  }
  window.alAddCurrentDevice = function(btn) {
    var cm = alCurMac();
    if (!cm) { alert('Could not auto-detect your device MAC (connected via VPN?). Select your device from the dropdown or paste its MAC below.'); return; }
    window._alClientMac = cm; window.alToggleAllowMac(cm, true);
    if (btn) { var o = btn.textContent; btn.textContent = 'Added (' + cm + ')'; setTimeout(function(){ btn.textContent = o; }, 1600); }
  };
  window.alToggleAllowMac = function(mac, on) {
    var mi = document.getElementById('alAllowMacsIn'); if (!mi) return;
    var map = {};
    String(mi.value || '').toUpperCase().split(',').forEach(function(m) { var k = m.trim(); if (/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(k)) map[k] = true; });
    if (on) map[mac] = true; else delete map[mac];
    mi.value = Object.keys(map).join(','); window.alSyncAllowPills();
  };
  window.alSyncAllowPills = function() {
    var mi = document.getElementById('alAllowMacsIn'), pb = document.getElementById('alAllowPillsBox'), lbl = document.getElementById('alAllowDdLbl');
    if (!mi) return;
    var sel = {};
    String(mi.value || '').toUpperCase().split(',').forEach(function(m) { var k = m.trim(); if (/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(k)) sel[k] = true; });
    var keys = Object.keys(sel), nM = {};
    (window._alMacCatalog || []).forEach(function(d) { nM[d.mac] = d.name; });
    if (lbl) lbl.textContent = keys.length ? (keys.length + ' Trusted Admin Device(s) whitelisted...') : 'Search & Pick Online / Offline Trusted Admin Devices...';
    if (pb) {
      pb.innerHTML = '';
      keys.forEach(function(m) {
        var sp = document.createElement('span');
        sp.style.cssText = 'display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:11.5px;background:rgba(56,189,248,0.14);border:1px solid #38bdf8;color:#f0f6fc;';
        var tag = (window._alClientMac === m) ? ' (This Device)' : '';
        sp.innerHTML = '<strong>' + escHtml(nM[m] || 'Trusted Device') + tag + '</strong> <code style="color:#79c0ff;">' + m + '</code>';
        var xb = document.createElement('span'); xb.style.cssText = 'cursor:pointer;color:#ff7b72;font-weight:700;'; xb.textContent = 'X';
        xb.onclick = function() { window.alToggleAllowMac(m, false); };
        sp.appendChild(xb); pb.appendChild(sp);
      });
    }
    document.querySelectorAll('.al-allow-dd-cb').forEach(function(cb) { cb.checked = !!sel[cb.value]; });
  };
  window.alRenderAllowMenu = function() {
    var lst = document.getElementById('alAllowDdList'), sb = document.getElementById('alAllowDdSearch'), mi = document.getElementById('alAllowMacsIn');
    if (!lst) return;
    var q = ((sb && sb.value) || '').toLowerCase().trim(), sel = {};
    String((mi && mi.value) || '').toUpperCase().split(',').forEach(function(m) { if (m.trim()) sel[m.trim()] = true; });
    var items = (window._alMacCatalog || []).filter(function(d) { return !q || (d.name + ' ' + d.mac + ' ' + d.ip + ' ' + d.st).toLowerCase().indexOf(q) !== -1; });
    lst.innerHTML = '';
    if (!items.length) { lst.textContent = 'No matching devices'; return; }
    items.forEach(function(d) {
      var row = document.createElement('label'); row.style.cssText = 'display:flex;align-items:center;gap:9px;padding:7px 11px;cursor:pointer;';
      var cb = document.createElement('input'); cb.type = 'checkbox'; cb.className = 'al-allow-dd-cb'; cb.value = d.mac; cb.checked = !!sel[d.mac];
      cb.onchange = function() { window.alToggleAllowMac(d.mac, this.checked); };
      var txt = document.createElement('span'); txt.style.cssText = 'font-size:12.5px;color:#f0f6fc;';
      txt.textContent = d.name + ' (' + d.st + ') - ' + d.mac + (d.ip ? ' - ' + d.ip : '');
      row.appendChild(cb); row.appendChild(txt); lst.appendChild(row);
    });
  };
  window.alToggleAllowMenu = function() {
    var m = document.getElementById('alAllowDdMenu'); if (!m) return;
    m.style.display = (m.style.display === 'block') ? 'none' : 'block';
    if (m.style.display === 'block') window.alRenderAllowMenu();
  };
  window.alLoadMacCatalog = function() {
    Promise.all([
      fetch('/user/command_center_data.json?t=' + Date.now()).then(function(r){ return r.json(); }).catch(function(){ return {}; }),
      fetch('/user/cc_historic_devices.json?t=' + Date.now()).then(function(r){ return r.json(); }).catch(function(){ return {}; })
    ]).then(function(res) {
      var seen = {}, out = [];
      ((res[0] && res[0].clients) || []).forEach(function(c) {
        var m = String(c.mac || '').toUpperCase();
        if (m && !seen[m]) { seen[m] = true; out.push({mac:m, name:c.name || m, ip:c.ip || '', st:'Online'}); }
      });
      ((res[1] && res[1].known) || []).forEach(function(k) {
        var m = String(k.mac || '').toUpperCase();
        if (m && !seen[m] && !k.hidden && !k.auto_hide) { seen[m] = true; out.push({mac:m, name:k.name || m, ip:k.ip || '', st:(k.status === 'CONNECTED' ? 'Online' : 'Offline')}); }
      });
      out.sort(function(a,b){ return (a.st === b.st) ? a.name.localeCompare(b.name) : (a.st === 'Online' ? -1 : 1); });
      window._alMacCatalog = out; var det = alCurMac(); if (det) window._alClientMac = det;
      var inp = document.getElementById('alAllowMacsIn');
      if (inp && !inp.value.trim() && window._alClientMac) window.alToggleAllowMac(window._alClientMac, true);
      window.alRenderAllowMenu(); window.alSyncAllowPills();
    });
  };
  window.alRenderVpnList = function() {
    var vb = document.getElementById('alVpnClientsBox'), q = ((document.getElementById('alVpnSearchIn')||{}).value || '').toLowerCase().trim();
    if (!vb) return;
    var list = window._alVpnClients.filter(function(vc) { return !q || (vc.name + ' ' + vc.ip + ' ' + vc.srv + ' ' + vc.type).toLowerCase().indexOf(q) !== -1; });
    vb.innerHTML = '';
    if (!list.length) { vb.textContent = window._alVpnClients.length ? 'No matching VPN clients.' : 'No active WireGuard, OpenVPN, or Instant Guard/IPsec peers detected.'; return; }
    list.forEach(function(vc) {
      var row = document.createElement('div');
      row.style.cssText = 'display:flex;justify-content:space-between;align-items:center;padding:7px 11px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid #3b434b;';
      var inf = document.createElement('span'); inf.style.cssText = 'font-size:13px;color:#f0f6fc;';
      inf.textContent = vc.name + (vc.type === 'nostatic' ? '' : (' (' + vc.ip + ')')) + ' - ' + vc.srv + ' [' + vc.type + ']';
      row.appendChild(inf);
      if (vc.type === 'nostatic') {
        var note = document.createElement('span'); note.style.cssText = 'font-size:11.5px;color:#e3b341;';
        note.textContent = 'Assign static IP in VPN settings to restrict';
        row.appendChild(note);
      } else {
        var lb = document.createElement('label'); lb.style.cssText = 'display:inline-flex;align-items:center;gap:6px;font-size:12px;font-weight:700;color:#ff7b72;cursor:pointer;';
        var cb = document.createElement('input'); cb.type = 'checkbox'; cb.checked = !!window._alVpnDenyMap[vc.ip];
        cb.onchange = function() { if (this.checked) window._alVpnDenyMap[vc.ip] = true; else delete window._alVpnDenyMap[vc.ip]; };
        lb.appendChild(cb); lb.appendChild(document.createTextNode('Restrict Access')); row.appendChild(lb);
      }
      vb.appendChild(row);
    });
  };
  function buildCleanAdminLockCard() {
    var pane = document.getElementById('tabAdminLock');
    if (!pane || document.getElementById('alCfgInner')) return;
    var iS = 'width:100%;box-sizing:border-box;background:#2d333b;color:#f0f6fc;border:1px solid #484f58;border-radius:6px;padding:6px 10px;font-size:13px;';
    var card = document.createElement('div');
    card.style.cssText = 'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #38bdf8;border-radius:10px;padding:14px 16px;';
    var top = document.createElement('div'); top.style.cssText = 'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:8px;';
    var ttl = document.createElement('strong'); ttl.style.cssText = 'color:#fff;font-size:15.5px;';
    ttl.textContent = 'Admin Lock: WebUI & SSH Access Control (Trusted Whitelist + VPN Blacklist)';
    var sBtn = document.createElement('button'); sBtn.type = 'button'; sBtn.id = 'btnSaveAdminLock'; sBtn.className = 'cc-btn refresh';
    sBtn.textContent = 'Save Lockdown Rules'; sBtn.onclick = function() { window.saveAdminLockSettings(null, sBtn); };
    top.appendChild(ttl); top.appendChild(sBtn); card.appendChild(top);
    var desc = document.createElement('div'); desc.style.cssText = 'font-size:13px;color:var(--cc-subtext);margin-bottom:10px;line-height:1.5;';
    desc.innerHTML = 'Enabling protects the Router &amp; Managed Node(s) <strong>Admin WebUI</strong> and <strong>SSH</strong> ports across local networks (regular and VLAN) and VPN tunnels from unauthorized access.<br><strong style="color:#e3b341;">Important:</strong> Turn <strong>OFF</strong> <em>Private Wi-Fi Address / Randomized MAC</em> (or custom MAC spoofing in adapter settings) for your <strong>wireless or wired connection(s)</strong> on trusted devices so their MAC address stays permanent and does not lose access.';
    card.appendChild(desc);
    var meta = document.createElement('div'); meta.id = 'alMetaSummary';
    meta.style.cssText = 'margin-bottom:12px;padding:8px 10px;border-radius:6px;background:rgba(0,0,0,0.28);font-size:12.5px;color:#c9d1d9;';
    card.appendChild(meta);
    var inner = document.createElement('div'); inner.id = 'alCfgInner';
    var sec1 = document.createElement('div'); sec1.style.cssText = 'padding:11px 13px;border-radius:8px;background:rgba(56,189,248,0.04);border:1px solid #3b434b;margin-bottom:12px;';
    var h1 = document.createElement('div'); h1.style.cssText = 'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:8px;';
    var l1 = document.createElement('strong'); l1.style.cssText = 'color:#ffffff;font-size:14.5px;'; l1.textContent = '1. Trusted Admin Devices Whitelist (Local & VLANs)';
    var r1 = document.createElement('div'); r1.style.cssText = 'display:flex;align-items:center;gap:10px;';
    var bCur = document.createElement('button'); bCur.type = 'button'; bCur.className = 'cc-btn'; bCur.textContent = '+ Add This Device';
    bCur.onclick = function() { window.alAddCurrentDevice(bCur); };
    var sl1 = mkAlSlide('chkAlWlEn', false, function(nextVal) {
      if (nextVal) {
        showAlConfirm('Enable Trusted Admin Whitelist?', 'WARNING: Make sure your current device MAC is added below and Private/Randomized MAC is turned OFF for your home Wi-Fi SSID, otherwise you could lock yourself out of local Admin WebUI & SSH!', 'Enable Whitelist', '#3fb950', function() {
          window._alWlEn = true; sl1.cb.syncUI(true); window.saveAdminLockSettings(null, null);
        });
      } else {
        showAlConfirm('Disable Trusted Admin Whitelist?', 'Disabling the whitelist allows any device on your local LAN, Wi-Fi, or VLANs to reach Admin WebUI & SSH login pages.', 'Disable Whitelist', '#ff7b72', function() {
          window._alWlEn = false; sl1.cb.syncUI(false); window.saveAdminLockSettings(null, null);
        });
      }
    });
    window._alWlSlide = sl1.cb; r1.appendChild(bCur); r1.appendChild(sl1.lb); h1.appendChild(l1); h1.appendChild(r1); sec1.appendChild(h1);
    var ddWrap = document.createElement('div'); ddWrap.id = 'alAllowDdWrap'; ddWrap.style.cssText = 'position:relative;margin-bottom:7px;';
    var ddBtn = document.createElement('button'); ddBtn.type = 'button'; ddBtn.style.cssText = iS + 'text-align:left;cursor:pointer;';
    var ddLbl = document.createElement('span'); ddLbl.id = 'alAllowDdLbl'; ddLbl.textContent = 'Search & Pick Online / Offline Trusted Admin Devices...';
    ddBtn.appendChild(ddLbl); ddBtn.onclick = function() { window.alToggleAllowMenu(); };
    var ddMenu = document.createElement('div'); ddMenu.id = 'alAllowDdMenu';
    ddMenu.style.cssText = 'display:none;position:absolute;top:100%;left:0;right:0;max-height:240px;background:#1c2128;border:1px solid #484f58;border-radius:8px;z-index:99;overflow:auto;padding:6px;';
    var ddSrch = document.createElement('input'); ddSrch.type = 'text'; ddSrch.id = 'alAllowDdSearch'; ddSrch.placeholder = 'Search devices...'; ddSrch.style.cssText = iS + 'margin-bottom:6px;';
    ddSrch.oninput = function() { window.alRenderAllowMenu(); };
    var ddList = document.createElement('div'); ddList.id = 'alAllowDdList';
    ddMenu.appendChild(ddSrch); ddMenu.appendChild(ddList); ddWrap.appendChild(ddBtn); ddWrap.appendChild(ddMenu); sec1.appendChild(ddWrap);
    var pills = document.createElement('div'); pills.id = 'alAllowPillsBox'; pills.style.cssText = 'display:flex;flex-wrap:wrap;gap:6px;margin-bottom:7px;';
    sec1.appendChild(pills);
    var macIn = document.createElement('input'); macIn.type = 'text'; macIn.id = 'alAllowMacsIn'; macIn.placeholder = 'Trusted Admin MACs (AA:BB:CC:DD:EE:FF,...)'; macIn.style.cssText = iS;
    macIn.oninput = function() { window.alSyncAllowPills(); };
    sec1.appendChild(macIn); inner.appendChild(sec1);
    var sec2 = document.createElement('div'); sec2.style.cssText = 'padding:11px 13px;border-radius:8px;background:rgba(56,189,248,0.04);border:1px solid #3b434b;';
    var h2 = document.createElement('div'); h2.style.cssText = 'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:8px;';
    var l2 = document.createElement('strong'); l2.style.cssText = 'color:#ffffff;font-size:14.5px;'; l2.textContent = '2. VPN Tunnel Admin / SSH Restrictions (Blacklist)';
    var r2 = document.createElement('div'); r2.style.cssText = 'display:flex;align-items:center;gap:10px;';
    var vSrch = document.createElement('input'); vSrch.type = 'text'; vSrch.id = 'alVpnSearchIn'; vSrch.placeholder = 'Search VPN devices...'; vSrch.style.cssText = iS + 'max-width:190px;';
    vSrch.oninput = function() { window.alRenderVpnList(); };
    var sl2 = mkAlSlide('chkAlVpnEn', false, function(nextVal) {
      if (nextVal) {
        showAlConfirm('Enable VPN Tunnel Restrictions?', 'VPN clients checked with "Restrict Access" below will be blocked from Admin WebUI & SSH. Leave your Admin VPN unchecked for fallback access.', 'Enable VPN Restrictions', '#3fb950', function() {
          window._alVpnEn = true; sl2.cb.syncUI(true); window.saveAdminLockSettings(null, null);
        });
      } else {
        showAlConfirm('Disable VPN Tunnel Restrictions?', 'Disabling VPN restrictions removes Admin WebUI & SSH blocks for all VPN clients.', 'Disable VPN Restrictions', '#ff7b72', function() {
          window._alVpnEn = false; sl2.cb.syncUI(false); window.saveAdminLockSettings(null, null);
        });
      }
    });
    window._alVpnSlide = sl2.cb; r2.appendChild(vSrch); r2.appendChild(sl2.lb); h2.appendChild(l2); h2.appendChild(r2); sec2.appendChild(h2);
    var vBox = document.createElement('div'); vBox.id = 'alVpnClientsBox'; vBox.style.cssText = 'display:flex;flex-direction:column;gap:6px;margin-bottom:8px;';
    sec2.appendChild(vBox);
    var vExt = document.createElement('input'); vExt.type = 'text'; vExt.id = 'alVpnExtraIn'; vExt.placeholder = 'Optional extra VPN IPs to restrict (e.g. 10.6.0.4)'; vExt.style.cssText = iS;
    sec2.appendChild(vExt); inner.appendChild(sec2);
    card.appendChild(inner); pane.appendChild(card);
  }
  window.toggleAdminLockQuick = function() { window.saveAdminLockSettings(window._alEnabledState ? '0' : '1'); };
  window.loadAdminLockStatus = function() {
    buildCleanAdminLockCard();
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.json(); }).then(function(j) {
      if (!j) return;
      window._alEnabledState = !!j.enabled; window._alWlEn = (j.wl_en !== false); window._alVpnEn = (j.vpn_en !== false); window._lastAlUpd = j.updated || '';
      if (window._alWlSlide) window._alWlSlide.syncUI(window._alWlEn);
      if (window._alVpnSlide) window._alVpnSlide.syncUI(window._alVpnEn);
      var tBtn = document.getElementById('btnSetAdminLockMod');
      if (tBtn) { tBtn.innerText = 'Admin Lock: ' + (j.enabled ? 'Enabled' : 'Disabled'); tBtn.style.borderColor = j.enabled ? '#3fb950' : '#f85149'; tBtn.style.color = j.enabled ? '#3fb950' : '#ff7b72'; }
      if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
      var bd = document.getElementById('alCfgInner'), sb = document.getElementById('btnSaveAdminLock');
      if (bd) { bd.style.opacity = j.enabled ? '1' : '0.45'; bd.style.pointerEvents = j.enabled ? 'auto' : 'none'; }
      if (sb) { sb.disabled = !j.enabled; sb.style.opacity = j.enabled ? '1' : '0.45'; }
      var ai = document.getElementById('alAllowMacsIn'); if (ai && j.allow_macs) ai.value = j.allow_macs;
      window.alLoadMacCatalog();
      window._alVpnClients = j.vpn_clients || []; window._alVpnDenyMap = {};
      var knownV = {}; window._alVpnClients.forEach(function(vc) { knownV[vc.ip] = true; });
      String(j.vpn_deny || '').split(',').forEach(function(x) { if (x.trim()) window._alVpnDenyMap[x.trim()] = true; });
      window.alRenderVpnList();
      var vi = document.getElementById('alVpnExtraIn'); if (vi) vi.value = String(j.vpn_deny || '').split(',').filter(function(x) { return x.trim() && !knownV[x.trim()]; }).join(',');
      var mt = document.getElementById('alMetaSummary');
      window._lastAlJson = j; if (typeof window.formatAlMetaBox === "function") window.formatAlMetaBox(j);
    }).catch(function(){});
  };
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0');
    var want = (en === '1');
    var aMacs = ((document.getElementById('alAllowMacsIn')||{}).value || '').replace(/[^0-9A-Fa-f:,]/g, '');
    if (want && window._alWlEn && !aMacs) {
      window.alAddCurrentDevice();
      aMacs = ((document.getElementById('alAllowMacsIn')||{}).value || '').replace(/[^0-9A-Fa-f:,]/g, '');
      if (!aMacs) { alert('Add at least one Trusted Admin MAC before enabling Whitelist enforcement.'); return; }
    }
    var exVpn = ((document.getElementById('alVpnExtraIn')||{}).value || '').replace(/[^0-9a-fA-F.:/,]/g, '');
    var vDeny = Object.keys(window._alVpnDenyMap).concat(exVpn ? exVpn.split(',') : []).filter(function(v, i, a){ return v && a.indexOf(v) === i; }).join(',');
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn && (forceEn === '0' || forceEn === '1')) { tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    if (sBtn) { sBtn.disabled = true; sBtn.innerText = 'Saving...'; }
    var prevU = window._lastAlUpd || '';
    sendNodeCmd('save_admin_lock|' + en + '|' + aMacs + '|' + vDeny + '|' + (window._alWlEn ? '1' : '0') + '|' + (window._alVpnEn ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.json(); }).then(function(j) {
          if ((j && j.updated && j.updated !== prevU) || t >= 24) {
            clearInterval(tm); window._alEnabledState = want;
            if (tBtn) { tBtn.disabled = false; tBtn.innerText = 'Admin Lock: ' + (want ? 'Enabled' : 'Disabled'); }
            if (sBtn) { sBtn.disabled = false; sBtn.innerText = 'Save Lockdown Rules'; }
            window.loadAdminLockStatus();
          }
        }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  window._alPin = null;
  window._alSaving = false;
  function renderAlSectionVisuals() {
    if (window._alPin && Date.now() < window._alPin.until) {
      window._alWlEn = window._alPin.wl;
      window._alVpnEn = window._alPin.vpn;
      if (window._alWlSlide) window._alWlSlide.syncUI(window._alWlEn);
      if (window._alVpnSlide) window._alVpnSlide.syncUI(window._alVpnEn);
    }
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    var wlOn = !!window._alWlEn, vpnOn = !!window._alVpnEn;
    var s1 = inner.children[0], s2 = inner.children[1];
    if (inner.parentNode && inner.parentNode.children[1]) {
      inner.parentNode.children[1].innerHTML = 'Enabling protects the Router &amp; Managed Node(s) <strong>Admin WebUI</strong> and <strong>SSH</strong> ports across local networks (regular and VLAN) and VPN tunnels from unauthorized access.<br><strong style="color:#e3b341;">Important:</strong> Turn <strong>OFF</strong> <em>Private Wi-Fi Address / Randomized MAC</em> (or custom MAC spoofing in adapter settings) for your <strong>wireless or wired connection(s)</strong> on trusted devices so their MAC address stays permanent and does not lose access.';
    }
    if (!document.getElementById('alWlDescBox')) {
      var d1 = document.createElement('div');
      d1.id = 'alWlDescBox';
      d1.style.cssText = 'margin-bottom:9px;padding:8px 11px;border-radius:7px;background:rgba(56,189,248,0.07);border-left:3px solid #38bdf8;font-size:13.5px;color:var(--cc-subtext);line-height:1.5;';
      d1.innerHTML = 'Blocks <strong style="color:#ff7b72;">all</strong> LAN, Wi-Fi, Guest, and VLAN devices from Admin WebUI &amp; SSH by default—allowing <strong>ONLY</strong> the whitelisted Trusted Admin MACs below (immune to randomized or spoofed MACs). Any devices added or removed require clicking <strong style="color:#f0f6fc;">Save Lockdown Rules</strong> above to take effect.';
      s1.insertBefore(d1, s1.children[1]);
    }
    var vBox = document.getElementById('alVpnClientsBox');
    if (vBox && vBox.parentNode && !document.getElementById('alVpnOverviewBox')) {
      var ov = document.createElement('div');
      ov.id = 'alVpnOverviewBox';
      ov.style.cssText = 'margin-bottom:9px;padding:9px 11px;border-radius:7px;background:rgba(56,189,248,0.08);border-left:3px solid #38bdf8;font-size:13.5px;color:var(--cc-subtext);line-height:1.5;';
      ov.innerHTML = 'VPN tunnels remain <strong style="color:#3fb950;">open by default</strong> so your Admin VPN acts as a cellular fallback if you ever get locked out locally. Check <strong style="color:#ff7b72;">Restrict Access</strong> on any non-admin VPN peer below to block its Admin WebUI &amp; SSH access (for <strong>OpenVPN</strong>, assign a static IP under <em>VPN Server &rarr; Advanced Settings &rarr; Client-Specific Options</em>). Disabling this section lifts all VPN blocks while keeping your selections saved.';
      vBox.parentNode.insertBefore(ov, vBox);
    }
    for (var i = 1; i < s1.children.length; i++) {
      s1.children[i].style.opacity = wlOn ? '1' : '0.45';
      s1.children[i].style.pointerEvents = 'auto';
    }
    for (var j = 1; j < s2.children.length; j++) {
      s2.children[j].style.opacity = vpnOn ? '1' : '0.45';
      s2.children[j].style.pointerEvents = 'auto';
    }
    if (!window._alSaving) {
      s1.querySelectorAll('button, input').forEach(function(el) { el.disabled = false; });
      s2.querySelectorAll('button, input').forEach(function(el) { el.disabled = false; });
      var sb = document.getElementById('btnSaveAdminLock');
      if (sb) { sb.disabled = !window._alEnabledState; sb.style.opacity = window._alEnabledState ? '1' : '0.45'; }
    }
    var menu = document.getElementById('alAllowDdMenu');
    var srch = document.getElementById('alAllowDdSearch');
    var list = document.getElementById('alAllowDdList');
    if (menu && srch && list && !menu.dataset.stickyDone) {
      menu.dataset.stickyDone = '1';
      menu.style.overflow = 'hidden'; menu.style.padding = '0';
      var topBar = document.createElement('div');
      topBar.style.cssText = 'padding:7px;background:#161b22;border-bottom:1px solid #30363d;position:sticky;top:0;z-index:2;';
      srch.style.marginBottom = '0';
      srch.placeholder = 'Search all online & offline devices by name, IP, or MAC...';
      topBar.appendChild(srch);
      list.style.cssText = 'max-height:190px;overflow-y:auto;padding:4px 0;';
      menu.innerHTML = ''; menu.appendChild(topBar); menu.appendChild(list);
    }
    var macIn = document.getElementById('alAllowMacsIn');
    if (macIn && macIn.type !== 'hidden' && !document.getElementById('alManMacWrap')) {
      macIn.type = 'hidden';
      var wrap = document.createElement('div');
      wrap.id = 'alManMacWrap';
      wrap.style.cssText = 'margin-top:8px;padding-top:8px;border-top:1px solid rgba(255,255,255,0.08);';
      var lbl = document.createElement('div');
      lbl.style.cssText = 'font-size:12px;font-weight:700;color:#cbd5e1;margin-bottom:5px;';
      lbl.textContent = 'Or Add Device Manually by MAC Address:';
      var row = document.createElement('div');
      row.style.cssText = 'display:flex;gap:7px;align-items:center;';
      var mInp = document.createElement('input');
      mInp.type = 'text'; mInp.id = 'alManMacIn'; mInp.placeholder = 'Enter MAC (e.g. AA:BB:CC:DD:EE:FF)';
      mInp.style.cssText = 'flex:1;background:#2d333b;color:#f0f6fc;border:1px solid #484f58;border-radius:6px;padding:6px 10px;font-size:13px;';
      var mBtn = document.createElement('button');
      mBtn.type = 'button'; mBtn.className = 'cc-btn'; mBtn.style.cssText = 'padding:6px 12px;font-size:12px;white-space:nowrap;';
      mBtn.textContent = '+ Add MAC';
      function addMan() {
        var raw = String(mInp.value || '').toUpperCase().trim();
        if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(raw)) { alert('Enter a valid MAC address (AA:BB:CC:DD:EE:FF).'); return; }
        window.alToggleAllowMac(raw, true); mInp.value = '';
      }
      mBtn.onclick = addMan;
      mInp.onkeydown = function(e){ if (e.key === 'Enter') { e.preventDefault(); addMan(); } };
      row.appendChild(mInp); row.appendChild(mBtn); wrap.appendChild(lbl); wrap.appendChild(row);
      macIn.parentNode.appendChild(wrap);
    }
    var sl1 = document.getElementById('chkAlWlEn');
    if (sl1 && sl1.parentNode && !sl1.parentNode.dataset.smartMod) {
      sl1.parentNode.dataset.smartMod = '1';
      sl1.parentNode.onclick = function(e) {
        e.preventDefault();
        if (window._alSaving) return;
        var nextVal = !sl1.checked;
        if (!nextVal) {
          if (confirm('Disable Trusted Admin Whitelist?\n\nDisabling allows any device on your local LAN, Wi-Fi, or VLANs to reach Admin WebUI & SSH login pages.')) {
            window._alWlEn = false;
            window._alPin = { wl: false, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(false);
            window.saveAdminLockSettings(null, null);
          }
          return;
        }
        var curList = String((macIn && macIn.value) || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(Boolean);
        var myMac = String(window._alClientMac || '').toUpperCase();
        var isListed = myMac && (curList.indexOf(myMac) !== -1);
        var ov = document.getElementById('ccAlSmartModal');
        if (!ov) {
          ov = document.createElement('div'); ov.id = 'ccAlSmartModal';
          ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.78);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
          document.body.appendChild(ov);
        }
        ov.innerHTML = ''; ov.style.display = 'flex';
        var box = document.createElement('div');
        box.style.cssText = 'background:#1c2430;border:1px solid ' + (isListed ? '#38bdf8' : '#f85149') + ';border-radius:10px;max-width:470px;width:100%;padding:18px 20px;color:#e6edf3;';
        var h = document.createElement('div'); h.style.cssText = 'font-size:16px;font-weight:700;color:#fff;margin-bottom:8px;';
        h.textContent = isListed ? 'Enable Trusted Admin Whitelist?' : 'WARNING: Current Device Not Whitelisted!';
        var p = document.createElement('div'); p.style.cssText = 'font-size:13.5px;color:#cbd5e1;line-height:1.5;margin-bottom:14px;';
        p.innerHTML = isListed
          ? '<div style="padding:8px 10px;border-radius:6px;background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;margin-bottom:10px;"><strong>&#10004; Current Device Verified:</strong> <code>' + myMac + '</code> is in your whitelist.</div><strong>Reminder:</strong> Keep <em>Private Wi-Fi Address / Randomized MAC</em> turned <strong>OFF</strong> for your home SSID.'
          : '<div style="padding:8px 10px;border-radius:6px;background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;margin-bottom:10px;"><strong>&#9888; Lockout Risk:</strong> ' + (myMac ? ('Your current device (<code>' + myMac + '</code>) is <strong>NOT</strong> in your whitelist!') : 'Your current MAC could not be auto-detected.') + '</div>Enabling without adding your device will immediately block local Admin WebUI &amp; SSH access!';
        var row = document.createElement('div'); row.style.cssText = 'display:flex;justify-content:flex-end;gap:8px;flex-wrap:wrap;';
        var bNo = document.createElement('button'); bNo.type = 'button'; bNo.className = 'cc-btn'; bNo.textContent = 'Cancel';
        bNo.onclick = function() { ov.style.display = 'none'; };
        row.appendChild(bNo);
        if (!isListed && myMac) {
          var bAddEn = document.createElement('button'); bAddEn.type = 'button'; bAddEn.className = 'cc-btn refresh';
          bAddEn.style.cssText = 'padding:6px 14px;font-weight:700;';
          bAddEn.textContent = '+ Add This Device & Enable';
          bAddEn.onclick = function() {
            ov.style.display = 'none'; window.alToggleAllowMac(myMac, true);
            window._alWlEn = true; window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(true); window.saveAdminLockSettings(null, null);
          };
          row.appendChild(bAddEn);
        }
        var bYes = document.createElement('button'); bYes.type = 'button'; bYes.className = 'cc-btn';
        bYes.style.cssText = 'padding:6px 14px;font-weight:700;border-color:' + (isListed ? '#3fb950' : '#e3b341') + ';color:' + (isListed ? '#3fb950' : '#e3b341') + ';';
        bYes.textContent = isListed ? 'Enable Whitelist' : 'Enable Anyway';
        bYes.onclick = function() {
          ov.style.display = 'none';
          window._alWlEn = true; window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
          if (sl1.syncUI) sl1.syncUI(true); window.saveAdminLockSettings(null, null);
        };
        row.appendChild(bYes); box.appendChild(h); box.appendChild(p); box.appendChild(row); ov.appendChild(box);
      };
    }
    var sl2 = document.getElementById('chkAlVpnEn');
    if (sl2 && sl2.parentNode && !sl2.parentNode.dataset.pinMod) {
      sl2.parentNode.dataset.pinMod = '1';
      var origSl2Click = sl2.parentNode.onclick;
      sl2.parentNode.onclick = function(e) {
        if (window._alSaving) { e.preventDefault(); return; }
        window._alPin = { wl: !!window._alWlEn, vpn: !sl2.checked, until: Date.now() + 6000 };
        if (origSl2Click) origSl2Click.call(this, e);
      };
    }
  }
  var _oSyncP = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    if (_oSyncP) _oSyncP();
    var lbl = document.getElementById('alAllowDdLbl'), mi = document.getElementById('alAllowMacsIn');
    if (!lbl || !mi) return;
    var cnt = String(mi.value || '').split(',').filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/i.test(x.trim()); }).length;
    lbl.textContent = cnt ? (cnt + ' Trusted Admin Device' + (cnt === 1 ? '' : 's') + ' Whitelisted (Click to Search / Pick)') : 'Search & Pick Online / Offline Trusted Admin Devices';
  };
  window.alLoadMacCatalog = function() {
    var ts = Date.now();
    Promise.all([
      fetch('/user/command_center_data.json?t=' + ts, {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; }),
      fetch('/user/cc_vpn_wol_data.json?t=' + ts, {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; }),
      fetch('/user/cc_historic_devices.json?t=' + ts, {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).catch(function(){ return null; })
    ]).then(function(res) {
      var map = {}, out = [];
      function add(mac, name, ip, st, prio) {
        var m = String(mac || '').toUpperCase().trim();
        if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)) return;
        if (!map[m]) { map[m] = {mac:m, name:name || m, ip:ip || '', st:st || 'Offline', prio:prio || 9}; out.push(map[m]); }
        else {
          if (st === 'Online') map[m].st = 'Online';
          if (ip && !map[m].ip) map[m].ip = ip;
          if (name && name !== m && (map[m].name === m || prio < map[m].prio)) { map[m].name = name; map[m].prio = prio; }
        }
      }
      ((res[0] && res[0].clients) || []).forEach(function(c){ add(c.mac, c.name, c.ip, 'Online', 1); });
      if (res[1]) {
        (res[1].saved || []).forEach(function(s){ add(s.mac, s.name, s.ip, s.status === 'CONNECTED' ? 'Online' : 'Offline', 2); });
        (res[1].known || []).forEach(function(k){ add(k.mac, k.name, k.ip, k.status === 'CONNECTED' ? 'Online' : 'Offline', 3); });
      }
      ((res[2] && res[2].known) || []).forEach(function(k){
        if (!k.hidden) add(k.mac, k.name, k.ip, k.status === 'CONNECTED' ? 'Online' : 'Offline', 4);
      });
      out.sort(function(a,b){ return (a.st === b.st) ? a.name.localeCompare(b.name) : (a.st === 'Online' ? -1 : 1); });
      window._alMacCatalog = out;
      var ip = (typeof login_ip_str === 'function') ? login_ip_str() : ((typeof login_ip_str !== 'undefined' && login_ip_str) ? login_ip_str : '');
      if (ip) { for (var i = 0; i < out.length; i++) if (out[i].ip === ip) { window._alClientMac = out[i].mac; break; } }
      window.alRenderAllowMenu(); window.alSyncAllowPills();
    });
  };
  var _oBaseLoad = window.loadAdminLockStatus, _oBaseSave = window.saveAdminLockSettings;
  window.loadAdminLockStatus = function() {
    if (_oBaseLoad) _oBaseLoad();
    renderAlSectionVisuals();
    setTimeout(renderAlSectionVisuals, 120);
  };
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    window._alSaving = true;
    window._alPin = { wl: !!window._alWlEn, vpn: !!window._alVpnEn, until: Date.now() + 6500 };
    var pane = document.getElementById('tabAdminLock');
    if (pane) pane.querySelectorAll('button, input').forEach(function(el){ el.disabled = true; });
    if (_oBaseSave) _oBaseSave(forceEn, sBtn);
    var doneTmr = setInterval(function() {
      var b = document.getElementById('btnSaveAdminLock');
      if (b && b.innerText === 'Save Lockdown Rules') {
        clearInterval(doneTmr);
        window._alSaving = false;
        renderAlSectionVisuals();
      }
    }, 200);
    setTimeout(function() {
      clearInterval(doneTmr);
      window._alSaving = false;
      renderAlSectionVisuals();
    }, 6500);
  };
  setTimeout(renderAlSectionVisuals, 200);
})();
(function(){
  function formatAlMetaBox(j) {
    var mt = document.getElementById('alMetaSummary');
    if (!mt || !j) return;
    var tList = j.target_list || [];
    var tHtml = tList.map(function(t) {
      return '<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:6px;padding:6px 10px;border-radius:6px;background:rgba(255,255,255,0.03);border:1px solid #30363d;">'
        + '<div><strong style="color:#f0f6fc;font-size:13px;">' + escHtml(t.name) + '</strong> '
        + '<span style="color:#8b949e;font-size:12px;">(' + escHtml(t.role || 'Target') + ' &bull; <code>' + escHtml(t.ip) + '</code>)</span></div>'
        + '<span style="padding:2px 9px;border-radius:999px;font-size:11.5px;font-weight:700;background:rgba(56,189,248,0.12);border:1px solid rgba(56,189,248,0.38);color:#79c0ff;">Protected: ' + escHtml(t.ports) + '</span>'
        + '</div>';
    }).join('');
    mt.innerHTML = '<div style="font-size:11.5px;font-weight:700;text-transform:uppercase;letter-spacing:0.4px;color:#8b949e;margin-bottom:6px;">Protected Targets &amp; Live Enforcement</div>'
      + '<div style="display:flex;flex-direction:column;gap:5px;margin-bottom:8px;">' + (tHtml || '<div>No targets</div>') + '</div>'
      + '<div style="display:flex;flex-wrap:wrap;gap:8px;padding-top:7px;border-top:1px solid rgba(255,255,255,0.08);font-size:12.5px;">'
      + '<span style="padding:3px 10px;border-radius:999px;background:rgba(56,189,248,0.12);border:1px solid rgba(56,189,248,0.35);color:#79c0ff;font-weight:700;">Whitelisted Devices: ' + (j.wl_count || 0) + '</span>'
      + '<span style="padding:3px 10px;border-radius:999px;background:rgba(248,81,73,0.12);border:1px solid rgba(248,81,73,0.35);color:#ff7b72;font-weight:700;">Restricted VPN IPs: ' + (j.vpn_deny_count || 0) + '</span>'
      + '<span id="alRuleCntPill" style="padding:3px 10px;border-radius:999px;background:rgba(63,185,80,0.14);border:1px solid rgba(63,185,80,0.4);color:#3fb950;font-weight:700;">Active Firewall Rules: ' + (j.rules || 0) + '</span>'
      + '</div>';
  }
  function wireAlSecCollapse(secEl, key) {
    if (!secEl || secEl.dataset.colWired) return;
    secEl.dataset.colWired = '1';
    var hdr = secEl.children[0];
    if (!hdr) return;
    var hint = document.createElement('span');
    hint.className = 'cc-sec-hint';
    hint.style.cssText = 'font-size:11.5px;color:var(--cc-subtext);cursor:pointer;user-select:none;white-space:nowrap;margin-left:6px;';
    var rGrp = hdr.children[1] || hdr;
    rGrp.appendChild(hint);
    function setCol(isCol) {
      for (var i = 2; i < secEl.children.length; i++) {
        secEl.children[i].style.display = isCol ? 'none' : '';
      }
      hint.textContent = isCol ? '▶ Expand' : '▼ Collapse';
      try { localStorage.setItem(key, isCol ? '1' : '0'); } catch(e){}
    }
    hint.onclick = function(e) { e.stopPropagation(); setCol(hint.textContent.indexOf('Collapse') !== -1); };
    try { setCol(localStorage.getItem(key) === '1'); } catch(e){ setCol(false); }
  }
  function polishAlHeaderAndSections() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    if (inner.parentNode && inner.parentNode.children[1]) {
      inner.parentNode.children[1].innerHTML = 'Enabling protects the Router &amp; Managed Node(s) <strong>Admin WebUI</strong> and <strong>SSH</strong> ports across local networks (regular and VLAN) and VPN tunnels from unauthorized access.<br><strong style="color:#e3b341;">Important:</strong> Turn <strong>OFF</strong> <em>Private Wi-Fi Address / Randomized MAC</em> (or custom MAC spoofing in adapter settings) for your <strong>wireless or wired connection(s)</strong> on trusted devices so their MAC address stays permanent and does not lose access.';
    }
    wireAlSecCollapse(inner.children[0], 'cc_al_sec1_col');
    wireAlSecCollapse(inner.children[1], 'cc_al_sec2_col');
  }
  function lockEntireAlPage(busy) {
    var pane = document.getElementById('tabAdminLock');
    if (!pane) return;
    pane.querySelectorAll('button, input').forEach(function(el) {
      el.disabled = !!busy;
      el.style.pointerEvents = busy ? 'none' : 'auto';
    });
    ['chkAlWlEn', 'chkAlVpnEn'].forEach(function(id) {
      var cb = document.getElementById(id);
      if (cb && cb.parentNode) {
        cb.parentNode.style.opacity = busy ? '0.42' : '1';
        cb.parentNode.style.pointerEvents = busy ? 'none' : 'auto';
      }
    });
  }
  var _oLdFin = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdFin) _oLdFin();
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j) {
        if (!j) return;
        window._alWlEn = !!j.wl_en;
        window._alVpnEn = !!j.vpn_en;
        if (window._alWlSlide) window._alWlSlide.syncUI(window._alWlEn);
        if (window._alVpnSlide) window._alVpnSlide.syncUI(window._alVpnEn);
        formatAlMetaBox(j);
        polishAlHeaderAndSections();
        if (window._alFullSaving) {
          window._alFullSaving = false;
          lockEntireAlPage(false);
        }
      }).catch(function(){});
    setTimeout(polishAlHeaderAndSections, 120);
  };
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var wlCb = document.getElementById('chkAlWlEn'), vpnCb = document.getElementById('chkAlVpnEn');
    if (wlCb) window._alWlEn = !!wlCb.checked;
    if (vpnCb) window._alVpnEn = !!vpnCb.checked;
    var aMacs = String(((document.getElementById('alAllowMacsIn')||{}).value) || '').toUpperCase().replace(/[^0-9A-F:,]/g, '').trim();
    if (!aMacs && window._alWlEn) {
      window._alWlEn = false;
      if (wlCb && wlCb.syncUI) wlCb.syncUI(false);
    }
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0');
    var want = (en === '1');
    var exVpn = String(((document.getElementById('alVpnExtraIn')||{}).value) || '').replace(/[^0-9a-fA-F.:/,]/g, '');
    var vDeny = Object.keys(window._alVpnDenyMap || {}).concat(exVpn ? exVpn.split(',') : []).filter(function(v, i, a){ return v && a.indexOf(v) === i; }).join(',');
    var m = document.getElementById('alAllowDdMenu'); if (m) m.style.display = 'none';
    window._alFullSaving = true;
    lockEntireAlPage(true);
    var sb = sBtn || document.getElementById('btnSaveAdminLock');
    if (sb) { sb.disabled = true; sb.innerText = 'Saving...'; }
    var prevU = window._lastAlUpd || '';
    sendNodeCmd('save_admin_lock|' + en + '|' + aMacs + '|' + vDeny + '|' + (window._alWlEn ? '1' : '0') + '|' + (window._alVpnEn ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
          if ((j && j.updated && j.updated !== prevU) || t >= 26) {
            clearInterval(tm);
            window._alEnabledState = want;
            if (sb) sb.innerText = 'Save Lockdown Rules';
            window.loadAdminLockStatus();
          }
        }).catch(function(){});
      }, 450);
    });
  };
  setTimeout(polishAlHeaderAndSections, 250);
})();
(function(){
  function getCurBrowserMac() {
    var ip = '';
    try { if (typeof login_ip_str === 'function') ip = login_ip_str(); else if (typeof login_ip_str !== 'undefined' && login_ip_str) ip = login_ip_str; } catch(e){}
    if (!ip && window.httpApi && typeof httpApi.nvramGet === 'function') {
      try { ip = httpApi.nvramGet(['login_ip_str']).login_ip_str || ''; } catch(e){}
    }
    var cat = window._alMacCatalog || [];
    if (ip) { for (var i = 0; i < cat.length; i++) if (cat[i].ip === ip && cat[i].mac) return cat[i].mac.toUpperCase(); }
    return String(window._alClientMac || '').toUpperCase();
  }
  function applyV130Visuals() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    if (inner.parentNode && inner.parentNode.children[1]) {
      inner.parentNode.children[1].innerHTML = 'Enabling protects the Router &amp; Managed Node(s) <strong>Admin WebUI</strong> and <strong>SSH</strong> ports across local networks (regular and VLAN) and VPN tunnels from unauthorized access.<br><strong style="color:#e3b341;">Important:</strong> Turn <strong>OFF</strong> <em>Private Wi-Fi Address / Randomized MAC</em> (or custom MAC spoofing in adapter settings) for your <strong>wireless or wired connection(s)</strong> on trusted devices so their MAC address stays permanent and does not lose access.';
    }
    var s1 = inner.children[0];
    var h1Title = s1 && s1.querySelector('strong');
    if (h1Title) h1Title.style.color = '#ffffff';
    var d1 = document.getElementById('alWlDescBox');
    if (d1) {
      d1.style.background = 'rgba(56,189,248,0.08)';
      d1.style.borderLeft = '3px solid #38bdf8';
      d1.style.fontSize = '13.5px';
      d1.querySelectorAll('strong').forEach(function(st){ if (st.style.color && st.style.color.indexOf('94') !== -1) st.style.color = '#79c0ff'; });
    }
    var curMac = getCurBrowserMac();
    if (curMac) window._alClientMac = curMac;
    var pb = document.getElementById('alAllowPillsBox');
    if (pb) {
      Array.prototype.slice.call(pb.children).forEach(function(sp) {
        sp.style.background = 'rgba(56,189,248,0.12)';
        sp.style.borderColor = '#38bdf8';
        var cd = sp.querySelector('code'), stEl = sp.querySelector('strong');
        if (cd) cd.style.color = '#79c0ff';
        if (cd && stEl && curMac) {
          var pm = (cd.textContent || '').trim().toUpperCase();
          var baseTxt = (stEl.textContent || '').replace(/\s*\(This Device\)\s*/gi, '').trim();
          stEl.innerHTML = escHtml(baseTxt) + (pm === curMac ? ' <span style="color:#3fb950;font-weight:800;">(This Device)</span>' : '');
        }
      });
    }
    var mt = document.getElementById('alMetaSummary');
    if (mt) {
      mt.querySelectorAll('span').forEach(function(sp) {
        if ((sp.textContent || '').indexOf('Whitelisted Devices:') === 0) {
          sp.style.background = 'rgba(56,189,248,0.12)';
          sp.style.borderColor = 'rgba(56,189,248,0.38)';
          sp.style.color = '#79c0ff';
        }
      });
    }
  }
  var _oCatNv2 = window.alLoadMacCatalog, _oLdV2 = window.loadAdminLockStatus, _oSyncV2 = window.alSyncAllowPills, _oRndV2 = window.alRenderAllowMenu;
  window.alLoadMacCatalog = function() {
    if (_oCatNv2) _oCatNv2();
    fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j) {
        if (!j || !Array.isArray(j.nvram_clients)) return;
        var map = {};
        (window._alMacCatalog || []).forEach(function(d){ map[d.mac] = d; });
        j.nvram_clients.forEach(function(n) {
          var m = String(n.mac || '').toUpperCase().trim();
          if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)) return;
          if (!map[m]) { var it = {mac:m, name:n.name || m, ip:n.ip || '', st:'Offline', prio:5}; map[m] = it; window._alMacCatalog.push(it); }
          else if (n.name && map[m].name === m) map[m].name = n.name;
        });
        window._alMacCatalog.sort(function(a,b){ return (a.st === b.st) ? a.name.localeCompare(b.name) : (a.st === 'Online' ? -1 : 1); });
        if (typeof window.alRenderAllowMenu === 'function') window.alRenderAllowMenu();
        applyV130Visuals();
      }).catch(function(){});
  };
  window.loadAdminLockStatus = function() {
    if (_oLdV2) _oLdV2();
    setTimeout(applyV130Visuals, 100);
    setTimeout(applyV130Visuals, 400);
  };
  window.alSyncAllowPills = function() { if (_oSyncV2) _oSyncV2(); applyV130Visuals(); };
  window.alRenderAllowMenu = function() {
    if (_oRndV2) _oRndV2();
    var lst = document.getElementById('alAllowDdList'), curMac = getCurBrowserMac();
    if (lst && curMac) {
      Array.prototype.slice.call(lst.children).forEach(function(row) {
        var cb = row.querySelector('input[type="checkbox"]'), sp = row.querySelector('span');
        if (cb && sp && (cb.value || '').trim().toUpperCase() === curMac && sp.innerHTML.indexOf('(This Device)') === -1) {
          sp.innerHTML += ' <strong style="color:#3fb950;font-weight:800;">(This Device)</strong>';
        }
      });
    }
  };
  setTimeout(applyV130Visuals, 200);
})();
(function(){
  function fixSec2HeaderAlign() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    var s2 = inner.children[1], h2 = s2.children[0], vSrch = document.getElementById('alVpnSearchIn'), vBox = document.getElementById('alVpnClientsBox');
    if (h2 && vSrch && vBox && !h2.dataset.aligned) {
      h2.dataset.aligned = '1';
      h2.style.flexWrap = 'nowrap';
      if (h2.children[1]) h2.children[1].style.marginLeft = 'auto';
      vSrch.style.maxWidth = '100%';
      vSrch.style.marginBottom = '8px';
      vSrch.placeholder = 'Search WireGuard, OpenVPN, IPsec, or Instant Guard devices...';
      s2.insertBefore(vSrch, vBox);
    }
  }
  window.ccShowStyledConfirm = function(opts) {
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccUnifiedConfirmModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.78);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      document.body.appendChild(ov);
    }
    ov.innerHTML = ''; ov.style.display = 'flex';
    var box = document.createElement('div');
    box.style.cssText = 'background:#1c2430;border:1px solid ' + (opts.borderColor || '#38bdf8') + ';border-radius:10px;max-width:460px;width:100%;padding:18px 20px;box-shadow:0 12px 32px rgba(0,0,0,0.72);color:#e6edf3;';
    var h = document.createElement('div'); h.style.cssText = 'font-size:16px;font-weight:700;color:#fff;margin-bottom:8px;padding-bottom:8px;border-bottom:1px solid rgba(255,255,255,0.1);';
    h.textContent = opts.title || 'Confirm Action';
    var p = document.createElement('div'); p.style.cssText = 'font-size:13.5px;color:#cbd5e1;line-height:1.5;margin-bottom:16px;';
    if (opts.html) p.innerHTML = opts.html; else p.textContent = opts.body || '';
    var row = document.createElement('div'); row.style.cssText = 'display:flex;justify-content:flex-end;gap:10px;flex-wrap:wrap;';
    var bNo = document.createElement('button'); bNo.type = 'button'; bNo.className = 'cc-btn'; bNo.textContent = 'Cancel';
    bNo.onclick = function() { ov.style.display = 'none'; };
    row.appendChild(bNo);
    (opts.buttons || []).forEach(function(bCfg) {
      var b = document.createElement('button'); b.type = 'button'; b.className = bCfg.refresh ? 'cc-btn refresh' : 'cc-btn';
      b.style.cssText = 'padding:6px 15px;font-weight:700;' + (bCfg.color ? ('border-color:' + bCfg.color + ';color:' + bCfg.color + ';') : '');
      b.textContent = bCfg.text;
      b.onclick = function() { ov.style.display = 'none'; if (bCfg.onClick) bCfg.onClick(); };
      row.appendChild(b);
    });
    box.appendChild(h); box.appendChild(p); box.appendChild(row); ov.appendChild(box);
  };
  var _oLdAlign = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdAlign) _oLdAlign();
    setTimeout(fixSec2HeaderAlign, 90);
  };
  setTimeout(fixSec2HeaderAlign, 200);
})();
(function(){
  function askStyled(title, body, btnTxt, btnCol, onOk) {
    if (typeof window.ccShowStyledConfirm === 'function') {
      window.ccShowStyledConfirm({
        title: title, borderColor: '#38bdf8', body: body,
        buttons: [{ text: btnTxt || 'Confirm', color: btnCol || '#3fb950', onClick: onOk }]
      });
    } else if (confirm(body)) { onOk(); }
  }
  window.delPoProfile = function(id, nm, btn) {
    askStyled('Remove Pushover Profile?', 'Remove Pushover profile "' + nm + '" and any associated portal login?', 'Remove Profile', '#ff7b72', function() {
      if (typeof window.closeAllPoDrawers === 'function') window.closeAllPoDrawers('');
      window._ccPoDelPin = window._ccPoDelPin || {}; window._ccPoDelPin[id] = Date.now() + 12000;
      window._ccPoProfiles = (window._ccPoProfiles || []).filter(function(x){ return x.id !== id; });
      var rEl = document.getElementById('poProfRow_' + id); if (rEl && rEl.parentNode) rEl.parentNode.removeChild(rEl);
      window.poWaitCmd('po_prof_del|' + id, btn, 'Removing...');
    });
  };
  window.wolClearHistory = function() {
    askStyled('Clear Wake-on-LAN History?', 'Permanently clear all Wake-on-LAN event history log entries?', 'Clear Log', '#ff7b72', function() {
      var p = document.getElementById('wolClearPill'), b = document.getElementById('btnWolClearLog'), prevUpd = (window.lastWolData && window.lastWolData.updated) || '';
      if (p) { p.style.display = 'inline-flex'; p.style.background = 'rgba(210,153,34,0.18)'; p.style.borderColor = 'rgba(210,153,34,0.45)'; p.style.color = '#e3b341'; p.innerText = 'Clearing log...'; }
      if (b) b.disabled = true; window._lastWolRaw = '';
      if (typeof pokeRouter === 'function') pokeRouter('start_cc_w_clear');
      var tries = 0, pollClr = setInterval(function() {
        tries++;
        fetch('/user/cc_vpn_wol_data.json?t=' + Date.now(), {cache: 'no-store'}).then(function(r){ return r.ok ? r.json() : null; }).then(function(j) {
          if (((j && j.updated && j.updated !== prevUpd) && (!j.history || j.history.length === 0)) || tries >= 20) {
            clearInterval(pollClr); if (j) { window.lastWolData = j; renderWolUI(); }
            if (p) { p.style.background = 'rgba(46,160,67,0.18)'; p.style.borderColor = 'rgba(46,160,67,0.45)'; p.style.color = '#3fb950'; p.innerText = 'Log cleared!'; }
            if (b) b.disabled = false; setTimeout(function() { if (p) p.style.display = 'none'; }, 2200);
          }
        }).catch(function(){});
      }, 750);
    });
  };
  window.wolPurgeMacs = function(macArr, label, isAll) {
    if (!macArr || !macArr.length) return;
    askStyled('Remove Historical Device(s)?', 'Remove ' + label + ' from ccMerlin device history?', 'Remove', '#ff7b72', function() {
      window.wolPurgedSet = window.wolPurgedSet || {}; var chunks = [];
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
    });
  };
  window.nodeAction = function(act, label) {
    var isRbt = (act.indexOf('_reboot') !== -1);
    askStyled(isRbt ? 'Reboot Router / Node?' : 'Restart Wi-Fi Radio?', isRbt ? 'Reboot this router node now? Active connections on this node will briefly drop.' : ('Restart ' + (label || 'Wi-Fi') + ' on this node now?'), isRbt ? 'Reboot Now' : 'Restart Radio', isRbt ? '#ff7b72' : '#e3b341', function() {
      var st = document.getElementById('hltStatusMsg'); if (st) st.innerText = 'Running ' + (label || act) + '...';
      pokeRouter('start_cc_h_node_' + act).finally(function() {
        setTimeout(function() { loadHealth(); if (st) { st.innerText = (label || act) + ' completed.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); } }, 3500);
      });
    });
  };
  window.runSvcRestart = function(svc, label) {
    askStyled('Restart ' + label + '?', 'Restart ' + label + ' service now?', 'Restart', '#e3b341', function() {
      var st = document.getElementById('hltStatusMsg'); if (st) st.innerText = 'Restarting ' + label + '...';
      pokeRouter('start_cc_h_svc_' + svc);
      setTimeout(function() { loadHealth(); if (st) { st.innerText = label + ' restarted.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); } }, 2200);
    });
  };
  window.restartFromQsvcDiag = function(svc, label) {
    askStyled('Restart ' + label + '?', 'Restart ' + label + ' now and re-verify live diagnostics?', 'Restart', '#e3b341', function() {
      var st = document.getElementById('hltStatusMsg'); if (st) st.innerText = 'Restarting ' + label + '...';
      var d = document.getElementById('ccQsvcDiagDrawer');
      if (d && d.style.display === 'block') { var desc = d.querySelector('.cc-inspect-desc'); if (desc) desc.innerHTML = 'Restarting <strong>' + escHtml(label) + '</strong> and re-verifying processes &amp; listeners...'; }
      pokeRouter('start_cc_h_svc_' + svc);
      setTimeout(function() {
        loadHealth();
        if (st) { st.innerText = label + ' restarted.'; clearTimeout(window._hltMsgTmr); window._hltMsgTmr = setTimeout(function(){ if(st) st.innerText = ''; }, 3000); }
        if (window._ccActiveQsvc === svc) openQuickSvcDiag(svc, label, true);
      }, 2500);
    });
  };
  window.restoreSelectedBackup = function() {
    var sel = document.getElementById('selBackupRestore'); if (!sel || !sel.value) { alert('Select a backup file first.'); return; }
    var fn = sel.value;
    askStyled('Restore Script Backup?', 'Restore ' + fn + ' over ' + currentEditPath + '?', 'Restore Backup', '#3fb950', function() {
      var msg = document.getElementById('scriptSaveMsg'); if (msg) msg.innerText = 'Restoring ' + fn + '...';
      pokeRouter('start_cc_h_restore_' + fn);
      setTimeout(function() { loadHealth(); setTimeout(function() { openScript(currentEditIdx, currentEditEditable); if (msg) msg.innerText = 'Restored ' + fn + '.'; }, 600); }, 2200);
    });
  };
  window.deleteSelectedBackup = function() {
    var sel = document.getElementById('selBackupRestore'); if (!sel || !sel.value) { alert('Select a backup file to delete first.'); return; }
    var fn = sel.value;
    askStyled('Delete Backup File?', 'Permanently delete backup file ' + fn + '?', 'Delete Backup', '#ff7b72', function() {
      window.ccDeletedBackups = window.ccDeletedBackups || {}; window.ccDeletedBackups[fn] = Date.now() + 25000;
      window.lastHealthBackups = (window.lastHealthBackups || []).filter(function(x){ return x !== fn; });
      populateBackupDropdown(currentEditPath, currentEditNode);
      var msg = document.getElementById('scriptSaveMsg');
      if (msg) { msg.style.color = '#3fb950'; msg.innerText = 'Deleted ' + fn + '.'; setTimeout(function(){ if (msg && msg.innerText === 'Deleted ' + fn + '.') msg.innerText = ''; }, 3000); }
      pokeRouter('start_cc_h_delbak_' + fn);
    });
  };
  window.unlockHookEdit = function() {
    askStyled('Unlock Shared System Hook?', 'Unlock ' + currentEditPath + ' for editing? Auto-backup and sh -n syntax checks remain active on save.', 'Unlock Hook', '#e3b341', function() {
      currentEditEditable = true;
      var ta = document.getElementById('scriptEditorArea'), ttl = document.getElementById('scriptEditorTitle'), sBtn = document.getElementById('btnSaveScript'), uBtn = document.getElementById('btnUnlockHook');
      if (ta) { ta.readOnly = false; ta.disabled = false; }
      if (ttl) ttl.innerText = 'Editing (Shared Hook): ' + currentEditPath;
      if (sBtn) { sBtn.style.display = 'inline-block'; sBtn.disabled = false; }
      if (uBtn) uBtn.style.display = 'none';
    });
  };
  window.uninstallCcMerlin = function() {
    askStyled('Uninstall ccMerlin?', 'Completely uninstall ccMerlin? This removes the WebUI tab, cron jobs, service-event hooks, firewall rules, ccMerlin SSH keys, and /jffs/addons/command-center/.', 'Uninstall ccMerlin', '#ff7b72', function() {
      pokeRouter('start_command_center_uninstall');
      var ub = document.querySelector('button[onclick*=uninstallCcMerlin]');
      if (ub) { ub.disabled = true; ub.innerText = 'Uninstalling...'; }
      setTimeout(function(){ window.location.href = '/index.asp'; }, 3000);
    });
  };
})();
(function(){
  window.ccShowStyledConfirm = function(opts) {
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov) { ov = document.createElement('div'); ov.id = 'ccUnifiedConfirmModal'; document.body.appendChild(ov); }
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    ov.innerHTML = '';
    var box = document.createElement('div'), h = document.createElement('div'), p = document.createElement('div'), row = document.createElement('div'), btnEls = [];
    h.textContent = opts.title || 'Confirm Action';
    if (opts.html) p.innerHTML = opts.html; else p.textContent = opts.body || '';
    (opts.buttons || []).forEach(function(bCfg) {
      var b = document.createElement('button'); b.type = 'button'; b.className = bCfg.refresh ? 'cc-btn refresh' : 'cc-btn';
      b.textContent = bCfg.text; b.dataset.col = bCfg.color || '';
      b.onclick = function() { ov.style.display = 'none'; cleanup(); if (bCfg.onClick) bCfg.onClick(); };
      row.appendChild(b); btnEls.push(b);
    });
    var bNo = document.createElement('button'); bNo.type = 'button'; bNo.className = 'cc-btn'; bNo.textContent = 'Cancel';
    bNo.onclick = function() { ov.style.display = 'none'; cleanup(); };
    if (isMob) row.appendChild(bNo); else row.insertBefore(bNo, row.firstChild);
    btnEls.push(bNo);
    box.appendChild(h); box.appendChild(p); box.appendChild(row); ov.appendChild(box);
    function layoutModal() {
      if (ov.style.display === 'none') return;
      var vv = window.visualViewport, sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth, vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var vx = (vv && vv.offsetLeft) ? vv.offsetLeft : 0, vy = (vv && vv.offsetTop) ? vv.offsetTop : 0, land = vw > vh;
      ov.style.cssText = 'position:fixed;left:' + vx + 'px;top:' + vy + 'px;width:' + vw + 'px;height:' + vh + 'px;background:rgba(0,0,0,0.84);z-index:99999;display:flex;align-items:center;justify-content:center;padding:' + Math.round(16 / sc) + 'px;box-sizing:border-box;overflow-y:auto;';
      if (!isMob) {
        box.style.cssText = 'background:#1c2430;border:1px solid ' + (opts.borderColor || '#38bdf8') + ';border-radius:10px;max-width:460px;width:100%;padding:18px 20px;box-shadow:0 12px 32px rgba(0,0,0,0.72);color:#e6edf3;';
        h.style.cssText = 'font-size:16px;font-weight:700;color:#fff;margin-bottom:8px;padding-bottom:8px;border-bottom:1px solid rgba(255,255,255,0.1);';
        p.style.cssText = 'font-size:13.5px;color:#cbd5e1;line-height:1.5;margin-bottom:16px;';
        row.style.cssText = 'display:flex;justify-content:flex-end;gap:10px;flex-wrap:wrap;';
        btnEls.forEach(function(b) { var c = b.dataset.col; b.style.cssText = 'padding:6px 15px;font-size:13px;font-weight:700;' + (c ? ('border-color:' + c + ';color:' + c + ';') : ''); });
        return;
      }
      var inv = 1 / sc, maxW = Math.round(land ? Math.min(vw * 0.68, 580) : Math.min(vw * 0.90, 620));
      var padV = Math.round((land ? 9 : 11) * inv), padH = Math.round(22 * inv);
      var tFs = Math.round((land ? 22 : 26) * inv), bFs = Math.round((land ? 18 : 21) * inv), btnFs = Math.round((land ? 14 : 16) * inv);
      var btnPad = Math.round((land ? 7 : 9) * inv) + 'px ' + Math.round(16 * inv) + 'px';
      box.style.cssText = 'background:#1c2430;border:2px solid ' + (opts.borderColor || '#38bdf8') + ';border-radius:' + Math.round(14 * inv) + 'px;max-width:' + maxW + 'px;width:100%;padding:' + padV + 'px ' + padH + 'px;box-shadow:0 18px 48px rgba(0,0,0,0.88);color:#e6edf3;box-sizing:border-box;';
      h.style.cssText = 'font-size:' + tFs + 'px !important;font-weight:700;color:#fff;margin-bottom:' + Math.round(8 * inv) + 'px;padding-bottom:' + Math.round(6 * inv) + 'px;border-bottom:1px solid rgba(255,255,255,0.16);line-height:1.25;';
      p.style.cssText = 'font-size:' + bFs + 'px !important;color:#cbd5e1;line-height:1.4;margin-bottom:' + Math.round(14 * inv) + 'px;';
      row.style.cssText = land ? ('display:flex;flex-direction:row;justify-content:flex-end;gap:' + Math.round(10 * inv) + 'px;width:100%;') : ('display:flex;flex-direction:column;gap:' + Math.round(8 * inv) + 'px;width:100%;');
      btnEls.forEach(function(b) { var c = b.dataset.col; b.style.cssText = (land ? 'flex:1;' : 'width:100%;') + 'padding:' + btnPad + ' !important;font-size:' + btnFs + 'px !important;justify-content:center;border-radius:' + Math.round(10 * inv) + 'px;font-weight:700;' + (c ? ('border-color:' + c + ';color:' + c + ';') : ''); });
    }
    function cleanup() {
      window.removeEventListener('resize', layoutModal); window.removeEventListener('orientationchange', layoutModal);
      if (window.visualViewport) { window.visualViewport.removeEventListener('resize', layoutModal); window.visualViewport.removeEventListener('scroll', layoutModal); }
    }
    ov.style.display = 'flex'; layoutModal();
    window.addEventListener('resize', layoutModal); window.addEventListener('orientationchange', layoutModal);
    if (window.visualViewport) { window.visualViewport.addEventListener('resize', layoutModal); window.visualViewport.addEventListener('scroll', layoutModal); }
  };
})();
(function(){
  window.ccShowStyledConfirm = function(opts) {
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccUnifiedConfirmModal';
      document.body.appendChild(ov);
    }
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    ov.innerHTML = '';
    var box = document.createElement('div');
    var h = document.createElement('div'); h.textContent = opts.title || 'Confirm Action';
    var p = document.createElement('div');
    if (opts.html) p.innerHTML = opts.html; else p.textContent = opts.body || '';
    var row = document.createElement('div');
    var btnEls = [];
    (opts.buttons || []).forEach(function(bCfg) {
      var b = document.createElement('button'); b.type = 'button'; b.className = bCfg.refresh ? 'cc-btn refresh' : 'cc-btn';
      b.textContent = bCfg.text; b.dataset.col = bCfg.color || '';
      b.onclick = function() { ov.style.display = 'none'; cleanup(); if (bCfg.onClick) bCfg.onClick(); };
      row.appendChild(b); btnEls.push(b);
    });
    var bNo = document.createElement('button'); bNo.type = 'button'; bNo.className = 'cc-btn'; bNo.textContent = 'Cancel';
    bNo.onclick = function() { ov.style.display = 'none'; cleanup(); };
    if (isMob) row.appendChild(bNo); else row.insertBefore(bNo, row.firstChild);
    btnEls.push(bNo);
    box.appendChild(h); box.appendChild(p); box.appendChild(row); ov.appendChild(box);

    function layoutModal() {
      if (ov.style.display === 'none') return;
      var vv = window.visualViewport;
      var sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth;
      var vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var vx = (vv && vv.offsetLeft) ? vv.offsetLeft : 0;
      var vy = (vv && vv.offsetTop) ? vv.offsetTop : 0;
      var land = vw > vh;
      ov.style.cssText = 'position:fixed;left:' + vx + 'px;top:' + vy + 'px;width:' + vw + 'px;height:' + vh + 'px;background:rgba(0,0,0,0.84);z-index:99999;display:flex;align-items:center;justify-content:center;padding:' + Math.round(18 / sc) + 'px;box-sizing:border-box;overflow-y:auto;';
      if (!isMob) {
        box.style.cssText = 'background:#1c2430;border:1px solid ' + (opts.borderColor || '#38bdf8') + ';border-radius:10px;max-width:460px;width:100%;padding:18px 20px;box-shadow:0 12px 32px rgba(0,0,0,0.72);color:#e6edf3;';
        h.style.cssText = 'font-size:16px;font-weight:700;color:#fff;margin-bottom:8px;padding-bottom:8px;border-bottom:1px solid rgba(255,255,255,0.1);';
        p.style.cssText = 'font-size:13.5px;color:#cbd5e1;line-height:1.5;margin-bottom:16px;';
        row.style.cssText = 'display:flex;justify-content:flex-end;gap:10px;flex-wrap:wrap;';
        btnEls.forEach(function(b) {
          var c = b.dataset.col;
          b.style.cssText = 'padding:6px 15px;font-size:13px;font-weight:700;' + (c ? ('border-color:' + c + ';color:' + c + ';') : '');
        });
        return;
      }
      var inv = 1 / sc;
      var maxW = Math.round((land ? Math.min(vw * 0.72, 620) : Math.min(vw * 0.92, 680)));
      var padV = Math.round((land ? 9 : 11) * inv), padH = Math.round(28 * inv);
      var tFs = Math.round((land ? 22 : 26) * inv);
      var bFs = Math.round((land ? 18 : 21) * inv);
      var btnFs = Math.round((land ? 14 : 16) * inv);
      var btnPad = Math.round((land ? 7 : 9) * inv) + 'px ' + Math.round(20 * inv) + 'px';
      box.style.cssText = 'background:#1c2430;border:2px solid ' + (opts.borderColor || '#38bdf8') + ';border-radius:' + Math.round(18 * inv) + 'px;max-width:' + maxW + 'px;width:100%;padding:' + padV + 'px ' + padH + 'px;box-shadow:0 18px 48px rgba(0,0,0,0.88);color:#e6edf3;box-sizing:border-box;';
      h.style.cssText = 'font-size:' + tFs + 'px !important;font-weight:700;color:#fff;margin-bottom:' + Math.round(16 * inv) + 'px;padding-bottom:' + Math.round(12 * inv) + 'px;border-bottom:1px solid rgba(255,255,255,0.16);line-height:1.25;';
      p.style.cssText = 'font-size:' + bFs + 'px !important;color:#cbd5e1;line-height:1.5;margin-bottom:' + Math.round(24 * inv) + 'px;';
      row.style.cssText = land ? ('display:flex;flex-direction:row;justify-content:flex-end;gap:' + Math.round(14 * inv) + 'px;width:100%;') : ('display:flex;flex-direction:column;gap:' + Math.round(15 * inv) + 'px;width:100%;');
      btnEls.forEach(function(b) {
        var c = b.dataset.col;
        b.style.cssText = (land ? 'flex:1;' : 'width:100%;') + 'padding:' + btnPad + ' !important;font-size:' + btnFs + 'px !important;justify-content:center;border-radius:' + Math.round(12 * inv) + 'px;font-weight:700;' + (c ? ('border-color:' + c + ';color:' + c + ';') : '');
      });
    }
    function cleanup() {
      window.removeEventListener('resize', layoutModal);
      window.removeEventListener('orientationchange', layoutModal);
      if (window.visualViewport) {
        window.visualViewport.removeEventListener('resize', layoutModal);
        window.visualViewport.removeEventListener('scroll', layoutModal);
      }
    }
    ov.style.display = 'flex';
    layoutModal();
    window.addEventListener('resize', layoutModal);
    window.addEventListener('orientationchange', layoutModal);
    if (window.visualViewport) {
      window.visualViewport.addEventListener('resize', layoutModal);
      window.visualViewport.addEventListener('scroll', layoutModal);
    }
  };
})();
(function(){
  function wireSec1AllModals() {
    var sl1 = document.getElementById('chkAlWlEn');
    if (!sl1 || !sl1.parentNode || sl1.parentNode.dataset.s1BothStyled) return;
    sl1.parentNode.dataset.s1BothStyled = '1';
    sl1.parentNode.onclick = function(e) {
      e.preventDefault();
      if (window._alSaving) return;
      var macIn = document.getElementById('alAllowMacsIn');
      if (sl1.checked) {
        window.ccShowStyledConfirm({
          title: 'Disable Trusted Admin Whitelist?', borderColor: '#38bdf8',
          body: 'Disabling the whitelist allows any device on your local LAN, Wi-Fi, or VLANs to reach Router & Managed Node Admin WebUI & SSH login pages.',
          buttons: [{ text: 'Disable Whitelist', color: '#ff7b72', onClick: function() {
            window._alWlEn = false; window._alPin = { wl: false, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(false); window.saveAdminLockSettings(null, null);
          }}]
        });
        return;
      }
      var curList = String((macIn && macIn.value) || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(Boolean);
      var myMac = String(window._alClientMac || '').toUpperCase();
      var isListed = myMac && (curList.indexOf(myMac) !== -1);
      var htmlBody = isListed
        ? '<div style="padding:9px 11px;border-radius:7px;background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;margin-bottom:8px;"><strong>&#10004; Current Device Verified:</strong> <code>' + myMac + '</code> is in your whitelist.</div><strong>Reminder:</strong> Keep <em>Private Wi-Fi Address / Randomized MAC</em> turned <strong>OFF</strong> for your wireless or wired connection(s).'
        : '<div style="padding:9px 11px;border-radius:7px;background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;margin-bottom:8px;"><strong>&#9888; Lockout Risk:</strong> ' + (myMac ? ('Your current device (<code>' + myMac + '</code>) is <strong>NOT</strong> in your whitelist!') : 'Your current MAC could not be auto-detected.') + '</div>Enabling without adding your device will immediately block local Admin WebUI &amp; SSH access!';
      var btns = [];
      if (!isListed && myMac) {
        btns.push({ text: '+ Add This Device & Enable', refresh: true, onClick: function() {
          window.alToggleAllowMac(myMac, true); window._alWlEn = true;
          window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
          if (sl1.syncUI) sl1.syncUI(true); window.saveAdminLockSettings(null, null);
        }});
      }
      btns.push({ text: isListed ? 'Enable Whitelist' : 'Enable Anyway', color: isListed ? '#3fb950' : '#e3b341', onClick: function() {
        window._alWlEn = true; window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
        if (sl1.syncUI) sl1.syncUI(true); window.saveAdminLockSettings(null, null);
      }});
      window.ccShowStyledConfirm({
        title: isListed ? 'Enable Trusted Admin Whitelist?' : 'WARNING: Current Device Not Whitelisted!',
        borderColor: isListed ? '#38bdf8' : '#f85149', html: htmlBody, buttons: btns
      });
    };
  }
  var _oLdS1B = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() { if (_oLdS1B) _oLdS1B(); setTimeout(wireSec1AllModals, 120); };
  setTimeout(wireSec1AllModals, 240);
})();
(function(){
  function askG(t, b, ok, col, fn) {
    window.ccShowStyledConfirm({ title: t, borderColor: '#38bdf8', html: b, buttons: [{ text: ok, color: col || '#3fb950', onClick: fn }] });
  }
  var _oDiag = window.runDiag, _oCat = window.toggleCat, _oWakeAll = window.wolWakeAll, _oRstThm = window.resetBothTabsToDefault, _oSvCol = window.saveCcColors, _oSvDr = window.saveDevRules;
  window.runDiag = function(act, cb) {
    if (act === 'kick' && !window._ccSkipKick && selectedClient) {
      askG('Kick / Re-Auth Wi-Fi?', 'Kick &amp; re-auth <strong>' + escHtml(selectedClient.name) + '</strong> (' + escHtml(selectedClient.ip) + ')?', 'Kick Device', '#e3b341', function() { window._ccSkipKick = true; _oDiag(act, cb); window._ccSkipKick = false; });
      return;
    }
    if (_oDiag) _oDiag(act, cb);
  };
  window.toggleCat = function() {
    if (!selectedClient) return;
    if (!window._ccSkipCat) {
      var nxt = (selectedClient.cat === 'IoT') ? 'Non IoT' : 'IoT';
      askG('Relabel Device Category?', 'Relabel <strong>' + escHtml(selectedClient.name) + '</strong> as <strong>' + nxt + '</strong>?', 'Relabel', '#38bdf8', function() { window._ccSkipCat = true; _oCat(); window._ccSkipCat = false; });
      return;
    }
    if (_oCat) _oCat();
  };
  window.wolWakeAll = function(btn) {
    var sv = (window.lastWolData && window.lastWolData.saved) || [];
    var tgs = sv.filter(function(s){ return s.mac && s.status !== 'CONNECTED' && s.status !== 'WAKING...'; });
    if (!tgs.length) { if (_oWakeAll) _oWakeAll(btn); return; }
    askG('Wake All Offline Devices?', 'Send Wake-on-LAN packet to <strong>' + tgs.length + '</strong> offline device(s)?<br><span style="color:#94a3b8;font-size:12px;">' + escHtml(tgs.map(function(s){ return s.name || s.mac; }).join(', ')) + '</span>', 'Wake All', '#3fb950', function() {
      var oC = window.confirm; window.confirm = function(){ return true; }; try { if (_oWakeAll) _oWakeAll(btn); } finally { window.confirm = oC; }
    });
  };
  window.resetBothTabsToDefault = function() { askG('Reset Theme Colors?', 'Reset all theme colors back to the default Merlin Slate theme?', 'Reset Theme', '#e3b341', function() { var oC = window.confirm; window.confirm = function(){ return true; }; try { if (_oRstThm) _oRstThm(); } finally { window.confirm = oC; } }); };
  window.saveCcColors = function(btn, rst) { if (rst && !window._ccSkipColRst) { askG('Reset Color Thresholds?', 'Reset all Wi-Fi &amp; Hardware color thresholds to default values?', 'Reset Defaults', '#e3b341', function() { window._ccSkipColRst = true; _oSvCol(btn, true); window._ccSkipColRst = false; }); return; } if (_oSvCol) _oSvCol(btn, rst); };
  window.saveDevRules = function(rst) { if (rst && !window._ccSkipDrRst) { askG('Reset Tuning Rules?', 'Reset all Auto-Detection &amp; Core Tuning Rules to default values?', 'Reset Defaults', '#e3b341', function() { window._ccSkipDrRst = true; _oSvDr(true); window._ccSkipDrRst = false; }); return; } if (_oSvDr) _oSvDr(rst); };
})();
(function(){
  var st = document.createElement('style');
  st.textContent = '#tabAdminLock .cc-sec-hint{display:inline-block;'
    + 'min-width:78px;text-align:right;flex-shrink:0;}';
  document.head.appendChild(st);
})();
(function(){
  var _oSyncNw = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw) _oSyncNw(j);
    var gwCb = document.getElementById('chkNetPtlGwifi'), box = document.getElementById('netPtlGwifiBox');
    if (!gwCb || !box || !j || window._gwDirty) return;
    var row = gwCb.parentNode.parentNode, svBtn = document.getElementById('btnNetPtlGwSave');
    row.style.cssText = 'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:10px 12px;margin:10px 0;border-radius:8px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;';
    if (svBtn && svBtn.parentNode === row) row.insertBefore(svBtn, box);
    box.style.cssText = 'width:100%;display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:8px;padding-top:9px;margin-top:2px;border-top:1px solid rgba(255,255,255,0.08);opacity:' + (gwCb.checked ? '1' : '0.42') + ';pointer-events:' + (gwCb.checked ? 'auto' : 'none') + ';';
    var list = j.gwifi_list || [], picked = String(j.portal_gwifi_id || '').split(',').filter(Boolean);
    box.innerHTML = '';
    list.forEach(function(g) {
      var on = (picked.indexOf(g.id) !== -1);
      var item = document.createElement('label');
      item.style.cssText = 'display:flex;justify-content:space-between;align-items:center;gap:10px;padding:8px 11px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid ' + (on ? 'rgba(56,189,248,0.45)' : '#30363d') + ';cursor:pointer;';
      var meta = [g.guest ? 'Guest Network' : 'Main Wi-Fi', g.node || 'Primary Router'].join(' • ');
      var inf = document.createElement('div');
      inf.innerHTML = '<div style="font-size:13px;font-weight:700;color:#f0f6fc;">' + escHtml(g.ssid) + '</div><div style="font-size:11.5px;color:#94a3b8;margin-top:2px;">' + escHtml(meta) + '</div>';
      var cb = document.createElement('input'); cb.type = 'checkbox'; cb.value = g.id; cb.checked = on; cb.style.display = 'none';
      var tr = document.createElement('span'); tr.style.cssText = 'position:relative;display:inline-block;width:36px;height:19px;border-radius:999px;background:' + (on ? '#488fad' : '#484f58') + ';transition:background .2s;flex-shrink:0;';
      var kn = document.createElement('span'); kn.style.cssText = 'position:absolute;top:2px;left:2px;width:15px;height:15px;border-radius:50%;background:#fff;transition:transform .2s;transform:' + (on ? 'translateX(17px)' : 'translateX(0px)') + ';';
      tr.appendChild(kn);
      cb.onchange = function() {
        window._gwDirty = true;
        tr.style.background = cb.checked ? '#488fad' : '#484f58';
        kn.style.transform = cb.checked ? 'translateX(17px)' : 'translateX(0px)';
        item.style.borderColor = cb.checked ? 'rgba(56,189,248,0.45)' : '#30363d';
      };
      item.appendChild(inf); item.appendChild(cb); item.appendChild(tr); box.appendChild(item);
    });
  };
})();
(function(){
  var _oSyncNw2 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw2) _oSyncNw2(j);
    var gwCb = document.getElementById('chkNetPtlGwifi'), box = document.getElementById('netPtlGwifiBox');
    if (!gwCb || !box) return;
    var row = gwCb.parentNode.parentNode, svBtn = document.getElementById('btnNetPtlGwSave');
    var pill = document.getElementById('netPtlGwPill'), hint = document.getElementById('netPtlGwHint');
    if (!pill) {
      pill = document.createElement('span'); pill.id = 'netPtlGwPill';
      gwCb.parentNode.parentNode.insertBefore(pill, svBtn || box);
    }
    if (!hint) {
      hint = document.createElement('span'); hint.id = 'netPtlGwHint';
      hint.className = 'cc-sec-hint';
      hint.style.cssText = 'font-size:11.5px;color:var(--cc-subtext);cursor:pointer;user-select:none;white-space:nowrap;';
      var rGrp = document.createElement('div');
      rGrp.style.cssText = 'display:inline-flex;align-items:center;gap:10px;margin-left:auto;';
      if (svBtn) rGrp.appendChild(svBtn);
      rGrp.appendChild(hint);
      row.insertBefore(rGrp, box);
      hint.onclick = function() {
        var col = localStorage.getItem('cc_ptl_gw_col') !== '0';
        localStorage.setItem('cc_ptl_gw_col', col ? '0' : '1');
        syncGwCurtain();
      };
    }
    function syncGwCurtain() {
      var col = localStorage.getItem('cc_ptl_gw_col') !== '0';
      var cnt = box.querySelectorAll('input:checked').length;
      var on = !!gwCb.checked;
      box.style.display = col ? 'none' : 'grid';
      hint.textContent = col ? '▶ Expand' : '▼ Collapse';
      pill.style.cssText = 'display:inline-flex;align-items:center;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;'
        + (on && cnt ? 'background:rgba(56,189,248,0.14);color:#79c0ff;border:1px solid rgba(56,189,248,0.4);'
          : (on ? 'background:rgba(210,153,34,0.16);color:#e3b341;border:1px solid #d29922;'
            : 'background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid #64748b;'));
      pill.textContent = !on ? 'Hidden on Portal' : (cnt ? (cnt + ' Wi-Fi Selected') : 'Enabled (0 Selected)');
    }
    gwCb.addEventListener('change', syncGwCurtain);
    box.addEventListener('change', syncGwCurtain);
    syncGwCurtain();
  };
})();
(function(){
  var _oSyncNw3 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw3) _oSyncNw3(j);
    var card = document.getElementById('netPortalCard'), sg = document.getElementById('netPtlStatsGrid'), gwCb = document.getElementById('chkNetPtlGwifi');
    if (!card || !sg || !gwCb) return;
    var topCol = document.getElementById('btnNetPtlCol');
    if (topCol) topCol.style.display = 'none';
    sg.style.display = 'flex';
    sg.style.marginBottom = '10px';
    var gwRow = gwCb.parentNode.parentNode;
    if (gwRow && sg.nextSibling !== gwRow) card.insertBefore(gwRow, sg.nextSibling);
  };
})();
(function(){
  var _oSyncNw4 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw4) _oSyncNw4(j);
    var hint = document.getElementById('netPtlGwHint'), svBtn = document.getElementById('btnNetPtlGwSave');
    if (hint && svBtn && hint.parentNode === svBtn.parentNode) {
      var rGrp = hint.parentNode;
      rGrp.style.cssText = 'display:flex;flex-direction:column;align-items:flex-end;gap:6px;margin-left:auto;';
      if (rGrp.firstChild !== hint) rGrp.insertBefore(hint, svBtn);
    }
  };
})();
(function(){
  var _oSyncNw5 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw5) _oSyncNw5(j);
    var gwCb = document.getElementById('chkNetPtlGwifi'), box = document.getElementById('netPtlGwifiBox');
    var hint = document.getElementById('netPtlGwHint'), svBtn = document.getElementById('btnNetPtlGwSave');
    if (!gwCb || !box || !hint || !svBtn) return;
    var subCard = box.parentNode;
    if (!subCard) return;
    subCard.style.cssText = 'padding:11px 13px;margin:10px 0;border-radius:8px;background:rgba(56,189,248,0.05);border:1px solid #3b434b;';
    var topHdr = document.getElementById('netPtlGwTopHdr');
    if (!topHdr) {
      topHdr = document.createElement('div');
      topHdr.id = 'netPtlGwTopHdr';
      topHdr.style.cssText = 'display:flex;justify-content:space-between;align-items:center;gap:10px;width:100%;';
      var lft = document.createElement('div');
      lft.style.cssText = 'display:flex;align-items:center;gap:10px;flex-wrap:wrap;';
      lft.appendChild(gwCb.parentNode);
      var pill = document.getElementById('netPtlGwPill');
      if (pill) lft.appendChild(pill);
      topHdr.appendChild(lft);
      topHdr.appendChild(hint);
      subCard.insertBefore(topHdr, subCard.firstChild);
    }
    var actRow = document.getElementById('netPtlGwActRow');
    if (!actRow) {
      actRow = document.createElement('div');
      actRow.id = 'netPtlGwActRow';
      actRow.style.cssText = 'display:flex;justify-content:flex-end;width:100%;margin-top:8px;';
      actRow.appendChild(svBtn);
      subCard.insertBefore(actRow, box);
    }
    var rGrp = document.getElementById('netPtlGwHint') ? null : null;
    Array.prototype.slice.call(subCard.children).forEach(function(ch) {
      if (ch !== topHdr && ch !== actRow && ch !== box && !ch.children.length) subCard.removeChild(ch);
    });
    box.style.marginTop = '8px';
  };
})();
(function(){
  var _oSyncNw6 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw6) _oSyncNw6(j);
    var card = document.getElementById('netPortalCard'), topCol = document.getElementById('btnNetPtlCol');
    var innerHint = document.getElementById('netPtlGwHint'), box = document.getElementById('netPtlGwifiBox');
    var topHdr = document.getElementById('netPtlGwTopHdr'), actRow = document.getElementById('netPtlGwActRow');
    var svBtn = document.getElementById('btnNetPtlGwSave');
    if (!card || !topCol || !box) return;
    if (innerHint) innerHint.style.display = 'none';
    if (topHdr && actRow && svBtn) {
      topHdr.appendChild(svBtn);
      actRow.style.display = 'none';
    }
    topCol.style.display = 'inline-block';
    function syncMainCol() {
      var col = localStorage.getItem('cc_ptl_gw_col') !== '0';
      box.style.display = col ? 'none' : 'grid';
      topCol.textContent = col ? '▶ Expand' : '▼ Collapse';
    }
    topCol.onclick = function(e) {
      e.stopPropagation();
      var col = localStorage.getItem('cc_ptl_gw_col') !== '0';
      localStorage.setItem('cc_ptl_gw_col', col ? '0' : '1');
      syncMainCol();
    };
    syncMainCol();
  };
})();
(function(){
  var _oSyncNw7 = window.syncNetPortalCard;
  window.syncNetPortalCard = function(j) {
    if (_oSyncNw7) _oSyncNw7(j);
    var gwCb = document.getElementById('chkNetPtlGwifi');
    if (!gwCb || !gwCb.parentNode) return;
    var lb = gwCb.parentNode;
    if (!lb.dataset.hintAdded) {
      lb.dataset.hintAdded = '1';
      var sp = document.createElement('span');
      sp.style.cssText = 'font-weight:400;font-size:12px;color:var(--cc-subtext);';
      sp.textContent = ' (Expand to select Wi-Fi(s))';
      lb.appendChild(sp);
    }
  };
})();
(function(){
  function mkAlGridSlide(on, onChg) {
    var lb = document.createElement('label');
    lb.style.cssText = 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;flex-shrink:0;';
    var cb = document.createElement('input'); cb.type = 'checkbox'; cb.checked = !!on; cb.style.display = 'none';
    var tr = document.createElement('span');
    tr.style.cssText = 'position:relative;display:inline-block;width:36px;height:19px;border-radius:999px;background:' + (on ? '#f85149' : '#484f58') + ';transition:background .2s;';
    var kn = document.createElement('span');
    kn.style.cssText = 'position:absolute;top:2px;left:2px;width:15px;height:15px;border-radius:50%;background:#fff;transition:transform .2s;transform:' + (on ? 'translateX(17px)' : 'translateX(0px)') + ';';
    tr.appendChild(kn); lb.appendChild(cb); lb.appendChild(tr);
    cb.onchange = function() {
      tr.style.background = cb.checked ? '#f85149' : '#484f58';
      kn.style.transform = cb.checked ? 'translateX(17px)' : 'translateX(0px)';
      if (onChg) onChg(cb.checked);
    };
    return lb;
  }
  function updateAlSectionPills() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    var s1 = inner.children[0], s2 = inner.children[1];
    var h1 = s1.children[0], h2 = s2.children[0];
    var mi = document.getElementById('alAllowMacsIn');
    var wlCnt = String((mi && mi.value) || '').split(',').filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/i.test(x.trim()); }).length;
    var vCnt = Object.keys(window._alVpnDenyMap || {}).length;
    if (h1 && h1.children[0]) {
      var p1 = document.getElementById('alSec1StatPill');
      if (!p1) { p1 = document.createElement('span'); p1.id = 'alSec1StatPill'; h1.children[0].appendChild(p1); }
      p1.style.cssText = 'display:inline-flex;align-items:center;margin-left:8px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;'
        + (wlCnt ? 'background:rgba(56,189,248,0.14);color:#79c0ff;border:1px solid rgba(56,189,248,0.4);' : 'background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid #64748b;');
      p1.textContent = wlCnt + ' Whitelisted';
    }
    if (h2 && h2.children[0]) {
      var p2 = document.getElementById('alSec2StatPill');
      if (!p2) { p2 = document.createElement('span'); p2.id = 'alSec2StatPill'; h2.children[0].appendChild(p2); }
      p2.style.cssText = 'display:inline-flex;align-items:center;margin-left:8px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;'
        + (vCnt ? 'background:rgba(248,81,73,0.16);color:#ff7b72;border:1px solid rgba(248,81,73,0.42);' : 'background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid #64748b;');
      p2.textContent = vCnt + ' Restricted';
    }
  }
  var _oSync2Col = window.alSyncAllowPills, _oVpn2Col = window.alRenderVpnList, _oLd2Col = window.loadAdminLockStatus;
  window.alSyncAllowPills = function() {
    if (_oSync2Col) _oSync2Col();
    var pb = document.getElementById('alAllowPillsBox'), mi = document.getElementById('alAllowMacsIn');
    if (!pb || !mi) return;
    pb.style.cssText = 'display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:8px;margin-bottom:8px;';
    var keys = String(mi.value || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x); });
    var nM = {}, iM = {};
    (window._alMacCatalog || []).forEach(function(d){ nM[d.mac] = d.name; iM[d.mac] = d.ip || ''; });
    var myMac = String(window._alClientMac || '').toUpperCase();
    pb.innerHTML = '';
    if (!keys.length) {
      pb.innerHTML = '<div style="padding:8px 11px;border-radius:7px;background:rgba(0,0,0,0.22);border:1px dashed #3b434b;font-size:12px;color:var(--cc-subtext);">No Trusted Admin Devices whitelisted yet.</div>';
    } else {
      keys.forEach(function(m) {
        var card = document.createElement('div');
        card.style.cssText = 'display:flex;justify-content:space-between;align-items:center;gap:10px;padding:8px 11px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid rgba(56,189,248,0.42);';
        var inf = document.createElement('div');
        var selfTag = (myMac && m === myMac) ? ' <span style="color:#3fb950;font-weight:800;">(This Device)</span>' : '';
        inf.innerHTML = '<div style="font-size:13px;font-weight:700;color:#f0f6fc;">' + escHtml(nM[m] || 'Trusted Device') + selfTag + '</div>'
          + '<div style="font-size:11.5px;color:#79c0ff;font-family:monospace;margin-top:2px;">' + m + (iM[m] ? ' &bull; ' + escHtml(iM[m]) : '') + '</div>';
        var rm = document.createElement('button'); rm.type = 'button'; rm.className = 'cc-btn';
        rm.style.cssText = 'padding:3px 9px;font-size:11px;background:rgba(248,81,73,0.16);border-color:rgba(248,81,73,0.42);color:#ff7b72;flex-shrink:0;';
        rm.textContent = 'Remove';
        rm.onclick = function() { window.alToggleAllowMac(m, false); };
        card.appendChild(inf); card.appendChild(rm); pb.appendChild(card);
      });
    }
    updateAlSectionPills();
  };
  window.alRenderVpnList = function() {
    if (_oVpn2Col) _oVpn2Col();
    var vb = document.getElementById('alVpnClientsBox');
    if (!vb) return;
    var q = ((document.getElementById('alVpnSearchIn')||{}).value || '').toLowerCase().trim();
    var list = (window._alVpnClients || []).filter(function(vc){ return !q || (vc.name + ' ' + vc.ip + ' ' + vc.srv + ' ' + vc.type).toLowerCase().indexOf(q) !== -1; });
    vb.style.cssText = 'display:grid;grid-template-columns:repeat(auto-fit,minmax(265px,1fr));gap:8px;margin-bottom:8px;';
    vb.innerHTML = '';
    if (!list.length) {
      vb.innerHTML = '<div style="padding:8px 11px;border-radius:7px;background:rgba(0,0,0,0.22);border:1px dashed #3b434b;font-size:12px;color:var(--cc-subtext);">' + ((window._alVpnClients || []).length ? 'No matching VPN clients.' : 'No active WireGuard, OpenVPN, or Instant Guard/IPsec peers detected.') + '</div>';
      updateAlSectionPills(); return;
    }
    list.forEach(function(vc) {
      var denied = !!(window._alVpnDenyMap && window._alVpnDenyMap[vc.ip]);
      var card = document.createElement('div');
      card.style.cssText = 'display:flex;justify-content:space-between;align-items:center;gap:10px;padding:8px 11px;border-radius:7px;background:rgba(0,0,0,0.24);border:1px solid ' + (denied ? 'rgba(248,81,73,0.45)' : '#30363d') + ';';
      var inf = document.createElement('div');
      var sub = [vc.srv, (vc.type === 'nostatic' ? 'Dynamic IP' : vc.ip)].join(' • ');
      inf.innerHTML = '<div style="font-size:13px;font-weight:700;color:#f0f6fc;">' + escHtml(vc.name) + '</div>'
        + '<div style="font-size:11.5px;color:#94a3b8;margin-top:2px;">' + escHtml(sub) + '</div>';
      card.appendChild(inf);
      if (vc.type === 'nostatic') {
        var nt = document.createElement('span'); nt.style.cssText = 'font-size:11px;color:#e3b341;text-align:right;';
        nt.textContent = 'Assign static IP'; card.appendChild(nt);
      } else {
        card.appendChild(mkAlGridSlide(denied, function(on) {
          if (on) window._alVpnDenyMap[vc.ip] = true; else delete window._alVpnDenyMap[vc.ip];
          card.style.borderColor = on ? 'rgba(248,81,73,0.45)' : '#30363d';
          updateAlSectionPills();
        }));
      }
      vb.appendChild(card);
    });
    updateAlSectionPills();
  };
  window.loadAdminLockStatus = function() {
    if (_oLd2Col) _oLd2Col();
    setTimeout(updateAlSectionPills, 120);
  };
  setTimeout(updateAlSectionPills, 200);
})();
(function(){
  function alignSec1TopRow() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 1) return;
    var s1 = inner.children[0], h1 = s1.children[0], ddWrap = document.getElementById('alAllowDdWrap');
    if (!h1 || !ddWrap || h1.dataset.sec1Aligned) return;
    h1.dataset.sec1Aligned = '1';
    h1.style.flexWrap = 'nowrap';
    var r1 = h1.children[1];
    if (r1) {
      r1.style.marginLeft = 'auto';
      r1.style.flexShrink = '0';
      var addBtn = r1.querySelector('button');
      if (addBtn) {
        var row = document.createElement('div');
        row.style.cssText = 'display:flex;gap:8px;align-items:center;margin-bottom:8px;';
        ddWrap.style.flex = '1';
        ddWrap.style.marginBottom = '0';
        addBtn.style.whiteSpace = 'nowrap';
        addBtn.style.flexShrink = '0';
        ddWrap.parentNode.insertBefore(row, ddWrap);
        row.appendChild(ddWrap);
        row.appendChild(addBtn);
      }
    }
  }
  var _oLdS1A = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdS1A) _oLdS1A();
    setTimeout(alignSec1TopRow, 100);
  };
  setTimeout(alignSec1TopRow, 200);
})();
(function(){
  function fixAlGridColSync() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    [
      { sec: inner.children[0], key: 'cc_al_sec1_col', gridId: 'alAllowPillsBox' },
      { sec: inner.children[1], key: 'cc_al_sec2_col', gridId: 'alVpnClientsBox' }
    ].forEach(function(cfg) {
      var hdr = cfg.sec.children[0], hint = hdr ? hdr.querySelector('.cc-sec-hint') : null;
      if (!hint) return;
      function applyState(isCol) {
        for (var i = 2; i < cfg.sec.children.length; i++) {
          var ch = cfg.sec.children[i];
          if (isCol) ch.style.display = 'none';
          else ch.style.display = (ch.id === cfg.gridId) ? 'grid' : (ch.id === 'alManMacWrap' ? 'block' : 'flex');
        }
        hint.textContent = isCol ? '▶ Expand' : '▼ Collapse';
      }
      hint.onclick = function(e) {
        e.stopPropagation();
        var nextCol = (hint.textContent.indexOf('Collapse') !== -1);
        try { localStorage.setItem(cfg.key, nextCol ? '1' : '0'); } catch(err){}
        applyState(nextCol);
      };
      var savedCol = false;
      try { savedCol = (localStorage.getItem(cfg.key) === '1'); } catch(err){}
      applyState(savedCol);
    });
  }
  var _oLdGridSync = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdGridSync) _oLdGridSync();
    setTimeout(fixAlGridColSync, 140);
    setTimeout(fixAlGridColSync, 420);
  };
  setTimeout(fixAlGridColSync, 250);
})();
(function(){
  var sEl = document.createElement('style');
  sEl.id = 'ccAlPreColCss';
  function syncPreColCss() {
    var c1 = false, c2 = false;
    try { c1 = localStorage.getItem('cc_al_sec1_col') === '1'; c2 = localStorage.getItem('cc_al_sec2_col') === '1'; } catch(e){}
    sEl.textContent = (c1 ? '#alCfgInner>div:nth-child(1)>*:nth-child(n+3){display:none !important;}' : '')
      + (c2 ? '#alCfgInner>div:nth-child(2)>*:nth-child(n+3){display:none !important;}' : '');
  }
  syncPreColCss();
  document.head.appendChild(sEl);
  window._syncAlPreColCss = syncPreColCss;
  var _oLdPre = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    syncPreColCss();
    if (_oLdPre) _oLdPre();
    setTimeout(function() {
      syncPreColCss();
      var inner = document.getElementById('alCfgInner');
      if (!inner || inner.children.length < 2) return;
      [0, 1].forEach(function(idx) {
        var hint = inner.children[idx].children[0] && inner.children[idx].children[0].querySelector('.cc-sec-hint');
        if (hint && !hint.dataset.cssWired) {
          hint.dataset.cssWired = '1';
          var origClk = hint.onclick;
          hint.onclick = function(e) { if (origClk) origClk.call(this, e); syncPreColCss(); };
        }
      });
    }, 150);
  };
})();
(function(){
  var _oLdSyncHdrs = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdSyncHdrs) _oLdSyncHdrs();
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    var s1 = inner.children[0], h1 = s1.children[0], ddWrap = document.getElementById('alAllowDdWrap');
    if (h1 && ddWrap && !h1.dataset.sec1Aligned) {
      h1.dataset.sec1Aligned = '1'; h1.style.flexWrap = 'nowrap';
      var r1 = h1.children[1], addBtn = r1 && r1.querySelector('button');
      if (r1) { r1.style.marginLeft = 'auto'; r1.style.flexShrink = '0'; }
      if (addBtn) {
        var row = document.createElement('div');
        row.style.cssText = 'display:flex;gap:8px;align-items:center;margin-bottom:8px;';
        ddWrap.style.flex = '1'; ddWrap.style.marginBottom = '0';
        addBtn.style.whiteSpace = 'nowrap'; addBtn.style.flexShrink = '0';
        ddWrap.parentNode.insertBefore(row, ddWrap); row.appendChild(ddWrap); row.appendChild(addBtn);
      }
    }
    var s2 = inner.children[1], h2 = s2.children[0], vSrch = document.getElementById('alVpnSearchIn'), vBox = document.getElementById('alVpnClientsBox');
    if (h2 && vSrch && vBox && !h2.dataset.aligned) {
      h2.dataset.aligned = '1'; h2.style.flexWrap = 'nowrap';
      if (h2.children[1]) h2.children[1].style.marginLeft = 'auto';
      vSrch.style.maxWidth = '100%'; vSrch.style.marginBottom = '8px';
      vSrch.placeholder = 'Search WireGuard, OpenVPN, IPsec, or Instant Guard devices...';
      s2.insertBefore(vSrch, vBox);
    }
    if (window._syncAlPreColCss) window._syncAlPreColCss();
  };
})();
(function(){
  var oldCss = document.getElementById('ccAlPreColCss');
  if (oldCss && oldCss.parentNode) oldCss.parentNode.removeChild(oldCss);
  window._syncAlPreColCss = function(){};
  function bindAlColClean() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    [
      { sec: inner.children[0], key: 'cc_al_sec1_col', gridId: 'alAllowPillsBox' },
      { sec: inner.children[1], key: 'cc_al_sec2_col', gridId: 'alVpnClientsBox' }
    ].forEach(function(cfg) {
      var hdr = cfg.sec.children[0], hint = hdr ? hdr.querySelector('.cc-sec-hint') : null;
      if (!hint) return;
      function setOpen(open) {
        for (var i = 2; i < cfg.sec.children.length; i++) {
          var ch = cfg.sec.children[i];
          if (!open) ch.style.display = 'none';
          else ch.style.display = (ch.id === cfg.gridId) ? 'grid' : (ch.id === 'alManMacWrap' ? 'block' : 'flex');
        }
        hint.textContent = open ? '▼ Collapse' : '▶ Expand';
      }
      hint.onclick = function(e) {
        e.stopPropagation();
        var open = (hint.textContent.indexOf('Expand') !== -1);
        try { localStorage.setItem(cfg.key, open ? '0' : '1'); } catch(err){}
        setOpen(open);
      };
      var open = true;
      try { if (localStorage.getItem(cfg.key) === '1') open = false; } catch(err){}
      setOpen(open);
    });
  }
  var _oLdBind = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdBind) _oLdBind();
    bindAlColClean();
    setTimeout(bindAlColClean, 160);
  };
  bindAlColClean();
})();
(function(){
  var s = document.createElement('style');
  s.id = 'ccAlFrame0Css';
  function updF0() {
    var c1 = false, c2 = false;
    try { c1 = localStorage.getItem('cc_al_sec1_col') === '1'; c2 = localStorage.getItem('cc_al_sec2_col') === '1'; } catch(e){}
    s.textContent = (c1 ? '#alCfgInner>div:nth-child(1)>*:nth-child(n+3){display:none;}' : '')
      + (c2 ? '#alCfgInner>div:nth-child(2)>*:nth-child(n+3){display:none;}' : '');
  }
  updF0();
  document.head.appendChild(s);
  var _oLdF0 = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    updF0();
    if (_oLdF0) _oLdF0();
  };
})();
(function(){
  var _oSpF = window.alSyncAllowPills, _oVpF = window.alRenderVpnList;
  function enforceAlCol() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 2) return;
    [
      { sec: inner.children[0], key: 'cc_al_sec1_col', gridId: 'alAllowPillsBox' },
      { sec: inner.children[1], key: 'cc_al_sec2_col', gridId: 'alVpnClientsBox' }
    ].forEach(function(cfg) {
      var col = false;
      try { col = localStorage.getItem(cfg.key) === '1'; } catch(e){}
      if (!col) return;
      for (var i = 2; i < cfg.sec.children.length; i++) cfg.sec.children[i].style.display = 'none';
    });
  }
  window.alSyncAllowPills = function() { if (_oSpF) _oSpF(); enforceAlCol(); };
  window.alRenderVpnList = function() { if (_oVpF) _oVpF(); enforceAlCol(); };
})();
(function(){
  var _oLdOv = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdOv) _oLdOv();
    var ov = document.getElementById('alVpnOverviewBox');
    if (ov && !ov.dataset.vpnNoteUpd) {
      ov.dataset.vpnNoteUpd = '1';
      ov.innerHTML = 'VPN tunnels remain <strong style="color:#3fb950;">open by default</strong> so your Admin VPN acts as a cellular fallback if you ever get locked out locally. Toggle <strong style="color:#ff7b72;">Restrict Access</strong> on any non-admin VPN peer below to block its Admin WebUI &amp; SSH access.<br><span style="font-size:12.5px;color:#94a3b8;"><strong>Static Peer IPs:</strong> <strong>WireGuard</strong> peers use static IPs automatically; for <strong>OpenVPN</strong>, assign a static IP under <em>VPN Server &rarr; Advanced Settings &rarr; Client-Specific Options</em>. <strong>IPsec, Instant Guard &amp; PPTP</strong> assign dynamic pool IPs in stock Merlin (unless pinned via custom <code>ipsec.postconf</code> / <code>ppp</code> scripts), so they appear when connected or can be restricted by IP/subnet below.</span>';
    }
  };
})();
(function(){
  var _oSyncKeepBlue = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    if (_oSyncKeepBlue) _oSyncKeepBlue();
    var pb = document.getElementById('alAllowPillsBox');
    if (!pb) return;
    Array.prototype.slice.call(pb.children).forEach(function(card) {
      if (!card.querySelector('button')) return;
      card.style.background = 'rgba(56,189,248,0.12)';
      card.style.border = '1px solid #38bdf8';
    });
  };
  setTimeout(window.alSyncAllowPills, 150);
})();
(function(){
  var _oSync3Line = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    if (_oSync3Line) _oSync3Line();
    var pb = document.getElementById('alAllowPillsBox');
    if (!pb) return;
    var iM = {};
    (window._alMacCatalog || []).forEach(function(d){ iM[d.mac] = d.ip || ''; });
    Array.prototype.slice.call(pb.children).forEach(function(card) {
      if (!card.querySelector('button')) return;
      card.style.background = 'rgba(56,189,248,0.12)';
      card.style.border = '1px solid #38bdf8';
      var inf = card.firstElementChild;
      if (!inf || inf.children.length < 2) return;
      var line2 = inf.children[1];
      var mMatch = (line2.textContent || '').match(/([0-9A-F]{2}:){5}[0-9A-F]{2}/i);
      if (!mMatch) return;
      var mac = mMatch[0].toUpperCase();
      var ip = iM[mac] || '';
      line2.innerHTML = '<div>' + mac + '</div>'
        + '<div style="color:' + (ip ? '#cbd5e1' : '#8b949e') + ';margin-top:2px;">'
        + (ip ? escHtml(ip) : 'No IP / Offline') + '</div>';
    });
  };
  setTimeout(window.alSyncAllowPills, 150);
})();
(function(){
  window._wolEmPin = window._wolEmPin || {};
  window._wolEmBatch = window._wolEmBatch || {};
  window._wolEmTmr = null;

  window.buildWolEmSelect = function(mac, curVal, kind) {
    var um = (mac || '').toUpperCase();
    var pin = window._wolEmPin[um];
    if (pin && Date.now() < pin.until) curVal = (kind === 'mon') ? pin.mon : pin.wol;
    var emTabOn = !!(window._ccTabModState && window._ccTabModState.email_tab);
    var emReady = !!window._lastEmReady;
    if (!emTabOn && !emReady) return '';
    var v = (curVal || '0');
    var lbl = (kind === 'mon') ? 'Power-On Monitor:' : 'WoL:';
    var profs = window._ccPoProfiles || [];
    var opts = '<option value="0"' + ((v === '0' || v === 'off' || !v) ? ' selected' : '') + '>Off</option>'
      + '<option value="admin"' + (v === 'admin' ? ' selected' : '') + '>All Admin</option>';
    profs.forEach(function(p) {
      opts += '<option value="' + p.id + '"' + (v === p.id ? ' selected' : '') + '>' + escHtml(p.name) + '</option>';
    });
    if (profs.length > 1) {
      opts += '<option value="all"' + ((v === 'all' || v === 'ALL') ? ' selected' : '') + '>All Profiles</option>';
    }
    var active = (v && v !== '0' && v !== 'off');
    var bCol = active ? 'rgba(56,189,248,0.45)' : '#3b434b';
    var lCol = active ? '#79c0ff' : '#94a3b8';
    return (kind === 'wol' ? '<strong style="font-size:13.5px;color:#e6edf3;margin-right:2px;min-width:158px;display:inline-block;">Email Notifications:</strong>' : '')
      + '<label style="display:inline-flex;align-items:center;gap:7px;padding:3px 9px;border-radius:7px;background:rgba(0,0,0,0.28);border:1px solid ' + bCol + ';font-size:12px;color:' + lCol + ';font-weight:600;">'
      + '<span style="white-space:nowrap;">' + lbl + '</span>'
      + '<select data-emmac="' + um + '" data-emkind="' + kind + '" onchange="window.saveWolDevEm(this.getAttribute(\'data-emmac\'),this)" style="background:#161b22;color:#f0f6fc;border:1px solid #48545a;border-radius:5px;padding:2px 7px;font-size:12px;min-width:132px;cursor:pointer;">'
      + opts + '</select></label>';
  };

  window._flushWolEmQ = function() {
    var keys = Object.keys(window._wolEmBatch);
    if (!keys.length) return;
    var items = keys.map(function(k) {
      var v = window._wolEmBatch[k];
      return k + '|' + v.ew + '|' + v.em;
    }).join(';');
    window._wolEmBatch = {};
    sendNodeCmd('wol_set_em|' + items, function() {
      if (typeof wolSetToast === 'function') {
        wolSetToast('Saved Email settings (' + keys.length + ' device' + (keys.length > 1 ? 's' : '') + ')');
      }
    });
  };

  window.saveWolDevEm = function(mac, selEl) {
    var um = (mac || '').toUpperCase();
    var row = selEl ? selEl.closest('tr') : null;
    var sels = row ? row.querySelectorAll('select[data-emmac]') : [];
    var ew = '0', em = '0';
    for (var i = 0; i < sels.length; i++) {
      if (sels[i].getAttribute('data-emkind') === 'wol') ew = sels[i].value || '0';
      if (sels[i].getAttribute('data-emkind') === 'mon') em = sels[i].value || '0';
    }
    if (window.lastWolData && window.lastWolData.saved) {
      window.lastWolData.saved.forEach(function(s) {
        if ((s.mac || '').toUpperCase() === um) { s.em_wol = ew; s.em_mon = em; }
      });
    }
    window._wolEmPin[um] = { wol: ew, mon: em, until: Date.now() + 5000 };
    window._wolEmBatch[um] = { ew: ew, em: em };
    var lbl = selEl ? selEl.closest('label') : null;
    if (lbl) {
      var act = (selEl.value && selEl.value !== '0');
      lbl.style.borderColor = act ? 'rgba(56,189,248,0.45)' : '#3b434b';
      lbl.style.color = act ? '#79c0ff' : '#94a3b8';
    }
    clearTimeout(window._wolEmTmr);
    window._wolEmTmr = setTimeout(window._flushWolEmQ, 400);
    if (typeof wolSetToast === 'function') wolSetToast('Saved Email preference for ' + um);
  };

  var _oRndWolEm = window.renderWolUI;
  window.renderWolUI = function() {
    if (_oRndWolEm) _oRndWolEm();
    var sv = (window.lastWolData && window.lastWolData.saved) || [];
    var subRows = document.querySelectorAll('#wolSavedRows tr.wol-sub');
    for (var i = 0; i < sv.length && i < subRows.length; i++) {
      var s = sv[i], td = subRows[i].firstElementChild;
      if (!td) continue;
      var poDiv = td.querySelector('div');
      if (poDiv) {
        var poLbl = poDiv.querySelector('strong');
        if (poLbl) { poLbl.style.minWidth = '158px'; poLbl.style.display = 'inline-block'; }
      }
      var oldEm = td.querySelector('.cc-wol-em-row');
      if (oldEm && oldEm.parentNode) oldEm.parentNode.removeChild(oldEm);
      var emHtml = window.buildWolEmSelect(s.mac, s.em_wol, 'wol') + window.buildWolEmSelect(s.mac, s.em_mon, 'mon');
      if (emHtml) {
        var emDiv = document.createElement('div');
        emDiv.className = 'cc-wol-em-row';
        emDiv.style.cssText = 'padding-left:18px;margin-top:7px;display:flex;flex-wrap:wrap;gap:10px;align-items:center;';
        emDiv.innerHTML = emHtml;
        td.appendChild(emDiv);
      }
    }
  };

  var _oMntEmP = window.mountSecPermsBox, _oEdEmP = window.editPoProfile, _oSvEmP = window.savePoProfileForm;
  window.mountSecPermsBox = function(frm, iS) {
    if (_oMntEmP) _oMntEmP(frm, iS);
    var row = document.querySelector('#poSecOnlyBox div');
    if (row && !document.getElementById('poPermEmWol')) {
      function mkCb(id, txt) {
        var lb = document.createElement('label');
        lb.style.cssText = 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;';
        var cb = document.createElement('input');
        cb.type = 'checkbox'; cb.id = id;
        cb.style.cssText = 'accent-color:#38bdf8;color-scheme:dark;width:15px;height:15px;margin:0;';
        lb.appendChild(cb); lb.appendChild(document.createTextNode(txt));
        return lb;
      }
      row.appendChild(mkCb('poPermEmWol', 'Allow Email WoL Result Alerts (SUCCESS / FAILED)'));
      row.appendChild(mkCb('poPermEmMon', 'Allow Email Manual PC Power-On Monitor Alerts'));
    }
  };

  window.editPoProfile = function(id, nm) {
    if (_oEdEmP) _oEdEmP(id, nm);
    var list = window._ccPoProfiles || [], prof = null;
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) { prof = list[i]; break; } }
    var pm = ',' + ((prof && prof.perms != null) ? prof.perms : 'wol,mon') + ',';
    var cEw = document.getElementById('poPermEmWol'), cEm = document.getElementById('poPermEmMon');
    if (cEw) cEw.checked = pm.indexOf(',em_wol,') >= 0;
    if (cEm) cEm.checked = pm.indexOf(',em_mon,') >= 0;
  };

  window.savePoProfileForm = function(btn) {
    var sb = document.getElementById('poSecOnlyBox');
    if (sb && sb.style.display !== 'none') {
      var id = (document.getElementById('poEditId').value || 'p1').trim();
      var nm = (document.getElementById('poEditName').value || '').trim() || 'User';
      var uk = (document.getElementById('poEditUser').value || '').trim();
      var pa = [];
      if ((document.getElementById('poPermWol')||{}).checked) pa.push('wol');
      if ((document.getElementById('poPermMon')||{}).checked) pa.push('mon');
      if ((document.getElementById('poPermEmWol')||{}).checked) pa.push('em_wol');
      if ((document.getElementById('poPermEmMon')||{}).checked) pa.push('em_mon');
      if ((document.getElementById('poPermWake')||{}).checked) pa.push('wake');
      if ((document.getElementById('poPermChpw')||{}).checked) pa.push('chpw');
      if ((document.getElementById('poPermSys')||{}).checked) pa.push('sys');
      if ((document.getElementById('poPermReq')||{}).checked) pa.push('req');
      var tsOn = !!(document.getElementById('poTsAllowChk')||{}).checked;
      var tsm = (tsOn ? ((document.getElementById('poEditTsMacs')||{}).value || '').trim() : '') || 'CLEAR';
      if (tsOn && tsm !== 'CLEAR') pa.push('ts');
      var mcs = ((document.getElementById('poEditMacs')||{}).value || '').trim();
      var em = ((document.getElementById('poEditEmail')||{}).value || '').trim() || 'CLEAR';
      var u = (document.getElementById('poAuthUsr')||{}).value || '';
      var pw = (document.getElementById('poAuthPwd')||{}).value || '';
      var on = !!(document.getElementById('poPtlAllowChk')||{}).checked;
      if (on && !u.trim()) { alert('Enter a Portal Username or turn off Allow Portal.'); return; }
      var prof = (window._ccPoProfiles || []).filter(function(x){ return x.id === id; })[0];
      if (on && u.trim() && !pw.trim() && !(prof && prof.has_pass)) {
        alert('Enter a Password / PIN for this new portal login.'); return;
      }
      if (u.trim()) {
        sendNodeCmd('po_ptl_auth|' + id + '|' + u.trim() + '|' + pw.trim(), function() {
          sendNodeCmd('po_ptl_en|' + id + '|' + (on ? '1' : '0'));
        });
      }
      window.poWaitCmd('po_prof_save|' + id + '|' + nm + '|' + uk + '||' + (pa.length ? pa.join(',') : 'none') + '|' + mcs + '|' + em + '|' + tsm, btn, 'Saving...');
      return;
    }
    if (_oSvEmP) _oSvEmP(btn);
  };

  var _oLdEmWol = window.loadEmailModStatus;
  window.loadEmailModStatus = function() {
    if (_oLdEmWol) _oLdEmWol();
    setTimeout(function() { if (typeof renderWolUI === 'function' && window.lastWolData) renderWolUI(); }, 350);
  };
})();
(function(){
  var _oMdlBox = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (_oMdlBox) _oMdlBox(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var box = ov.firstElementChild;
    box.style.overflow = 'hidden';
    var p = box.children[1];
    if (p) {
      p.style.width = '100%';
      p.style.maxWidth = '100%';
      p.style.boxSizing = 'border-box';
      p.querySelectorAll('div, code, strong, span').forEach(function(el) {
        if (el.tagName === 'DIV') el.style.width = '100%';
        el.style.maxWidth = '100%';
        el.style.boxSizing = 'border-box';
        el.style.overflowWrap = 'anywhere';
        el.style.wordBreak = 'break-word';
      });
    }
  };

  function wireWlEnableNoAnyway() {
    var sl1 = document.getElementById('chkAlWlEn');
    if (!sl1 || !sl1.parentNode || sl1.parentNode.dataset.noAnywayDone) return;
    sl1.parentNode.dataset.noAnywayDone = '1';
    sl1.parentNode.onclick = function(e) {
      e.preventDefault();
      if (window._alSaving || window._alFullSaving) return;
      var macIn = document.getElementById('alAllowMacsIn');
      if (sl1.checked) {
        window.ccShowStyledConfirm({
          title: 'Disable Trusted Admin Whitelist?', borderColor: '#38bdf8',
          body: 'Disabling the whitelist allows any device on your local LAN, Wi-Fi, or VLANs to reach Router & Managed Node Admin WebUI & SSH login pages.',
          buttons: [{ text: 'Disable Whitelist', color: '#ff7b72', onClick: function() {
            window._alWlEn = false;
            window._alPin = { wl: false, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(false);
            window.saveAdminLockSettings(null, null);
          }}]
        });
        return;
      }
      var curList = String((macIn && macIn.value) || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x); });
      var myMac = String(window._alClientMac || '').toUpperCase();
      var isListed = myMac && (curList.indexOf(myMac) !== -1);
      var ip = '';
      try { if (typeof login_ip_str === 'function') ip = login_ip_str(); else if (typeof login_ip_str !== 'undefined' && login_ip_str) ip = login_ip_str; } catch(ex) {}
      var isVpn = !!(ip && !myMac && (/^(10\.6\.|10\.8\.|10\.10\.10\.|10\.16\.|172\.(1[6-9]|2[0-9]|3[01])\.)/.test(ip)));
      var boxCss = 'width:100%;max-width:100%;box-sizing:border-box;padding:9px 11px;border-radius:7px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';

      if (curList.length === 0) {
        if (!myMac) {
          var noDetMsg = isVpn
            ? '<div style="' + boxCss + 'background:rgba(210,153,34,0.16);border:1px solid #d29922;color:#e3b341;"><strong>&#9888; Connected via VPN (' + escHtml(ip) + '):</strong> Device MAC addresses are not sent over Layer-3 VPN tunnels, so auto-detect could not identify this device.</div>You must select or manually enter at least one Trusted Admin MAC address in the whitelist before enabling.'
            : '<div style="' + boxCss + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Device Not Auto-Detected:</strong> Your current device MAC could not be auto-detected, and no devices are listed in the whitelist yet.</div>Please select or manually enter at least one Trusted Admin MAC address before enabling.';
          window.ccShowStyledConfirm({ title: 'Add a Whitelisted Device First', borderColor: '#e3b341', html: noDetMsg, buttons: new Array() });
          return;
        }
        var addFirstMsg = '<div style="' + boxCss + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Whitelist Empty:</strong> No devices are listed yet. Auto-detected your current device MAC as <code>' + myMac + '</code>.</div>Add this device to your whitelist to enable safely, or cancel to add devices manually first.';
        window.ccShowStyledConfirm({
          title: 'Add Current Device & Enable?', borderColor: '#38bdf8', html: addFirstMsg,
          buttons: [{ text: '+ Add This Device & Enable', refresh: true, onClick: function() {
            window.alToggleAllowMac(myMac, true);
            window._alWlEn = true;
            window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(true);
            window.saveAdminLockSettings(null, null);
          }}]
        });
        return;
      }

      var htmlBody = isListed
        ? '<div style="' + boxCss + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;"><strong>&#10004; Current Device Verified:</strong> <code>' + myMac + '</code> is in your whitelist.</div><strong>Reminder:</strong> Keep <em>Private Wi-Fi Address / Randomized MAC</em> turned <strong>OFF</strong> for your wireless or wired connection(s).'
        : '<div style="' + boxCss + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Lockout Risk:</strong> ' + (myMac ? ('Your current device (<code>' + myMac + '</code>) is <strong>NOT</strong> in your whitelist!') : (isVpn ? ('Connected via VPN (<code>' + escHtml(ip) + '</code>) &mdash; device MACs are not sent over VPN, so verify your local devices are listed below.') : 'Your current device MAC could not be auto-detected.')) + '</div>Enabling without adding your local device(s) will immediately block local Admin WebUI &amp; SSH access!';
      var btns = new Array();
      if (!isListed && myMac) {
        btns.push({ text: '+ Add This Device & Enable', refresh: true, onClick: function() {
          window.alToggleAllowMac(myMac, true);
          window._alWlEn = true;
          window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
          if (sl1.syncUI) sl1.syncUI(true);
          window.saveAdminLockSettings(null, null);
        }});
      }
      btns.push({ text: isListed ? 'Enable Whitelist' : 'Enable Anyway', color: isListed ? '#3fb950' : '#e3b341', onClick: function() {
        window._alWlEn = true;
        window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
        if (sl1.syncUI) sl1.syncUI(true);
        window.saveAdminLockSettings(null, null);
      }});
      window.ccShowStyledConfirm({
        title: isListed ? 'Enable Trusted Admin Whitelist?' : 'WARNING: Current Device Not Whitelisted!',
        borderColor: isListed ? '#38bdf8' : '#f85149', html: htmlBody, buttons: btns
      });
    };
  }

  var _oLdNoAny = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdNoAny) _oLdNoAny();
    setTimeout(wireWlEnableNoAnyway, 130);
  };
  setTimeout(wireWlEnableNoAnyway, 250);
})();
(function(){
  window.alAddCurrentDevice = function(btn) {
    var cm = window._alClientMac || '';
    if (!cm) {
      var ip = '';
      try { if (typeof login_ip_str === 'function') ip = login_ip_str(); else if (typeof login_ip_str !== 'undefined' && login_ip_str) ip = login_ip_str; } catch(e){}
      var cat = window._alMacCatalog || [];
      if (ip) { for (var i = 0; i < cat.length; i++) if (cat[i].ip === ip && cat[i].mac) { cm = cat[i].mac.toUpperCase(); break; } }
    }
    if (!cm) {
      window.ccShowStyledConfirm({
        title: 'Device MAC Not Auto-Detected', borderColor: '#e3b341',
        body: 'Could not auto-detect your device MAC (connected via VPN?). Select your device from the dropdown or enter its MAC address manually below.',
        buttons: new Array()
      });
      return;
    }
    window._alClientMac = cm;
    window.alToggleAllowMac(cm, true);
    if (btn) {
      if (typeof lockBtnW === 'function') lockBtnW(btn);
      var orig = btn.textContent;
      btn.textContent = 'Added!';
      setTimeout(function(){ btn.textContent = orig; }, 1400);
    }
  };

  function keepAddBtnLit() {
    var inner = document.getElementById('alCfgInner');
    if (!inner || inner.children.length < 1) return;
    var s1 = inner.children[0], ddWrap = document.getElementById('alAllowDdWrap');
    var addRow = ddWrap ? ddWrap.parentNode : null;
    if (addRow && addRow !== s1) {
      addRow.style.opacity = window._alFullSaving ? '0.45' : '1';
      addRow.style.pointerEvents = window._alFullSaving ? 'none' : 'auto';
      addRow.querySelectorAll('button').forEach(function(b) {
        b.disabled = !!window._alFullSaving;
        b.style.opacity = '1';
      });
    }
  }

  var _oMdlStep1 = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (opts && opts.title === 'Add Current Device & Enable?' && opts.html) {
      opts.html = opts.html
        .replace('background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;', 'background:rgba(56,189,248,0.12);border:1px solid #38bdf8;color:#79c0ff;')
        .replace('&#9888; Whitelist Empty:', '&#10004; Current Device Detected:');
    }
    if (_oMdlStep1) _oMdlStep1(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var box = ov.firstElementChild;
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    if (isMob) {
      var vv = window.visualViewport, sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth, vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var land = vw > vh, inv = 1 / sc;
      var maxW = Math.round(land ? Math.min(vw * 0.78, 660) : Math.min(vw * 0.95, 720));
      box.style.maxWidth = maxW + 'px';
      box.style.padding = Math.round((land ? 10 : 13) * inv) + 'px ' + Math.round(24 * inv) + 'px';
    }
    var p = box.children[1];
    if (p) {
      p.querySelectorAll('code').forEach(function(c) {
        c.style.whiteSpace = 'nowrap';
        c.style.wordBreak = 'normal';
        c.style.overflowWrap = 'normal';
        c.style.fontSize = '0.92em';
      });
    }
  };

  var _oLdLit = window.loadAdminLockStatus, _oSyncLit = window.alSyncAllowPills;
  window.loadAdminLockStatus = function() {
    if (_oLdLit) _oLdLit();
    setTimeout(keepAddBtnLit, 140);
  };
  window.alSyncAllowPills = function() {
    if (_oSyncLit) _oSyncLit();
    keepAddBtnLit();
  };
  setTimeout(keepAddBtnLit, 220);
})();
(function(){
  var _oMdlFinal = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (opts && opts.html) {
      var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
      var topLine = '<div style="color:#ff7b72;font-weight:700;text-align:center;letter-spacing:0.4px;margin-bottom:13px;">NO DEVICES LISTED YET.</div>';
      if (opts.title === 'Add Current Device & Enable?') {
        var mMatch = opts.html.match(/([0-9A-F]{2}:){5}[0-9A-F]{2}/i);
        var macTxt = mMatch ? mMatch[0].toUpperCase() : '';
        opts.borderColor = '#38bdf8';
        opts.html = topLine
          + '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;">'
          + '<strong>&#10004; Device Auto-Detected:</strong> <code style="white-space:nowrap;">' + macTxt + '</code></div>'
          + 'Add this device to your whitelist to enable safely, or cancel to add devices manually first.';
      } else if (opts.title === 'Add a Whitelisted Device First' && opts.html.indexOf('Connected via VPN') === -1) {
        opts.borderColor = '#38bdf8';
        opts.html = topLine
          + '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;">'
          + '<strong>&#9888; Auto detect can&#39;t detect your device. Please add manually before enabling!</strong></div>';
        opts.buttons = new Array();
      }
    }
    if (_oMdlFinal) _oMdlFinal(opts);
  };
})();
(function(){
  var _oMdlUni = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (_oMdlUni) _oMdlUni(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var box = ov.firstElementChild;
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    if (!isMob) return;
    function syncUni() {
      if (ov.style.display === 'none') return;
      var vv = window.visualViewport, sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth, vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var land = vw > vh, inv = 1 / sc;
      var baseW = Math.round(land ? Math.min(vw * sc * 0.76, 640) : Math.min(vw * sc * 0.96, 700));
      var maxW = Math.min(Math.round(baseW * inv), Math.max(260, Math.round(vw - 10)));
      ov.style.padding = Math.round(8 / sc) + 'px ' + Math.round(5 / sc) + 'px';
      box.style.maxWidth = maxW + 'px';
      box.style.width = maxW + 'px';
      box.style.padding = Math.round((land ? 10 : 12) * inv) + 'px ' + Math.round(14 * inv) + 'px';
    }
    syncUni();
    window.addEventListener('resize', syncUni);
    window.addEventListener('orientationchange', syncUni);
    if (window.visualViewport) {
      window.visualViewport.addEventListener('resize', syncUni);
      window.visualViewport.addEventListener('scroll', syncUni);
    }
  };
})();
(function(){
  var _oMdlDesk = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (_oMdlDesk) _oMdlDesk(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    if (!isMob) ov.firstElementChild.style.maxWidth = '480px';
  };
})();
(function(){
  var _oMdlRes = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (_oMdlRes) _oMdlRes(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var box = ov.firstElementChild;
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    if (!isMob) return;
    function fitRes() {
      if (ov.style.display === 'none') return;
      var vv = window.visualViewport, sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth, vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var land = vw > vh, inv = 1 / sc;
      var cssW = Math.round(land ? vh * sc : vw * sc);
      var ratio = Math.max(0.76, Math.min(1.05, cssW / 412));
      var tFs = Math.round((land ? 21 : 25) * ratio * inv);
      var bFs = Math.round((land ? 17 : 20) * ratio * inv);
      var btnFs = Math.round((land ? 14 : 16) * ratio * inv);
      box.style.maxHeight = Math.round(vh - 14) + 'px';
      box.style.overflowY = 'auto';
      var h = box.children[0], p = box.children[1], row = box.children[2];
      if (h) h.style.setProperty('font-size', tFs + 'px', 'important');
      if (p) p.style.setProperty('font-size', bFs + 'px', 'important');
      if (row) {
        row.querySelectorAll('button').forEach(function(b) {
          b.style.setProperty('font-size', btnFs + 'px', 'important');
        });
      }
    }
    fitRes();
    window.addEventListener('resize', fitRes);
    window.addEventListener('orientationchange', fitRes);
    if (window.visualViewport) {
      window.visualViewport.addEventListener('resize', fitRes);
      window.visualViewport.addEventListener('scroll', fitRes);
    }
  };
})();
(function(){
  window.ccDetectAdminClient = function() {
    var ip = '';
    try {
      if (typeof login_ip_str === 'function') ip = login_ip_str();
      else if (typeof login_ip_str !== 'undefined' && login_ip_str) ip = login_ip_str;
    } catch (e) {}
    if (!ip && window.httpApi && typeof httpApi.nvramGet === 'function') {
      try { ip = httpApi.nvramGet(['login_ip_str']).login_ip_str || ''; } catch (e) {}
    }
    var mac = '', cat = window._alMacCatalog || [];
    if (ip) {
      for (var i = 0; i < cat.length; i++) {
        if (cat[i].ip === ip && cat[i].mac) { mac = cat[i].mac.toUpperCase(); break; }
      }
      if (!mac && typeof allClients !== 'undefined' && Array.isArray(allClients)) {
        for (var j = 0; j < allClients.length; j++) {
          if (allClients[j].ip === ip && allClients[j].mac) { mac = allClients[j].mac.toUpperCase(); break; }
        }
      }
    }
    if (mac) window._alClientMac = mac;
    var lanIp = (window._lastPoJson && window._lastPoJson.lan_ip) || '';
    if (!lanIp) {
      var tList = (window._lastAlJson && window._lastAlJson.target_list) || [];
      if (tList[0] && tList[0].ip) lanIp = tList[0].ip;
    }
    var isVpn = false;
    if (ip && !mac) {
      if (/^(10\.6\.|10\.8\.|10\.10\.10\.|10\.16\.|172\.(1[6-9]|2[0-9]|3[01])\.)/.test(ip)) isVpn = true;
      else if (lanIp && ip.split('.').slice(0, 3).join('.') !== lanIp.split('.').slice(0, 3).join('.')) isVpn = true;
    }
    return { ip: ip, mac: mac || String(window._alClientMac || '').toUpperCase(), isVpn: isVpn };
  };

  window.alAddCurrentDevice = function(btn) {
    var det = window.ccDetectAdminClient();
    if (!det.mac) {
      var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
      var msg = det.isVpn
        ? '<div style="' + boxBase + 'background:rgba(210,153,34,0.16);border:1px solid #d29922;color:#e3b341;"><strong>&#9888; Connected via VPN (' + escHtml(det.ip) + '):</strong> Device MAC addresses are not transmitted over Layer-3 VPN tunnels.</div>Select your local device from the dropdown or enter its MAC address manually below.'
        : '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Auto detect can&#39;t detect your device.</strong></div>Select your device from the dropdown or enter its MAC address manually below.';
      window.ccShowStyledConfirm({ title: det.isVpn ? 'Connected via VPN' : 'Device Not Auto-Detected', borderColor: '#38bdf8', html: msg, buttons: new Array() });
      return;
    }
    window.alToggleAllowMac(det.mac, true);
    if (btn) {
      if (typeof lockBtnW === 'function') lockBtnW(btn);
      var orig = btn.textContent;
      btn.textContent = 'Added!';
      setTimeout(function(){ btn.textContent = orig; }, 1400);
    }
  };

  function wireUnifiedWlModal() {
    var sl1 = document.getElementById('chkAlWlEn');
    if (!sl1 || !sl1.parentNode || sl1.parentNode.dataset.unifiedWl) return;
    sl1.parentNode.dataset.unifiedWl = '1';
    sl1.parentNode.onclick = function(e) {
      e.preventDefault();
      if (window._alSaving || window._alFullSaving) return;
      var macIn = document.getElementById('alAllowMacsIn');
      if (sl1.checked) {
        window.ccShowStyledConfirm({
          title: 'Disable Trusted Admin Whitelist?', borderColor: '#38bdf8',
          body: 'Disabling the whitelist allows any device on your local LAN, Wi-Fi, or VLANs to reach Router & Managed Node Admin WebUI & SSH login pages.',
          buttons: [{ text: 'Disable Whitelist', color: '#ff7b72', onClick: function() {
            window._alWlEn = false;
            window._alPin = { wl: false, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(false);
            window.saveAdminLockSettings(null, null);
          }}]
        });
        return;
      }
      var curList = String((macIn && macIn.value) || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x); });
      var det = window.ccDetectAdminClient();
      var myMac = det.mac, isVpn = det.isVpn;
      var isListed = myMac && (curList.indexOf(myMac) !== -1);
      var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
      var topLine = '<div style="color:#ff7b72;font-weight:700;text-align:center;letter-spacing:0.4px;margin-bottom:13px;">NO DEVICES LISTED YET.</div>';

      if (curList.length === 0) {
        if (!myMac) {
          var noDetHtml = isVpn
            ? topLine + '<div style="' + boxBase + 'background:rgba(210,153,34,0.16);border:1px solid #d29922;color:#e3b341;"><strong>&#9888; Connected via VPN (' + escHtml(det.ip) + '):</strong> Device MAC addresses are not sent over Layer-3 VPN tunnels. Please add a local device MAC manually before enabling!</div>'
            : topLine + '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Auto detect can&#39;t detect your device. Please add manually before enabling!</strong></div>';
          window.ccShowStyledConfirm({ title: 'Add a Whitelisted Device First', borderColor: '#38bdf8', html: noDetHtml, buttons: new Array() });
          return;
        }
        var addFirstHtml = topLine
          + '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;">'
          + '<strong>&#10004; Device Auto-Detected:</strong> <code style="white-space:nowrap;">' + myMac + '</code></div>'
          + 'Add this device to your whitelist to enable safely, or cancel to add devices manually first.';
        window.ccShowStyledConfirm({
          title: 'Add Current Device & Enable?', borderColor: '#38bdf8', html: addFirstHtml,
          buttons: [{ text: '+ Add This Device & Enable', refresh: true, onClick: function() {
            window.alToggleAllowMac(myMac, true);
            window._alWlEn = true;
            window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
            if (sl1.syncUI) sl1.syncUI(true);
            window.saveAdminLockSettings(null, null);
          }}]
        });
        return;
      }

      var htmlBody = isListed
        ? '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;"><strong>&#10004; Current Device Verified:</strong> <code style="white-space:nowrap;">' + myMac + '</code> is in your whitelist.</div><strong>Reminder:</strong> Keep <em>Private Wi-Fi Address / Randomized MAC</em> turned <strong>OFF</strong> for your wireless or wired connection(s).'
        : '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Lockout Risk:</strong> ' + (myMac ? ('Your current device (<code style="white-space:nowrap;">' + myMac + '</code>) is <strong>NOT</strong> in your whitelist!') : (isVpn ? ('Connected via VPN (<code style="white-space:nowrap;">' + escHtml(det.ip) + '</code>) &mdash; device MACs are not sent over VPN, so verify your local devices are listed below.') : 'Your current device MAC could not be auto-detected.')) + '</div>Enabling without adding your local device(s) will immediately block local Admin WebUI &amp; SSH access!';
      var btns = new Array();
      if (!isListed && myMac) {
        btns.push({ text: '+ Add This Device & Enable', refresh: true, onClick: function() {
          window.alToggleAllowMac(myMac, true);
          window._alWlEn = true;
          window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
          if (sl1.syncUI) sl1.syncUI(true);
          window.saveAdminLockSettings(null, null);
        }});
      }
      btns.push({ text: isListed ? 'Enable Whitelist' : 'Enable Anyway', color: isListed ? '#3fb950' : '#e3b341', onClick: function() {
        window._alWlEn = true;
        window._alPin = { wl: true, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
        if (sl1.syncUI) sl1.syncUI(true);
        window.saveAdminLockSettings(null, null);
      }});
      window.ccShowStyledConfirm({
        title: isListed ? 'Enable Trusted Admin Whitelist?' : 'WARNING: Current Device Not Whitelisted!',
        borderColor: '#38bdf8', html: htmlBody, buttons: btns
      });
    };
  }

  var _oLdUniWl = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdUniWl) _oLdUniWl();
    window.ccDetectAdminClient();
    setTimeout(wireUnifiedWlModal, 140);
  };
  setTimeout(wireUnifiedWlModal, 240);
})();
(function(){
  var _oMdlHdr = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (_oMdlHdr) _oMdlHdr(opts);
    var ov = document.getElementById('ccUnifiedConfirmModal');
    if (!ov || !ov.firstElementChild) return;
    var box = ov.firstElementChild;
    var isMob = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent || '') || (window.innerWidth && window.innerWidth < 820);
    if (!isMob) return;
    function fitHdr() {
      if (ov.style.display === 'none') return;
      var vv = window.visualViewport, sc = (vv && vv.scale) ? vv.scale : 1;
      var vw = (vv && vv.width) ? vv.width : window.innerWidth, vh = (vv && vv.height) ? vv.height : window.innerHeight;
      var land = vw > vh, inv = 1 / sc;
      var cssW = Math.round(land ? vh * sc : vw * sc);
      var ratio = Math.max(0.76, Math.min(1.05, cssW / 412));
      var tFs = Math.round((land ? 19 : 22) * ratio * inv);
      var h = box.children[0];
      if (h) h.style.setProperty('font-size', tFs + 'px', 'important');
    }
    fitHdr();
    window.addEventListener('resize', fitHdr);
    window.addEventListener('orientationchange', fitHdr);
    if (window.visualViewport) {
      window.visualViewport.addEventListener('resize', fitHdr);
      window.visualViewport.addEventListener('scroll', fitHdr);
    }
  };
})();
(function(){
  function setAlVpnPeersLocked(busy) {
    var vb = document.getElementById('alVpnClientsBox');
    if (!vb) return;
    vb.querySelectorAll('label').forEach(function(lb) {
      lb.style.opacity = busy ? '0.42' : '1';
      lb.style.pointerEvents = busy ? 'none' : 'auto';
    });
  }

  var _oSyncCard = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    if (_oSyncCard) _oSyncCard();
    var pb = document.getElementById('alAllowPillsBox');
    if (!pb) return;
    var wlOn = !!window._alWlEn;
    Array.prototype.slice.call(pb.children).forEach(function(card) {
      var rm = card.querySelector('button');
      if (!rm) return;
      card.style.background = 'rgba(56,189,248,0.12)';
      card.style.border = '1px solid #38bdf8';
      card.style.opacity = wlOn ? '1' : '0.48';
      rm.style.opacity = '1';
      rm.style.filter = 'none';
    });
  };

  var _oVpnLive2 = window.alRenderVpnList;
  window.alRenderVpnList = function() {
    if (_oVpnLive2) _oVpnLive2();
    var vb = document.getElementById('alVpnClientsBox');
    if (!vb) return;
    var cards = Array.prototype.slice.call(vb.children);
    var q = ((document.getElementById('alVpnSearchIn')||{}).value || '').toLowerCase().trim();
    var list = (window._alVpnClients || []).filter(function(vc) {
      return !q || (vc.name + ' ' + vc.ip + ' ' + vc.srv + ' ' + vc.type).toLowerCase().indexOf(q) !== -1;
    });
    cards.forEach(function(card, idx) {
      var vc = list[idx];
      if (!vc || vc.type === 'nostatic') return;
      var lb = card.querySelector('label');
      var cb = lb ? lb.querySelector('input[type="checkbox"]') : null;
      if (!lb || !cb) return;
      if (window._alFullSaving) {
        lb.style.opacity = '0.42';
        lb.style.pointerEvents = 'none';
      }
      cb.onchange = function() {
        if (window._alFullSaving) { cb.checked = !cb.checked; return; }
        var on = !!cb.checked;
        var tr = lb.querySelector('span');
        var kn = tr ? tr.firstElementChild : null;
        if (tr) tr.style.background = on ? '#f85149' : '#484f58';
        if (kn) kn.style.transform = on ? 'translateX(17px)' : 'translateX(0px)';
        card.style.borderColor = on ? 'rgba(248,81,73,0.45)' : '#30363d';
        if (on) window._alVpnDenyMap[vc.ip] = true;
        else delete window._alVpnDenyMap[vc.ip];
        var vCnt = Object.keys(window._alVpnDenyMap || {}).length;
        var p2 = document.getElementById('alSec2StatPill');
        if (p2) {
          p2.style.cssText = 'display:inline-flex;align-items:center;margin-left:8px;padding:2px 9px;border-radius:999px;font-size:11px;font-weight:700;vertical-align:middle;'
            + (vCnt ? 'background:rgba(248,81,73,0.16);color:#ff7b72;border:1px solid rgba(248,81,73,0.42);' : 'background:rgba(148,163,184,0.14);color:#94a3b8;border:1px solid #64748b;');
          p2.textContent = vCnt + ' Restricted';
        }
        setAlVpnPeersLocked(true);
        window.saveAdminLockSettings(null, null);
      };
    });
  };

  var _oSvAlFin = window.saveAdminLockSettings;
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    setAlVpnPeersLocked(true);
    if (_oSvAlFin) _oSvAlFin(forceEn, sBtn);
    var mi = document.getElementById('alAllowMacsIn');
    var cnt = String((mi && mi.value) || '').split(',').filter(function(x){
      return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/i.test(x.trim());
    }).length;
    var mt = document.getElementById('alMetaSummary');
    if (mt) {
      mt.querySelectorAll('span').forEach(function(sp) {
        if ((sp.textContent || '').indexOf('Whitelisted Devices:') === 0) {
          sp.textContent = 'Whitelisted Devices: ' + cnt;
        }
      });
    }
    try { localStorage.setItem('cc_al_last_state', JSON.stringify({ wl: !!window._alWlEn, vpn: !!window._alVpnEn })); } catch(e){}
  };

  var _oLdAlFin = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (!window._alBootSynced) {
      window._alBootSynced = true;
      try {
        var sv = JSON.parse(localStorage.getItem('cc_al_last_state') || 'null');
        if (sv) {
          window._alWlEn = !!sv.wl;
          window._alVpnEn = !!sv.vpn;
          if (window._alWlSlide) window._alWlSlide.syncUI(window._alWlEn);
          if (window._alVpnSlide) window._alVpnSlide.syncUI(window._alVpnEn);
        }
      } catch(e){}
    }
    if (_oLdAlFin) _oLdAlFin();
    setTimeout(function() {
      setAlVpnPeersLocked(!!window._alFullSaving);
      window.alSyncAllowPills();
      try { localStorage.setItem('cc_al_last_state', JSON.stringify({ wl: !!window._alWlEn, vpn: !!window._alVpnEn })); } catch(e){}
    }, 180);
  };
})();
(function(){
  var _oNoDupPb = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    var pb = document.getElementById('alAllowPillsBox');
    var prev = pb ? pb.innerHTML : '';
    if (_oNoDupPb) _oNoDupPb();
    if (pb && pb.innerHTML === prev) return;
  };
})();
(function(){
  try {
    var dCache = JSON.parse(localStorage.getItem('cc_al_dev_cache') || '{}');
    if (dCache && typeof dCache === 'object') {
      window._alMacCatalog = Object.keys(dCache).map(function(m) {
        return { mac: m, name: dCache[m].name || m, ip: dCache[m].ip || '', st: 'Offline', prio: 9 };
      });
    }
  } catch (e) {}

  var _oCatSave = window.alLoadMacCatalog;
  window.alLoadMacCatalog = function() {
    if (_oCatSave) _oCatSave();
    setTimeout(function() {
      var cat = window._alMacCatalog || [];
      if (!cat.length) return;
      var obj = {};
      cat.forEach(function(d) {
        if (d.mac && d.name && d.name !== d.mac) obj[d.mac] = { name: d.name, ip: d.ip || '' };
      });
      try { localStorage.setItem('cc_al_dev_cache', JSON.stringify(obj)); } catch (e) {}
    }, 450);
  };

  function syncBootSwitches() {
    try {
      var sv = JSON.parse(localStorage.getItem('cc_al_last_state') || 'null');
      if (!sv) return;
      window._alWlEn = !!sv.wl;
      window._alVpnEn = !!sv.vpn;
      if (window._alWlSlide) window._alWlSlide.syncUI(window._alWlEn);
      if (window._alVpnSlide) window._alVpnSlide.syncUI(window._alVpnEn);
    } catch (e) {}
  }

  var _oLdBoot = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (!window._alFrame0Done) {
      window._alFrame0Done = true;
      syncBootSwitches();
    }
    if (_oLdBoot) _oLdBoot();
  };
  syncBootSwitches();
})();
(function(){
  try {
    var sv = JSON.parse(localStorage.getItem('cc_al_last_state') || 'null');
    if (sv) { window._alWlEn = !!sv.wl; window._alVpnEn = !!sv.vpn; }
  } catch (e) {}

  var _oLdRoot = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdRoot) _oLdRoot();
    if (!window._alDomBooted) {
      window._alDomBooted = true;
      try {
        var sv = JSON.parse(localStorage.getItem('cc_al_last_state') || 'null');
        if (sv) {
          window._alWlEn = !!sv.wl;
          window._alVpnEn = !!sv.vpn;
          [window._alWlSlide, window._alVpnSlide].forEach(function(cb) {
            if (!cb || !cb.parentNode) return;
            var tr = cb.parentNode.querySelector('span');
            var kn = tr ? tr.firstElementChild : null;
            if (tr) tr.style.transition = 'none';
            if (kn) kn.style.transition = 'none';
            cb.syncUI(cb.id === 'chkAlWlEn' ? window._alWlEn : window._alVpnEn);
            setTimeout(function() {
              if (tr) tr.style.transition = 'background .2s';
              if (kn) kn.style.transition = 'transform .2s';
            }, 80);
          });
        }
      } catch (e) {}
    }
  };

  var _oSyncRoot = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    var pb = document.getElementById('alAllowPillsBox'), mi = document.getElementById('alAllowMacsIn');
    if (pb && mi) {
      var macs = String(mi.value || '').toUpperCase().split(',').map(function(x){ return x.trim(); }).filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x); });
      var cat = window._alMacCatalog || [], nM = {}, iM = {};
      cat.forEach(function(d){ nM[d.mac] = d.name; iM[d.mac] = d.ip || ''; });
      var sig = JSON.stringify({ m: macs, n: macs.map(function(k){ return nM[k] || ''; }), i: macs.map(function(k){ return iM[k] || ''; }), w: !!window._alWlEn, c: window._alClientMac || '' });
      if (pb.dataset.renderedSig === sig && pb.children.length > 0) return;
      if (_oSyncRoot) _oSyncRoot();
      pb.dataset.renderedSig = sig;
      return;
    }
    if (_oSyncRoot) _oSyncRoot();
  };
})();
(function(){
  function forceAddRowLit() {
    var dd = document.getElementById('alAllowDdWrap');
    var row = dd ? dd.parentNode : null;
    if (!row || row.id === 'alCfgInner') return;
    row.style.opacity = window._alFullSaving ? '0.45' : '1';
    row.style.pointerEvents = window._alFullSaving ? 'none' : 'auto';
    row.querySelectorAll('button').forEach(function(b) {
      b.disabled = !!window._alFullSaving;
      b.style.opacity = '1';
    });
  }
  var _oSpLit = window.alSyncAllowPills, _oLdLit2 = window.loadAdminLockStatus;
  window.alSyncAllowPills = function() { if (_oSpLit) _oSpLit(); forceAddRowLit(); };
  window.loadAdminLockStatus = function() { if (_oLdLit2) _oLdLit2(); setTimeout(forceAddRowLit, 150); setTimeout(forceAddRowLit, 450); };
  setTimeout(forceAddRowLit, 200);
})();
(function(){
  function keepS1AddLit() {
    var dd = document.getElementById('alAllowDdWrap');
    var row = dd ? dd.parentNode : null;
    if (!row || row.id === 'alCfgInner') return;
    row.style.setProperty('opacity', window._alFullSaving ? '0.45' : '1', 'important');
    row.style.setProperty('pointer-events', window._alFullSaving ? 'none' : 'auto', 'important');
  }
  var _oSyncM = window._ccSyncMods;
  window._ccSyncMods = function() { if (_oSyncM) _oSyncM(); keepS1AddLit(); };
  setInterval(keepS1AddLit, 300);
  keepS1AddLit();
})();
(function(){
  function keepManMacLit() {
    var mw = document.getElementById('alManMacWrap');
    if (!mw) return;
    mw.style.setProperty('opacity', window._alFullSaving ? '0.45' : '1', 'important');
    mw.style.setProperty('pointer-events', window._alFullSaving ? 'none' : 'auto', 'important');
  }
  var _oSyncM2 = window._ccSyncMods;
  window._ccSyncMods = function() { if (_oSyncM2) _oSyncM2(); keepManMacLit(); };
  setInterval(keepManMacLit, 300);
  keepManMacLit();
})();
(function(){
  function keepAllS1AddControlsLit() {
    var busy = !!(window._alFullSaving || window._alSaving);
    var op = busy ? '0.45' : '1', pe = busy ? 'none' : 'auto';
    var dd = document.getElementById('alAllowDdWrap');
    if (dd) {
      dd.style.setProperty('opacity', op, 'important');
      dd.style.setProperty('pointer-events', pe, 'important');
      var p = dd.parentNode;
      if (p && p.children && p.children.length === 2 && p.querySelector('button')) {
        p.id = 'alTopAddRow';
        p.style.setProperty('opacity', op, 'important');
        p.style.setProperty('pointer-events', pe, 'important');
      }
    }
    var mw = document.getElementById('alManMacWrap');
    if (mw) {
      mw.style.setProperty('opacity', op, 'important');
      mw.style.setProperty('pointer-events', pe, 'important');
    }
  }
  setInterval(keepAllS1AddControlsLit, 120);
  keepAllS1AddControlsLit();
})();
(function(){
  var _oDetOrig = window.ccDetectAdminClient;
  window.ccDetectAdminClient = function() {
    var j = window._lastAlJson;
    if (j && (j.client_ip || j.client_is_vpn)) {
      var isV = !!j.client_is_vpn;
      var cm = isV ? '' : String(j.client_mac || '').toUpperCase();
      if (cm) window._alClientMac = cm;
      return { ip: j.client_ip || '', mac: cm, isVpn: isV };
    }
    return _oDetOrig ? _oDetOrig() : { ip: '', mac: '', isVpn: false };
  };
  var _oSwAlRefresh = window.switchMainTab;
  window.switchMainTab = function(t) {
    if (_oSwAlRefresh) _oSwAlRefresh(t);
    if (t === 'ADMINLOCK' && typeof pokeRouter === 'function') {
      pokeRouter('start_command_center_reapply_blocks');
      setTimeout(function(){ if (typeof window.loadAdminLockStatus === 'function') window.loadAdminLockStatus(); }, 900);
    }
  };
})();
(function(){
  function el(t,a,h){var e=document.createElement(t);if(a)for(var k in a){if(k==='style')e.style.cssText=a[k];else if(k==='className')e.className=a[k];else e.setAttribute(k,a[k]);}if(h!=null)e.innerHTML=h;return e;}
  function styleModBtn(btn, lbl, on) {
    if (!btn) return;
    btn.innerText = lbl + ': ' + (on ? 'Enabled' : 'Disabled');
    btn.style.borderColor = on ? '#3fb950' : '#f85149';
    btn.style.color = on ? '#3fb950' : '#ff7b72';
  }
  function setFlex(id, show) {
    var b = document.getElementById(id);
    if (b) b.style.setProperty('display', show ? 'inline-flex' : 'none', 'important');
  }
  function pickFallbackTab(st) {
    if (st.health_tab !== false) return 'HEALTH';
    if (st.devices_tab !== false) return 'DEVICES';
    return 'MODULES';
  }
  function mountCoreTabsCategory() {
    var pane = document.getElementById('tabModules');
    if (!pane || document.getElementById('modCatBody_core')) return;
    var sv = null; try { sv = localStorage.getItem('cc_mod_cat_core'); } catch(e) {}
    var isOpen = (sv === '0') ? false : true;
    var wrap = el('div', {style:'background:var(--cc-card);border:1px solid #48545a;border-top:3px solid #2dd4bf;border-radius:10px;margin-bottom:12px;overflow:hidden;'});
    var hdr = el('div', {style:'display:flex;justify-content:space-between;align-items:center;gap:10px;padding:11px 15px;cursor:pointer;background:rgba(255,255,255,0.03);user-select:none;'});
    hdr.onclick = function() { if (typeof window.ccToggleModCat === 'function') window.ccToggleModCat('core'); };
    var left = el('div', {style:'display:flex;align-items:center;gap:10px;flex-wrap:wrap;flex:1;'});
    left.appendChild(el('strong', {style:'color:#fff;font-size:15px;'}, 'Core Feature Tabs'));
    left.appendChild(el('span', {id:'modCatBadge_core', className:'badge b-reg', style:'margin:0;'}, '2 / 2 Active'));
    left.appendChild(el('div', {style:'width:100%;font-size:12.5px;color:var(--cc-subtext);margin-top:2px;'}, 'Primary router hardware health & live connected device telemetry tabs (enabled by default on fresh installs)'));
    var hint = el('span', {id:'modCatBtn_core', className:'cc-sec-hint', style:'font-size:11.5px;color:var(--cc-subtext);white-space:nowrap;flex-shrink:0;'}, isOpen ? '▼ Collapse' : '▶ Expand');
    hdr.appendChild(left); hdr.appendChild(hint);
    var body = el('div', {id:'modCatBody_core', style:'display:' + (isOpen ? 'block' : 'none') + ';padding:14px 15px;border-top:1px solid rgba(255,255,255,0.08);'});
    var mBox = 'background:rgba(26,32,40,0.72);border:1px solid #3b434b;border-radius:8px;padding:12px 14px;';
    var pillCss = 'display:inline-block;margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:#79c0ff;border:1px solid rgba(88,166,255,0.32);vertical-align:middle;';
    body.innerHTML = [
      '<div style="' + mBox + 'margin-bottom:10px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">',
      '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">Health &amp; Hardware Telemetry</strong>',
      '<span style="' + pillCss + '">Adds Top Tab: Health</span>',
      '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Monitors primary router &amp; managed node CPU/Wi-Fi temps, RAM/NVRAM/JFFS/USB storage health, installed services, and quick service diagnostics.</div></div>',
      '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">',
      '<button type="button" id="jmpModHlt" class="cc-btn" style="padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="switchMainTab(&quot;HEALTH&quot;)">Open Tab &rarr;</button>',
      '<button type="button" id="btnModHealthTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;health&quot;,this)">Health Tab: Enabled</button>',
      '</div></div>',
      '<div style="' + mBox + 'display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">',
      '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">Wi-Fi &amp; LAN Devices Telemetry</strong>',
      '<span style="' + pillCss + '">Adds Top Tab: Wi-Fi &amp; LAN Devices</span>',
      '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Live wireless &amp; wired client inventory with RSSI/SNR signal metrics, 24-hour stability drop tracking, offline device filter, custom labels, and per-client access blocks.</div></div>',
      '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">',
      '<button type="button" id="jmpModDev" class="cc-btn" style="padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="switchMainTab(&quot;DEVICES&quot;)">Open Tab &rarr;</button>',
      '<button type="button" id="btnModDevicesTab" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleTabModule(&quot;devices&quot;,this)">Devices Tab: Enabled</button>',
      '</div></div>'
    ].join('');
    wrap.appendChild(hdr); wrap.appendChild(body);
    var intro = pane.firstElementChild;
    if (intro && intro.nextSibling) pane.insertBefore(wrap, intro.nextSibling);
    else pane.appendChild(wrap);
  }
  function applyCoreTabsState(j) {
    mountCoreTabsCategory();
    var st = j || window._ccTabModState || {};
    var hOn = (st.health_tab !== false);
    var dOn = (st.devices_tab !== false);
    st.health_tab = hOn;
    st.devices_tab = dOn;
    window._ccTabModState = st;
    styleModBtn(document.getElementById('btnModHealthTab'), 'Health Tab', hOn);
    styleModBtn(document.getElementById('btnModDevicesTab'), 'Devices Tab', dOn);
    setFlex('mainTabHlt', hOn);
    setFlex('mainTabDev', dOn);
    setFlex('jmpModHlt', hOn);
    setFlex('jmpModDev', dOn);
    var cb = document.getElementById('modCatBadge_core');
    if (cb) {
      var cnt = (hOn ? 1 : 0) + (dOn ? 1 : 0);
      cb.className = 'badge ' + (cnt ? 'b-reg' : 'b-iot');
      cb.innerText = cnt + ' / 2 Active';
    }
    if (!dOn) {
      var ac = document.getElementById('chkAutoRef');
      if (ac && ac.checked) { ac.checked = false; if (typeof updateAutoRef === 'function') updateAutoRef(); }
    }
    var cur = window.activeMainTab || 'HEALTH';
    if ((cur === 'HEALTH' && !hOn) || (cur === 'DEVICES' && !dOn)) {
      if (typeof window.switchMainTab === 'function') window.switchMainTab(pickFallbackTab(st));
    }
  }
  var _oLmCore = window.loadTabModsStatus;
  window.loadTabModsStatus = function() {
    mountCoreTabsCategory();
    if (_oLmCore) _oLmCore();
    fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){ if (j) applyCoreTabsState(j); })
      .catch(function(){});
  };
  var _oSwCore = window.switchMainTab;
  window.switchMainTab = function(t) {
    var st = window._ccTabModState || {};
    if (t === 'HEALTH' && st.health_tab === false) t = pickFallbackTab(st);
    if (t === 'DEVICES' && st.devices_tab === false) t = pickFallbackTab(st);
    if (_oSwCore) _oSwCore(t);
  };
  var _oLandH = window.landHealthOnce;
  window.landHealthOnce = function() {
    if (window._ccTabModState && window._ccTabModState.health_tab === false) return;
    if (_oLandH) _oLandH();
  };
  var _oLoadD = window.loadData;
  window.loadData = function() {
    if (window._ccTabModState && window._ccTabModState.devices_tab === false && window.activeMainTab !== 'SETTINGS' && window.activeMainTab !== 'MODULES') return;
    if (_oLoadD) _oLoadD();
  };
  var _oTrigR = window.triggerRefresh;
  window.triggerRefresh = function() {
    var st = window._ccTabModState || {};
    if (window.activeMainTab === 'HEALTH' && st.health_tab === false) return;
    if (window.activeMainTab === 'DEVICES' && st.devices_tab === false) return;
    if (_oTrigR) _oTrigR();
  };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function(){ mountCoreTabsCategory(); window.loadTabModsStatus(); });
  else { mountCoreTabsCategory(); window.loadTabModsStatus(); }
})();
(function(){
  function runGitHubUpdate(cmd, btn, busyTxt) {
    var b1 = document.getElementById('btnChkUpd'), b2 = document.getElementById('btnForceUpd');
    if (btn && typeof lockBtnW === 'function') lockBtnW(btn);
    if (b1) b1.disabled = true;
    if (b2) b2.disabled = true;
    if (btn) btn.innerText = busyTxt || 'Updating...';
    var sub = document.getElementById('ccUpdSub');
    if (sub) sub.innerHTML = '<span style="color:#e3b341;">Downloading &amp; verifying SHA-256 checksums from GitHub...</span>';
    pokeRouter(cmd);
    setTimeout(function() { location.reload(); }, 6500);
  }

  window.forceCcUpdate = function(btn) {
    var curV = ((document.getElementById('ccVerBadge') || {}).innerText || 'v1.3.0').trim();
    var boxCss = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;background:rgba(56,189,248,0.10);border:1px solid #38bdf8;color:#79c0ff;overflow-wrap:anywhere;word-break:break-word;';
    var html = '<div style="' + boxCss + '"><strong>Force Reinstall (' + escHtml(curV) + '):</strong> Re-downloads all core scripts &amp; WebUI files directly from GitHub with full <code>SHA256SUMS</code> and <code>sh -n</code> syntax verification.</div>'
      + 'All saved settings, profiles, device labels, and SSH keys are preserved.';
    if (typeof window.ccShowStyledConfirm === 'function') {
      window.ccShowStyledConfirm({
        title: 'Force Reinstall from GitHub?', borderColor: '#38bdf8', html: html,
        buttons: [{ text: 'Force Reinstall Now', color: '#e3b341', onClick: function() {
          runGitHubUpdate('start_cc_d_forceupdate', btn, 'Reinstalling...');
        }}]
      });
    } else if (confirm('Force reinstall ccMerlin from GitHub now? All settings & keys are preserved.')) {
      runGitHubUpdate('start_cc_d_forceupdate', btn, 'Reinstalling...');
    }
  };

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
            runGitHubUpdate('start_cc_d_amtmupdate', btn, 'Updating...');
          }}]
        });
      } else if (confirm('Install ccMerlin v' + rv + ' from GitHub now?')) {
        runGitHubUpdate('start_cc_d_amtmupdate', btn, 'Updating...');
      }
      return;
    }
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.innerText = 'Checking...'; }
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
  };

  function enhanceUpdateCard() {
    var bChk = document.getElementById('btnChkUpd');
    if (!bChk || document.getElementById('btnForceUpd')) return;
    var card = bChk.parentNode;
    var ttl = card ? card.querySelector('strong') : null;
    if (ttl) ttl.textContent = 'Updates & Installation';
    var sub = document.getElementById('ccUpdSub');
    if (sub && sub.textContent.indexOf('Check GitHub') !== -1) {
      sub.textContent = 'Check GitHub for new releases or force reinstall the current release (preserves all settings).';
    }
    var btnRow = document.createElement('div');
    btnRow.style.cssText = 'display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-left:auto;';
    bChk.style.marginLeft = '0';
    var bForce = document.createElement('button');
    bForce.type = 'button';
    bForce.id = 'btnForceUpd';
    bForce.className = 'cc-btn';
    bForce.style.cssText = 'padding:5px 14px;font-size:13.5px;border-color:#d29922;color:#e3b341;';
    bForce.textContent = 'Force Reinstall';
    bForce.onclick = function() { window.forceCcUpdate(bForce); };
    card.appendChild(btnRow);
    btnRow.appendChild(bChk);
    btnRow.appendChild(bForce);
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', enhanceUpdateCard);
  else enhanceUpdateCard();
})();
(function(){
  function cmpSemver(cur, rem) {
    var a = String(cur || '').replace(/^v/i, '').split('.');
    var b = String(rem || '').replace(/^v/i, '').split('.');
    for (var i = 0; i < 3; i++) {
      var av = parseInt(a[i] || '0', 10) || 0;
      var bv = parseInt(b[i] || '0', 10) || 0;
      if (bv > av) return 1;
      if (bv < av) return -1;
    }
    return 0;
  }

  function runGitHubUpdate(cmd, btn, busyTxt) {
    var b1 = document.getElementById('btnChkUpd'), b2 = document.getElementById('btnForceUpd');
    if (btn && typeof lockBtnW === 'function') lockBtnW(btn);
    if (b1) b1.disabled = true;
    if (b2) b2.disabled = true;
    if (btn) btn.innerText = busyTxt || 'Updating...';
    var sub = document.getElementById('ccUpdSub');
    if (sub) sub.innerHTML = '<span style="color:#e3b341;">Downloading &amp; verifying SHA-256 checksums before applying...</span>';
    pokeRouter(cmd);
    setTimeout(function() { location.reload(); }, 6500);
  }

  window.forceCcUpdate = function(btn) {
    var origTxt = btn ? btn.textContent : 'Force Reinstall';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.textContent = 'Checking...'; }
    pokeRouter('start_cc_d_chkupdate');
    var tr = 0, tm = setInterval(function() {
      tr++;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j) {
          if ((j && j.remote) || tr >= 14) {
            clearInterval(tm);
            if (btn) { btn.disabled = false; btn.textContent = origTxt; }
            var curV = (j && j.cur) || ((document.getElementById('ccVerBadge') || {}).innerText || '1.3.0').replace(/^v/i, '').trim();
            var remV = (j && j.remote) || '';
            var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
            if (!remV) {
              if (typeof window.ccShowStyledConfirm === 'function') {
                window.ccShowStyledConfirm({
                  title: 'GitHub Unreachable', borderColor: '#38bdf8',
                  html: '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;">Could not reach GitHub to verify remote version or checksums. No files were changed.</div>',
                  buttons: new Array()
                });
              }
              return;
            }
            var diff = cmpSemver(curV, remV);
            var isDown = (diff < 0);
            var callout = isDown
              ? '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Version Mismatch (Downgrade Warning):</strong><br>Installed: <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> &rarr; GitHub: <code style="white-space:nowrap;">v' + escHtml(remV) + '</code></div>GitHub currently hosts an <strong>older</strong> version than what is installed on your router. Proceeding will downgrade your scripts to <strong>v' + escHtml(remV) + '</strong> (verified via <code>SHA256SUMS</code> &amp; <code>sh -n</code> before touching live files).'
              : '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;"><strong>&#10004; Version Verified:</strong> Installed <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> matches GitHub <code style="white-space:nowrap;">v' + escHtml(remV) + '</code>.</div>Re-downloads all core files into a staging folder and verifies <code>SHA256SUMS</code> + <code>sh -n</code> syntax before touching any live files. All settings &amp; SSH keys are preserved.';
            if (typeof window.ccShowStyledConfirm === 'function') {
              window.ccShowStyledConfirm({
                title: isDown ? ('Downgrade to v' + remV + '?') : ('Force Reinstall v' + remV + '?'),
                borderColor: '#38bdf8',
                html: callout,
                buttons: [{
                  text: isDown ? ('Downgrade to v' + remV) : 'Force Reinstall Now',
                  color: isDown ? '#ff7b72' : '#3fb950',
                  onClick: function() { runGitHubUpdate('start_cc_d_forceupdate', btn, isDown ? 'Downgrading...' : 'Reinstalling...'); }
                }]
              });
            }
          }
        }).catch(function(){});
    }, 550);
  };
})();
(function(){
  function showUpdProgressModal(titleTxt) {
    var ov = document.getElementById('ccUpdProgModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccUpdProgModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccUpdMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;">Updating ccMerlin</div>'
        + '<div id="ccUpdMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;">Initializing GitHub download...</div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccUpdMdlBar" style="height:100%;width:5%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.25s;"></div></div>'
        + '<div id="ccUpdMdlSub" style="font-size:11.5px;color:#94a3b8;margin-top:10px;">Verifying SHA256SUMS &amp; shell syntax before applying. Do not close this page.</div>'
        + '<button id="ccUpdMdlClose" type="button" class="cc-btn" style="display:none;margin:14px auto 0;padding:6px 18px;font-size:13px;" onclick="document.getElementById(\'ccUpdProgModal\').style.display=\'none\'">Close</button></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    var t = document.getElementById('ccUpdMdlTitle'), m = document.getElementById('ccUpdMdlTxt');
    var b = document.getElementById('ccUpdMdlBar'), s = document.getElementById('ccUpdMdlSub'), c = document.getElementById('ccUpdMdlClose');
    if (t) t.textContent = titleTxt || 'Updating ccMerlin';
    if (m) { m.style.color = '#cbd5e1'; m.textContent = 'Connecting to GitHub...'; }
    if (b) { b.style.width = '5%'; b.style.background = 'linear-gradient(90deg,#38bdf8,#3fb950)'; }
    if (s) s.style.display = '';
    if (c) c.style.display = 'none';
  }

  function runGitHubUpdateLive(cmd, btn, titleTxt) {
    var b1 = document.getElementById('btnChkUpd'), b2 = document.getElementById('btnForceUpd');
    if (b1) b1.disabled = true;
    if (b2) b2.disabled = true;
    showUpdProgressModal(titleTxt);
    pokeRouter(cmd);
    var tr = 0, tm = setInterval(function() {
      tr++;
      fetch('/user/cc_upd_status.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(st) {
          var m = document.getElementById('ccUpdMdlTxt'), b = document.getElementById('ccUpdMdlBar');
          var s = document.getElementById('ccUpdMdlSub'), c = document.getElementById('ccUpdMdlClose');
          if (st) {
            if (b && st.pct) b.style.width = st.pct + '%';
            if (m && st.msg) m.textContent = st.msg;
            if (st.done) {
              clearInterval(tm);
              if (b1) b1.disabled = false;
              if (b2) b2.disabled = false;
              if (st.ok) {
                if (m) m.style.color = '#3fb950';
                setTimeout(function() { location.reload(); }, 2000);
              } else {
                if (b) { b.style.width = '100%'; b.style.background = '#da3633'; }
                if (m) m.style.color = '#ff7b72';
                if (s) s.style.display = 'none';
                if (c) c.style.display = 'inline-block';
              }
            }
          } else if (tr >= 40) {
            clearInterval(tm);
            if (b1) b1.disabled = false;
            if (b2) b2.disabled = false;
            if (m) { m.style.color = '#e3b341'; m.textContent = 'Update finished — reloading page...'; }
            setTimeout(function() { location.reload(); }, 1200);
          }
        }).catch(function(){});
    }, 450);
  }

  var _oChkLive = window.checkCcUpdate;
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
            runGitHubUpdateLive('start_cc_d_amtmupdate', btn, 'Installing ccMerlin v' + rv);
          }}]
        });
      }
      return;
    }
    if (_oChkLive) _oChkLive(btn);
  };

  var _oForceLive = window.forceCcUpdate;
  window.forceCcUpdate = function(btn) {
    var origTxt = btn ? btn.textContent : 'Force Reinstall';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.textContent = 'Checking...'; }
    pokeRouter('start_cc_d_chkupdate');
    var tr = 0, tm = setInterval(function() {
      tr++;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j) {
          if ((j && j.remote) || tr >= 14) {
            clearInterval(tm);
            if (btn) { btn.disabled = false; btn.textContent = origTxt; }
            var curV = (j && j.cur) || ((document.getElementById('ccVerBadge') || {}).innerText || '1.3.0').replace(/^v/i, '').trim();
            var remV = (j && j.remote) || '';
            var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
            if (!remV) {
              if (typeof window.ccShowStyledConfirm === 'function') {
                window.ccShowStyledConfirm({
                  title: 'GitHub Unreachable', borderColor: '#38bdf8',
                  html: '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;">Could not reach GitHub to verify remote version or checksums. No files were changed.</div>',
                  buttons: new Array()
                });
              }
              return;
            }
            var a = String(curV).split('.'), b = String(remV).split('.'), diff = 0;
            for (var i = 0; i < 3; i++) { var av = parseInt(a[i]||'0',10)||0, bv = parseInt(b[i]||'0',10)||0; if (bv > av) { diff = 1; break; } if (bv < av) { diff = -1; break; } }
            var isDown = (diff < 0);
            var callout = isDown
              ? '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Version Mismatch (Downgrade Warning):</strong><br>Installed: <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> &rarr; GitHub: <code style="white-space:nowrap;">v' + escHtml(remV) + '</code></div>GitHub currently hosts an <strong>older</strong> version than what is installed on your router. Proceeding will downgrade your scripts to <strong>v' + escHtml(remV) + '</strong> (verified via <code>SHA256SUMS</code> &amp; <code>sh -n</code> before touching live files).'
              : '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;"><strong>&#10004; Version Verified:</strong> Installed <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> matches GitHub <code style="white-space:nowrap;">v' + escHtml(remV) + '</code>.</div>Re-downloads all core files into a staging folder and verifies <code>SHA256SUMS</code> + <code>sh -n</code> syntax before touching any live files. All settings &amp; SSH keys are preserved.';
            if (typeof window.ccShowStyledConfirm === 'function') {
              window.ccShowStyledConfirm({
                title: isDown ? ('Downgrade to v' + remV + '?') : ('Force Reinstall v' + remV + '?'),
                borderColor: '#38bdf8', html: callout,
                buttons: [{
                  text: isDown ? ('Downgrade to v' + remV) : 'Force Reinstall Now',
                  color: isDown ? '#ff7b72' : '#3fb950',
                  onClick: function() { runGitHubUpdateLive('start_cc_d_forceupdate', btn, isDown ? ('Downgrading to v' + remV) : ('Reinstalling ccMerlin v' + remV)); }
                }]
              });
            }
          }
        }).catch(function(){});
    }, 550);
  };
})();
(function(){
  window._setLockCnt = 0;
  window.ccLockSettingsPage = function(busy) {
    var root = document.getElementById('tabSettings');
    if (!root) return;
    if (busy) window._setLockCnt++;
    else window._setLockCnt = Math.max(0, window._setLockCnt - 1);
    var isLocked = window._setLockCnt > 0;
    if (root._setLockTmr) { clearTimeout(root._setLockTmr); root._setLockTmr = null; }
    root.querySelectorAll('button, input, select').forEach(function(el) {
      if (el.classList.contains('cc-nav-tab') || el.classList.contains('cc-sec-hint')) return;
      el.disabled = isLocked;
      el.style.pointerEvents = isLocked ? 'none' : '';
    });
    root.querySelectorAll('label.cc-btn').forEach(function(lb) {
      lb.style.opacity = isLocked ? '0.42' : '';
      lb.style.filter = isLocked ? 'grayscale(0.5)' : '';
      lb.style.pointerEvents = isLocked ? 'none' : '';
      lb.style.cursor = isLocked ? 'not-allowed' : 'pointer';
    });
    if (!isLocked) { var b1 = document.getElementById('btnChkUpd'); if (b1 && b1.innerText === 'Up to Date') b1.disabled = true;
      var b1 = document.getElementById('btnChkUpd');
      
    } else {
      root._setLockTmr = setTimeout(function() {
        window._setLockCnt = 0;
        window.ccLockSettingsPage(false);
      }, 18000);
    }
  };

  var _oChkS = window.checkCcUpdate;
  window.checkCcUpdate = function(btn) {
    var wasReady = !!(btn && btn.dataset.ready === '1');
    if (_oChkS) _oChkS(btn);
    if (!wasReady) {
      window.ccLockSettingsPage(true);
      var t = 0, tm = setInterval(function() {
        t++;
        var b1 = document.getElementById('btnChkUpd');
        if ((b1 && b1.innerText !== 'Checking...') || t >= 24) {
          clearInterval(tm);
          window.ccLockSettingsPage(false);
        }
      }, 250);
    }
  };

  var _oFrcS = window.forceCcUpdate;
  window.forceCcUpdate = function(btn) {
    window.ccLockSettingsPage(true);
    if (_oFrcS) _oFrcS(btn);
    var t = 0, tm = setInterval(function() {
      t++;
      var b2 = document.getElementById('btnForceUpd');
      var mdl = document.getElementById('ccUpdProgModal');
      var installing = !!(mdl && mdl.style.display === 'flex');
      if (!installing && ((b2 && b2.textContent !== 'Checking...') || t >= 24)) {
        clearInterval(tm);
        window.ccLockSettingsPage(false);
      }
    }, 250);
  };

  var _oDbgS = window.genDebugReport;
  window.genDebugReport = function() {
    window.ccLockSettingsPage(true);
    if (_oDbgS) _oDbgS();
    var t = 0, tm = setInterval(function() {
      t++;
      var box = document.getElementById('ccDebugBox');
      if ((box && box.value && box.value.indexOf('Generating debug report') === -1) || t >= 36) {
        clearInterval(tm);
        window.ccLockSettingsPage(false);
      }
    }, 350);
  };

  var _oBakS = window.dlCcSettingsBak;
  window.dlCcSettingsBak = function(btn) {
    window.ccLockSettingsPage(true);
    if (_oBakS) _oBakS(btn);
    var t = 0, tm = setInterval(function() {
      t++;
      if ((btn && btn.textContent === 'Download Settings Backup (.tar.gz)' && t > 2) || t >= 32) {
        clearInterval(tm);
        window.ccLockSettingsPage(false);
      }
    }, 350);
  };

  var _oTstN = window.testManagedNode;
  window.testManagedNode = function(ip) {
    window.ccLockSettingsPage(true);
    if (_oTstN) _oTstN(ip);
    var t = 0, tm = setInterval(function() {
      t++;
      var busyPill = false;
      document.querySelectorAll('.cc-node-status-pill').forEach(function(p) {
        if ((p.innerText || '').indexOf('Testing SSH') !== -1) busyPill = true;
      });
      if ((!busyPill && t > 3) || t >= 28) {
        clearInterval(tm);
        window.ccLockSettingsPage(false);
      }
    }, 350);
  };

  var _oPrgS = window.wolPurgeMacs;
  window.wolPurgeMacs = function(macArr, label, isAll) {
    if (_oPrgS) _oPrgS(macArr, label, isAll);
    setTimeout(function() {
      if (window._wolHoldUntil && Date.now() < window._wolHoldUntil) {
        window.ccLockSettingsPage(true);
        var waitMs = Math.max(800, window._wolHoldUntil - Date.now() + 300);
        setTimeout(function() { window.ccLockSettingsPage(false); }, waitMs);
      }
    }, 100);
  };
})();
(function(){
  function mountNtpModuleRow() {
    var netBody = document.getElementById('modCatBody_net');
    if (!netBody || document.getElementById('btnSetNtpMod')) return;
    var mBox = 'background:rgba(26,32,40,0.72);border:1px solid #3b434b;border-radius:8px;padding:12px 14px;';
    var pillCss = 'display:inline-block;margin-left:8px;padding:2px 8px;border-radius:999px;font-size:11px;font-weight:600;background:rgba(88,166,255,0.12);color:#79c0ff;border:1px solid rgba(88,166,255,0.32);vertical-align:middle;';
    var row = document.createElement('div');
    row.style.cssText = mBox + 'margin-top:10px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;';
    row.innerHTML = '<div style="flex:1;min-width:240px;"><strong style="color:#fff;font-size:15px;">Guest / IoT Dual-Stack NTP Relay (UDP:123)</strong>'
      + '<span style="' + pillCss + '">Adds Top Tab: Network Services</span>'
      + '<div style="font-size:13.5px;color:var(--cc-subtext);margin-top:5px;line-height:1.5;">Runs lightweight IPv4 &amp; IPv6 <code>socat</code> relays on isolated Guest/IoT/VPN bridges so smart devices sync time locally without WAN NTP leaks.</div></div>'
      + '<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;min-width:274px;flex-shrink:0;">'
      + '<button type="button" id="jmpModNtp" class="cc-btn" style="display:none;padding:5px 12px;font-size:12px;border-color:#38bdf8;color:#79c0ff;" onclick="switchMainTab(&quot;NETWORK&quot;)">Open Tab &rarr;</button>'
      + '<button type="button" id="btnSetNtpMod" class="cc-btn" style="padding:6px 14px;font-size:13px;min-width:176px;" onclick="toggleNtpModule(this)">NTP Relay: Loading...</button></div>';
    var v6Btn = document.getElementById('btnModIpv6Dns');
    var v6Row = v6Btn ? v6Btn.closest('div[style*="border-radius:8px"]') : null;
    if (v6Row && v6Row.parentNode === netBody) netBody.insertBefore(row, v6Row);
    else netBody.appendChild(row);
  }
  var _oNtpSt = window.loadNtpStatus;
  window.loadNtpStatus = function() {
    mountNtpModuleRow();
    if (_oNtpSt) _oNtpSt();
    setTimeout(function() { if (typeof window._ccSyncMods === 'function') window._ccSyncMods(); }, 180);
  };
  var _oSwNtp = window.switchMainTab;
  window.switchMainTab = function(t) {
    mountNtpModuleRow();
    if (_oSwNtp) _oSwNtp(t);
    if (t === 'MODULES' || t === 'NETWORK') window.loadNtpStatus();
  };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function(){ mountNtpModuleRow(); window.loadNtpStatus(); });
  else { mountNtpModuleRow(); window.loadNtpStatus(); }
})();
(function(){
  function placeNtpTop() {
    var netBody = document.getElementById('modCatBody_net');
    var ntpBtn = document.getElementById('btnSetNtpMod');
    var ntpRow = ntpBtn ? ntpBtn.closest('div[style*="border-radius:8px"]') : null;
    if (netBody && ntpRow && ntpRow.parentNode === netBody && netBody.firstElementChild !== ntpRow) {
      ntpRow.style.marginTop = '0';
      ntpRow.style.marginBottom = '10px';
      netBody.insertBefore(ntpRow, netBody.firstElementChild);
    }
  }
  var _oNtpTop = window.loadNtpStatus;
  window.loadNtpStatus = function() {
    if (_oNtpTop) _oNtpTop();
    placeNtpTop();
  };
  setTimeout(placeNtpTop, 120);
})();
(function(){
  function moveNtpFirst() {
    var netBody = document.getElementById('modCatBody_net');
    var el = document.getElementById('btnSetNtpMod');
    if (!netBody || !el) return;
    while (el && el.parentNode !== netBody) el = el.parentNode;
    if (el && el.parentNode === netBody && netBody.firstElementChild !== el) {
      el.style.marginTop = '0';
      el.style.marginBottom = '10px';
      netBody.insertBefore(el, netBody.firstElementChild);
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', moveNtpFirst);
  else moveNtpFirst();
  setTimeout(moveNtpFirst, 150);
  setTimeout(moveNtpFirst, 500);
})();
(function(){
  function polishModuleCards() {
    var bodies = ['modCatBody_core', 'modCatBody_sec', 'modCatBody_net', 'modCatBody_sys', 'modCatBody_alrt'];
    bodies.forEach(function(bid) {
      var body = document.getElementById(bid);
      if (!body) return;
      Array.prototype.slice.call(body.children).forEach(function(card) {
        if (card.dataset.cardPolished || card.children.length < 2) return;
        var left = card.children[0], right = card.children[1];
        var titleEl = left.querySelector('strong');
        var pillEl = left.querySelector('span');
        var descEl = left.querySelector('div');
        if (!titleEl || !pillEl || !descEl) return;
        card.dataset.cardPolished = '1';
        card.style.display = 'flex';
        card.style.flexDirection = 'column';
        card.style.alignItems = 'stretch';
        card.style.gap = '6px';

        var topRow = document.createElement('div');
        topRow.style.cssText = 'display:flex;align-items:center;flex-wrap:wrap;gap:8px;width:100%;';
        pillEl.style.marginLeft = '0';
        pillEl.style.whiteSpace = 'nowrap';
        topRow.appendChild(titleEl);
        topRow.appendChild(pillEl);

        var botRow = document.createElement('div');
        botRow.style.cssText = 'display:flex;justify-content:space-between;align-items:center;gap:12px;width:100%;';
        descEl.style.marginTop = '0';
        descEl.style.flex = '1';
        descEl.style.minWidth = '0';

        right.style.width = '274px';
        right.style.minWidth = '274px';
        right.style.maxWidth = '274px';
        right.style.flexShrink = '0';
        right.style.justifyContent = 'flex-end';

        botRow.appendChild(descEl);
        botRow.appendChild(right);

        card.innerHTML = '';
        card.appendChild(topRow);
        card.appendChild(botRow);
      });
    });
  }
  var _oLmPol = window.loadTabModsStatus, _oNtpPol = window.loadNtpStatus;
  window.loadTabModsStatus = function() { if (_oLmPol) _oLmPol(); setTimeout(polishModuleCards, 60); };
  window.loadNtpStatus = function() { if (_oNtpPol) _oNtpPol(); setTimeout(polishModuleCards, 60); };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', polishModuleCards);
  else polishModuleCards();
  setTimeout(polishModuleCards, 200);
  setTimeout(polishModuleCards, 600);
})();
(function(){
  var DESC_MAP = {
    btnModHealthTab: 'Monitors primary router &amp; managed node CPU/Wi-Fi temps, RAM/NVRAM/JFFS/USB storage health, and service diagnostics via local sysfs/<code>wl</code> and SSH (<code>dbclient</code>). Disabling hides the tab and pauses scheduled <code>ccMerlin_health</code> background polling.',
    btnModDevicesTab: 'Tracks live wireless &amp; wired clients with RSSI/SNR signal metrics, 24-hour stability drop tracking, offline filtering, custom labels, and per-client access blocks. Disabling hides the tab and pauses scheduled <code>ccMerlin_telemetry</code> polling.',
    btnSetAdminLockMod: 'Protects Router &amp; Managed Node(s) Admin WebUI and SSH ports via Layer-2 <code>ebtables</code> + Layer-3 <code>iptables</code>/<code>ip6tables</code> (<code>CC_ADMIN_LOCK</code> with instant <code>REJECT</code>) using a local/VLAN MAC whitelist and live VPN peer blacklist, enforced across boot and firewall reloads.',
    btnModPortalTab: 'Runs a supervised <code>socat</code> listener (<code>TCP:8099</code>) protected by fail-closed <code>CC_PORTAL</code> firewall rules (LAN &amp; VPN only; WAN &amp; Guest/IoT blocked) with salted SHA-256 logins, CSRF tokens, Wake PC buttons, Time Scheduling requests, and Wi-Fi QR cards.',
    btnModWolTab: 'Binds supervised <code>socat</code> <code>UDP:9</code> listeners across LAN &amp; VPN interfaces to intercept routed magic packets, verify whitelisted MACs, re-inject Layer-2 <code>ether-wake</code> + subnet broadcasts, and verify boot via ping/ARP.',
    btnModEmailTab: 'Dispatches customizable HTML router, node, &amp; USB health digests plus threshold/service alerts via <code>amtm</code> Mail and/or Pushover with per-agent cooldowns and automatic <code>syslog</code> root-cause correlation.',
    btnModPushoverTab: 'Enables multi-recipient Pushover notifications (router/node health, Time Schedule bypass, WoL results, &amp; manual PC Power-On monitoring) stored privately (<code>chmod 600</code>) and scrubbed from exports. Requires an Admin User Key &amp; App API Token.'
  };
  function enrichModuleDescriptions() {
    Object.keys(DESC_MAP).forEach(function(btnId) {
      var btn = document.getElementById(btnId);
      if (!btn || btn.dataset.descEnriched) return;
      var card = btn.parentNode && btn.parentNode.parentNode;
      var descEl = card ? card.querySelector('div') : null;
      if (descEl && descEl !== btn.parentNode) {
        btn.dataset.descEnriched = '1';
        descEl.innerHTML = DESC_MAP[btnId];
      }
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', enrichModuleDescriptions);
  else enrichModuleDescriptions();
  setTimeout(enrichModuleDescriptions, 250);
  setTimeout(enrichModuleDescriptions, 750);
})();
(function(){
  var DESC_MAP2 = {
    btnModHealthTab: 'Monitors primary router &amp; managed node CPU/Wi-Fi temps, RAM/NVRAM/JFFS/USB storage health, and service diagnostics via local sysfs/<code>wl</code> and SSH (<code>dbclient</code>). Disabling hides the tab and pauses scheduled <code>ccMerlin_health</code> background polling.',
    btnModDevicesTab: 'Tracks live wireless &amp; wired clients with RSSI/SNR signal metrics, 24-hour stability drop tracking, offline filtering, custom labels, and per-client access blocks. Disabling hides the tab and pauses scheduled <code>ccMerlin_telemetry</code> polling.',
    btnSetAdminLockMod: 'Protects Router &amp; Managed Node(s) Admin WebUI and SSH ports via Layer-2 <code>ebtables</code> + Layer-3 <code>iptables</code>/<code>ip6tables</code> (<code>CC_ADMIN_LOCK</code> with instant <code>REJECT</code>) using a local/VLAN MAC whitelist and live VPN peer blacklist, enforced across boot and firewall reloads.',
    btnModPortalTab: 'Runs a supervised <code>socat</code> listener (<code>TCP:8099</code>) protected by fail-closed <code>CC_PORTAL</code> firewall rules (LAN &amp; VPN only; WAN &amp; Guest/IoT blocked) with salted SHA-256 logins, CSRF tokens, Wake PC buttons, Time Scheduling requests, and Wi-Fi QR cards.',
    btnModWolTab: 'Binds supervised <code>socat</code> <code>UDP:9</code> listeners across LAN &amp; VPN interfaces to intercept routed magic packets, verify whitelisted MACs, re-inject Layer-2 <code>ether-wake</code> + subnet broadcasts, and verify boot via ping/ARP.',
    btnModEmailTab: 'Dispatches customizable HTML router, node, &amp; USB health digests plus threshold/service alerts via <code>amtm</code> Mail and/or Pushover with per-agent cooldowns and automatic <code>syslog</code> root-cause correlation.',
    btnModPushoverTab: 'Enables multi-recipient Pushover notifications (router/node health, Time Schedule bypass, WoL results, &amp; manual PC Power-On monitoring) stored privately (<code>chmod 600</code>) and scrubbed from exports. Requires an Admin User Key &amp; App API Token.'
  };
  function stackPillsAndSetDesc() {
    var bodies = ['modCatBody_core', 'modCatBody_sec', 'modCatBody_net', 'modCatBody_sys', 'modCatBody_alrt'];
    bodies.forEach(function(bid) {
      var body = document.getElementById(bid);
      if (!body) return;
      Array.prototype.slice.call(body.children).forEach(function(card) {
        if (card.children.length < 2) return;
        var topRow = card.children[0], botRow = card.children[1];
        if (topRow && topRow.querySelector('strong') && topRow.querySelector('span')) {
          topRow.style.flexDirection = 'column';
          topRow.style.alignItems = 'flex-start';
          topRow.style.gap = '4px';
        }
        var btn = botRow ? botRow.querySelector('button[id]') : null;
        var descEl = botRow ? botRow.firstElementChild : null;
        if (btn && descEl && DESC_MAP2[btn.id] && !btn.dataset.descV2) {
          btn.dataset.descV2 = '1';
          descEl.innerHTML = DESC_MAP2[btn.id];
        }
      });
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', stackPillsAndSetDesc);
  else stackPillsAndSetDesc();
  setTimeout(stackPillsAndSetDesc, 260);
  setTimeout(stackPillsAndSetDesc, 800);
})();
(function(){
  function resolveNodeLabel(act) {
    var tgt = String(act || '').split('_')[0];
    var card = document.querySelector('button[onclick*="nodeAction(\'' + act + '\'"]');
    if (card) {
      var box = card.closest('#hltAxeBox, .cc-sat-card');
      var nmEl = box ? box.querySelector('strong') : null;
      var roleEl = box ? box.querySelector('div[style*="font-weight:600"]') : null;
      if (nmEl) {
        var nm = nmEl.textContent.trim();
        var ipM = roleEl ? (roleEl.textContent || '').match(/\b\d+\.\d+\.\d+\.\d+\b/) : null;
        return nm;
      }
    }
    if (tgt === 'axe') return (typeof priRouterName !== 'undefined' && priRouterName) ? priRouterName : 'Primary Router';
    var sats = window.ccSatellites || [];
    var idx = parseInt(tgt.replace(/^sat/i, ''), 10) - 1;
    if (!isNaN(idx) && sats[idx]) return (sats[idx].name || tgt) ;
    return 'this router node';
  }

  window.nodeAction = function(act, label) {
    var isRbt = (String(act || '').indexOf('_reboot') !== -1);
    var nodeLbl = resolveNodeLabel(act);
    var title = isRbt ? ('Reboot ' + nodeLbl + '?') : ('Restart Wi-Fi on ' + nodeLbl + '?');
    var body = isRbt
      ? ('Reboot <strong>' + escHtml(nodeLbl) + '</strong> now? Active wired and wireless connections on this node will briefly drop while it restarts.')
      : ('Restart <strong>' + escHtml(label || 'Wi-Fi') + '</strong> on <strong>' + escHtml(nodeLbl) + '</strong> now?');
    window.ccShowStyledConfirm({
      title: title,
      borderColor: '#38bdf8',
      html: body,
      buttons: [{
        text: isRbt ? 'Reboot Now' : 'Restart Radio',
        color: isRbt ? '#ff7b72' : '#e3b341',
        onClick: function() {
          var st = document.getElementById('hltStatusMsg');
          if (st) st.innerText = 'Running ' + (label || act) + ' on ' + nodeLbl + '...';
          pokeRouter('start_cc_h_node_' + act).finally(function() {
            setTimeout(function() {
              loadHealth();
              if (st) {
                st.innerText = (label || act) + ' completed on ' + nodeLbl + '.';
                clearTimeout(window._hltMsgTmr);
                window._hltMsgTmr = setTimeout(function(){ if (st) st.innerText = ''; }, 3000);
              }
            }, 3500);
          });
        }
      }]
    });
  };
})();
(function(){
  var _oBldCard = window.buildNodeCardHtml;
  window.buildNodeCardHtml = function(n, fallbackName, nodeKey) {
    var html = _oBldCard ? _oBldCard(n, fallbackName, nodeKey) : '';
    if (nodeKey === 'axe') {
      var pIp = (n && n.ip) || (window._lastPoJson && window._lastPoJson.lan_ip) || '';
      if (!pIp) {
        var tList = (window._lastAlJson && window._lastAlJson.target_list) || [];
        if (tList[0] && tList[0].ip) pIp = tList[0].ip;
      }
      if (!pIp) {
        var elT = document.getElementById('ntpTargetIp');
        if (elT) pIp = (elT.textContent || '').split(':')[0].trim();
      }
      if (pIp && /^\d+\.\d+\.\d+\.\d+$/.test(pIp)) {
        html = html.replace('>Primary Router<', '>Primary Router &bull; ' + escHtml(pIp) + '<');
      }
    }
    return html;
  };

  function resolveNodeMeta(act) {
    var tgt = String(act || '').split('_')[0];
    var card = document.querySelector('button[onclick*="nodeAction(\'' + act + '\'"]');
    if (card) {
      var box = card.closest('#hltAxeBox, .cc-sat-card');
      var nmEl = box ? box.querySelector('strong') : null;
      var roleEl = box ? box.querySelector('div[style*="font-weight:600"]') : null;
      var nm = nmEl ? nmEl.textContent.trim() : '';
      var ipM = roleEl ? (roleEl.textContent || '').match(/\b\d+\.\d+\.\d+\.\d+\b/) : null;
      if (nm) return { name: nm, ip: ipM ? ipM[0] : '' };
    }
    if (tgt === 'axe') {
      var pIp = (window._lastPoJson && window._lastPoJson.lan_ip) || '';
      if (!pIp) {
        var tList = (window._lastAlJson && window._lastAlJson.target_list) || [];
        if (tList[0] && tList[0].ip) pIp = tList[0].ip;
      }
      return { name: (typeof priRouterName !== 'undefined' && priRouterName) ? priRouterName : 'Primary Router', ip: pIp };
    }
    var sats = window.ccSatellites || [];
    var idx = parseInt(tgt.replace(/^sat/i, ''), 10) - 1;
    if (!isNaN(idx) && sats[idx]) return { name: sats[idx].name || tgt, ip: sats[idx].ip || '' };
    return { name: 'this router node', ip: '' };
  }

  window.nodeAction = function(act, label) {
    var isRbt = (String(act || '').indexOf('_reboot') !== -1);
    var info = resolveNodeMeta(act);
    var targetRef = info.ip ? ('<strong>' + escHtml(info.ip) + '</strong>') : 'this node';
    var title = isRbt ? ('Reboot ' + info.name + '?') : ('Restart Wi-Fi on ' + info.name + '?');
    var body = isRbt
      ? ('Reboot ' + targetRef + ' now? Active wired and wireless connections on this node will briefly drop while it restarts.')
      : ('Restart <strong>' + escHtml(label || 'Wi-Fi') + '</strong> on ' + targetRef + ' now?');
    window.ccShowStyledConfirm({
      title: title,
      borderColor: '#38bdf8',
      html: body,
      buttons: [{
        text: isRbt ? 'Reboot Now' : 'Restart Radio',
        color: isRbt ? '#ff7b72' : '#e3b341',
        onClick: function() {
          var st = document.getElementById('hltStatusMsg');
          if (st) st.innerText = 'Running ' + (label || act) + ' on ' + info.name + '...';
          pokeRouter('start_cc_h_node_' + act).finally(function() {
            setTimeout(function() {
              loadHealth();
              if (st) {
                st.innerText = (label || act) + ' completed on ' + info.name + '.';
                clearTimeout(window._hltMsgTmr);
                window._hltMsgTmr = setTimeout(function(){ if (st) st.innerText = ''; }, 3000);
              }
            }, 3500);
          });
        }
      }]
    });
  };
})();
(function(){
  function showEl(id, disp) {
    var el = document.getElementById(id);
    if (!el) return;
    if (disp && disp !== 'none') el.style.setProperty('display', disp, 'important');
    else el.style.setProperty('display', 'none', 'important');
  }

  window.closeScriptEditor = function() {
    var box = document.getElementById('scriptEditorBox');
    if (box) {
      box.style.setProperty('display', 'none', 'important');
      document.body.appendChild(box);
    }
    document.querySelectorAll('#inlineScriptTr').forEach(function(tr) {
      if (tr.parentNode) tr.parentNode.removeChild(tr);
    });
    currentEditPath = '';
    currentEditIdx = -1;
    currentEditEditable = false;
  };

  var _oPopBak = window.populateBackupDropdown;
  window.populateBackupDropdown = function(spath, nodeKey) {
    if (_oPopBak) _oPopBak(spath, nodeKey);
    var sel = document.getElementById('selBackupRestore');
    var hasOpts = !!(sel && sel.options && sel.options.length > 1);
    showEl('selBackupRestore', hasOpts ? 'inline-block' : 'none');
    showEl('btnRestoreBak', hasOpts ? 'inline-flex' : 'none');
    showEl('btnDeleteBak', hasOpts ? 'inline-flex' : 'none');
  };

  var _oOpenSc = window.openScript;
  window.openScript = function(idx, editable) {
    if (_oOpenSc) _oOpenSc(idx, editable);
    if (!document.getElementById('inlineScriptTr')) return;
    var ed = !!editable;
    showEl('btnSaveScript', ed ? 'inline-flex' : 'none');
    showEl('btnUnlockHook', ed ? 'none' : 'inline-flex');
    showEl('hookCautionBox', ed ? 'none' : 'block');
    window.populateBackupDropdown(currentEditPath, currentEditNode);
  };

  var _oOpenCf = window.openConfig;
  window.openConfig = function(idx) {
    if (_oOpenCf) _oOpenCf(idx);
    if (!document.getElementById('inlineScriptTr')) return;
    showEl('btnSaveScript', 'inline-flex');
    showEl('btnUnlockHook', 'none');
    showEl('hookCautionBox', 'none');
    window.populateBackupDropdown(currentEditPath, currentEditNode);
  };

  var _oOpenLg = window.openLogViewer;
  window.openLogViewer = function(idx) {
    if (_oOpenLg) _oOpenLg(idx);
    if (!document.getElementById('inlineScriptTr')) return;
    showEl('btnSaveScript', 'none');
    showEl('btnUnlockHook', 'none');
    showEl('hookCautionBox', 'none');
    showEl('selBackupRestore', 'none');
    showEl('btnRestoreBak', 'none');
    showEl('btnDeleteBak', 'none');
  };

  var _oUnlk = window.unlockHookEdit;
  window.unlockHookEdit = function() {
    if (_oUnlk) _oUnlk();
    setTimeout(function() {
      if (currentEditEditable) {
        showEl('btnSaveScript', 'inline-flex');
        showEl('btnUnlockHook', 'none');
        window.populateBackupDropdown(currentEditPath, currentEditNode);
      }
    }, 60);
  };

  var _oPark = window.parkInlineDrawer;
  window.parkInlineDrawer = function(drawerEl, trId) {
    if (drawerEl && drawerEl.id === 'scriptEditorBox' && currentEditPath && document.getElementById('inlineScriptTr')) {
      return;
    }
    if (_oPark) _oPark(drawerEl, trId);
  };
})();
(function(){
  function enableEditorControls() {
    var box = document.getElementById('scriptEditorBox');
    if (!box) return;
    box.style.pointerEvents = 'auto';
    box.querySelectorAll('button, select, input').forEach(function(el) {
      el.disabled = false;
      el.style.pointerEvents = 'auto';
    });
    var clsBtn = box.querySelector('button[onclick*="closeScriptEditor"]');
    if (clsBtn && !clsBtn.dataset.stopWired) {
      clsBtn.dataset.stopWired = '1';
      clsBtn.onclick = function(ev) {
        if (ev) { ev.preventDefault(); ev.stopPropagation(); }
        window.closeScriptEditor();
      };
    }
  }

  var _oMntDrw = window.mountInlineDrawer;
  window.mountInlineDrawer = function(rowEl, drawerEl, trId, colSpan) {
    if (_oMntDrw) _oMntDrw(rowEl, drawerEl, trId, colSpan);
    if (drawerEl && drawerEl.id === 'scriptEditorBox') {
      enableEditorControls();
      setTimeout(enableEditorControls, 120);
    }
  };

  var _oLockSc = window.ccLockScope;
  window.ccLockScope = function(sel, busy, activeBtn) {
    if (_oLockSc) _oLockSc(sel, busy, activeBtn);
    enableEditorControls();
  };

  var _oUnlk2 = window.unlockHookEdit;
  window.unlockHookEdit = function() {
    if (_oUnlk2) _oUnlk2();
    setTimeout(enableEditorControls, 80);
  };
})();
(function(){
  function remountActiveEditor() {
    if (!currentEditPath || currentEditIdx < 0) return;
    var box = document.getElementById('scriptEditorBox');
    if (!box) return;
    var rowId = (currentEditIdx >= 2000) ? ('logRow_' + (currentEditIdx - 2000))
      : ((currentEditIdx >= 1000) ? ('cfgRow_' + (currentEditIdx - 1000)) : ('scrRow_' + currentEditIdx));
    var rowEl = document.getElementById(rowId);
    if (!rowEl) return;
    if (typeof window.mountInlineDrawer === 'function') {
      window.mountInlineDrawer(rowEl, box, 'inlineScriptTr', 3);
    }
    if (typeof window.populateBackupDropdown === 'function') {
      window.populateBackupDropdown(currentEditPath, currentEditNode);
    }
    var ed = !!currentEditEditable;
    var sBtn = document.getElementById('btnSaveScript');
    var uBtn = document.getElementById('btnUnlockHook');
    var cBox = document.getElementById('hookCautionBox');
    if (sBtn) sBtn.style.setProperty('display', ed ? 'inline-flex' : 'none', 'important');
    if (uBtn) uBtn.style.setProperty('display', ed ? 'none' : 'inline-flex', 'important');
    if (cBox) cBox.style.setProperty('display', ed ? 'none' : 'block', 'important');
    box.style.pointerEvents = 'auto';
    box.querySelectorAll('button, select, input, textarea').forEach(function(el) {
      el.disabled = false;
      el.style.pointerEvents = 'auto';
    });
  }

  var _oParkKeep = window.parkInlineDrawer;
  window.parkInlineDrawer = function(drawerEl, trId) {
    if (drawerEl && drawerEl.id === 'scriptEditorBox' && currentEditPath) {
      drawerEl.style.setProperty('display', 'none', 'important');
      document.body.appendChild(drawerEl);
      var oldTr = document.getElementById(trId);
      if (oldTr && oldTr.parentNode) oldTr.parentNode.removeChild(oldTr);
      return;
    }
    if (_oParkKeep) _oParkKeep(drawerEl, trId);
  };

  var _oRerenderHlt = window.renderHltRows;
  window.renderHltRows = function(list) {
    if (_oRerenderHlt) _oRerenderHlt(list);
    setTimeout(remountActiveEditor, 30);
  };

  var _oSaveSc = window.saveScriptNow;
  window.saveScriptNow = function() {
    if (_oSaveSc) _oSaveSc();
    setTimeout(function() {
      if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabScripts', false);
      remountActiveEditor();
    }, 2400);
  };
})();
(function(){
  function showScriptSaveModal(filePath) {
    var ov = document.getElementById('ccScriptSaveModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccScriptSaveModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccScMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;">Saving &amp; Validating Script</div>'
        + '<div id="ccScMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;">Preparing upload...</div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccScMdlBar" style="height:100%;width:8%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.22s;"></div></div>'
        + '<div id="ccScMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;">Please wait &mdash; do not refresh or close this page while saving.</div>'
        + '<button id="ccScMdlClose" type="button" class="cc-btn" style="display:none;margin:14px auto 0;padding:6px 18px;font-size:13px;" onclick="document.getElementById(\'ccScriptSaveModal\').style.display=\'none\'">Close</button></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    var t = document.getElementById('ccScMdlTitle'), m = document.getElementById('ccScMdlTxt');
    var b = document.getElementById('ccScMdlBar'), s = document.getElementById('ccScMdlSub'), c = document.getElementById('ccScMdlClose');
    if (t) t.textContent = 'Saving ' + ((filePath || '').split('/').pop() || 'File');
    if (m) { m.style.color = '#cbd5e1'; m.textContent = 'Uploading file chunks...'; }
    if (b) { b.style.width = '8%'; b.style.background = 'linear-gradient(90deg,#38bdf8,#3fb950)'; }
    if (s) s.style.display = '';
    if (c) c.style.display = 'none';
  }

  function keepEditorMounted() {
    if (!currentEditPath || currentEditIdx < 0) return;
    var box = document.getElementById('scriptEditorBox');
    if (!box) return;
    var rowId = (currentEditIdx >= 2000) ? ('logRow_' + (currentEditIdx - 2000))
      : ((currentEditIdx >= 1000) ? ('cfgRow_' + (currentEditIdx - 1000)) : ('scrRow_' + currentEditIdx));
    var rowEl = document.getElementById(rowId);
    if (!rowEl) return;
    if (typeof window.mountInlineDrawer === 'function') {
      window.mountInlineDrawer(rowEl, box, 'inlineScriptTr', 3);
    }
    if (typeof window.populateBackupDropdown === 'function') {
      window.populateBackupDropdown(currentEditPath, currentEditNode);
    }
    var ed = !!currentEditEditable;
    var sBtn = document.getElementById('btnSaveScript');
    var uBtn = document.getElementById('btnUnlockHook');
    var cBox = document.getElementById('hookCautionBox');
    if (sBtn) sBtn.style.setProperty('display', ed ? 'inline-flex' : 'none', 'important');
    if (uBtn) uBtn.style.setProperty('display', ed ? 'none' : 'inline-flex', 'important');
    if (cBox) cBox.style.setProperty('display', ed ? 'none' : 'block', 'important');
    box.style.pointerEvents = 'auto';
    box.querySelectorAll('button, select, input, textarea').forEach(function(el) {
      el.disabled = false;
      el.style.pointerEvents = 'auto';
    });
  }

  var _oRenderLogs = window.renderHltLogs;
  window.renderHltLogs = function(list) {
    if (_oRenderLogs) _oRenderLogs(list);
    setTimeout(keepEditorMounted, 25);
  };

  function executeScriptSave() {
    var ta = document.getElementById('scriptEditorArea');
    var msg = document.getElementById('scriptSaveMsg');
    var sBtn = document.getElementById('btnSaveScript');
    var raw = String((ta && ta.value) || '').replace(/\r\n/g, '\n').replace(/\r/g, '\n');
    var utf8 = unescape(encodeURIComponent(raw)), hex = '';
    for (var hi = 0; hi < utf8.length; hi++) hex += ('0' + utf8.charCodeAt(hi).toString(16)).slice(-2);
    var rid = 'r' + (Date.now() % 10000);
    if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabScripts', true, sBtn);
    if (sBtn) { if (typeof lockBtnW === 'function') lockBtnW(sBtn); sBtn.disabled = true; sBtn.innerText = 'Saving...'; }
    showScriptSaveModal(currentEditPath);
    var chunks = [];
    for (var i = 0; i < hex.length; i += 32) chunks.push(hex.slice(i, i + 32));
    if (!chunks.length) chunks.push('');

    function finishUnlock(ok, resMsg) {
      if (typeof window.ccLockScope === 'function') window.ccLockScope('#tabScripts', false);
      if (sBtn) {
        sBtn.disabled = false;
        sBtn.innerText = ok ? 'Saved!' : 'Backup & Save Script';
        if (ok) setTimeout(function(){ if (sBtn) sBtn.innerText = 'Backup & Save Script'; }, 2200);
      }
      if (msg) {
        msg.style.color = ok ? '#56d364' : '#ff7b72';
        msg.innerText = resMsg || '';
      }
      keepEditorMounted();
    }

    (function sendChk(idx) {
      var mTxt = document.getElementById('ccScMdlTxt'), mBar = document.getElementById('ccScMdlBar');
      if (idx < chunks.length) {
        var pct = Math.min(72, Math.round(8 + ((idx + 1) / chunks.length) * 64));
        if (mTxt) mTxt.textContent = 'Uploading file chunks (' + (idx + 1) + ' / ' + chunks.length + ')...';
        if (mBar) mBar.style.width = pct + '%';
        pokeRouter('start_cc_h_chunk_' + rid + '_' + idx + '_' + chunks[idx]).finally(function() {
          setTimeout(function(){ sendChk(idx + 1); }, 55);
        });
      } else {
        if (mTxt) mTxt.textContent = 'Validating syntax (sh -n) & creating timestamped backup...';
        if (mBar) mBar.style.width = '86%';
        setTimeout(function() {
          pokeRouter('start_cc_h_save_' + rid + '_' + currentEditIdx + '_' + chunks.length);
          var tries = 0;
          var tmr = setInterval(function() {
            tries++;
            fetch('/user/cc_script_io.json?_=' + Date.now(), {cache:'no-store'})
              .then(function(r) { return r.ok ? r.json() : null; })
              .then(function(res) {
                var ov = document.getElementById('ccScriptSaveModal');
                var mT = document.getElementById('ccScMdlTxt'), mB = document.getElementById('ccScMdlBar');
                var mS = document.getElementById('ccScMdlSub'), mC = document.getElementById('ccScMdlClose');
                if (res && res.req === rid) {
                  clearInterval(tmr);
                  if (res.ok) {
                    if (mB) mB.style.width = '100%';
                    if (mT) { mT.style.color = '#3fb950'; mT.textContent = res.msg || 'Saved & verified!'; }
                    setTimeout(function() {
                      if (ov) ov.style.display = 'none';
                      finishUnlock(true, res.msg);
                      if (typeof loadHealth === 'function') loadHealth();
                    }, 2000);
                  } else {
                    if (mB) { mB.style.width = '100%'; mB.style.background = '#da3633'; }
                    if (mT) { mT.style.color = '#ff7b72'; mT.textContent = res.msg || 'Save blocked by syntax check.'; }
                    if (mS) mS.style.display = 'none';
                    if (mC) mC.style.display = 'inline-block';
                    finishUnlock(false, res.msg);
                  }
                } else if (tries >= 60) {
                  clearInterval(tmr);
                  if (mB) { mB.style.width = '100%'; mB.style.background = '#da3633'; }
                  if (mT) { mT.style.color = '#ff7b72'; mT.textContent = 'Timed out waiting for save response.'; }
                  if (mS) mS.style.display = 'none';
                  if (mC) mC.style.display = 'inline-block';
                  finishUnlock(false, 'Timed out waiting for save response.');
                }
              }).catch(function(){});
          }, 450);
        }, 220);
      }
    })(0);
  }

  window.saveScriptNow = function() {
    if (!currentEditPath || !currentEditEditable) return;
    if (typeof window.ccShowStyledConfirm === 'function') {
      window.ccShowStyledConfirm({
        title: 'Backup & Save Changes?',
        borderColor: '#38bdf8',
        html: 'Save changes to <code>' + escHtml(currentEditPath) + '</code>?<br><span style="color:#94a3b8;font-size:12.5px;">A timestamped backup and <code>sh -n</code> syntax check run automatically before writing.</span>',
        buttons: [{ text: 'Backup & Save', refresh: true, onClick: executeScriptSave }]
      });
    } else if (confirm('Save changes to ' + currentEditPath + '?')) {
      executeScriptSave();
    }
  };
})();
(function(){
  function showSysOpModal(titleTxt, msgTxt, subTxt) {
    var ov = document.getElementById('ccSysOpModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccSysOpModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccSysMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccSysMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccSysMdlBar" style="height:100%;width:15%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.35s;"></div></div>'
        + '<div id="ccSysMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;"></div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccSysMdlTitle').textContent = titleTxt;
    var m = document.getElementById('ccSysMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = msgTxt;
    document.getElementById('ccSysMdlBar').style.width = '18%';
    document.getElementById('ccSysMdlSub').textContent = subTxt || 'Please wait — do not refresh or close this page.';
  }

  var _oSvAlMdl = window.saveAdminLockSettings;
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    showSysOpModal(
      'Applying Admin Lockdown Rules',
      'Updating ebtables & iptables firewall chains across router & nodes...',
      'Please wait — do not refresh or close this page while rules are applied.'
    );
    setTimeout(function() {
      var b = document.getElementById('ccSysMdlBar');
      if (b) b.style.width = '72%';
    }, 350);
    if (_oSvAlMdl) _oSvAlMdl(forceEn, sBtn);
    var t = 0, tm = setInterval(function() {
      t++;
      if (!window._alFullSaving || t >= 28) {
        clearInterval(tm);
        var b = document.getElementById('ccSysMdlBar'), m = document.getElementById('ccSysMdlTxt'), ov = document.getElementById('ccSysOpModal');
        if (b) b.style.width = '100%';
        if (m) { m.style.color = '#3fb950'; m.textContent = 'Firewall lockdown rules verified & active!'; }
        setTimeout(function() { if (ov) ov.style.display = 'none'; }, 750);
      }
    }, 250);
  };

  window.uninstallCcMerlin = function() {
    window.ccShowStyledConfirm({
      title: 'Uninstall ccMerlin?',
      borderColor: '#f85149',
      body: 'Completely uninstall ccMerlin? This removes the WebUI tab, cron jobs, service-event hooks, firewall rules, ccMerlin SSH keys, and /jffs/addons/command-center/.',
      buttons: [{ text: 'Uninstall ccMerlin', color: '#ff7b72', onClick: function() {
        pokeRouter('start_command_center_uninstall');
        showSysOpModal(
          'Uninstalling ccMerlin',
          'Stopping daemons, cleaning hooks, & stripping node SSH keys...',
          'Do not close or refresh — redirecting to router login when complete.'
        );
        setTimeout(function() {
          var b = document.getElementById('ccSysMdlBar'), m = document.getElementById('ccSysMdlTxt');
          if (b) b.style.width = '65%';
          if (m) m.textContent = 'Flushing firewall chains & removing addon files...';
        }, 1400);
        setTimeout(function() {
          var b = document.getElementById('ccSysMdlBar'), m = document.getElementById('ccSysMdlTxt');
          if (b) b.style.width = '100%';
          if (m) { m.style.color = '#3fb950'; m.textContent = 'ccMerlin completely removed! Redirecting...'; }
        }, 3200);
        setTimeout(function() { window.location.href = '/index.asp'; }, 4400);
      }}]
    });
  };
})();
(function(){
  function resolveAdminMacMeta(mac) {
    var m = String(mac || '').toUpperCase().trim();
    var nm = '', ip = '';
    (window._alMacCatalog || []).forEach(function(d) {
      if ((d.mac || '').toUpperCase() === m) {
        if (d.name && d.name.toUpperCase() !== m) nm = d.name;
        if (d.ip) ip = d.ip;
      }
    });
    if ((!nm || !ip) && typeof allClients !== 'undefined' && Array.isArray(allClients)) {
      allClients.forEach(function(c) {
        if ((c.mac || '').toUpperCase() === m) {
          if (!nm && c.name && c.name.toUpperCase() !== m) nm = c.name;
          if (!ip && c.ip) ip = c.ip;
        }
      });
    }
    if ((!nm || !ip) && window.lastWolData) {
      (window.lastWolData.saved || []).concat(window.lastWolData.known || []).forEach(function(w) {
        if ((w.mac || '').toUpperCase() === m) {
          if (!nm && w.name && w.name.toUpperCase() !== m) nm = w.name;
          if (!ip && w.ip) ip = w.ip;
        }
      });
    }
    try {
      var dc = JSON.parse(localStorage.getItem('cc_al_dev_cache') || '{}');
      if (dc[m]) {
        if (!nm && dc[m].name && dc[m].name.toUpperCase() !== m) nm = dc[m].name;
        if (!ip && dc[m].ip) ip = dc[m].ip;
      }
      if (nm && nm.toUpperCase() !== m) {
        dc[m] = { name: nm, ip: ip || (dc[m] && dc[m].ip) || '' };
        localStorage.setItem('cc_al_dev_cache', JSON.stringify(dc));
      }
    } catch (e) {}
    return { name: nm || m, ip: ip };
  }

  var _oSyncNoFlash = window.alSyncAllowPills;
  window.alSyncAllowPills = function() {
    var mi = document.getElementById('alAllowMacsIn');
    if (mi) {
      window._alMacCatalog = window._alMacCatalog || [];
      var catMap = {};
      window._alMacCatalog.forEach(function(d) { catMap[(d.mac || '').toUpperCase()] = d; });
      String(mi.value || '').toUpperCase().split(',').forEach(function(raw) {
        var m = raw.trim();
        if (!/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(m)) return;
        var meta = resolveAdminMacMeta(m);
        if (!catMap[m]) {
          var item = { mac: m, name: meta.name, ip: meta.ip, st: 'Offline', prio: 8 };
          catMap[m] = item;
          window._alMacCatalog.push(item);
        } else {
          if (meta.name && meta.name !== m) catMap[m].name = meta.name;
          if (meta.ip && !catMap[m].ip) catMap[m].ip = meta.ip;
        }
      });
    }
    if (_oSyncNoFlash) _oSyncNoFlash();
  };
})();
(function(){
  function syncPoJumpPill() {
    var b = document.getElementById('btnModPushoverTab');
    var j = document.getElementById('jmpModPo');
    if (!b || !j) return;
    var on = (b.textContent || '').indexOf('Enabled') !== -1;
    j.style.setProperty('display', on ? 'inline-flex' : 'none', 'important');
  }
  var _oPoSync = window._ccSyncMods;
  window._ccSyncMods = function() {
    if (_oPoSync) _oPoSync();
    syncPoJumpPill();
  };
  setInterval(syncPoJumpPill, 500);
})();
(function(){
  function syncAlAndWolPills() {
    var bAl = document.getElementById('btnSetAdminLockMod');
    var jAl = document.getElementById('jmpModAl');
    if (bAl && jAl) {
      var alOn = (bAl.textContent || '').indexOf('Enabled') !== -1;
      jAl.style.setProperty('display', alOn ? 'inline-flex' : 'none', 'important');
    }
    var bWl = document.getElementById('btnModWolTab');
    var jWl = document.getElementById('jmpModWol');
    if (bWl && jWl) {
      var wlOn = (bWl.textContent || '').indexOf('Enabled') !== -1;
      jWl.style.setProperty('display', wlOn ? 'inline-flex' : 'none', 'important');
    }
  }
  setInterval(syncAlAndWolPills, 500);
})();
(function(){
  window._modBusy = false;
  window.ccLockModButtons = function(busy) {
    window._modBusy = !!busy;
    var root = document.getElementById('tabModules');
    if (!root) return;
    if (root._modLockTmr) { clearTimeout(root._modLockTmr); root._modLockTmr = null; }
    root.querySelectorAll('button').forEach(function(b) {
      if (b.id && b.id.indexOf('jmpMod') === 0) return;
      b.disabled = window._modBusy;
      b.style.pointerEvents = window._modBusy ? 'none' : '';
    });
    if (window._modBusy) {
      root._modLockTmr = setTimeout(function() { window.ccLockModButtons(false); }, 10000);
    }
  };

  window.toggleTabModule = function(key, btn) {
    if (window._modBusy) return;
    var cur = !!(window._ccTabModState && window._ccTabModState[key + '_tab']);
    var nxt = cur ? '0' : '1', want = (nxt === '1');
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    window.ccLockModButtons(true);
    sendNodeCmd('set_tab_mod|' + key + '|' + nxt, function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && typeof j[key + '_tab'] === 'boolean' && j[key + '_tab'] === want) || t >= 20) {
              clearInterval(tm);
              window.ccLockModButtons(false);
              window.loadTabModsStatus();
              if (key === 'email' && typeof window.loadEmailModStatus === 'function') window.loadEmailModStatus();
              if (typeof window.loadPoNotifyStatus === 'function') window.loadPoNotifyStatus();
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  function showCoreModModal(titleTxt, msgTxt) {
    var ov = document.getElementById('ccCoreModModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccCoreModModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccCmMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccCmMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccCmMdlBar" style="height:100%;width:15%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.3s;"></div></div>'
        + '<div style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;">Please wait &mdash; do not refresh or close this page while polling telemetry.</div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccCmMdlTitle').textContent = titleTxt;
    var m = document.getElementById('ccCmMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = msgTxt;
    document.getElementById('ccCmMdlBar').style.width = '18%';
  }

  function paintModBtn(id, lbl, on) {
    var b = document.getElementById(id);
    if (!b) return;
    b.innerText = lbl + ': ' + (on ? 'Enabled' : 'Disabled');
    b.style.borderColor = on ? '#3fb950' : '#f85149';
    b.style.color = on ? '#3fb950' : '#ff7b72';
  }

  function paintAllModUi(j) {
    if (!j) return;
    window._ccTabModState = j;
    paintModBtn('btnModHealthTab', 'Health Tab', !!j.health_tab);
    paintModBtn('btnModDevicesTab', 'Devices Tab', !!j.devices_tab);
    paintModBtn('btnModWolTab', 'VPN WoL', !!j.wol_tab);
    paintModBtn('btnModSchedTab', 'Time Sched', !!j.sched_tab);
    paintModBtn('btnModScriptsTab', 'Scripts Tab', !!j.scripts_tab);
    paintModBtn('btnModEmailTab', 'Notifications', !!j.email_tab);
    paintModBtn('btnModPushoverTab', 'Pushover', !!j.pushover_tab);
    paintModBtn('btnModPortalTab', 'User Portal', !!j.portal_tab);
    var map = {
      mainTabHlt: !!j.health_tab, jmpModHlt: !!j.health_tab,
      mainTabDev: !!j.devices_tab, jmpModDev: !!j.devices_tab,
      mainTabWol: !!j.wol_tab, jmpModWol: !!j.wol_tab,
      mainTabSched: !!j.sched_tab, jmpModSched: !!j.sched_tab,
      mainTabScr: !!j.scripts_tab, jmpModScr: !!j.scripts_tab,
      mainTabEm: !!j.email_tab, jmpModEm: !!j.email_tab,
      mainTabPtl: !!j.portal_tab, jmpModPtl: !!j.portal_tab,
      jmpModPo: !!j.pushover_tab
    };
    Object.keys(map).forEach(function(id) {
      var el = document.getElementById(id);
      if (el) el.style.setProperty('display', map[id] ? 'inline-flex' : 'none', 'important');
    });
    var cb = document.getElementById('modCatBadge_core');
    if (cb) {
      var cnt = (j.health_tab ? 1 : 0) + (j.devices_tab ? 1 : 0);
      cb.className = 'badge ' + (cnt ? 'b-reg' : 'b-iot');
      cb.innerText = cnt + ' / 2 Active';
    }
  }

  window.loadTabModsStatus = function() {
    fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){ if (j) paintAllModUi(j); })
      .catch(function(){});
  };

  window.toggleTabModule = function(key, btn) {
    if (window._modBusy) return;
    var cur = !!(window._ccTabModState && window._ccTabModState[key + '_tab']);
    var nxt = cur ? '0' : '1', want = (nxt === '1');
    var isCoreRefresh = want && (key === 'health' || key === 'devices');
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    window.ccLockModButtons(true);
    if (isCoreRefresh) {
      showCoreModModal(
        key === 'health' ? 'Enabling Health & Hardware Telemetry' : 'Enabling Wi-Fi & LAN Devices Telemetry',
        key === 'health' ? 'Scheduling cron & polling router/node health telemetry...' : 'Scheduling cron & scanning connected wireless/wired clients...'
      );
    }
    sendNodeCmd('set_tab_mod|' + key + '|' + nxt, function() {
      var b = document.getElementById('ccCmMdlBar');
      if (b) b.style.width = '55%';
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_tab_mods.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && typeof j[key + '_tab'] === 'boolean' && j[key + '_tab'] === want) || t >= 22) {
              clearInterval(tm);
              if (j) paintAllModUi(j);
              if (isCoreRefresh) {
                var b2 = document.getElementById('ccCmMdlBar'), m2 = document.getElementById('ccCmMdlTxt'), ov = document.getElementById('ccCoreModModal');
                if (b2) b2.style.width = '90%';
                if (m2) m2.textContent = 'Loading fresh telemetry into WebUI...';
                if (key === 'health' && typeof loadHealth === 'function') loadHealth();
                if (key === 'devices' && typeof loadData === 'function') loadData();
                setTimeout(function() {
                  if (b2) b2.style.width = '100%';
                  if (m2) { m2.style.color = '#3fb950'; m2.textContent = 'Module enabled & live telemetry ready!'; }
                  setTimeout(function() { if (ov) ov.style.display = 'none'; window.ccLockModButtons(false); }, 2000);
                }, 1400);
              } else {
                window.ccLockModButtons(false);
                if (key === 'email' && typeof window.loadEmailModStatus === 'function') window.loadEmailModStatus();
                if (typeof window.loadPoNotifyStatus === 'function') window.loadPoNotifyStatus();
              }
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  function addDevicesCountNote() {
    var devTab = document.getElementById('tabDevices');
    if (!devTab || document.getElementById('ccDevCountNote')) return;
    var tblBox = devTab.querySelector('.cc-table-box');
    if (!tblBox) return;
    var note = document.createElement('div');
    note.id = 'ccDevCountNote';
    note.style.cssText = 'margin:0 0 8px 0;padding:7px 11px;border-radius:7px;background:rgba(56,189,248,0.06);border-left:3px solid #38bdf8;font-size:12px;color:var(--cc-subtext);line-height:1.45;';
    note.innerHTML = '<strong style="color:#79c0ff;">Live Count Note:</strong> <strong>All</strong> reflects actively associated Wi-Fi radios &amp; live ARP/ping-verified wired clients right now (excluding <strong>Blocked</strong> devices) &mdash; this may differ from ASUS Network Map, which includes stale cached entries and AiMesh nodes.';
    tblBox.parentNode.insertBefore(note, tblBox);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', addDevicesCountNote);
  else addDevicesCountNote();
  setTimeout(addDevicesCountNote, 200);
})();
(function(){
  var _oLmBadges = window.loadTabModsStatus;
  window.loadTabModsStatus = function() {
    if (_oLmBadges) _oLmBadges();
    setTimeout(function() {
      var st = window._ccTabModState || {};
      var emOn = !!st.email_tab, poOn = !!st.pushover_tab;
      var ab = document.getElementById('modCatBadge_alrt');
      if (ab) {
        var acCnt = (emOn ? 1 : 0) + (poOn ? 1 : 0);
        ab.className = 'badge ' + (acCnt > 0 ? 'b-reg' : 'b-iot');
        ab.innerText = acCnt + ' / 2 Active';
      }
      if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
    }, 120);
  };

  function streamlineAlDisableSwitches() {
    var sl1 = document.getElementById('chkAlWlEn');
    if (sl1 && sl1.parentNode && !sl1.parentNode.dataset.noDisConfirm) {
      sl1.parentNode.dataset.noDisConfirm = '1';
      var origOn1 = sl1.parentNode.onclick;
      sl1.parentNode.onclick = function(e) {
        if (sl1.checked) {
          e.preventDefault();
          if (window._alSaving || window._alFullSaving) return;
          window._alWlEn = false;
          window._alPin = { wl: false, vpn: !!window._alVpnEn, until: Date.now() + 6000 };
          if (sl1.syncUI) sl1.syncUI(false);
          window.saveAdminLockSettings(null, null);
          return;
        }
        if (origOn1) origOn1.call(this, e);
      };
    }
    var sl2 = document.getElementById('chkAlVpnEn');
    if (sl2 && sl2.parentNode && !sl2.parentNode.dataset.noDisConfirm2) {
      sl2.parentNode.dataset.noDisConfirm2 = '1';
      sl2.parentNode.onclick = function(e) {
        e.preventDefault();
        if (window._alSaving || window._alFullSaving) return;
        if (sl2.checked) {
          window._alVpnEn = false;
          window._alPin = { wl: !!window._alWlEn, vpn: false, until: Date.now() + 6000 };
          if (sl2.syncUI) sl2.syncUI(false);
          window.saveAdminLockSettings(null, null);
          return;
        }
        window.ccShowStyledConfirm({
          title: 'Enable VPN Tunnel Restrictions?', borderColor: '#38bdf8',
          body: 'VPN clients toggled with "Restrict Access" below will be blocked from Admin WebUI & SSH. Leave your Admin VPN unrestricted for fallback access.',
          buttons: [{ text: 'Enable VPN Restrictions', color: '#3fb950', onClick: function() {
            window._alVpnEn = true;
            window._alPin = { wl: !!window._alWlEn, vpn: true, until: Date.now() + 6000 };
            if (sl2.syncUI) sl2.syncUI(true);
            window.saveAdminLockSettings(null, null);
          }}]
        });
      };
    }
  }

  var _oLdStream = window.loadAdminLockStatus;
  window.loadAdminLockStatus = function() {
    if (_oLdStream) _oLdStream();
    setTimeout(streamlineAlDisableSwitches, 150);
  };
  setTimeout(streamlineAlDisableSwitches, 250);
})();
(function(){
  function isBtnOn(id) {
    var b = document.getElementById(id);
    return !!(b && (b.textContent || '').indexOf('Enabled') !== -1);
  }

  function syncAllModulePillsAndBadges() {
    var hOn = isBtnOn('btnModHealthTab');
    var dOn = isBtnOn('btnModDevicesTab');
    var alOn = isBtnOn('btnSetAdminLockMod');
    var scOn = isBtnOn('btnModSchedTab');
    var ptOn = isBtnOn('btnModPortalTab');
    var wlOn = isBtnOn('btnModWolTab');
    var ntOn = isBtnOn('btnSetNtpMod');
    var v6On = isBtnOn('btnModIpv6Dns');
    var srOn = isBtnOn('btnModScriptsTab');
    var emOn = isBtnOn('btnModEmailTab');
    var poOn = isBtnOn('btnModPushoverTab');

    var pairs = [
      ['mainTabHlt', hOn], ['jmpModHlt', hOn],
      ['mainTabDev', dOn], ['jmpModDev', dOn],
      ['mainTabAl', alOn], ['jmpModAl', alOn],
      ['mainTabSched', scOn], ['jmpModSched', scOn],
      ['mainTabPtl', ptOn], ['jmpModPtl', ptOn],
      ['mainTabWol', wlOn], ['jmpModWol', wlOn],
      ['mainTabNet', ntOn || v6On], ['jmpModNtp', ntOn], ['jmpModV6', v6On],
      ['mainTabScr', srOn], ['jmpModScr', srOn],
      ['mainTabEm', emOn], ['jmpModEm', emOn],
      ['jmpModPo', poOn]
    ];
    pairs.forEach(function(p) {
      var el = document.getElementById(p[0]);
      if (el) el.style.setProperty('display', p[1] ? 'inline-flex' : 'none', 'important');
    });

    function setCatBadge(id, active, total) {
      var b = document.getElementById(id);
      if (!b) return;
      b.className = 'badge ' + (active > 0 ? 'b-reg' : 'b-iot');
      b.innerText = active + ' / ' + total + ' Active';
    }
    setCatBadge('modCatBadge_core', (hOn ? 1 : 0) + (dOn ? 1 : 0), 2);
    setCatBadge('modCatBadge_sec', (alOn ? 1 : 0) + (scOn ? 1 : 0) + (ptOn ? 1 : 0), 3);
    setCatBadge('modCatBadge_net', (wlOn ? 1 : 0) + (ntOn ? 1 : 0) + (v6On ? 1 : 0), 3);
    setCatBadge('modCatBadge_sys', srOn ? 1 : 0, 1);
    setCatBadge('modCatBadge_alrt', (emOn ? 1 : 0) + (poOn ? 1 : 0), 2);
  }

  window._ccSyncMods = syncAllModulePillsAndBadges;
  setInterval(syncAllModulePillsAndBadges, 350);
})();
(function(){
  var _oSvAlClean = window.saveAdminLockSettings;
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var isDisabling = (forceEn === '0');
    if (isDisabling) {
      var tBtn = document.getElementById('btnSetAdminLockMod');
      if (tBtn) { tBtn.disabled = true; tBtn.innerText = 'Disabling...'; }
      var prevU = window._lastAlUpd || '';
      sendNodeCmd('save_admin_lock|0||||0|0', function() {
        var t = 0, tm = setInterval(function() {
          t++;
          fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
            .then(function(r){ return r.ok ? r.json() : null; })
            .then(function(j) {
              if ((j && !j.enabled && j.updated !== prevU) || t >= 22) {
                clearInterval(tm);
                window._alEnabledState = false;
                if (tBtn) {
                  tBtn.disabled = false;
                  tBtn.innerText = 'Admin Lock: Disabled';
                  tBtn.style.borderColor = '#f85149';
                  tBtn.style.color = '#ff7b72';
                }
                if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
                window.loadAdminLockStatus();
              }
            }).catch(function(){});
        }, 400);
      });
      return;
    }

    if (_oSvAlClean) _oSvAlClean(forceEn, sBtn);
    var t2 = 0, tm2 = setInterval(function() {
      t2++;
      var ov = document.getElementById('ccSysOpModal');
      if ((!ov || ov.style.display === 'none') && !window._alFullSaving) {
        clearInterval(tm2);
        var b = document.getElementById('btnSetAdminLockMod');
        if (b) {
          b.disabled = false;
          var on = !!window._alEnabledState;
          b.innerText = 'Admin Lock: ' + (on ? 'Enabled' : 'Disabled');
          b.style.borderColor = on ? '#3fb950' : '#f85149';
          b.style.color = on ? '#3fb950' : '#ff7b72';
        }
        if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
      } else if (t2 >= 30) {
        clearInterval(tm2);
      }
    }, 250);
  };
})();
(function(){
  function openAlProgModal(isDisabling) {
    var ov = document.getElementById('ccSysOpModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccSysOpModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccSysMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccSysMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccSysMdlBar" style="height:100%;width:18%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.35s;"></div></div>'
        + '<div id="ccSysMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;"></div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccSysMdlTitle').textContent = isDisabling ? 'Disabling Admin Lockdown Rules' : 'Applying Admin Lockdown Rules';
    var m = document.getElementById('ccSysMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = isDisabling
      ? 'Flushing ebtables & iptables lockdown chains across router & nodes...'
      : 'Updating ebtables & iptables firewall chains across router & nodes...';
    document.getElementById('ccSysMdlBar').style.width = '22%';
    document.getElementById('ccSysMdlSub').textContent = isDisabling
      ? 'Please wait — do not refresh or close this page while rules are removed.'
      : 'Please wait — do not refresh or close this page while rules are applied.';
    setTimeout(function() {
      var b = document.getElementById('ccSysMdlBar');
      if (b && ov.style.display === 'flex') b.style.width = '74%';
    }, 350);
  }

  function closeAlProgModal(isDisabling, onDone) {
    var b = document.getElementById('ccSysMdlBar'), m = document.getElementById('ccSysMdlTxt'), ov = document.getElementById('ccSysOpModal');
    if (b) b.style.width = '100%';
    if (m) {
      m.style.color = isDisabling ? '#e3b341' : '#3fb950';
      m.textContent = isDisabling
        ? 'All firewall lockdown rules removed & no longer active!'
        : 'Firewall lockdown rules verified & active!';
    }
    setTimeout(function() {
      if (ov) ov.style.display = 'none';
      if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(false);
      var tBtn = document.getElementById('btnSetAdminLockMod');
      if (tBtn) {
        tBtn.disabled = false;
        var on = !!window._alEnabledState;
        tBtn.innerText = 'Admin Lock: ' + (on ? 'Enabled' : 'Disabled');
        tBtn.style.borderColor = on ? '#3fb950' : '#f85149';
        tBtn.style.color = on ? '#3fb950' : '#ff7b72';
      }
      if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
      if (onDone) onDone();
    }, 2000);
  }

  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var isDisabling = (forceEn === '0');
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0');
    var want = (en === '1');
    var wlCb = document.getElementById('chkAlWlEn'), vpnCb = document.getElementById('chkAlVpnEn');
    if (wlCb) window._alWlEn = !!wlCb.checked;
    if (vpnCb) window._alVpnEn = !!vpnCb.checked;
    var aMacs = String(((document.getElementById('alAllowMacsIn')||{}).value) || '').toUpperCase().replace(/[^0-9A-Fa-f:,]/g, '').trim();
    if (!aMacs && window._alWlEn) {
      window._alWlEn = false;
      if (wlCb && wlCb.syncUI) wlCb.syncUI(false);
    }
    var exVpn = String(((document.getElementById('alVpnExtraIn')||{}).value) || '').replace(/[^0-9a-fA-F.:/,]/g, '');
    var vDeny = Object.keys(window._alVpnDenyMap || {}).concat(exVpn ? exVpn.split(',') : []).filter(function(v, i, a){ return v && a.indexOf(v) === i; }).join(',');
    var m = document.getElementById('alAllowDdMenu'); if (m) m.style.display = 'none';

    if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(true);
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn && (forceEn === '0' || forceEn === '1')) { tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }
    var sb = sBtn || document.getElementById('btnSaveAdminLock');
    if (sb) { sb.disabled = true; sb.innerText = 'Saving...'; }

    openAlProgModal(isDisabling);
    var prevU = window._lastAlUpd || '';
    sendNodeCmd('save_admin_lock|' + en + '|' + aMacs + '|' + vDeny + '|' + (window._alWlEn ? '1' : '0') + '|' + (window._alVpnEn ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && j.updated && j.updated !== prevU) || t >= 26) {
              clearInterval(tm);
              window._alEnabledState = j ? !!j.enabled : want;
              window._alFullSaving = false;
              if (sb) { sb.disabled = !window._alEnabledState; sb.innerText = 'Save Lockdown Rules'; }
              closeAlProgModal(isDisabling, function() {
                window.loadAdminLockStatus();
              });
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  function getAlCounts() {
    var aMacs = String(((document.getElementById('alAllowMacsIn')||{}).value) || '').toUpperCase().split(',').filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x.trim()); });
    var exVpn = String(((document.getElementById('alVpnExtraIn')||{}).value) || '').split(',').filter(function(x){ return x.trim(); });
    var vMap = window._alVpnDenyMap || {};
    var vAll = Object.keys(vMap).concat(exVpn).filter(function(v, i, a){ return v && a.indexOf(v) === i; });
    return { wl: aMacs.length, vpn: vAll.length };
  }

  var _oSvDyn = window.saveAdminLockSettings;
  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var isDisabling = (forceEn === '0');
    var cnt = getAlCounts();
    var hasRules = (cnt.wl > 0 || cnt.vpn > 0);
    if (_oSvDyn) _oSvDyn(forceEn, sBtn);

    setTimeout(function() {
      var t = document.getElementById('ccSysMdlTitle'), m = document.getElementById('ccSysMdlTxt');
      if (!t || !m) return;
      if (isDisabling) {
        t.textContent = 'Disabling Admin Lockdown Rules';
        m.textContent = 'Flushing ebtables & iptables lockdown chains across router & nodes...';
      } else if (!hasRules) {
        t.textContent = 'Enabling Admin Lock Module';
        m.textContent = 'Activating Admin Lock tab (0 whitelist MACs & 0 VPN restrictions configured yet)...';
      } else {
        t.textContent = 'Applying Admin Lockdown Rules';
        m.textContent = 'Enforcing ebtables & iptables rules (' + cnt.wl + ' whitelisted MAC(s), ' + cnt.vpn + ' VPN restriction(s))...';
      }
    }, 30);

    var w = 0, wTmr = setInterval(function() {
      w++;
      var m = document.getElementById('ccSysMdlTxt'), ov = document.getElementById('ccSysOpModal');
      if (!ov || ov.style.display === 'none' || w >= 40) { clearInterval(wTmr); return; }
      var txt = m ? (m.textContent || '') : '';
      if (txt.indexOf('verified & active') !== -1 || txt.indexOf('removed & no longer') !== -1) {
        clearInterval(wTmr);
        if (!isDisabling && !hasRules) {
          m.style.color = '#38bdf8';
          m.textContent = 'Admin Lock enabled (no rules enforced yet — add trusted devices or VPN restrictions).';
        } else if (!isDisabling && window._lastAlJson && typeof window._lastAlJson.rules === 'number') {
          m.textContent = 'Firewall lockdown rules verified & active (' + window._lastAlJson.rules + ' active rules)!';
        }
      }
    }, 150);
  };
})();
(function(){
  window.toggleAdminLockQuick = function() {
    var want = !window._alEnabledState;
    var isDisabling = !want;
    var j = window._lastAlJson || {};
    var wlCnt = j.wl_count || 0, vpnCnt = j.vpn_deny_count || 0;
    var hasRules = (wlCnt > 0 || vpnCnt > 0);
    if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(true);
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn) { tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }

    var ov = document.getElementById('ccSysOpModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccSysOpModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccSysMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccSysMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccSysMdlBar" style="height:100%;width:22%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.35s;"></div></div>'
        + '<div id="ccSysMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;"></div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccSysMdlTitle').textContent = isDisabling ? 'Disabling Admin Lockdown Rules' : (hasRules ? 'Applying Admin Lockdown Rules' : 'Enabling Admin Lock Module');
    var m = document.getElementById('ccSysMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = isDisabling
      ? 'Flushing ebtables & iptables lockdown chains across router & nodes...'
      : (hasRules ? ('Enforcing ebtables & iptables rules (' + wlCnt + ' whitelisted MAC(s), ' + vpnCnt + ' VPN restriction(s))...') : 'Activating Admin Lock tab (0 whitelist MACs & 0 VPN restrictions configured yet)...');
    document.getElementById('ccSysMdlBar').style.width = '30%';
    document.getElementById('ccSysMdlSub').textContent = 'Please wait — do not refresh or close this page.';
    setTimeout(function(){ var b = document.getElementById('ccSysMdlBar'); if (b && ov.style.display === 'flex') b.style.width = '75%'; }, 350);

    var prevU = window._lastAlUpd || '';
    sendNodeCmd('set_tab_mod|admin_lock|' + (want ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(res) {
            if ((res && res.updated && res.updated !== prevU && !!res.enabled === want) || t >= 24) {
              clearInterval(tm);
              if (res) window._lastAlJson = res;
              window._alEnabledState = res ? !!res.enabled : want;
              var b = document.getElementById('ccSysMdlBar');
              if (b) b.style.width = '100%';
              if (isDisabling) {
                m.style.color = '#e3b341';
                m.textContent = 'All firewall lockdown rules removed & no longer active!';
              } else if (res && res.rules > 0) {
                m.style.color = '#3fb950';
                m.textContent = 'Firewall lockdown rules verified & active (' + res.rules + ' active rules)!';
              } else {
                m.style.color = '#38bdf8';
                m.textContent = 'Admin Lock enabled (no rules enforced yet — add trusted devices or VPN restrictions).';
              }
              setTimeout(function() {
                ov.style.display = 'none';
                if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(false);
                if (tBtn) {
                  tBtn.disabled = false;
                  tBtn.innerText = 'Admin Lock: ' + (window._alEnabledState ? 'Enabled' : 'Disabled');
                  tBtn.style.borderColor = window._alEnabledState ? '#3fb950' : '#f85149';
                  tBtn.style.color = window._alEnabledState ? '#3fb950' : '#ff7b72';
                }
                if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
                window.loadAdminLockStatus();
              }, 2000);
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  window.toggleAdminLockQuick = function() {
    var want = !window._alEnabledState;
    var isDisabling = !want;
    var j = window._lastAlJson || {};
    var hasSettings = !!((j.wl_count || 0) > 0 || (j.vpn_deny_count || 0) > 0 || (j.allow_macs && j.allow_macs.trim()) || (j.vpn_deny && j.vpn_deny.trim()));
    if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(true);
    var tBtn = document.getElementById('btnSetAdminLockMod');
    if (tBtn) { tBtn.disabled = true; tBtn.innerText = want ? 'Enabling...' : 'Disabling...'; }

    var ov = document.getElementById('ccSysOpModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccSysOpModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccSysMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccSysMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccSysMdlBar" style="height:100%;width:22%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.35s;"></div></div>'
        + '<div id="ccSysMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;"></div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccSysMdlTitle').textContent = isDisabling ? 'Disabling Admin Lockdown Rules' : (hasSettings ? 'Applying Admin Lockdown Rules' : 'Enabling Admin Lock Module');
    var m = document.getElementById('ccSysMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = isDisabling
      ? 'Flushing ebtables & iptables lockdown chains across router & nodes...'
      : (hasSettings ? 'Enforcing ebtables & iptables lockdown rules across router & nodes...' : 'Activating Admin Lock tab (no saved restrictions configured yet)...');
    document.getElementById('ccSysMdlBar').style.width = '30%';
    document.getElementById('ccSysMdlSub').textContent = 'Please wait — do not refresh or close this page.';
    setTimeout(function(){ var b = document.getElementById('ccSysMdlBar'); if (b && ov.style.display === 'flex') b.style.width = '75%'; }, 350);

    var prevU = window._lastAlUpd || '';
    sendNodeCmd('set_tab_mod|admin_lock|' + (want ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(res) {
            if ((res && res.updated && res.updated !== prevU && !!res.enabled === want) || t >= 24) {
              clearInterval(tm);
              if (res) window._lastAlJson = res;
              window._alEnabledState = res ? !!res.enabled : want;
              var b = document.getElementById('ccSysMdlBar');
              if (b) b.style.width = '100%';
              if (isDisabling) {
                m.style.color = '#e3b341';
                m.textContent = 'All firewall lockdown rules removed & no longer active!';
              } else if (hasSettings) {
                m.style.color = '#3fb950';
                m.textContent = 'Firewall lockdown rules verified & active!';
              } else {
                m.style.color = '#38bdf8';
                m.textContent = 'Admin Lock enabled — open Admin Lock tab to add trusted devices or VPN restrictions.';
              }
              setTimeout(function() {
                ov.style.display = 'none';
                if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(false);
                if (tBtn) {
                  tBtn.disabled = false;
                  tBtn.innerText = 'Admin Lock: ' + (window._alEnabledState ? 'Enabled' : 'Disabled');
                  tBtn.style.borderColor = window._alEnabledState ? '#3fb950' : '#f85149';
                  tBtn.style.color = window._alEnabledState ? '#3fb950' : '#ff7b72';
                }
                if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
                window.loadAdminLockStatus();
              }, 2000);
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  function hasAlSettings() {
    var aMacs = String(((document.getElementById('alAllowMacsIn')||{}).value) || '').toUpperCase().split(',').filter(function(x){ return /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/.test(x.trim()); });
    var exVpn = String(((document.getElementById('alVpnExtraIn')||{}).value) || '').split(',').filter(function(x){ return x.trim(); });
    var vMap = window._alVpnDenyMap || {};
    var vAll = Object.keys(vMap).concat(exVpn).filter(function(v, i, a){ return v && a.indexOf(v) === i; });
    var j = window._lastAlJson || {};
    return !!(aMacs.length > 0 || vAll.length > 0 || (j.wl_count || 0) > 0 || (j.vpn_deny_count || 0) > 0);
  }

  function openCleanAlModal(isDisabling, hasSettings) {
    var ov = document.getElementById('ccSysOpModal');
    if (!ov) {
      ov = document.createElement('div'); ov.id = 'ccSysOpModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccSysMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;"></div>'
        + '<div id="ccSysMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;"></div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccSysMdlBar" style="height:100%;width:22%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.35s;"></div></div>'
        + '<div id="ccSysMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;"></div></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    document.getElementById('ccSysMdlTitle').textContent = isDisabling ? 'Disabling Admin Lockdown Rules' : (hasSettings ? 'Applying Admin Lockdown Rules' : 'Enabling Admin Lock Module');
    var m = document.getElementById('ccSysMdlTxt');
    m.style.color = '#cbd5e1';
    m.textContent = isDisabling
      ? 'Flushing ebtables & iptables lockdown chains across router & nodes...'
      : (hasSettings ? 'Enforcing ebtables & iptables lockdown rules across router & nodes...' : 'Activating Admin Lock tab (no saved restrictions configured yet)...');
    document.getElementById('ccSysMdlBar').style.width = '30%';
    document.getElementById('ccSysMdlSub').textContent = 'Please wait — do not refresh or close this page.';
    setTimeout(function(){ var b = document.getElementById('ccSysMdlBar'); if (b && ov.style.display === 'flex') b.style.width = '75%'; }, 350);
  }

  function finishCleanAlModal(isDisabling, hasSettings, onDone) {
    var ov = document.getElementById('ccSysOpModal'), b = document.getElementById('ccSysMdlBar'), m = document.getElementById('ccSysMdlTxt');
    if (b) b.style.width = '100%';
    if (m) {
      if (isDisabling) { m.style.color = '#e3b341'; m.textContent = 'All firewall lockdown rules removed & no longer active!'; }
      else if (hasSettings) { m.style.color = '#3fb950'; m.textContent = 'Firewall lockdown rules verified & active!'; }
      else { m.style.color = '#38bdf8'; m.textContent = 'Admin Lock enabled — open Admin Lock tab to add trusted devices or VPN restrictions.'; }
    }
    setTimeout(function() {
      if (ov) ov.style.display = 'none';
      if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(false);
      var tBtn = document.getElementById('btnSetAdminLockMod');
      if (tBtn) {
        tBtn.disabled = false;
        var on = !!window._alEnabledState;
        tBtn.innerText = 'Admin Lock: ' + (on ? 'Enabled' : 'Disabled');
        tBtn.style.borderColor = on ? '#3fb950' : '#f85149';
        tBtn.style.color = on ? '#3fb950' : '#ff7b72';
      }
      if (typeof window._ccSyncMods === 'function') window._ccSyncMods();
      if (onDone) onDone();
    }, 2000);
  }

  window.saveAdminLockSettings = function(forceEn, sBtn) {
    var isDisabling = (forceEn === '0');
    var en = (forceEn === '0' || forceEn === '1') ? forceEn : (window._alEnabledState ? '1' : '0');
    var want = (en === '1');
    var wlCb = document.getElementById('chkAlWlEn'), vpnCb = document.getElementById('chkAlVpnEn');
    if (wlCb) window._alWlEn = !!wlCb.checked;
    if (vpnCb) window._alVpnEn = !!vpnCb.checked;
    var aMacs = String(((document.getElementById('alAllowMacsIn')||{}).value) || '').toUpperCase().replace(/[^0-9A-Fa-f:,]/g, '').trim();
    if (!aMacs && window._alWlEn) {
      window._alWlEn = false;
      if (wlCb && wlCb.syncUI) wlCb.syncUI(false);
    }
    var exVpn = String(((document.getElementById('alVpnExtraIn')||{}).value) || '').replace(/[^0-9a-fA-F.:/,]/g, '');
    var vDeny = Object.keys(window._alVpnDenyMap || {}).concat(exVpn ? exVpn.split(',') : []).filter(function(v, i, a){ return v && a.indexOf(v) === i; }).join(',');
    var hasSettings = !!(aMacs.length > 0 || vDeny.length > 0);
    var m = document.getElementById('alAllowDdMenu'); if (m) m.style.display = 'none';

    window._alFullSaving = true;
    if (typeof window.ccLockModButtons === 'function') window.ccLockModButtons(true);
    var sb = sBtn || document.getElementById('btnSaveAdminLock');
    if (sb) { sb.disabled = true; sb.innerText = 'Saving...'; }

    openCleanAlModal(isDisabling, hasSettings);
    var prevU = window._lastAlUpd || '';
    sendNodeCmd('save_admin_lock|' + en + '|' + aMacs + '|' + vDeny + '|' + (window._alWlEn ? '1' : '0') + '|' + (window._alVpnEn ? '1' : '0'), function() {
      var t = 0, tm = setInterval(function() {
        t++;
        fetch('/user/cc_admin_lock.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j) {
            if ((j && j.updated && j.updated !== prevU) || t >= 26) {
              clearInterval(tm);
              if (j) window._lastAlJson = j;
              window._alEnabledState = j ? !!j.enabled : want;
              window._alFullSaving = false;
              if (sb) { sb.disabled = !window._alEnabledState; sb.innerText = 'Save Lockdown Rules'; }
              finishCleanAlModal(isDisabling, hasSettings, function() {
                window.loadAdminLockStatus();
              });
            }
          }).catch(function(){});
      }, 450);
    });
  };
})();
(function(){
  var navIds = ['mainTabHlt','mainTabDev','mainTabNet','mainTabWol','mainTabAl','mainTabSched','mainTabPtl','mainTabScr','mainTabEm','mainTabMod'];
  try {
    var cached = JSON.parse(localStorage.getItem('cc_nav_vis_v1') || 'null');
    if (cached && typeof cached === 'object') {
      navIds.forEach(function(id) {
        var el = document.getElementById(id);
        if (el && typeof cached[id] === 'boolean') {
          el.style.setProperty('display', cached[id] ? 'inline-flex' : 'none', 'important');
        }
      });
    }
  } catch (e) {}

  var sPre = document.getElementById('ccPreNavHide');
  if (sPre && sPre.parentNode) sPre.parentNode.removeChild(sPre);
  var nav = document.querySelector('.cc-nav-bar');
  if (nav) nav.style.setProperty('visibility', 'visible', 'important');

  var _oSyncFast = window._ccSyncMods;
  window._ccSyncMods = function() {
    if (_oSyncFast) _oSyncFast();
    try {
      var snap = {};
      navIds.forEach(function(id) {
        var el = document.getElementById(id);
        if (el) snap[id] = (el.style.display !== 'none');
      });
      localStorage.setItem('cc_nav_vis_v1', JSON.stringify(snap));
    } catch (e) {}
  };
})();
(function(){
  function showUpdModalClean(titleTxt) {
    var ov = document.getElementById('ccUpdProgModal');
    if (!ov) {
      ov = document.createElement('div');
      ov.id = 'ccUpdProgModal';
      ov.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.82);z-index:99999;display:flex;align-items:center;justify-content:center;padding:16px;';
      ov.innerHTML = '<div style="background:#1c2430;border:1px solid #38bdf8;border-radius:12px;max-width:440px;width:100%;padding:20px 22px;box-shadow:0 12px 32px rgba(0,0,0,0.78);color:#e6edf3;text-align:center;">'
        + '<div id="ccUpdMdlTitle" style="font-size:16px;font-weight:700;color:#fff;margin-bottom:6px;">Updating ccMerlin</div>'
        + '<div id="ccUpdMdlTxt" style="font-size:13.5px;color:#cbd5e1;margin-bottom:14px;">Initializing GitHub download...</div>'
        + '<div style="height:8px;width:100%;background:rgba(0,0,0,0.45);border-radius:999px;overflow:hidden;border:1px solid #30363d;">'
        + '<div id="ccUpdMdlBar" style="height:100%;width:5%;background:linear-gradient(90deg,#38bdf8,#3fb950);transition:width 0.25s;"></div></div>'
        + '<div id="ccUpdMdlSub" style="font-size:11.5px;color:#e3b341;margin-top:10px;font-weight:600;">Please wait &mdash; do not refresh or close this page while updating.</div>'
        + '<button id="ccUpdMdlClose" type="button" class="cc-btn" style="display:none !important;margin:14px auto 0;padding:6px 18px;font-size:13px;" onclick="document.getElementById(\'ccUpdProgModal\').style.display=\'none\'">Close</button></div>';
      document.body.appendChild(ov);
    }
    ov.style.display = 'flex';
    var t = document.getElementById('ccUpdMdlTitle'), m = document.getElementById('ccUpdMdlTxt');
    var b = document.getElementById('ccUpdMdlBar'), s = document.getElementById('ccUpdMdlSub'), c = document.getElementById('ccUpdMdlClose');
    if (t) t.textContent = titleTxt || 'Updating ccMerlin';
    if (m) { m.style.color = '#cbd5e1'; m.textContent = 'Connecting to GitHub...'; }
    if (b) { b.style.width = '5%'; b.style.background = 'linear-gradient(90deg,#38bdf8,#3fb950)'; }
    if (s) s.style.setProperty('display', 'block', 'important');
    if (c) c.style.setProperty('display', 'none', 'important');
  }

  function runGitHubUpdateClean(cmd, titleTxt) {
    var b1 = document.getElementById('btnChkUpd'), b2 = document.getElementById('btnForceUpd');
    if (b1) b1.disabled = true;
    if (b2) b2.disabled = true;
    showUpdModalClean(titleTxt);
    pokeRouter(cmd);
    var tr = 0, tm = setInterval(function() {
      tr++;
      fetch('/user/cc_upd_status.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(st) {
          var m = document.getElementById('ccUpdMdlTxt'), b = document.getElementById('ccUpdMdlBar');
          var s = document.getElementById('ccUpdMdlSub'), c = document.getElementById('ccUpdMdlClose');
          if (st) {
            if (b && st.pct) b.style.width = st.pct + '%';
            if (m && st.msg) m.textContent = st.msg;
            if (st.done) {
              clearInterval(tm);
              if (b1) b1.disabled = false;
              if (b2) b2.disabled = false;
              if (st.ok) {
                if (m) m.style.color = '#3fb950';
                setTimeout(function() { location.reload(); }, 2000);
              } else {
                if (b) { b.style.width = '100%'; b.style.background = '#da3633'; }
                if (m) m.style.color = '#ff7b72';
                if (s) s.style.setProperty('display', 'none', 'important');
                if (c) c.style.setProperty('display', 'inline-flex', 'important');
              }
            }
          } else if (tr >= 40) {
            clearInterval(tm);
            if (b1) b1.disabled = false;
            if (b2) b2.disabled = false;
            if (m) { m.style.color = '#e3b341'; m.textContent = 'Update finished — reloading page...'; }
            setTimeout(function() { location.reload(); }, 2000);
          }
        }).catch(function(){});
    }, 450);
  }

  var _oChkClean = window.checkCcUpdate;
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
            runGitHubUpdateClean('start_cc_d_amtmupdate', 'Installing ccMerlin v' + rv);
          }}]
        });
      }
      return;
    }
    if (_oChkClean) _oChkClean(btn);
  };

  window.forceCcUpdate = function(btn) {
    var origTxt = btn ? btn.textContent : 'Force Reinstall';
    if (btn) { if (typeof lockBtnW === 'function') lockBtnW(btn); btn.disabled = true; btn.textContent = 'Checking...'; }
    pokeRouter('start_cc_d_chkupdate');
    var tr = 0, tm = setInterval(function() {
      tr++;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j) {
          if ((j && j.remote) || tr >= 14) {
            clearInterval(tm);
            if (btn) { btn.disabled = false; btn.textContent = origTxt; }
            var curV = (j && j.cur) || ((document.getElementById('ccVerBadge') || {}).innerText || '1.3.0').replace(/^v/i, '').trim();
            var remV = (j && j.remote) || '';
            var boxBase = 'width:100%;max-width:100%;box-sizing:border-box;padding:10px 12px;border-radius:8px;margin-bottom:10px;overflow-wrap:anywhere;word-break:break-word;';
            if (!remV) {
              if (typeof window.ccShowStyledConfirm === 'function') {
                window.ccShowStyledConfirm({
                  title: 'GitHub Unreachable', borderColor: '#38bdf8',
                  html: '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;">Could not reach GitHub to verify remote version or checksums. No files were changed.</div>',
                  buttons: new Array()
                });
              }
              return;
            }
            var a = String(curV).split('.'), b = String(remV).split('.'), diff = 0;
            for (var i = 0; i < 3; i++) { var av = parseInt(a[i]||'0',10)||0, bv = parseInt(b[i]||'0',10)||0; if (bv > av) { diff = 1; break; } if (bv < av) { diff = -1; break; } }
            var titleTxt = (diff > 0) ? ('Update to v' + remV + '?') : ((diff < 0) ? ('Downgrade to v' + remV + '?') : ('Force Reinstall v' + remV + '?'));
            var btnTxt = (diff > 0) ? ('Update to v' + remV) : ((diff < 0) ? ('Downgrade to v' + remV) : 'Force Reinstall Now');
            var btnCol = (diff < 0) ? '#ff7b72' : '#3fb950';
            var bodyHtml = '';
            if (diff > 0) {
              bodyHtml = '<div style="' + boxBase + 'background:rgba(63,185,80,0.14);border:1px solid #3fb950;color:#56d364;"><strong>&#10004; Newer Version Available:</strong><br>Installed: <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> &rarr; GitHub: <code style="white-space:nowrap;">v' + escHtml(remV) + '</code></div>Downloads and verifies <code>SHA256SUMS</code> + <code>sh -n</code> syntax in staging before applying. All settings &amp; SSH keys are preserved.';
            } else if (diff < 0) {
              bodyHtml = '<div style="' + boxBase + 'background:rgba(248,81,73,0.16);border:1px solid #f85149;color:#ff7b72;"><strong>&#9888; Version Mismatch (Downgrade Warning):</strong><br>Installed: <code style="white-space:nowrap;">v' + escHtml(curV) + '</code> &rarr; GitHub: <code style="white-space:nowrap;">v' + escHtml(remV) + '</code></div>GitHub currently hosts an <strong>older</strong> version than what is installed on your router. Proceeding will downgrade your scripts to <strong>v' + escHtml(remV) + '</strong> (verified via <code>SHA256SUMS</code> &amp; <code>sh -n</code> before touching live files).';
            } else {
              bodyHtml = 'Re-downloads all core files for <code style="white-space:nowrap;">v' + escHtml(remV) + '</code> into a staging folder and verifies <code>SHA256SUMS</code> + <code>sh -n</code> syntax before touching any live files.<br><br>All saved settings, profiles, device labels, and SSH keys are preserved.';
            }
            if (typeof window.ccShowStyledConfirm === 'function') {
              window.ccShowStyledConfirm({
                title: titleTxt, borderColor: '#38bdf8', html: bodyHtml,
                buttons: [{
                  text: btnTxt, color: btnCol,
                  onClick: function() { runGitHubUpdateClean('start_cc_d_forceupdate', (diff > 0) ? ('Updating to v' + remV) : ((diff < 0) ? ('Downgrading to v' + remV) : ('Reinstalling ccMerlin v' + remV))); }
                }]
              });
            }
          }
        }).catch(function(){});
    }, 550);
  };
})();
(function(){
  var _oForceFmt = window.forceCcUpdate;
  var _oMdlFmt = window.ccShowStyledConfirm;
  window.ccShowStyledConfirm = function(opts) {
    if (opts && opts.title && /^(Force Reinstall|Update to|Downgrade to) v/.test(opts.title) && opts.html) {
      var codePill = 'display:inline-block;padding:1px 7px;border-radius:5px;background:rgba(56,189,248,0.12);border:1px solid rgba(56,189,248,0.32);color:#79c0ff;font-family:Consolas,monospace;font-size:12px;font-weight:600;white-space:nowrap;';
      opts.html = opts.html
        .replace(/<code[^>]*>([^<]+)<\/code>/g, '<span style="' + codePill + '">$1</span>')
        .replace(/<br><br>/g, '</div><div style="margin-top:10px;padding:8px 11px;border-radius:7px;background:rgba(63,185,80,0.08);border:1px solid rgba(63,185,80,0.28);color:#8ddb8c;font-size:12.5px;">&#10004; ');
      opts.html = '<div style="line-height:1.55;">' + opts.html + '</div>';
    }
    if (_oMdlFmt) _oMdlFmt(opts);
  };
})();
(function(){
  function renderHotfixBanner(j) {
    var btnForce = document.getElementById('btnForceUpd');
    if (!btnForce) return;
    var card = btnForce.closest ? (btnForce.closest('.cc-card') || btnForce.parentNode) : btnForce.parentNode;
    if (!card) return;
    var note = document.getElementById('ccHotfixNote');
    if (j && j.hotfix && !j.avail) {
      if (!note) {
        note = document.createElement('div');
        note.id = 'ccHotfixNote';
        note.style.cssText = 'margin-top:10px;padding:8px 11px;border-radius:7px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12.5px;line-height:1.45;';
        card.appendChild(note);
      }
      var cnt = j.changed || 1;
      note.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + String(j.cur || '1.3.0').replace(/[^0-9.]/g, '') + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
    } else if (note && note.parentNode) {
      note.parentNode.removeChild(note);
    }
  }

  var _oChkHf = window.checkCcUpdate;
  window.checkCcUpdate = function(btn) {
    if (_oChkHf) _oChkHf(btn);
    setTimeout(function() {
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j){ if (j) renderHotfixBanner(j); })
        .catch(function(){});
    }, 1800);
  };

  var _hfAutoRan = false;
  var _oShowTabHf = window.showMainTab;
  window.showMainTab = function(tab) {
    if (_oShowTabHf) _oShowTabHf(tab);
    if (String(tab||'').toUpperCase() === 'SETTINGS' && !_hfAutoRan) {
      _hfAutoRan = true;
      pokeRouter('start_cc_d_chkupdate');
      setTimeout(function() {
        fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
          .then(function(r){ return r.ok ? r.json() : null; })
          .then(function(j){ if (j) renderHotfixBanner(j); })
          .catch(function(){});
      }, 2200);
    }
  };
})();
(function(){
  function showHfBanner(j) {
    var bf = document.getElementById('btnForceUpd');
    if (!bf) return;
    var row = bf.parentNode && bf.parentNode.parentNode ? bf.parentNode.parentNode : bf.parentNode;
    var card = row && row.parentNode ? row.parentNode : row;
    if (!card) return;
    var note = document.getElementById('ccHotfixNote');
    if (j && j.hotfix && !j.avail) {
      if (!note) {
        note = document.createElement('div');
        note.id = 'ccHotfixNote';
        note.style.cssText = 'margin-top:10px;padding:8px 11px;border-radius:7px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12.5px;line-height:1.45;';
        card.appendChild(note);
      }
      var cnt = j.changed || 1;
      note.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + String(j.cur || '1.3.0').replace(/[^0-9.]/g, '') + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
    } else if (note && note.parentNode) {
      note.parentNode.removeChild(note);
    }
  }

  function pollHfJson(delayMs) {
    setTimeout(function() {
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j){ if (j) showHfBanner(j); })
        .catch(function(){});
    }, delayMs || 0);
  }

  pollHfJson(150);

  ['showMainTab','openMainTab','switchMainTab','showTab'].forEach(function(fn) {
    if (typeof window[fn] === 'function') {
      var orig = window[fn];
      window[fn] = function(t) {
        var res = orig.apply(this, arguments);
        if (String(t || '').toUpperCase().indexOf('SETTING') !== -1) {
          pokeRouter('start_cc_d_chkupdate');
          pollHfJson(2200);
        }
        return res;
      };
    }
  });

  var bSet = document.getElementById('mainTabSet') || document.getElementById('btnSettings');
  if (bSet) {
    bSet.addEventListener('click', function() {
      pokeRouter('start_cc_d_chkupdate');
      pollHfJson(2200);
    });
  }
})();
(function(){
  function placeHfNote(j) {
    var sub = document.getElementById('ccUpdSub');
    var host = sub && sub.parentNode ? sub.parentNode : null;
    if (!host) return;
    var oldOuter = document.getElementById('ccHotfixNote');
    if (oldOuter && oldOuter.parentNode !== host && oldOuter.parentNode) {
      oldOuter.parentNode.removeChild(oldOuter);
      oldOuter = null;
    }
    if (j && j.hotfix && !j.avail) {
      if (!oldOuter) {
        oldOuter = document.createElement('div');
        oldOuter.id = 'ccHotfixNote';
        oldOuter.style.cssText = 'margin-top:8px;padding:7px 10px;border-radius:6px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12px;line-height:1.4;';
        host.appendChild(oldOuter);
      }
      var cnt = j.changed || 1;
      var ver = String(j.cur || '1.3.0').replace(/[^0-9.]/g, '');
      oldOuter.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + ver + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
    } else if (oldOuter && oldOuter.parentNode) {
      oldOuter.parentNode.removeChild(oldOuter);
    }
  }

  function syncHf() {
    fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? r.json() : null; })
      .then(function(j){ if (j) placeHfNote(j); })
      .catch(function(){});
  }

  var tries = 0, bootTm = setInterval(function() {
    tries++;
    if (document.getElementById('ccUpdSub')) {
      clearInterval(bootTm);
      syncHf();
    } else if (tries > 25) {
      clearInterval(bootTm);
    }
  }, 200);

  var _oChkSync = window.checkCcUpdate;
  window.checkCcUpdate = function(btn) {
    if (_oChkSync) _oChkSync(btn);
    setTimeout(syncHf, 1800);
    setTimeout(syncHf, 3200);
  };
})();
(function(){
  var _oSyncNPill = window.syncNetPortalCard;
  function pinSaveWifiBtn() {
    var gwCb = document.getElementById('chkNetPtlGwifi');
    var bSv = document.getElementById('btnNetPtlGwSave');
    var box = document.getElementById('netPtlGwifiBox');
    if (!gwCb || !bSv) return;
    var row = gwCb.parentNode && gwCb.parentNode.parentNode;
    if (!row) return;
    row.style.display = 'flex';
    row.style.flexWrap = 'wrap';
    row.style.alignItems = 'center';
    row.style.gap = '10px';
    if (gwCb.parentNode) gwCb.parentNode.style.flexShrink = '0';
    if (box) {
      box.style.flex = '1 1 220px';
      box.style.minWidth = '0';
    }
    bSv.style.marginLeft = 'auto';
    bSv.style.flexShrink = '0';
    bSv.style.whiteSpace = 'nowrap';
    if (bSv.parentNode === row && row.lastElementChild !== bSv) {
      row.appendChild(bSv);
    }
  }
  window.syncNetPortalCard = function(j) {
    if (_oSyncNPill) _oSyncNPill(j);
    pinSaveWifiBtn();
  };
  setTimeout(pinSaveWifiBtn, 160);

  function liveCheckHotfix() {
    var sub = document.getElementById('ccUpdSub');
    if (!sub) return;
    pokeRouter('start_cc_d_chkupdate');
    var tries = 0, tm = setInterval(function() {
      tries++;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? r.json() : null; })
        .then(function(j) {
          if (j && j.remote) {
            clearInterval(tm);
            var host = sub.parentNode;
            if (!host) return;
            var note = document.getElementById('ccHotfixNote');
            if (j.hotfix && !j.avail) {
              if (!note) {
                note = document.createElement('div');
                note.id = 'ccHotfixNote';
                note.style.cssText = 'margin-top:8px;padding:7px 10px;border-radius:6px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12px;line-height:1.4;';
                host.appendChild(note);
              }
              var cnt = j.changed || 1;
              var ver = String(j.cur || '1.3.0').replace(/[^0-9.]/g, '');
              note.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + ver + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
            } else if (note && note.parentNode) {
              note.parentNode.removeChild(note);
            }
          } else if (tries >= 14) {
            clearInterval(tm);
          }
        }).catch(function(){});
    }, 550);
  }

  var bSet = document.getElementById('mainTabSet');
  if (bSet && !bSet.dataset.hfWired) {
    bSet.dataset.hfWired = '1';
    bSet.addEventListener('click', liveCheckHotfix);
  }
  var _oSwLiveHf = window.switchMainTab;
  window.switchMainTab = function(t) {
    if (_oSwLiveHf) _oSwLiveHf(t);
    if (String(t || '').toUpperCase() === 'SETTINGS') liveCheckHotfix();
  };
  var _oForceLive = window.forceCcUpdate;
  window.forceCcUpdate = function(btn) {
    var note = document.getElementById('ccHotfixNote');
    if (note && note.parentNode) note.parentNode.removeChild(note);
    if (_oForceLive) _oForceLive(btn);
  };
})();
(function(){
  function paintHfBanner(j) {
    var sub = document.getElementById('ccUpdSub');
    var host = sub && sub.parentNode ? sub.parentNode : null;
    if (!host) return;
    var note = document.getElementById('ccHotfixNote');
    if (j && j.hotfix && !j.avail) {
      if (!note) {
        note = document.createElement('div');
        note.id = 'ccHotfixNote';
        note.style.cssText = 'margin-top:8px;padding:7px 10px;border-radius:6px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12px;line-height:1.4;';
        host.appendChild(note);
      }
      var cnt = j.changed || 1;
      var ver = String(j.cur || '1.3.0').replace(/[^0-9.]/g, '');
      note.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + ver + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
    } else if (note && note.parentNode) {
      note.parentNode.removeChild(note);
    }
  }

  function runFreshHfProbe() {
    if (!document.getElementById('ccUpdSub')) return;
    fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
      .then(function(r){ return r.ok ? (r.headers.get('Last-Modified') || '') : ''; })
      .catch(function(){ return ''; })
      .then(function(prevLm) {
        pokeRouter('start_cc_d_chkupdate');
        var tries = 0, tm = setInterval(function() {
          tries++;
          fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
            .then(function(r) {
              if (!r.ok) return null;
              var lm = r.headers.get('Last-Modified') || '';
              return r.json().then(function(j){ return { j: j, lm: lm }; });
            })
            .then(function(res) {
              if (!res || !res.j) return;
              if ((res.lm && res.lm !== prevLm) || tries >= 12) {
                clearInterval(tm);
                paintHfBanner(res.j);
              }
            }).catch(function(){});
        }, 550);
      });
  }

  var _oSwFreshHf = window.switchMainTab;
  window.switchMainTab = function(t) {
    if (_oSwFreshHf) _oSwFreshHf(t);
    if (String(t || '').toUpperCase() === 'SETTINGS') {
      setTimeout(runFreshHfProbe, 120);
    }
  };
  if (window.activeMainTab === 'SETTINGS') setTimeout(runFreshHfProbe, 250);
})();
(function(){
  function wireSetBtnHf() {
    var b = document.getElementById('mainTabSet');
    if (!b || b.dataset.hfDirect) return;
    b.dataset.hfDirect = '1';
    b.addEventListener('click', function() {
      var sub = document.getElementById('ccUpdSub');
      if (!sub) return;
      fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
        .then(function(r){ return r.ok ? (r.headers.get('Last-Modified') || '') : ''; })
        .catch(function(){ return ''; })
        .then(function(prevLm) {
          pokeRouter('start_cc_d_chkupdate');
          var tries = 0, tm = setInterval(function() {
            tries++;
            fetch('/user/cc_update_chk.json?t=' + Date.now(), {cache:'no-store'})
              .then(function(r) {
                if (!r.ok) return null;
                var lm = r.headers.get('Last-Modified') || '';
                return r.json().then(function(j){ return { j: j, lm: lm }; });
              })
              .then(function(res) {
                if (!res || !res.j) return;
                if ((res.lm && res.lm !== prevLm) || tries >= 12) {
                  clearInterval(tm);
                  var host = sub.parentNode;
                  if (!host) return;
                  var note = document.getElementById('ccHotfixNote');
                  if (res.j.hotfix && !res.j.avail) {
                    if (!note) {
                      note = document.createElement('div');
                      note.id = 'ccHotfixNote';
                      note.style.cssText = 'margin-top:8px;padding:7px 10px;border-radius:6px;background:rgba(227,179,65,0.12);border:1px solid rgba(227,179,65,0.45);color:#e3b341;font-size:12px;line-height:1.4;';
                      host.appendChild(note);
                    }
                    var cnt = res.j.changed || 1;
                    var ver = String(res.j.cur || '1.3.0').replace(/[^0-9.]/g, '');
                    note.innerHTML = '<strong>&#9889; Same-Version Hotfix Available:</strong> ' + cnt + ' file' + (cnt === 1 ? '' : 's') + ' updated on GitHub under <strong>v' + ver + '</strong> &mdash; click <strong>Force Reinstall</strong> to apply.';
                  } else if (note && note.parentNode) {
                    note.parentNode.removeChild(note);
                  }
                }
              }).catch(function(){});
          }, 500);
        });
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', wireSetBtnHf);
  else wireSetBtnHf();
})();
(function(){
  function fixUpdCardLayout() {
    var bChk = document.getElementById('btnChkUpd');
    var note = document.getElementById('ccHotfixNote');
    var card = bChk && bChk.parentNode ? bChk.parentNode.parentNode : null;
    if (!card || card.id === 'tabSettings') return;
    card.style.alignItems = 'flex-start';
    card.style.flexWrap = 'wrap';
    if (note && note.parentNode !== card) {
      note.style.flexBasis = '100%';
      note.style.width = '100%';
      note.style.boxSizing = 'border-box';
      card.appendChild(note);
    } else if (note) {
      note.style.flexBasis = '100%';
      note.style.width = '100%';
      note.style.boxSizing = 'border-box';
    }
  }
  var obs = new MutationObserver(fixUpdCardLayout);
  var tab = document.getElementById('tabSettings');
  if (tab) obs.observe(tab, {childList:true, subtree:true});
  setTimeout(fixUpdCardLayout, 100);
})();
