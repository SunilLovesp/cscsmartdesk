// SmartDesk Form Assistant — popup UI.
const $ = (id) => document.getElementById(id);
const send = (msg) => chrome.runtime.sendMessage(msg);

function show(id) {
  for (const s of ['offline', 'unpaired', 'nosession', 'session']) $(s).hidden = s !== id;
  $('unpair').hidden = id === 'offline' || id === 'unpaired';
}

function setStatus(text, ok) {
  $('status').textContent = text || '';
  $('status').className = 'status ' + (ok === undefined ? '' : ok ? 'ok' : 'bad');
}

function mask(value) {
  const v = String(value || '');
  return v.length <= 4 ? '•'.repeat(v.length) : '•'.repeat(Math.min(6, v.length - 4)) + v.slice(-4);
}

function renderSession(session) {
  $('template').textContent = session.template;
  $('customer').textContent = session.customer;
  const list = $('fields');
  list.replaceChildren();
  for (const f of session.fields) {
    const li = document.createElement('li');
    const text = document.createElement('div');
    text.className = 'text';
    const label = document.createElement('div');
    label.className = 'label';
    label.textContent = f.label;
    const value = document.createElement('div');
    value.className = 'value';
    value.textContent = f.value ? (f.sensitive ? mask(f.value) : f.value) : '— empty —';
    text.append(label, value);
    if (f.group) {
      const g = document.createElement('div');
      g.className = 'group';
      g.textContent = f.group;
      text.append(g);
    }
    const fill = document.createElement('button');
    fill.textContent = 'Fill';
    fill.disabled = !f.value;
    fill.addEventListener('click', async () => {
      const r = await send({ type: 'fillFocused', field: f });
      setStatus(r && r.message, r && r.ok);
    });
    const copy = document.createElement('button');
    copy.className = 'secondary';
    copy.textContent = 'Copy';
    copy.disabled = !f.value;
    copy.addEventListener('click', async () => {
      await navigator.clipboard.writeText(f.value);
      setStatus(`Copied ${f.label}`, true);
    });
    li.append(text, fill, copy);
    list.append(li);
  }
  $('matching').hidden = !session.fields.some((f) => f.selector);
  $('fillMatching').onclick = async () => {
    const r = await send({ type: 'fillMatching', fields: session.fields.filter((f) => f.selector && f.value) });
    setStatus(r && r.message, r && r.ok);
  };
}

async function refresh() {
  setStatus('');
  $('subtitle').textContent = 'Connecting…';
  const s = await send({ type: 'status' });
  const titles = { offline: 'App not running', unpaired: 'Not paired', nosession: 'Connected', session: 'Connected', error: 'Error' };
  $('subtitle').textContent = titles[s.state] || '';
  if (s.state === 'session') {
    renderSession(s.session);
    show('session');
  } else if (s.state === 'error') {
    show('offline');
    setStatus(s.message, false);
  } else {
    show(s.state);
  }
  if (s.state === 'unpaired') $('code').focus();
}

$('pairForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  $('pairError').textContent = '';
  const r = await send({ type: 'pair', code: $('code').value });
  if (r.ok) refresh();
  else $('pairError').textContent = r.message;
});
$('retry').addEventListener('click', refresh);
$('refresh').addEventListener('click', refresh);
$('unpair').addEventListener('click', async (e) => {
  e.preventDefault();
  await send({ type: 'unpair' });
  refresh();
});

refresh();
