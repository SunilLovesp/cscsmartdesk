// Runs inside web pages (injected with chrome.scripting.executeScript).
// Must be self-contained: no references to anything outside this function.
//
// Safety rules (enforced here, in the page):
//  * never submits a form or clicks anything;
//  * never fills password, OTP, PIN, CAPTCHA or hidden fields;
//  * only fills the field the operator selected, or fields the operator's
//    template points at with an explicit CSS selector.
function smartdeskFill(mode, payload) {
  var BLOCK = /pass\s*word|passcode|\botp\b|one[\s-]*time|captcha|\bcvv\b|\bpin\b|mpin|secret|security\s*code/i;
  var NOT_TEXT = ['password', 'hidden', 'file', 'submit', 'button', 'image', 'reset', 'checkbox', 'radio', 'range', 'color'];

  function labelText(el) {
    var out = [];
    if (el.labels) for (var i = 0; i < el.labels.length; i++) out.push(el.labels[i].textContent || '');
    var by = el.getAttribute('aria-labelledby');
    if (by) by.split(/\s+/).forEach(function (id) {
      var l = document.getElementById(id);
      if (l) out.push(l.textContent || '');
    });
    return out.join(' ');
  }

  function blocked(el) {
    if (!el || el === document.body) return 'Click into a form field on the page first.';
    var tag = el.tagName;
    if (tag !== 'INPUT' && tag !== 'TEXTAREA' && tag !== 'SELECT') return 'The selected element is not a form field.';
    var type = (el.getAttribute('type') || 'text').toLowerCase();
    if (tag === 'INPUT' && NOT_TEXT.indexOf(type) >= 0) {
      return type === 'password' ? 'Password fields are never filled.' : 'This kind of field cannot be filled.';
    }
    if ((el.getAttribute('autocomplete') || '').indexOf('one-time-code') >= 0) return 'OTP fields are never filled.';
    var hints = [el.name, el.id, el.getAttribute('placeholder'), el.getAttribute('aria-label'), el.getAttribute('title'), labelText(el)].join(' ');
    if (BLOCK.test(hints)) return 'Password, OTP, PIN and CAPTCHA fields are never filled.';
    if (el.disabled || el.readOnly) return 'This field is read-only.';
    return null;
  }

  function setValue(el, value) {
    var text = String(value == null ? '' : value);
    if (el.tagName === 'SELECT') {
      var want = text.trim().toLowerCase();
      var match = null;
      for (var i = 0; i < el.options.length; i++) {
        var o = el.options[i];
        if (o.value.trim().toLowerCase() === want || (o.textContent || '').trim().toLowerCase() === want) { match = o; break; }
      }
      if (!match) return false;
      el.value = match.value;
    } else {
      // Use the native setter so frameworks (React etc.) notice the change.
      var proto = el.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
      var setter = Object.getOwnPropertyDescriptor(proto, 'value').set;
      setter.call(el, text);
    }
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
    try {
      var old = el.style.outline;
      el.style.outline = '2px solid #2563eb';
      setTimeout(function () { el.style.outline = old; }, 1200);
    } catch (e) { /* styling is cosmetic */ }
    return true;
  }

  if (mode === 'probe') {
    // Is the operator's selected field in this frame?
    var a = document.activeElement;
    var isField = !!a && (a.tagName === 'INPUT' || a.tagName === 'TEXTAREA' || a.tagName === 'SELECT');
    return { candidate: isField, top: window === window.top };
  }

  if (mode === 'focused') {
    var el = document.activeElement;
    var why = blocked(el);
    if (why) return { ok: false, message: why };
    if (!setValue(el, payload.value)) return { ok: false, message: 'No option in this list matches "' + payload.value + '".' };
    return { ok: true, message: 'Filled "' + payload.label + '". Check it before continuing.' };
  }

  if (mode === 'matching') {
    var filled = 0, skipped = 0, missing = 0;
    (payload.fields || []).forEach(function (f) {
      if (!f.selector) return;
      var target = null;
      try { target = document.querySelector(f.selector); } catch (e) { missing++; return; }
      if (!target) { missing++; return; }
      if (blocked(target)) { skipped++; return; }
      if (setValue(target, f.value)) filled++; else skipped++;
    });
    var parts = ['Filled ' + filled + ' field' + (filled === 1 ? '' : 's')];
    if (skipped) parts.push(skipped + ' skipped (protected or no matching option)');
    if (missing) parts.push(missing + ' not found on this page');
    return { ok: filled > 0, filled: filled, skipped: skipped, missing: missing, message: parts.join(', ') + '. Review the form, then submit it yourself.' };
  }

  return { ok: false, message: 'Unknown action' };
}

if (typeof module !== 'undefined') module.exports = { smartdeskFill: smartdeskFill };
