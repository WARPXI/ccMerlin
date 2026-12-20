(function(){
  var tok = window._ccPtlTok || '';
  var card = document.querySelector('.card');
  if (tok) {
    var pend = ''; try { pend = sessionStorage.getItem('cc_ptl_tab_pend') || ''; } catch(e){}
    if (pend === '1' || window._ccJustLoggedIn) {
      try { sessionStorage.removeItem('cc_ptl_tab_pend'); sessionStorage.setItem('cc_ptl_tab_ok', tok); } catch(e){}
    } else {
      var ok = ''; try { ok = sessionStorage.getItem('cc_ptl_tab_ok') || ''; } catch(e){}
      if (ok !== tok) {
        try { sessionStorage.removeItem('cc_ptl_tab_ok'); } catch(e){}
        fetch('/', {method:'POST', keepalive:true, headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'act=logout'}).catch(function(){});
        if (card) {
          var hdr = card.firstElementChild ? card.firstElementChild.outerHTML : '';
          card.innerHTML = hdr + '<h2>User Portal</h2>'
            + '<div class="sub">Sign in on LAN or VPN to manage your notifications, assigned devices, and allowed self-service controls.</div>'
            + '<div class="note">Notice: Pushover User Keys and portal accounts are stored on the router and manageable by the Admin (portal passwords are stored as salted hashes; User Keys are delivery-only identifiers revocable anytime on pushover.net).</div>'
            + '<form method="POST"><input type="hidden" name="act" value="login">'
            + '<label>Username</label><input type="text" name="usr" autocomplete="off" required>'
            + '<label>Password / PIN</label><input type="password" name="pwd" required>'
            + '<div class="btns"><button type="submit">Sign In</button></div></form>';
          card.style.visibility = 'visible';
        }
        bindF();
        return;
      }
    }
  } else {
    try { sessionStorage.removeItem('cc_ptl_tab_ok'); } catch(e){}
  }
  if (card) card.style.visibility = 'visible';
  function fadeP() {
    setTimeout(function() {
      document.querySelectorAll('.fl-pill,#flMsg').forEach(function(e) {
        e.style.opacity = '0';
        setTimeout(function(){ e.style.display = 'none'; }, 450);
      });
    }, 4200);
  }
  function drawQr() {
    var jq = window.jQuery || window.$;
    if (!jq) return;
    jq('.cc-wqr').each(function() {
      jq(this).empty().qrcode({render:'canvas', width:136, height:136, text:this.getAttribute('data-qr') || ''});
    });
  }
  function bindF() {
    document.querySelectorAll('.card form').forEach(function(f) {
      if (f.dataset.aj) return;
      f.dataset.aj = '1';
      f.addEventListener('submit', function(ev) {
        var act = (f.querySelector('input[name=act]') || {}).value;
        if (act === 'login') { try { sessionStorage.setItem('cc_ptl_tab_pend', '1'); } catch(e){} return; }
        if (act === 'logout') { try { sessionStorage.removeItem('cc_ptl_tab_ok'); sessionStorage.removeItem('cc_ptl_tab_pend'); } catch(e){} return; }
        if (!act) return;
        ev.preventDefault();
        var b = f.querySelector('button[type=submit]');
        if (b) { b.disabled = true; b.style.opacity = '0.6'; }
        var fd = new URLSearchParams(new FormData(f)).toString();
        fetch('/', {method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:fd})
          .then(function(r){ return r.text(); })
          .then(function(h) {
            var d = new DOMParser().parseFromString(h, 'text/html');
            var nc = d.querySelector('.card'), oc = document.querySelector('.card');
            if (nc && oc) { oc.innerHTML = nc.innerHTML; bindF(); drawQr(); fadeP(); }
          }).catch(function(){ f.submit(); });
      });
    });
  }
  bindF(); fadeP();
})();
