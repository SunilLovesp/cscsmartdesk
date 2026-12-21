// SmartDesk Form Assistant — service worker.
// Talks to the CSC SmartDesk app on this computer (127.0.0.1 only) and
// fills the operator's selected field. It never submits forms.
importScripts('fill.js');

const PORTS = [47615, 47616, 47617, 47618, 47619];

async function request(port, path, { method = 'GET', token, body } = {}) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 1500);
  try {
    const res = await fetch(`http://127.0.0.1:${port}${path}`, {
      method,
      signal: controller.signal,
      headers: {
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...(body ? { 'Content-Type': 'application/json' } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    const text = await res.text();
    return { status: res.status, json: text ? JSON.parse(text) : null };
  } finally {
    clearTimeout(timer);
  }
}

/** Finds the running app; remembers the port for the browser session. */
async function findApp() {
  const { port } = await chrome.storage.session.get('port');
  const order = port ? [port, ...PORTS.filter((p) => p !== port)] : PORTS;
  for (const p of order) {
    try {
      const r = await request(p, '/v1/hello');
      if (r.status === 200 && r.json && r.json.app === 'CSC SmartDesk') {
        await chrome.storage.session.set({ port: p });
        return p;
      }
    } catch (e) {
      /* not running on this port */
    }
  }
  return null;
}

async function token() {
  return (await chrome.storage.local.get('token')).token || null;
}

/** App status for the popup: offline / unpaired / no session / session. */
async function status() {
  const port = await findApp();
  if (!port) return { state: 'offline' };
  const t = await token();
  if (!t) return { state: 'unpaired' };
  const r = await request(port, '/v1/session', { token: t });
  if (r.status === 401) {
    await chrome.storage.local.remove('token');
    return { state: 'unpaired' };
  }
  if (r.status !== 200) return { state: 'error', message: `The app answered ${r.status}.` };
  return r.json.session ? { state: 'session', session: r.json.session } : { state: 'nosession' };
}

async function pair(code) {
  const port = await findApp();
  if (!port) return { ok: false, message: 'CSC SmartDesk is not running, or the browser link is turned off.' };
  const brand = (navigator.userAgentData && navigator.userAgentData.brands || []).map((b) => b.brand).find((b) => /Edge|Chrome/.test(b)) || 'Browser';
  const r = await request(port, '/v1/pair', { method: 'POST', body: { code: String(code).trim(), name: brand } });
  if (r.status === 200 && r.json.token) {
    await chrome.storage.local.set({ token: r.json.token });
    return { ok: true };
  }
  const reasons = {
    no_pairing_in_progress: 'Start pairing in the app first (Auto-Fill Assistant → Browser).',
    wrong_code: 'That code is not correct.',
    too_many_attempts: 'Too many attempts. Start pairing again in the app.',
  };
  return { ok: false, message: reasons[r.json && r.json.error] || 'Pairing failed.' };
}

async function activeTab() {
  const [tab] = await chrome.tabs.query({ active: true, lastFocusedWindow: true });
  return tab;
}

/** Fills the field the operator selected, in whichever frame holds it. */
async function fillFocused(field) {
  const tab = await activeTab();
  if (!tab || !/^https?:/.test(tab.url || '')) return { ok: false, message: 'Open the portal page first.' };
  const probes = await chrome.scripting.executeScript({ target: { tabId: tab.id, allFrames: true }, func: smartdeskFill, args: ['probe', null] });
  const candidates = probes.filter((p) => p.result && p.result.candidate);
  const chosen = candidates.find((p) => !p.result.top) || candidates[0] || probes.find((p) => p.result && p.result.top);
  if (!chosen) return { ok: false, message: 'Click into a form field on the page first.' };
  const [res] = await chrome.scripting.executeScript({
    target: { tabId: tab.id, frameIds: [chosen.frameId] },
    func: smartdeskFill,
    args: ['focused', { label: field.label, value: field.value }],
  });
  return res.result;
}

/** Fills every template field that has a selector (top frame). */
async function fillMatching(fields) {
  const tab = await activeTab();
  if (!tab || !/^https?:/.test(tab.url || '')) return { ok: false, message: 'Open the portal page first.' };
  const [res] = await chrome.scripting.executeScript({ target: { tabId: tab.id }, func: smartdeskFill, args: ['matching', { fields }] });
  return res.result;
}

/** Keyboard command: fill the next field of the session, in order. */
async function fillNext() {
  const s = await status();
  if (s.state !== 'session') {
    await flashBadge('!', s.state === 'unpaired' ? 'Pair the extension with SmartDesk first' : 'Start a form in SmartDesk first');
    return;
  }
  const fields = s.session.fields;
  const key = `next:${s.session.template}:${s.session.customer}`;
  const index = ((await chrome.storage.session.get(key))[key] || 0) % fields.length;
  const result = await fillFocused(fields[index]);
  if (result && result.ok) {
    await chrome.storage.session.set({ [key]: index + 1 });
    await flashBadge(`${index + 1}/${fields.length}`, `Filled ${fields[index].label}`);
  } else {
    await flashBadge('!', (result && result.message) || 'Could not fill');
  }
}

async function flashBadge(text, title) {
  await chrome.action.setBadgeBackgroundColor({ color: text === '!' ? '#dc2626' : '#2563eb' });
  await chrome.action.setBadgeText({ text });
  await chrome.action.setTitle({ title: `SmartDesk: ${title}` });
  setTimeout(() => chrome.action.setBadgeText({ text: '' }), 4000);
}

chrome.commands.onCommand.addListener((command) => {
  if (command === 'fill-next-field') fillNext();
});

chrome.runtime.onMessage.addListener((msg, _sender, reply) => {
  const handlers = {
    status: () => status(),
    pair: () => pair(msg.code),
    unpair: async () => { await chrome.storage.local.remove('token'); return { ok: true }; },
    fillFocused: () => fillFocused(msg.field),
    fillMatching: () => fillMatching(msg.fields),
    resetOrder: async () => { await chrome.storage.session.clear(); return { ok: true }; },
  };
  const handler = handlers[msg.type];
  if (!handler) return false;
  handler().then(reply, (e) => reply({ ok: false, message: String(e && e.message || e) }));
  return true; // async reply
});
