// End-to-end test: real Chrome + the extension + the SmartDesk bridge.
// Usage: node e2e.mjs <bridgePort> <pairingCode>   (started by the Dart test)
// Chrome is driven over --remote-debugging-pipe; the extension is loaded with
// CDP Extensions.loadUnpacked (branded Chrome no longer honours --load-extension).
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const [bridgePort, pairingCode] = process.argv.slice(2);
const chromePath = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const extensionDir = resolve(import.meta.dirname, '../../assets/browser_extension');
const profile = mkdtempSync(join(tmpdir(), 'sd-chrome-'));

const chrome = spawn(chromePath, [
  '--headless=new', '--remote-debugging-pipe', '--enable-unsafe-extension-debugging',
  `--user-data-dir=${profile}`, '--no-first-run', '--no-default-browser-check', 'about:blank',
], { stdio: ['ignore', 'ignore', 'ignore', 'pipe', 'pipe'] });

// ---- CDP over the pipe (messages are NUL-terminated JSON) ----
let nextId = 1;
const pending = new Map();
const listeners = [];
let buffer = '';
chrome.stdio[4].on('data', (chunk) => {
  buffer += chunk.toString();
  let i;
  while ((i = buffer.indexOf('\0')) >= 0) {
    const msg = JSON.parse(buffer.slice(0, i));
    buffer = buffer.slice(i + 1);
    if (msg.id && pending.has(msg.id)) {
      const { resolve: ok, reject } = pending.get(msg.id);
      pending.delete(msg.id);
      msg.error ? reject(new Error(`${msg.error.message}`)) : ok(msg.result);
    } else listeners.forEach((l) => l(msg));
  }
});
function cdp(method, params = {}, sessionId) {
  const id = nextId++;
  chrome.stdio[3].write(JSON.stringify({ id, method, params, ...(sessionId ? { sessionId } : {}) }) + '\0');
  return new Promise((ok, reject) => pending.set(id, { resolve: ok, reject }));
}
async function evaluate(sessionId, expression) {
  const r = await cdp('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true }, sessionId);
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description ?? r.exceptionDetails.text);
  return r.result.value;
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
function check(cond, what) {
  if (!cond) throw new Error(`FAILED: ${what}`);
  console.log(`ok - ${what}`);
}

// A local "portal" page with a form.
const page = createServer((_, res) => {
  res.writeHead(200, { 'content-type': 'text/html' });
  res.end(`<!doctype html><form id="f" onsubmit="window.submitted=true;return false">
    <label for="name">Applicant name</label><input id="name">
    <label for="otp">OTP</label><input id="otp">
    <input id="pw" type="password">
    <select id="gender"><option value="">--</option><option value="M">Male</option></select>
    <button>Submit</button></form>`);
}).listen(0, '127.0.0.1');
await new Promise((r) => page.once('listening', r));
const pageUrl = `http://127.0.0.1:${page.address().port}/form`;

try {
  const { id: extensionId } = await cdp('Extensions.loadUnpacked', { path: extensionDir });
  check(!!extensionId, `extension loaded (${extensionId})`);

  // Find and attach to the extension's service worker.
  await cdp('Target.setDiscoverTargets', { discover: true });
  let sw;
  for (let i = 0; i < 50 && !sw; i++) {
    const { targetInfos } = await cdp('Target.getTargets');
    sw = targetInfos.find((t) => t.type === 'service_worker' && t.url.includes(extensionId));
    if (!sw) await sleep(100);
  }
  check(!!sw, 'service worker started (manifest and background.js valid)');
  const { sessionId: swSession } = await cdp('Target.attachToTarget', { targetId: sw.targetId, flatten: true });
  // The worker may still be evaluating its scripts right after it starts
  // (slow under load), so give importScripts a moment.
  let fillType;
  for (let i = 0; i < 50 && fillType !== 'function'; i++) {
    fillType = await evaluate(swSession, 'typeof smartdeskFill');
    if (fillType !== 'function') await sleep(100);
  }
  check(fillType === 'function', 'fill.js imported into the worker');

  if (bridgePort) {
    check((await evaluate(swSession, 'findApp()')) === Number(bridgePort), 'extension found the SmartDesk bridge');
    check((await evaluate(swSession, 'status().then(s => s.state)')) === 'unpaired', 'reports "unpaired" before pairing');
    check((await evaluate(swSession, `pair('000000').then(r => r.ok)`)) === false, 'wrong pairing code refused');
    check((await evaluate(swSession, `pair('${pairingCode}').then(r => r.ok)`)) === true, 'paired with the code from the app');
    const s = await evaluate(swSession, 'status()');
    check(s.state === 'session' && s.session.fields.length === 3, 'reads the active fill session');

    // Open the portal page, focus a field, fill via the extension.
    const { targetId } = await cdp('Target.createTarget', { url: pageUrl });
    const { sessionId: pageSession } = await cdp('Target.attachToTarget', { targetId, flatten: true });
    await cdp('Target.activateTarget', { targetId });
    for (let i = 0; i < 50; i++) {
      if ((await evaluate(pageSession, 'document.readyState')) === 'complete') break;
      await sleep(100);
    }
    await evaluate(pageSession, "document.getElementById('name').focus()");
    const r1 = await evaluate(swSession, `fillFocused({label: 'Applicant name', value: 'Ramesh Kumar'})`);
    check(r1.ok && (await evaluate(pageSession, "document.getElementById('name').value")) === 'Ramesh Kumar', 'filled the focused field in a real page');

    await evaluate(pageSession, "document.getElementById('otp').focus()");
    const r2 = await evaluate(swSession, `fillFocused({label: 'X', value: '123456'})`);
    check(!r2.ok && (await evaluate(pageSession, "document.getElementById('otp').value")) === '', 'refused the OTP field');

    const r3 = await evaluate(swSession, `fillMatching([{selector: '#gender', value: 'Male'}, {selector: '#pw', value: 'x'}])`);
    check(r3.filled === 1 && r3.skipped === 1, 'fill matching: selected the option, skipped the password field');
    check((await evaluate(pageSession, 'window.submitted === true')) === false, 'the form was never submitted');
  }
  console.log('E2E PASSED');
} catch (e) {
  console.error(String(e?.stack ?? e));
  process.exitCode = 1;
} finally {
  page.close();
  chrome.kill();
  await sleep(300);
  rmSync(profile, { recursive: true, force: true });
}
