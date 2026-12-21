import { test } from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const { smartdeskFill } = require(process.env.FILL_JS ?? '../../assets/browser_extension/fill.js');

function page(html) {
  const dom = new JSDOM(`<!doctype html><body>${html}</body>`, { pretendToBeVisual: true });
  const { window } = dom;
  // Expose the page's globals the way a content script sees them.
  for (const k of ['document', 'window', 'HTMLInputElement', 'HTMLTextAreaElement', 'Event']) globalThis[k] = window[k];
  return window;
}

test('fills the focused input and fires input/change events', () => {
  const w = page('<input id="name">');
  const el = w.document.getElementById('name');
  const events = [];
  el.addEventListener('input', () => events.push('input'));
  el.addEventListener('change', () => events.push('change'));
  el.focus();
  const r = smartdeskFill('focused', { label: 'Name', value: 'Ramesh' });
  assert.equal(r.ok, true);
  assert.equal(el.value, 'Ramesh');
  assert.deepEqual(events, ['input', 'change']);
});

test('refuses password, OTP, CAPTCHA and PIN fields however they are marked', () => {
  const cases = [
    '<input id="f" type="password">',
    '<input id="f" autocomplete="one-time-code">',
    '<input id="f" name="otp">',
    '<input id="f" placeholder="Enter CAPTCHA">',
    '<label for="f">Login PIN</label><input id="f">',
    '<span id="l">Enter OTP</span><input id="f" aria-labelledby="l">',
    '<input id="f" readonly>',
    '<input id="f" type="hidden">',
  ];
  for (const html of cases) {
    const w = page(html);
    const el = w.document.getElementById('f');
    el.focus();
    const r = smartdeskFill('focused', { label: 'X', value: 'secret' });
    assert.equal(r.ok, false, html);
    assert.notEqual(el.value, 'secret', html);
  }
});

test('selects a matching option by text or value; reports no match', () => {
  const w = page('<select id="g"><option value="">--</option><option value="M">Male</option><option value="F">Female</option></select>');
  const el = w.document.getElementById('g');
  el.focus();
  assert.equal(smartdeskFill('focused', { label: 'Gender', value: 'Female' }).ok, true);
  assert.equal(el.value, 'F');
  assert.equal(smartdeskFill('focused', { label: 'Gender', value: 'Other' }).ok, false);
});

test('nothing focused gives guidance', () => {
  page('<input id="a">');
  assert.match(smartdeskFill('focused', { label: 'X', value: 'y' }).message, /Click into a form field/);
});

test('matching fill uses selectors, skips protected fields, and never submits', () => {
  const w = page(`<form id="frm">
    <input name="applicant">
    <input id="pw" type="password">
    <textarea id="addr"></textarea>
    <button type="submit">Submit</button></form>`);
  let submitted = false;
  w.document.getElementById('frm').addEventListener('submit', () => { submitted = true; });
  const r = smartdeskFill('matching', {
    fields: [
      { selector: '[name=applicant]', value: 'Ramesh' },
      { selector: '#pw', value: 'nope' },
      { selector: '#addr', value: '12 MG Road' },
      { selector: '#missing', value: 'x' },
      { selector: '<<bad', value: 'x' },
    ],
  });
  assert.equal(r.filled, 2);
  assert.equal(r.skipped, 1);
  assert.equal(r.missing, 2);
  assert.equal(w.document.querySelector('[name=applicant]').value, 'Ramesh');
  assert.equal(w.document.getElementById('pw').value, '');
  assert.equal(w.document.getElementById('addr').value, '12 MG Road');
  assert.equal(submitted, false);
  assert.match(r.message, /submit it yourself/);
});

test('works with React-style controlled inputs (native setter)', () => {
  const w = page('<input id="r">');
  const el = w.document.getElementById('r');
  // Simulate React overriding the instance value property.
  let tracked = '';
  Object.defineProperty(el, 'value', { configurable: true, get: () => tracked, set: (v) => { tracked = 'via-instance:' + v; } });
  el.focus();
  smartdeskFill('focused', { label: 'X', value: 'abc' });
  assert.equal(tracked, '', 'the instance setter (React tracker) must be bypassed');
  delete el.value;
  assert.equal(el.value, 'abc', 'the real DOM value was set through the prototype setter');
});

test('probe reports whether this frame holds a focused field', () => {
  const w = page('<input id="a">');
  assert.equal(smartdeskFill('probe').candidate, false);
  w.document.getElementById('a').focus();
  assert.equal(smartdeskFill('probe').candidate, true);
});
