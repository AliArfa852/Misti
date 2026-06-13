// Misti — first-time user guide (shown once on first launch).
// Self-contained: injects its own DOM + styles, theme-aware via CSS vars.
// Re-openable any time via window.mistiShowWelcome().

import Storage from './storage.js';

const SEEN_KEY = 'misti-welcome-seen';

function _openSettingsTab(tab) {
  const railSettings = document.getElementById('rail-settings');
  if (railSettings) railSettings.click();
  // Activate the requested settings tab once the modal is in the DOM.
  setTimeout(() => {
    const tabBtn = document.querySelector(`[data-settings-tab="${tab}"]`);
    if (tabBtn) tabBtn.click();
  }, 60);
}

function _injectStyles() {
  if (document.getElementById('misti-welcome-styles')) return;
  const css = `
  #misti-welcome-overlay{position:fixed;inset:0;z-index:10000;display:flex;
    align-items:center;justify-content:center;background:rgba(0,0,0,0.55);
    backdrop-filter:blur(2px);animation:misti-w-fade .18s ease-out}
  #misti-welcome-card{width:min(560px,92vw);max-height:90vh;overflow:auto;
    background:var(--panel,#1a1a1a);color:var(--fg,#eee);
    border:1px solid var(--border,#333);border-radius:14px;
    box-shadow:0 18px 60px rgba(0,0,0,0.45);padding:28px 30px 24px;
    animation:misti-w-rise .22s ease-out}
  #misti-welcome-card h2{margin:0 0 4px;font-size:1.5rem;font-weight:650}
  #misti-welcome-card .misti-w-sub{opacity:.7;margin:0 0 18px;font-size:.92rem;line-height:1.5}
  #misti-welcome-card ul.misti-w-feats{list-style:none;margin:0 0 20px;padding:0;
    display:grid;grid-template-columns:1fr 1fr;gap:10px 18px}
  #misti-welcome-card ul.misti-w-feats li{font-size:.86rem;opacity:.9;line-height:1.4}
  #misti-welcome-card ul.misti-w-feats li b{display:block;font-weight:600;opacity:1}
  .misti-w-steps{border:1px solid var(--border,#333);border-radius:10px;padding:14px 16px;margin-bottom:20px}
  .misti-w-steps ol{margin:0;padding-left:20px}
  .misti-w-steps li{font-size:.88rem;line-height:1.7;margin:0}
  .misti-w-actions{display:flex;gap:10px;flex-wrap:wrap;justify-content:flex-end}
  .misti-w-btn{font:inherit;font-size:.9rem;padding:9px 16px;border-radius:8px;
    cursor:pointer;border:1px solid var(--border,#333);background:transparent;
    color:var(--fg,#eee);transition:opacity .15s}
  .misti-w-btn:hover{opacity:.8}
  .misti-w-btn.primary{border-color:transparent;
    background:var(--send-btn-bg,#2f81f7);color:#fff;font-weight:600}
  @keyframes misti-w-fade{from{opacity:0}to{opacity:1}}
  @keyframes misti-w-rise{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}
  @media(max-width:520px){#misti-welcome-card ul.misti-w-feats{grid-template-columns:1fr}}
  `;
  const el = document.createElement('style');
  el.id = 'misti-welcome-styles';
  el.textContent = css;
  document.head.appendChild(el);
}

function _close() {
  const o = document.getElementById('misti-welcome-overlay');
  if (o) o.remove();
}

function show() {
  _injectStyles();
  _close();
  const overlay = document.createElement('div');
  overlay.id = 'misti-welcome-overlay';
  overlay.innerHTML = `
    <div id="misti-welcome-card" role="dialog" aria-modal="true" aria-label="Welcome to Misti">
      <h2>Welcome to Misti</h2>
      <p class="misti-w-sub">Your self-hosted AI workspace. Everything runs on your
        own hardware with your own data &mdash; private by default. Here is a
        quick tour to get you running.</p>
      <ul class="misti-w-feats">
        <li><b>Chat</b>Talk to any local model or API.</li>
        <li><b>Agent</b>Hand it tools to complete tasks.</li>
        <li><b>Model Catalog</b>Find, download &amp; serve models.</li>
        <li><b>Deep Research</b>Multi-step research reports.</li>
        <li><b>Documents</b>Write with AI assistance.</li>
        <li><b>Memory</b>It learns your preferences over time.</li>
      </ul>
      <div class="misti-w-steps">
        <ol>
          <li><b>Connect a model.</b> Open <b>Settings &rarr; Add Models</b> to add
            an endpoint and paste your <b>API key</b> (stored encrypted).</li>
          <li><b>Set a usage limit (optional).</b> Set <code>MISTI_DAILY_REQUEST_LIMIT</code>
            in <code>.env</code> to cap daily API requests and avoid surprise bills.</li>
          <li><b>Pick a theme.</b> Light, Dark, or Grey from the Theme panel.</li>
        </ol>
      </div>
      <div class="misti-w-actions">
        <button class="misti-w-btn" data-misti-w="theme">Pick a theme</button>
        <button class="misti-w-btn" data-misti-w="later">Maybe later</button>
        <button class="misti-w-btn primary" data-misti-w="setup">Add a model / API key</button>
      </div>
    </div>`;

  overlay.addEventListener('click', (e) => {
    const act = e.target && e.target.getAttribute && e.target.getAttribute('data-misti-w');
    if (e.target === overlay) { Storage.set(SEEN_KEY, '1'); _close(); return; }
    if (!act) return;
    Storage.set(SEEN_KEY, '1');
    _close();
    if (act === 'setup') _openSettingsTab('services');
    else if (act === 'theme') { const t = document.getElementById('rail-theme'); if (t) t.click(); }
  });
  document.addEventListener('keydown', function esc(e) {
    if (e.key === 'Escape') { Storage.set(SEEN_KEY, '1'); _close(); document.removeEventListener('keydown', esc); }
  });

  document.body.appendChild(overlay);
}

export function maybeShowOnboarding() {
  try {
    if (Storage.get(SEEN_KEY, '')) return;
  } catch (_) { /* if storage unavailable, still show once */ }
  const run = () => setTimeout(show, 600);
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', run, { once: true });
  } else {
    run();
  }
}

// Allow re-opening the guide on demand (e.g. from a help/menu hook).
try { window.mistiShowWelcome = show; } catch (_) {}

export default { maybeShowOnboarding, show };
