/* ===== CONFIG: the site always talks to the live Spring Boot API ===== */
const CONFIG = {
  API_BASE: '/api',
  // Google sign-in: paste your OAuth "Web application" Client ID here (Google Cloud Console > APIs & Services > Credentials).
  // A Client ID is public, it is safe to commit; never commit the client SECRET.
  GOOGLE_CLIENT_ID: '387986591955-kkcc9gpidmqiam05l6ash61vfl5sh27v.apps.googleusercontent.com'
};
const ICON = { Programming: '💻', Data: '📊', Design: '🎨', Business: '💼', Languages: '🌍', Marketing: '📣' };
const CATS = Object.keys(ICON); // seed categories only; the real list comes from GET /categories
const $ = s => document.querySelector(s), $$ = s => document.querySelectorAll(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const fmt = d => new Date(d).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' });
const formData = f => Object.fromEntries(new FormData(f));
// Remember me: a remembered login lives in localStorage (survives closing the browser); otherwise in sessionStorage (cleared when the tab/browser closes)
const stored = k => sessionStorage.getItem(k) ?? localStorage.getItem(k);
const state = { user: JSON.parse(stored('user') || 'null'), token: stored('token') };
if (state.user?.role === 'INSTRUCTOR') { [localStorage, sessionStorage].forEach(s => { s.removeItem('user'); s.removeItem('token'); }); state.user = null; state.token = null; } // the instructor role no longer exists: drop any session saved before it was removed

/* ===== popups ===== */
const TOAST = { success: ['check-circle-fill', 'Success'], danger: ['x-circle-fill', 'Error'], warning: ['exclamation-triangle-fill', 'Heads up'], info: ['info-circle-fill', 'Notice'] };
function toast(msg, type = 'success') {
  const [icon, title] = TOAST[type] || TOAST.info, el = document.createElement('div');
  el.className = 'lh-toast lh-' + type;
  el.innerHTML = `<i class="bi bi-${icon}"></i><div class="lh-body"><b>${title}</b><span>${esc(msg)}</span></div><button class="lh-x" aria-label="Close">&times;</button><i class="lh-bar"></i>`;
  const close = () => { el.classList.add('out'); setTimeout(() => el.remove(), 300); };
  el.querySelector('.lh-x').onclick = close; $('#toasts').append(el); setTimeout(close, 1800);
}
// Styled replacement for confirm(): if (!await confirmBox('Delete?', { title: 'Delete', confirmText: 'Delete' })) return;
function confirmBox(message, { title = 'Are you sure?', confirmText = 'Confirm', danger = true } = {}) {
  return new Promise(resolve => {
    const el = $('#confirmModal'), m = bootstrap.Modal.getOrCreateInstance(el), ok = $('#cfOk'); let result = false;
    $('#cfTitle').textContent = title; $('#cfMsg').textContent = message; ok.textContent = confirmText; ok.className = 'btn ' + (danger ? 'btn-danger' : 'btn-primary');
    $('#cfIcon').className = 'cf-icon ' + (danger ? 'danger' : 'primary'); $('#cfIcon i').className = 'bi ' + (danger ? 'bi-exclamation-triangle-fill' : 'bi-question-circle-fill');
    ok.onclick = () => { result = true; m.hide(); };
    el.addEventListener('hidden.bs.modal', () => resolve(result), { once: true }); m.show();
  });
}
const flash = (msg, type = 'success') => sessionStorage.setItem('flash', JSON.stringify([msg, type])); // shown on the next page

/* ===== session ===== */
function setSession(user, token, remember) { // remember omitted = keep the session wherever it already lives (new sessions are remembered)
  const keep = remember ?? sessionStorage.getItem('user') === null, [on, off] = keep ? [localStorage, sessionStorage] : [sessionStorage, localStorage];
  state.user = user; state.token = token;
  on.setItem('user', JSON.stringify(user)); on.setItem('token', token); off.removeItem('user'); off.removeItem('token');
}
function updateToken(t) { if (!t) return; state.token = t; [localStorage, sessionStorage].forEach(s => { if (s.getItem('token')) s.setItem('token', t); }); } // after a password change the server issues a new token
function clearSession() { [localStorage, sessionStorage].forEach(s => { s.removeItem('user'); s.removeItem('token'); }); state.user = null; state.token = null; }
async function logout() { try { await api('/auth/logout', 'POST'); } catch (e) { } clearSession(); flash('Logged out', 'info'); location.href = 'index.html'; } // the server ends the token first, then the browser forgets it
/* ===== Google sign-in =====
   Put your OAuth Web Client ID in CONFIG.GOOGLE_CLIENT_ID at the top of this file. Google gives the page a signed ID token (JWT)
   which is POSTed to /auth/google; the server verifies that token with Google. */
const goNext = () => { const n = new URLSearchParams(location.search).get('next'); location.href = n && /^[\w.\-]+\.html(\?[\w=&%.\-]*)?$/.test(n) ? n : 'index.html'; };
async function googleSignIn(credential) {
  try {
    const r = await api('/auth/google', 'POST', { credential });
    setSession(r.user, r.token); flash(r.created ? 'Welcome to SkillTrail! Your account was created.' : 'Signed in with Google'); goNext();
  } catch (x) { toast(x.message || 'Google sign-in failed', 'danger'); }
}
const GOOGLE_G = '<svg width="18" height="18" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';
const loadGsi = () => new Promise((ok, no) => {
  if (window.google?.accounts?.id) return ok();
  const s = document.createElement('script'); s.src = 'https://accounts.google.com/gsi/client?hl=en'; s.async = true;
  s.onload = ok; s.onerror = () => no(new Error('Could not load Google sign-in')); document.head.append(s);
});
async function initGoogleButton(box) {
  if (!box) return;
  const id = CONFIG.GOOGLE_CLIENT_ID;
  const plain = () => {
    box.innerHTML = `<button type="button" class="btn btn-outline-light w-100 google-btn">${GOOGLE_G} Continue with Google</button>`;
    box.firstChild.onclick = () => id ? toast('Google sign-in could not be loaded. Check your connection.', 'danger')
      : toast('Google sign-in is not configured. Set CONFIG.GOOGLE_CLIENT_ID in js/common.js.', 'warning');
  };
  if (!id) return plain();
  try {
    await loadGsi();
    const draw = () => { box.innerHTML = ''; google.accounts.id.renderButton(box, { type: 'standard', theme: currentTheme() === 'light' ? 'outline' : 'filled_black', size: 'large', shape: 'pill', text: 'signin_with', width: Math.min(400, box.clientWidth || 360) }); };
    google.accounts.id.initialize({ client_id: id, callback: r => googleSignIn(r.credential) });
    draw(); document.addEventListener('themechange', draw);
  } catch (e) { plain(); }
}

/* ===== Sign-up validation: one rule set used by signup.html (inline messages) and mirrored by the Spring Boot SignupValidator ===== */
const SIGNUP_RULES = {
  fullName: v => { v = String(v || '').trim(); return !v ? 'Full name is required' : v.length < 2 ? 'Full name must be at least 2 characters' : v.length > 100 ? 'Full name must be at most 100 characters' : !/^[\p{L}][\p{L} .'\-]*$/u.test(v) ? 'Full name can only contain letters, spaces, . \' and -' : ''; },
  email: v => { v = String(v || '').trim(); return !v ? 'Email is required' : v.length > 150 ? 'Email must be at most 150 characters' : !/^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$/.test(v) ? 'Enter a valid email, for example name@gmail.com' : ''; },
  password: v => { v = String(v || ''); return !v ? 'Password is required' : v.length < 6 ? 'Password must be at least 6 characters' : v.length > 64 ? 'Password must be at most 64 characters' : /\s/.test(v) ? 'Password cannot contain spaces' : !/[A-Za-z]/.test(v) || !/\d/.test(v) ? 'Password needs at least one letter and one number' : ''; }
};
function validateSignup(d) { // returns { field: message } for every invalid field; {} = valid
  const out = {}; Object.keys(SIGNUP_RULES).forEach(k => { const m = SIGNUP_RULES[k](d?.[k]); if (m) out[k] = m; }); return out;
}

/* ===== site-wide numbers: index.html and about.html both use these, so the figures always match ===== */
const siteStats = cs => ({ courses: cs.length, students: cs.reduce((t, c) => t + (c.enrolledCount || 0), 0), instructors: new Set(cs.map(c => c.instructor?.userId)).size });
function countUp(el, to) {
  let n = 0; const step = Math.max(1, Math.ceil(to / 45));
  const t = setInterval(() => { n = Math.min(to, n + step); el.textContent = n.toLocaleString('en-US'); if (n >= to) clearInterval(t); }, 28);
}

// Admin Refresh buttons: let go of focus after a mouse click so the button goes back to normal (keyboard use keeps its focus)
document.addEventListener('click', ev => { const b = ev.target.closest('button[id$="Refresh"]'); if (b && ev.detail > 0) setTimeout(() => b.blur(), 150); });

const currentRole = () => state.user?.role || 'GUEST'; // GUEST = nobody logged in (never stored in the database)
function guard(...roles) {
  if (!state.user) { flash('Guests cannot open that page. Please log in or sign up.', 'warning'); location.href = 'login.html?next=' + encodeURIComponent(location.pathname.split('/').pop() + location.search); return false; }
  if (roles.length && !roles.includes(state.user.role)) { flash('You do not have access to that page', 'danger'); location.href = 'index.html'; return false; }
  return true;
}

/* ===== API LAYER ===== */
async function api(path, method = 'GET', body) {
  const res = await fetch(CONFIG.API_BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(state.token && { Authorization: 'Bearer ' + state.token }) },
    body: body ? JSON.stringify(body) : undefined
  });
  if (!res.ok) {
    const e = await res.json().catch(() => ({})), message = e.message || res.statusText;
    if (res.status === 403 && state.user && /banned/i.test(message)) { // an admin banned this account while it was signed in: end the session
      clearSession(); flash(message, 'danger'); location.href = 'login.html'; await new Promise(() => {});
    }
    throw { status: res.status, message };
  }
  return res.status === 204 ? null : res.json();
}

/* ===== helpers ===== */
const money = n => n > 0 ? new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n) : 'Free';
const isoLocal = d => { const p = x => String(x).padStart(2, '0'); return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}T${p(d.getHours())}:${p(d.getMinutes())}:00`; };
const stars = r => '★'.repeat(Math.round(r)) + '☆'.repeat(5 - Math.round(r));
const catClass = c => 'c-' + String(c).replace(/[^A-Za-z]/g, '');
const fallbackImg = c => '/img/categories/' + encodeURIComponent(String(c.category || 'programming').toLowerCase()) + '.svg';
// Last-resort artwork (inline, so it can never fail to load)
const FALLBACK_SVG = 'data:image/svg+xml;charset=UTF-8,' + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 720 420'><defs><linearGradient id='g' x1='0' y1='0' x2='1' y2='1'><stop stop-color='#24235d'/><stop offset='1' stop-color='#087e8b'/></linearGradient></defs><rect width='720' height='420' fill='url(#g)'/><g fill='none' stroke='#fff' stroke-opacity='.3' stroke-width='3'><path d='M0 70H720M0 140H720M0 210H720M0 280H720M0 350H720M80 0V420M160 0V420M240 0V420M320 0V420M400 0V420M480 0V420M560 0V420M640 0V420'/></g><g transform='translate(360 165)' fill='none' stroke='#fff' stroke-width='9' stroke-linecap='round' stroke-linejoin='round'><path d='M-90 5 0-40 90 5 0 50Z'/><path d='M-58 30v48q58 34 116 0V30M90 5v78'/><circle cx='90' cy='98' r='8' fill='#fff' stroke='none'/></g><text x='360' y='330' text-anchor='middle' fill='#fff' font-family='Arial,sans-serif' font-size='26' font-weight='700'>SKILLTRAIL</text></svg>");
// onerror handler: 1) course image -> 2) seeded stock photo -> 3) inline artwork
function imgFallback(img) {
  if (img.dataset.step === '2') { img.onerror = null; return; }
  if (img.dataset.step !== '1' && img.dataset.fallback) { img.dataset.step = '1'; img.src = img.dataset.fallback; return; }
  img.dataset.step = '2'; img.src = FALLBACK_SVG;
}
const imgTag = (c, cls = '', alt = '') => `<img ${cls ? `class="${cls}" ` : ''}loading="lazy" src="${esc(c.imageUrl || fallbackImg(c))}" data-fallback="${esc(fallbackImg(c))}" alt="${esc(alt)}" onerror="imgFallback(this)">`;
/* Safety net (added with the skills feature): an <img> with no error handler of its own (testimonial avatars, the navbar profile photo, any URL an admin typed in)
   shows inline artwork instead of a broken-image icon. Images built with imgTag() have their own 3-step fallback above and are skipped. */
const AVATAR_SVG = 'data:image/svg+xml;charset=UTF-8,' + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 96 96'><defs><linearGradient id='g' x1='0' y1='0' x2='1' y2='1'><stop stop-color='#6d5dfc'/><stop offset='1' stop-color='#ff5fa2'/></linearGradient></defs><rect width='96' height='96' fill='url(#g)'/><circle cx='48' cy='37' r='16' fill='#fff' fill-opacity='.9'/><path d='M16 88c3-20 17-30 32-30s29 10 32 30z' fill='#fff' fill-opacity='.9'/></svg>");
function guardImage(img) {
  if (!img || img.tagName !== 'IMG' || img.dataset.step || img.dataset.guarded || img.getAttribute('onerror')) return;
  img.dataset.guarded = '1'; // once: the replacement is inline, so it cannot fail, and this flag stops any loop
  img.src = img.clientWidth && img.clientWidth <= 120 ? AVATAR_SVG : FALLBACK_SVG; // small round photos get an avatar, larger ones the course artwork
}
document.addEventListener('error', e => guardImage(e.target), true); // error events do not bubble, so listen in the capture phase
addEventListener('load', () => document.querySelectorAll('img[src]').forEach(i => { if (i.complete && i.naturalWidth === 0) guardImage(i); })); // images that failed before this script ran
const LICON = { VIDEO: 'play-circle', TEXT: 'file-text', FILE: 'file-earmark-arrow-down' };
const SBADGE = { DRAFT: 'secondary', PENDING: 'warning text-dark', PUBLISHED: 'success', REJECTED: 'danger' };
const statusBadge = s => `<span class="badge bg-${SBADGE[s]}">${s}</span>`;
const safeUrl = u => /^(https?:\/\/|\/uploads\/)/i.test(u || '') ? u : '#'; // /uploads/... = a file stored by this site
const textHtml = t => String(t || '').split(/\n\n+/).filter(Boolean).map(p => p.startsWith('## ') ? '<h6 class="mt-3">' + esc(p.slice(3)) + '</h6>'
  : p.startsWith('- ') ? '<ul class="checks">' + p.split('\n').map(x => '<li><i class="bi bi-dot"></i> ' + esc(x.replace(/^- /, '')) + '</li>').join('') + '</ul>' : '<p>' + esc(p).replace(/\n/g, '<br>') + '</p>').join('');

/* ===== course videos: one place that turns a lesson's link into a real player =====
   Accepts: YouTube (watch / youtu.be / shorts / embed), Vimeo, Google Drive "view" links, and direct files (.mp4 .webm .ogg .mov,
   including files uploaded to this site under /uploads/videos/). Anything else becomes an "Open video" link. */
function videoEmbed(url, title = 'Lesson video') {
  url = String(url || '').trim(); if (!url) return '';
  const t = esc(title);
  const yt = url.match(/(?:youtube\.com\/(?:watch\?(?:.*&)?v=|embed\/|shorts\/|live\/)|youtu\.be\/)([\w-]{11})/i);
  if (yt) return `<div class="ratio ratio-16x9"><iframe src="https://www.youtube-nocookie.com/embed/${yt[1]}?rel=0" title="${t}" allow="accelerometer; encrypted-media; picture-in-picture; fullscreen" allowfullscreen loading="lazy"></iframe></div>`;
  const vm = url.match(/vimeo\.com\/(?:video\/)?(\d+)/i);
  if (vm) return `<div class="ratio ratio-16x9"><iframe src="https://player.vimeo.com/video/${vm[1]}" title="${t}" allow="fullscreen; picture-in-picture" allowfullscreen loading="lazy"></iframe></div>`;
  const gd = url.match(/drive\.google\.com\/file\/d\/([\w-]+)/i);
  if (gd) return `<div class="ratio ratio-16x9"><iframe src="https://drive.google.com/file/d/${gd[1]}/preview" title="${t}" allow="autoplay; fullscreen" allowfullscreen loading="lazy"></iframe></div>`;
  if (/\.(mp4|webm|ogg|ogv|mov|m4v)(\?.*)?$/i.test(url) && /^(https?:\/\/|\/uploads\/)/i.test(url))
    return `<video class="lesson-video" controls controlsList="nodownload" preload="metadata" playsinline src="${esc(url)}">Your browser cannot play this video. <a href="${esc(url)}">Download it</a>.</video>`;
  return /^https?:\/\//i.test(url) ? `<a class="player text-decoration-none" href="${esc(url)}" target="_blank" rel="noopener"><i class="bi bi-play-circle-fill"></i><span>Open video: ${t}</span></a>` : '';
}
/* Upload a video file to /api/videos (admins and students; the server checks the real file type). Returns the stored path, e.g. /uploads/videos/ab12.mp4.
   Uses XHR instead of fetch so the progress bar can move. */
function uploadVideo(file, onProgress) {
  return new Promise((ok, no) => {
    if (!file) return no({ message: 'Choose a video file first' });
    const fd = new FormData(); fd.append('file', file);
    const x = new XMLHttpRequest(); x.open('POST', CONFIG.API_BASE + '/videos');
    if (state.token) x.setRequestHeader('Authorization', 'Bearer ' + state.token);
    x.upload.onprogress = e => { if (e.lengthComputable && onProgress) onProgress(Math.round(e.loaded / e.total * 100)); };
    x.onerror = () => no({ message: 'Upload failed. Check your connection.' });
    x.onload = () => { let j = {}; try { j = JSON.parse(x.responseText); } catch (_) { }
      x.status >= 200 && x.status < 300 && j.url ? ok(j.url) : no({ message: j.message || (x.status === 413 ? 'That video is too large' : 'Upload failed') }); };
    x.send(fd);
  });
}

/* Adds "Upload a video file" under a link input. After the upload the input holds the stored path, so saving the lesson works as before.
   Returns sync(): call it whenever the lesson type changes (the picker is only shown for VIDEO lessons). */
function videoPicker(input, typeSelect) {
  if (!input) return () => { };
  input.insertAdjacentHTML('afterend', `<div class="vid-up mt-2"><label class="btn btn-sm btn-outline-light mb-0"><i class="bi bi-cloud-arrow-up"></i> Upload a video file<input type="file" accept="video/mp4,video/webm,video/ogg" hidden></label>
    <span class="small text-secondary ms-2 vid-name">MP4 or WebM, up to 300 MB. Or paste a YouTube / Vimeo link above.</span>
    <div class="progress mt-2 d-none" style="height:6px"><div class="progress-bar" style="width:0"></div></div></div>`);
  const box = input.nextElementSibling, file = box.querySelector('input[type=file]'), bar = box.querySelector('.progress-bar'), wrap = box.querySelector('.progress'), name = box.querySelector('.vid-name');
  file.onchange = async () => {
    const f = file.files[0]; if (!f) return;
    wrap.classList.remove('d-none'); bar.style.width = '0'; name.textContent = 'Uploading ' + f.name + '…'; file.disabled = true;
    try { input.value = await uploadVideo(f, p => { bar.style.width = p + '%'; name.textContent = 'Uploading ' + f.name + ' (' + p + '%)'; }); name.textContent = 'Uploaded: ' + f.name; toast('Video uploaded'); }
    catch (e) { name.textContent = 'Upload failed'; toast(e.message || 'Upload failed', 'danger'); }
    finally { file.disabled = false; file.value = ''; setTimeout(() => wrap.classList.add('d-none'), 800); }
  };
  const sync = () => box.classList.toggle('d-none', !!typeSelect && typeSelect.value !== 'VIDEO');
  sync(); return sync;
}
function lessonHtml(l) {
  let media = '';
  if (l.type === 'VIDEO') media = '<div class="mb-3">' + (videoEmbed(l.contentUrl, l.title) || '<p class="text-secondary">No video has been added yet.</p>') + '</div>';
  if (l.type === 'FILE') media = `<a class="btn btn-outline-light mb-3" href="${esc(safeUrl(l.contentUrl))}" target="_blank" rel="noopener"><i class="bi bi-file-earmark-arrow-down"></i> Download file</a>`;
  return media + textHtml(l.text);
}

const UI_CSS = `
.trophy { width: 96px; height: 96px; margin: 0 auto 1rem; display: grid; place-items: center; border-radius: 50%; font-size: 2.6rem; color: #fff; background: linear-gradient(135deg, #f59e0b, #fbbf24); box-shadow: 0 0 0 10px rgba(245, 158, 11, 0.15); }
.confetti { position: fixed; inset: 0; pointer-events: none; overflow: hidden; z-index: 2000; }
.confetti i { position: absolute; top: -20px; width: 9px; height: 14px; border-radius: 2px; animation: confFall linear forwards; }
@keyframes confFall { to { top: 105vh; margin-left: 60px; } }
.lh-toast {
    position: relative;
    display: flex;
    align-items: flex-start;
    gap: 0.8rem;
    min-width: 300px;
    max-width: 380px;
    margin-bottom: 0.75rem;
    padding: 0.9rem 2.2rem 0.9rem 1rem;
    border-radius: 14px;
    background: rgba(20, 22, 48, 0.96);
    backdrop-filter: blur(12px);
    border: 1px solid rgba(255, 255, 255, 0.1);
    box-shadow: 0 12px 30px rgba(0, 0, 0, 0.45);
    overflow: hidden;
    animation: lhIn 0.35s ease;
    transition: opacity 0.3s, transform 0.3s;
}
.lh-toast.out { opacity: 0; transform: translateX(30px); }
.lh-toast > i:first-child { font-size: 1.5rem; margin-top: 2px; }
.lh-body { display: flex; flex-direction: column; line-height: 1.35; }
.lh-body b { font-size: 0.9rem; }
.lh-body span { font-size: 0.85rem; color: #cbd5ff; }
.lh-x { position: absolute; top: 0.35rem; right: 0.7rem; border: 0; background: none; color: #8b93b8; font-size: 1.3rem; line-height: 1; }
.lh-bar { position: absolute; left: 0; bottom: 0; display: block; width: 100%; height: 3px; transform-origin: left; animation: lhBar 4s linear forwards; }
.lh-success > i:first-child { color: #22c55e; } .lh-success .lh-bar { background: #22c55e; }
.lh-danger > i:first-child { color: #ef4444; } .lh-danger .lh-bar { background: #ef4444; }
.lh-warning > i:first-child { color: #f59e0b; } .lh-warning .lh-bar { background: #f59e0b; }
.lh-info > i:first-child { color: #22d3ee; } .lh-info .lh-bar { background: #22d3ee; }
@keyframes lhIn { from { opacity: 0; transform: translateX(40px); } to { opacity: 1; transform: none; } }
@keyframes lhBar { to { transform: scaleX(0); } }
@media (max-width: 576px) { .lh-toast { min-width: 0; max-width: none; width: calc(100vw - 2rem); } }
#confirmModal .modal-dialog { max-width: 420px; }
#confirmModal .modal-body { padding: 1.25rem 1.5rem 1rem; }
#confirmModal #cfMsg { line-height: 1.55; }
.cf-actions { display: flex; gap: 0.75rem; }
.cf-actions .btn { flex: 1 1 0; white-space: nowrap; padding: 0.6rem 1.25rem; }
.cf-actions #cfOk { flex: 1.6 1 0; }
#confirmModal .modal-content { border-radius: 20px; background: rgba(20, 22, 48, 0.97); border: 1px solid rgba(255, 255, 255, 0.1); }
.cf-icon { width: 64px; height: 64px; margin: 0 auto 1rem; display: grid; place-items: center; border-radius: 50%; font-size: 1.8rem; }
.cf-icon.danger { background: rgba(239, 68, 68, 0.15); color: #ef4444; }
.cf-icon.primary { background: rgba(109, 93, 252, 0.15); color: #a5b4fc; }
.admin-pill { display: inline-block; margin-left: 0.4rem; padding: 0.15rem 0.6rem; border-radius: 50rem; font-size: 0.7rem; font-weight: 800; letter-spacing: 0.05em; color: #1a1040; }
.admin-pill { background: linear-gradient(135deg, #f59e0b, #fbbf24); }
.admin-nav { border-bottom: 2px solid #f59e0b !important; }
.lesson-video { display: block; width: 100%; aspect-ratio: 16 / 9; border-radius: 14px; background: #000; }
.player { display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 0.5rem; aspect-ratio: 16 / 9; border-radius: 14px; background: linear-gradient(135deg, #1a1040, #2a3358); color: #cbd5ff; }
.player i { font-size: 3.5rem; color: var(--brand2); }
.lesson.active { background: rgba(109, 93, 252, 0.22); color: #fff; }
.qopt { cursor: pointer; }
.qopt.ok { color: #22c55e; font-weight: 600; }
.qopt.bad { color: #ef4444; }
.starpick i { cursor: pointer; font-size: 1.5rem; color: #fbbf24; }
.notif { padding: 0.7rem 1rem; border-bottom: 1px solid rgba(255, 255, 255, 0.08); font-size: 0.85rem; }
.notif.unread { background: rgba(109, 93, 252, 0.15); }
`;

/* ===== course completion helpers (congrats.html, quiz.html) ===== */
const isDone = e => !!e && (Number(e.percent ?? e.progressPercent ?? 0) >= 100 || e.completed === true || e.status === 'COMPLETED');
// Up to n courses the learner is not enrolled in; same category as finished courses first, then best rated.
function suggestNext(courses, mine, n = 3) {
  const taken = new Set((mine || []).map(e => Number(e.courseId))), cats = new Set((mine || []).filter(isDone).map(e => e.category).filter(Boolean));
  return (courses || []).filter(c => !taken.has(Number(c.courseId)) && c.status !== 'DRAFT')
    .map(c => ({ c, same: cats.has(c.category) })).sort((a, b) => (b.same - a.same) || ((b.c.rating || 0) - (a.c.rating || 0))).slice(0, n)
    .map(x => ({ c: x.c, why: x.same ? 'More in ' + x.c.category : 'Top rated' }));
}
const sugCard = (c, why) => `<div class="col-sm-6 col-lg-4"><a href="course.html?id=${c.courseId}" class="text-reset text-decoration-none"><div class="card ev h-100 glass">
  <div class="ev-img ${catClass(c.category)}">${imgTag(c)}<span class="ev-cat">${ICON[c.category] || '📚'} ${esc(c.category)}</span></div>
  <div class="card-body"><h5>${esc(c.title)}</h5><p class="small text-secondary mb-2"><i class="bi bi-person-video3"></i> ${esc(c.instructor?.fullName || c.instructor || '')}</p>
  <span class="badge text-bg-dark">${esc(why)}</span> <span class="float-end fw-bold">${money(c.price)}</span></div></div></a></div>`;
const certDate = e => new Date(e.completedAt || Date.now()).toLocaleDateString([], { year: 'numeric', month: 'long', day: 'numeric' });
const certId = e => 'ST-' + String(e.courseId).padStart(3, '0') + '-' + String(state.user?.userId ?? 0).slice(-4).padStart(4, '0');
// Mortarboard icon geometry (same icon as the site logo), shared by the HTML (SVG) and the canvas certificate
const capGeom = (cx, cy, s) => { const m = pts => pts.map(([x, y]) => [cx + (x - 50) * s, cy + (y - 51) * s]);
  return { cap: m([[50, 24], [88, 41], [50, 58], [12, 41]]), base: m([[28, 52], [50, 62], [72, 52], [72, 68], [50, 78], [28, 68]]), tassel: m([[84, 43], [84, 64]]), dot: m([[84, 67]])[0], dotR: 3.2 * s, tw: 3 * s }; };
const capInner = (cx, cy, s) => { const G = capGeom(cx, cy, s), p = a => a.map(([x, y]) => x.toFixed(1) + ',' + y.toFixed(1)).join(' ');
  return '<polygon points="' + p(G.cap) + '" fill="#fff"/><polygon points="' + p(G.base) + '" fill="#fff" fill-opacity=".85"/><line x1="' + G.tassel[0][0].toFixed(1) + '" y1="' + G.tassel[0][1].toFixed(1) + '" x2="' + G.tassel[1][0].toFixed(1) + '" y2="' + G.tassel[1][1].toFixed(1) + '" stroke="#fff" stroke-width="' + G.tw.toFixed(1) + '" stroke-linecap="round"/><circle cx="' + G.dot[0].toFixed(1) + '" cy="' + G.dot[1].toFixed(1) + '" r="' + G.dotR.toFixed(1) + '" fill="#fff"/>'; };
const CAP_SVG = '<svg viewBox="0 0 100 100" aria-hidden="true">' + capInner(50, 50, .78) + '</svg>';
const SEAL_SVG = '<svg class="cert-seal" viewBox="0 0 100 100" aria-hidden="true"><defs><linearGradient id="stSealG" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6d5dfc"/><stop offset="1" stop-color="#ff5fa2"/></linearGradient></defs>'
  + '<circle class="cert-ring" cx="50" cy="50" r="47" fill="none" stroke="rgba(255,255,255,.3)" stroke-width="1.6" stroke-linecap="round" stroke-dasharray="0.1 4.3"/><circle cx="50" cy="50" r="42" fill="none" stroke="#22d3ee" stroke-width="1.4"/><circle cx="50" cy="50" r="38" fill="url(#stSealG)"/>' + capInner(50, 50, .62) + '</svg>';
const certificateHtml = e => `<div class="cert-wrap"><div class="cert"><div class="cert-paper"><div class="cert-fx" aria-hidden="true"><i class="o1"></i><i class="o2"></i><span class="sp s1"></span><span class="sp s2"></span><span class="sp s3"></span></div><div class="cert-in">
  <div class="cert-top"><div class="cert-brand"><span class="cert-logo">${CAP_SVG}</span><span>Skill<b class="cert-g">Trail</b></span></div>
  <div class="cert-eyebrow">CERTIFICATE OF COMPLETION</div></div>
  <div class="cert-mid"><div class="cert-line">This certifies that</div>
  <div class="cert-name">${esc(e.studentName || state.user?.fullName || 'Learner')}</div>
  <div class="cert-line">has successfully completed the course</div><div class="cert-course cert-g">${esc(e.title)}</div></div>
  <div class="cert-foot"><div class="cert-sig"><b>${certDate(e)}</b><small>Date</small></div>${SEAL_SVG}<div class="cert-sig"><b>${certId(e)}</b><small>Certificate ID</small></div></div></div></div></div></div>`;
// Print / Save as PDF: opens a blank A4-landscape page that the certificate fills edge to edge
function printCertificate(e) {
  const w = open('', '_blank'); if (!w) { toast('Allow pop-ups to print your certificate', 'warning'); return; }
  w.document.write('<!doctype html><title>Certificate - ' + esc(e.title) + '</title><link href="' + CERT_FONTS + '" rel="stylesheet"><style>' + CERT_CSS + '@page{size:A4 landscape;margin:0}html,body{margin:0;height:100%;background:#0b1020;font-family:Poppins,Arial,sans-serif}.cert-wrap{width:100vw;height:100vh}.cert{height:100%;aspect-ratio:auto;border-radius:0}.cert-paper{border-radius:0}.cert-fx .o1,.cert-fx .o2,.cert-fx .sp,.cert-ring{animation:none!important}.cert-fx .sp{opacity:.8}</style>' + certificateHtml(e) + '<script>onload=()=>(document.fonts?document.fonts.ready:Promise.resolve()).then(()=>setTimeout(()=>print(),300))<\/script>');
  w.document.close();
}
// Draws the certificate on a canvas (1754x1240 = A4 landscape @150dpi) so it can be downloaded or copied as a PNG
async function certificateCanvas(e) {
  try { await Promise.all([document.fonts.load('800 60px Poppins'), document.fonts.load('700 40px Poppins'), document.fonts.load('600 40px Poppins'), document.fonts.load('400 30px Poppins')]); } catch { }
  const W = 1754, H = 1240, cv = document.createElement('canvas'); cv.width = W; cv.height = H; const g = cv.getContext('2d'), F = 'Poppins, Arial, sans-serif';
  const BR1 = '#6d5dfc', BR2 = '#ff5fa2', BR3 = '#22d3ee', BR1L = '#8f82ff', MUTED = 'rgba(255,255,255,.62)';
  const ls = px => { if ('letterSpacing' in g) g.letterSpacing = px + 'px'; };
  const rr = (x, y, w, h, r) => { g.beginPath(); g.roundRect ? g.roundRect(x, y, w, h, r) : g.rect(x, y, w, h); };
  const fit = (t, weight, size, max) => { do { g.font = weight + ' ' + size + 'px ' + F; size -= 2; } while (g.measureText(t).width > max && size > 20); };
  const poly = pts => { g.beginPath(); pts.forEach(([x, y], i) => i ? g.lineTo(x, y) : g.moveTo(x, y)); g.closePath(); };
  const glow = (x, y, r, rgba) => { const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, rgba); gr.addColorStop(1, rgba.replace(/[\d.]+\)$/, '0)')); g.fillStyle = gr; g.fillRect(6, 6, W - 12, H - 12); };
  const fade = (x1, x2, y, h, flip, rgb) => { const gr = g.createLinearGradient(x1, 0, x2, 0); gr.addColorStop(flip ? 1 : 0, 'rgba(' + rgb + ',0)'); gr.addColorStop(flip ? 0 : 1, 'rgb(' + rgb + ')'); g.fillStyle = gr; g.fillRect(Math.min(x1, x2), y, Math.abs(x2 - x1), h); };
  const drawCap = (cx, cy, s) => { const G = capGeom(cx, cy, s); g.fillStyle = '#fff'; poly(G.cap); g.fill(); g.fillStyle = 'rgba(255,255,255,.85)'; poly(G.base); g.fill();
    g.strokeStyle = '#fff'; g.lineWidth = G.tw; g.lineCap = 'round'; g.beginPath(); g.moveTo(G.tassel[0][0], G.tassel[0][1]); g.lineTo(G.tassel[1][0], G.tassel[1][1]); g.stroke(); g.lineCap = 'butt';
    g.beginPath(); g.arc(G.dot[0], G.dot[1], G.dotR, 0, 7); g.fillStyle = '#fff'; g.fill(); };
  // gradient frame, dark navy page with soft brand glows, glass panel
  const fr = g.createLinearGradient(0, 0, W, H); fr.addColorStop(0, BR1); fr.addColorStop(.55, BR2); fr.addColorStop(1, BR3); g.fillStyle = fr; g.fillRect(0, 0, W, H);
  const bg = g.createLinearGradient(0, 0, W, H); bg.addColorStop(0, '#0b1020'); bg.addColorStop(.55, '#1a1040'); bg.addColorStop(1, '#0b1020'); g.fillStyle = bg; g.fillRect(6, 6, W - 12, H - 12);
  glow(W * .1, H * .06, 820, 'rgba(109,93,252,.5)'); glow(W * .92, H * .96, 880, 'rgba(255,95,162,.38)'); glow(W * .88, H * .08, 570, 'rgba(34,211,238,.18)');
  g.fillStyle = 'rgba(255,255,255,.04)'; rr(40, 40, W - 80, H - 80, 26); g.fill(); g.strokeStyle = 'rgba(255,255,255,.14)'; g.lineWidth = 2; g.stroke();
  const spark = (x, y, r, col, al) => { g.save(); g.globalAlpha = al; g.fillStyle = col; poly([[0, -1], [.24, -.24], [1, 0], [.24, .24], [0, 1], [-.24, .24], [-1, 0], [-.24, -.24]].map(([a, b]) => [x + a * r, y + b * r])); g.fill(); g.restore(); };
  spark(W * .87, H * .12 + 17, 17, '#fde68a', .85); spark(W * .06 + 13, H * .55 + 13, 13, '#fde68a', .7); spark(W * .11 + 9, H * .32 + 9, 9, '#ffffff', .75);
  g.textBaseline = 'alphabetic'; g.textAlign = 'left';
  // brand: gradient logo tile + "SkillTrail"
  g.font = '800 56px ' + F; const a = 'Skill', b = 'Trail', wa = g.measureText(a).width, wb = g.measureText(b).width, T = 72, gap = 22, x0 = W / 2 - (T + gap + wa + wb) / 2;
  const lg = g.createLinearGradient(x0, 120, x0 + T, 120 + T); lg.addColorStop(0, BR1); lg.addColorStop(1, BR2); g.fillStyle = lg; rr(x0, 120, T, T, 20); g.fill(); drawCap(x0 + T / 2, 120 + T / 2, T / 100 * .78);
  g.fillStyle = '#fff'; g.font = '800 56px ' + F; g.fillText(a, x0 + T + gap, 177); const tg = g.createLinearGradient(x0 + T + gap + wa, 0, x0 + T + gap + wa + wb, 0); tg.addColorStop(0, BR1L); tg.addColorStop(1, BR2); g.fillStyle = tg; g.fillText(b, x0 + T + gap + wa, 177);
  g.textAlign = 'center';
  // eyebrow
  g.fillStyle = BR3; g.font = '700 32px ' + F; ls(11); const et = 'CERTIFICATE OF COMPLETION', ew = g.measureText(et).width; g.fillText(et, W / 2 + 5, 290); ls(0);
  fade(W / 2 - ew / 2 - 40 - 190, W / 2 - ew / 2 - 40, 279, 3, false, '34,211,238'); fade(W / 2 + ew / 2 + 40, W / 2 + ew / 2 + 40 + 190, 279, 3, true, '34,211,238');
  // recipient
  g.fillStyle = MUTED; g.font = '400 34px ' + F; g.fillText('This certifies that', W / 2, 420);
  const name = e.studentName || state.user?.fullName || 'Learner'; g.fillStyle = '#fff'; fit(name, 800, 124, 1300); g.fillText(name, W / 2, 562);
  const nw = Math.min(1360, g.measureText(name).width + 160), ug = g.createLinearGradient(W / 2 - nw / 2, 0, W / 2 + nw / 2, 0); ug.addColorStop(0, 'rgba(109,93,252,0)'); ug.addColorStop(.3, BR1L); ug.addColorStop(.7, BR2); ug.addColorStop(1, 'rgba(255,95,162,0)'); g.fillStyle = ug; g.fillRect(W / 2 - nw / 2, 590, nw, 5);
  g.fillStyle = MUTED; g.font = '400 34px ' + F; g.fillText('has successfully completed the course', W / 2, 680);
  fit(e.title, 700, 76, 1400); const cw = g.measureText(e.title).width, cg = g.createLinearGradient(W / 2 - cw / 2, 0, W / 2 + cw / 2, 0); cg.addColorStop(0, BR1L); cg.addColorStop(1, BR2); g.fillStyle = cg; g.fillText(e.title, W / 2, 782);
  // seal: gradient disc, cyan ring, dotted outer ring, mortarboard
  const cy = 985, R = 88, k = R / 50, sg = g.createLinearGradient(W / 2 - 38 * k, cy - 38 * k, W / 2 + 38 * k, cy + 38 * k); sg.addColorStop(0, BR1); sg.addColorStop(1, BR2);
  g.save(); g.shadowColor = 'rgba(255,95,162,.5)'; g.shadowBlur = 36; g.beginPath(); g.arc(W / 2, cy, 38 * k, 0, 7); g.fillStyle = sg; g.fill(); g.restore();
  g.save(); g.setLineDash([0.1, 4.3 * k]); g.lineCap = 'round'; g.lineWidth = 2.2 * k; g.strokeStyle = 'rgba(255,255,255,.3)'; g.beginPath(); g.arc(W / 2, cy, 47 * k, 0, 7); g.stroke(); g.restore();
  g.beginPath(); g.arc(W / 2, cy, 42 * k, 0, 7); g.strokeStyle = BR3; g.lineWidth = 1.7 * k; g.stroke();
  drawCap(W / 2, cy, .62 * k);
  // date + certificate id
  [[certDate(e), 'DATE', 470], [certId(e), 'CERTIFICATE ID', W - 470]].forEach(([v, l, x]) => {
    g.fillStyle = '#fff'; g.font = '600 36px ' + F; g.fillText(v, x, 1034);
    g.fillStyle = 'rgba(255,255,255,.22)'; g.fillRect(x - 190, 1054, 380, 3);
    g.fillStyle = BR3; g.font = '500 24px ' + F; ls(5); g.fillText(l, x + 2, 1098); ls(0);
  });
  return cv;
}
const canvasBlob = cv => new Promise(ok => cv.toBlob(ok, 'image/png'));
// Wraps one JPEG in a minimal single-page A4-landscape PDF (no library needed), so the certificate opens in any normal PDF viewer / browser
function jpegToPdf(jpeg, w, h) {
  const enc = new TextEncoder(), parts = [], offs = []; let len = 0;
  const add = x => { const b = typeof x === 'string' ? enc.encode(x) : x; parts.push(b); len += b.length; };
  const obj = (n, body) => { offs[n] = len; add(n + ' 0 obj\n'); add(body); add('\nendobj\n'); };
  const PW = 842, PH = 595, content = 'q ' + PW + ' 0 0 ' + PH + ' 0 0 cm /Im0 Do Q';
  add('%PDF-1.4\n');
  obj(1, '<< /Type /Catalog /Pages 2 0 R >>');
  obj(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
  obj(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ' + PW + ' ' + PH + '] /Resources << /XObject << /Im0 4 0 R >> >> /Contents 5 0 R >>');
  offs[4] = len; add('4 0 obj\n<< /Type /XObject /Subtype /Image /Width ' + w + ' /Height ' + h + ' /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ' + jpeg.length + ' >>\nstream\n'); add(jpeg); add('\nendstream\nendobj\n');
  obj(5, '<< /Length ' + content.length + ' >>\nstream\n' + content + '\nendstream');
  const xref = len; add('xref\n0 6\n0000000000 65535 f \n'); for (let i = 1; i <= 5; i++) add(String(offs[i]).padStart(10, '0') + ' 00000 n \n');
  add('trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n' + xref + '\n%%EOF');
  const out = new Uint8Array(len); let o = 0; parts.forEach(b => { out.set(b, o); o += b.length; });
  return new Blob([out], { type: 'application/pdf' });
}
// Download = PDF (opens in any browser or PDF reader)
async function downloadCertificate(e) {
  try {
    const cv = await certificateCanvas(e), jb = await new Promise(ok => cv.toBlob(ok, 'image/jpeg', 0.95));
    const blob = jpegToPdf(new Uint8Array(await jb.arrayBuffer()), cv.width, cv.height), a = document.createElement('a');
    a.href = URL.createObjectURL(blob); a.download = 'SkillTrail-Certificate-' + certId(e) + '.pdf'; document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 2000);
    toast('Certificate downloaded');
  } catch (x) { toast('Could not create the certificate file', 'danger'); }
}
async function copyCertificate(e) {
  try {
    const blob = await canvasBlob(await certificateCanvas(e));
    await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]); toast('Certificate image copied to clipboard');
  } catch (x) {
    try { await navigator.clipboard.writeText(`${e.studentName || state.user?.fullName} completed "${e.title}" on ${certDate(e)}. Certificate ID: ${certId(e)}`); toast('Image copy is not supported here, so the certificate details were copied as text', 'info'); }
    catch { toast('Copy is not available in this browser', 'warning'); }
  }
}
function confetti() {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  const box = document.createElement('div'); box.className = 'confetti'; const colors = ['#6d5dfc', '#22d3ee', '#f59e0b', '#22c55e', '#ec4899'];
  for (let i = 0; i < 80; i++) { const b = document.createElement('i'); b.style.cssText = `left:${Math.random() * 100}%;background:${colors[i % 5]};animation-delay:${Math.random() * 1.2}s;animation-duration:${2.4 + Math.random() * 2}s;transform:rotate(${Math.random() * 360}deg)`; box.append(b); }
  document.body.append(box); setTimeout(() => box.remove(), 5500);
}
const CERT_FONTS = 'https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap';
const CERT_CSS = `.cert-wrap{container-type:inline-size;width:100%}
.cert{box-sizing:border-box;width:100%;aspect-ratio:297/210;padding:.14em;border-radius:1em;background:linear-gradient(135deg,#6d5dfc,#ff5fa2 55%,#22d3ee);color:#fff;font-size:1.9cqw;font-family:Poppins,Arial,sans-serif;overflow:hidden;-webkit-print-color-adjust:exact;print-color-adjust:exact}
.cert-paper{position:relative;overflow:hidden;box-sizing:border-box;height:100%;padding:.9em;border-radius:.9em;background:radial-gradient(circle at 10% 6%,rgba(109,93,252,.5),transparent 42%),radial-gradient(circle at 92% 96%,rgba(255,95,162,.38),transparent 44%),radial-gradient(circle at 88% 8%,rgba(34,211,238,.18),transparent 30%),linear-gradient(135deg,#0b1020,#1a1040 55%,#0b1020)}
.cert-in{position:relative;z-index:1;box-sizing:border-box;height:100%;border:.07em solid rgba(255,255,255,.14);border-radius:.7em;background:rgba(255,255,255,.04);padding:1.5em 2.4em 1.2em;display:flex;flex-direction:column;align-items:center;justify-content:space-between;text-align:center}
.cert-g{background:linear-gradient(90deg,#8f82ff,#ff5fa2);-webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;color:transparent}
.cert-top{display:flex;flex-direction:column;align-items:center;gap:1em}
.cert-brand{display:flex;align-items:center;gap:.6em;font-weight:800;font-size:1.75em;line-height:1.2}.cert-brand b{font-weight:800}
.cert-logo{display:grid;place-items:center;width:1.5em;height:1.5em;border-radius:.4em;background:linear-gradient(135deg,#6d5dfc,#ff5fa2)}.cert-logo svg{width:100%;height:100%}
.cert-eyebrow{display:flex;align-items:center;gap:1em;color:#22d3ee;font-size:1.05em;font-weight:700;letter-spacing:.3em}
.cert-eyebrow::before,.cert-eyebrow::after{content:"";width:5.5em;height:.08em;background:linear-gradient(90deg,rgba(34,211,238,0),#22d3ee)}.cert-eyebrow::after{transform:scaleX(-1)}
.cert-mid{display:flex;flex-direction:column;align-items:center;gap:.4em;max-width:100%}
.cert-line{color:rgba(255,255,255,.62);font-size:1.05em}
.cert-name{font-weight:800;font-size:3.4em;line-height:1.25;color:#fff;padding:0 1.2em .1em;max-width:100%;overflow-wrap:anywhere;background:linear-gradient(90deg,rgba(109,93,252,0),#8f82ff 30%,#ff5fa2 70%,rgba(255,95,162,0)) bottom/100% .08em no-repeat}
.cert-course{font-weight:700;font-size:2.1em;line-height:1.3;max-width:100%}
.cert-foot{display:grid;grid-template-columns:1fr auto 1fr;align-items:end;width:100%}
.cert-sig b{display:block;width:14em;max-width:90%;margin:0 auto;padding-bottom:.3em;font-size:1.1em;font-weight:600;border-bottom:.07em solid rgba(255,255,255,.22)}
.cert-sig small{display:block;margin-top:.35em;color:#22d3ee;font-size:.8em;font-weight:500;letter-spacing:.2em;text-transform:uppercase}
.cert-seal{display:block;width:6.4em;height:auto;filter:drop-shadow(0 0 .5em rgba(255,95,162,.45))}
.cert-fx{position:absolute;inset:0;pointer-events:none}
.cert-fx .o1,.cert-fx .o2{position:absolute;border-radius:50%;filter:blur(2.4em);animation:certFloat 18s ease-in-out infinite}
.cert-fx .o1{width:15em;height:15em;background:#6d5dfc;opacity:.34;top:-5em;left:-5em}
.cert-fx .o2{width:13em;height:13em;background:#ff5fa2;opacity:.26;bottom:-4em;right:-4em;animation-delay:-7s}
.cert-fx .sp{position:absolute;background:#fde68a;clip-path:polygon(50% 0,62% 38%,100% 50%,62% 62%,50% 100%,38% 62%,0 50%,38% 38%);animation:certTwinkle 3.6s ease-in-out infinite}
.cert-fx .s1{top:12%;right:13%;width:1em;height:1em}
.cert-fx .s2{top:55%;left:6%;width:.75em;height:.75em;animation-duration:4.2s;animation-delay:-1.3s}
.cert-fx .s3{top:32%;left:11%;width:.55em;height:.55em;background:#fff;animation-duration:3.1s;animation-delay:-2.2s}
.cert-ring{transform-box:fill-box;transform-origin:center;animation:certSpin 40s linear infinite}
@keyframes certFloat{0%,100%{transform:translate(0,0) scale(1)}33%{transform:translate(2em,-1.4em) scale(1.12)}66%{transform:translate(-1.6em,1.6em) scale(.92)}}
@keyframes certTwinkle{0%,100%{opacity:.25;transform:scale(.7) rotate(0)}50%{opacity:1;transform:scale(1.15) rotate(45deg)}}
@keyframes certSpin{to{transform:rotate(360deg)}}
@media(prefers-reduced-motion:reduce){.cert-fx .o1,.cert-fx .o2,.cert-fx .sp,.cert-ring{animation:none}}`;

/* ===== personal courses: private / public switch. Public needs an admin's approval; a rejection arrives as a notification with the reason ===== */
const VIS = { DRAFT: ['secondary', 'lock-fill', 'Private'], PENDING: ['warning text-dark', 'hourglass-split', 'Waiting for admin'], REJECTED: ['danger', 'x-octagon-fill', 'Not approved'], PUBLISHED: ['success', 'globe2', 'Public'] };
const visBadge = s => { const v = VIS[s] || VIS.DRAFT; return `<span class="badge bg-${v[0]}"><i class="bi bi-${v[1]}"></i> ${v[2]}</span>`; };
const visToggle = c => `<div class="form-check form-switch m-0"><input class="form-check-input" type="checkbox" role="switch" id="vis${c.courseId}" data-vis="${c.courseId}" data-title="${esc(c.title)}" data-status="${c.status}" ${c.status === 'PENDING' || c.status === 'PUBLISHED' ? 'checked' : ''}>
  <label class="form-check-label small" for="vis${c.courseId}">${c.status === 'PUBLISHED' ? 'Public' : c.status === 'PENDING' ? 'Public (waiting for approval)' : 'Make public'}</label></div>`;
const visNote = c => c.status === 'REJECTED' ? `<div class="alert alert-danger py-2 small mb-0 mt-2"><b>Not approved:</b> ${esc(c.rejectReason || 'No reason was given.')}<div class="text-secondary">Improve the course, then switch Make public on again.</div></div>`
  : c.status === 'PENDING' ? '<div class="small text-secondary mt-2">An admin is reviewing this course. Switch off to withdraw the request.</div>'
  : c.status === 'PUBLISHED' ? '<div class="small text-secondary mt-2">Listed with the other courses. Only you and an admin can edit it.</div>' : '';
/* input = the switch that was clicked; returns the updated course, or null when cancelled or refused (the switch is put back) */
async function changeVisibility(input) {
  const makePublic = input.checked, id = input.dataset.vis, title = input.dataset.title;
  const ok = makePublic
    ? await confirmBox('Ask an admin to make "' + title + '" public? If it is approved it is listed with the other courses and anyone can join it for free. If not, you get a message with the reason.', { title: 'Make course public', confirmText: 'Send request', danger: false })
    : await confirmBox(input.dataset.status === 'PENDING' ? 'Withdraw your request? The course stays private.' : 'Make "' + title + '" private again? It leaves the course list. This only works while nobody else is enrolled.', { title: 'Make course private', confirmText: 'Make private', danger: false });
  if (!ok) { input.checked = !makePublic; return null; }
  try {
    const c = await api('/personal/courses/' + id + (makePublic ? '/publish' : '/unpublish'), 'POST');
    toast(makePublic ? 'Request sent. An admin will review your course.' : 'Course is private again', makePublic ? 'success' : 'info');
    return c;
  } catch (e) { input.checked = !makePublic; toast(e.message || 'Could not change visibility', 'danger'); return null; }
}

/* ===== shared course card (course = GET /courses item) ===== */
function card(c, mine) {
  return `<div class="col-sm-6 col-lg-4"><a href="course.html?id=${c.courseId}" class="text-reset text-decoration-none"><div class="card ev h-100 glass">
   <div class="ev-img ${catClass(c.category)}">${imgTag(c)}<span class="ev-cat">${ICON[c.category] || '📚'} ${esc(c.category)}</span>${c.ratingCount ? `<span class="ev-rate">★ ${c.rating}</span>` : ''}</div>
   <div class="card-body"><h5>${esc(c.title)}</h5>
   <p class="small text-secondary mb-2"><i class="bi bi-person-video3"></i> ${esc(c.instructor.fullName)}</p>
   <p class="small text-secondary mb-3"><i class="bi bi-clock"></i> ${c.durationHours}h · <i class="bi bi-collection-play"></i> ${c.lessonCount} lessons · ${esc(c.level)}</p>
   <div class="d-flex justify-content-between align-items-center"><span class="fw-bold fs-5">${money(c.price)}</span>
   <small class="text-secondary">${mine ? '✓ Enrolled' : c.enrolledCount + ' students'}</small></div></div></div></a></div>`;
}

/* ===== shared layout: background, navbar, footer, scroll-to-top, popups ===== */
(function layout() {
  const p = location.pathname.split('/').pop() || 'index.html', on = h => p === h ? ' active' : '', u = state.user, role = u?.role;
  document.body.classList.add('d-flex', 'flex-column', 'min-vh-100');
  document.head.insertAdjacentHTML('beforeend', '<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"><style>' + UI_CSS + CERT_CSS + '</style><link href="css/fx.css" rel="stylesheet">');
  const pill = '';
  const MORE = [['support.html', 'Support', 'life-preserver'], ['feedback.html', 'Feedback', 'chat-square-heart'], ['about.html', 'About', 'info-circle'], ['contact.html', 'Contact', 'envelope']], moreOn = MORE.some(m => m[0] === p);
  const avatar = u?.avatar || '';
  document.body.insertAdjacentHTML('afterbegin', `<div class="bg"><i></i><i></i><i></i><i></i></div>
  <nav class="navbar navbar-expand-lg sticky-top glass ${role === 'ADMIN' ? 'admin-nav' : ''}"><div class="container">
   <a class="navbar-brand fw-bold" href="index.html"><b class="brand-mark"><i class="bi bi-mortarboard-fill"></i></b><span class="brand-word">Skill<span>Trail</span></span></a>
   <button class="navbar-toggler" data-bs-toggle="collapse" data-bs-target="#nav"><span class="navbar-toggler-icon"></span></button>
   <div class="collapse navbar-collapse" id="nav"><ul class="navbar-nav me-auto">
    <li class="nav-item"><a class="nav-link${on('index.html')}" href="index.html">Home</a></li>
    <li class="nav-item"><a class="nav-link${on('courses.html')}" href="courses.html">Courses</a></li>
    <li class="nav-item"><a class="nav-link${on('sessions.html') || on('session.html')}" href="sessions.html"><i class="bi bi-broadcast"></i> Sessions</a></li>
    ${u ? `<li class="nav-item"><a class="nav-link${on('my-courses.html')}" href="my-courses.html">My Courses</a></li>` : ''}
    ${u ? `<li class="nav-item"><a class="nav-link${on('skills.html') || on('skill-quiz.html')}" href="skills.html"><i class="bi bi-award"></i> Skills</a></li>` : ''}
    ${role === 'STUDENT' ? `<li class="nav-item"><a class="nav-link${on('personal-courses.html') || on('personal-course.html')}" href="personal-courses.html"><i class="bi bi-journal-plus"></i> Personal</a></li>` : ''}
    ${role === 'ADMIN' ? `<li class="nav-item"><a class="nav-link${on('admin.html')}" href="admin.html"><i class="bi bi-shield-lock"></i> Admin</a></li>` : ''}
    <li class="nav-item dropdown"><a class="nav-link dropdown-toggle${moreOn ? ' active' : ''}" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">More <i class="bi bi-chevron-down nav-caret"></i></a>
     <ul class="dropdown-menu glass">${MORE.map(m => `<li><a class="dropdown-item${on(m[0])}" href="${m[0]}"><i class="bi bi-${m[2]}"></i>${m[1]}</a></li>`).join('')}</ul></li>
   </ul>
   <div class="nav-tools">
   ${u ? `${role === 'STUDENT' ? '<a id="walletChip" href="topup.html" class="wallet-chip" title="Your balance. Click to top up"><i class="bi bi-wallet2"></i><span id="walletN">…</span><i class="bi bi-plus-circle-fill"></i></a>' : ''}
     <div class="dropdown d-inline-block"><button class="btn btn-outline-light btn-sm position-relative" id="bell" data-bs-toggle="dropdown" aria-label="Notifications"><i class="bi bi-bell"></i><span id="bellN" class="badge bg-danger rounded-pill position-absolute top-0 start-100 translate-middle d-none"></span></button>
      <div class="dropdown-menu dropdown-menu-end p-0 glass" id="bellList" style="width:320px;max-height:380px;overflow:auto"><div class="notif text-secondary">No notifications</div></div></div>
     <div class="dropdown d-inline-block"><button type="button" class="user-chip${on('profile.html')}" data-bs-toggle="dropdown" aria-expanded="false" aria-label="Account menu">${avatar ? `<img class="nav-avatar" src="${avatar}" alt="">` : `<span class="nav-avatar nav-avatar-fallback">${esc((u.fullName || 'U').split(' ').map(x => x[0]).slice(0, 2).join(''))}</span>`}<span class="user-name">${esc(u.fullName)}</span><i class="bi bi-chevron-down nav-caret"></i></button>
      <ul class="dropdown-menu dropdown-menu-end glass user-menu">
       <li class="user-menu-head"><b>${esc(u.fullName)}</b><small>${esc(u.email || '')}${u.email ? ' · ' : ''}${esc(role || '')}</small></li>
       <li><a class="dropdown-item" href="profile.html"><i class="bi bi-person-circle"></i>My profile</a></li>
       ${role === 'STUDENT' ? '<li><a class="dropdown-item" href="topup.html"><i class="bi bi-wallet2"></i>Top up balance</a></li><li><a class="dropdown-item" href="transactions.html"><i class="bi bi-receipt"></i>Transactions</a></li>' : ''}
       <li><hr class="dropdown-divider"></li>
       <li><button type="button" class="dropdown-item text-danger" onclick="logout()"><i class="bi bi-box-arrow-right"></i>Logout</button></li></ul></div>`
      : `<span class="badge rounded-pill text-bg-secondary" title="You are browsing as a guest. Log in to enroll, buy and review courses.">Guest</span><a href="login.html" class="btn btn-outline-light btn-sm">Login</a><a href="signup.html" class="btn btn-primary btn-sm">Sign up</a>`}
   <button class="btn btn-sm theme-toggle" id="themeToggle" type="button"></button></div></div></div></nav>`);
  const themeButton = document.getElementById('themeToggle'); if (themeButton) { themeButton.addEventListener('click', toggleTheme); paintThemeToggle(); }
  document.body.insertAdjacentHTML('beforeend', `<footer class="footer2 glass mt-auto"><div class="container"><div class="row g-4">
    <div class="col-lg-4"><a class="navbar-brand fw-bold mb-3" href="index.html"><b class="brand-mark"><i class="bi bi-mortarboard-fill"></i></b><span class="brand-word">Skill<span>Trail</span></span></a>
     <p class="text-secondary mb-3" style="max-width:330px">Expert-led online courses you can take anytime, on any device. Track your progress, pass quizzes and earn certificates.</p>
     <div class="soc"><a href="#" aria-label="Facebook"><i class="bi bi-facebook"></i></a><a href="#" aria-label="Instagram"><i class="bi bi-instagram"></i></a><a href="#" aria-label="X"><i class="bi bi-twitter-x"></i></a><a href="#" aria-label="GitHub"><i class="bi bi-github"></i></a></div></div>
    <div class="col-6 col-lg-2"><h6>Explore</h6><div class="fl"><a href="index.html">Home</a><a href="courses.html">Courses</a><a href="my-courses.html">My courses</a><a href="about.html">About us</a></div></div>
    <div class="col-6 col-lg-3"><h6>Support</h6><div class="fl"><a href="support.html#help">Help &amp; FAQ</a><a href="support.html#support">Send a request</a><a href="contact.html">Contact</a><a href="login.html">Login</a></div></div>
    <div class="col-lg-3"><h6>Get in touch</h6><div class="fl"><a href="contact.html"><i class="bi bi-geo-alt me-2"></i>FPT University, Hoa Lac, Hanoi</a><a href="mailto:support@skilltrail.com"><i class="bi bi-envelope me-2"></i>support@skilltrail.com</a><a href="contact.html"><i class="bi bi-clock me-2"></i>Mon - Fri, 8:00 - 17:00</a></div></div>
   </div><div class="bottom d-flex justify-content-between flex-wrap gap-2"><small class="text-secondary">&copy; 2026 SkillTrail. All rights reserved.</small></div></div></footer>
   <button id="toTop" class="btn btn-primary rounded-circle" aria-label="Scroll to top"><i class="bi bi-arrow-up"></i></button>
   <div id="toasts" class="toast-container position-fixed top-0 end-0 p-3"></div>
   <div class="modal fade" id="confirmModal" tabindex="-1"><div class="modal-dialog modal-dialog-centered"><div class="modal-content text-center p-3">
    <div class="modal-body"><div id="cfIcon" class="cf-icon danger"><i class="bi bi-exclamation-triangle-fill"></i></div><h5 id="cfTitle" class="mb-2"></h5><p id="cfMsg" class="text-secondary mb-4"></p>
    <div class="cf-actions"><button class="btn btn-outline-light" data-bs-dismiss="modal">Cancel</button><button id="cfOk" class="btn btn-danger"></button></div></div></div></div></div>`);
  
  const fxScript = document.createElement('script'); fxScript.src = 'js/fx.js'; document.body.appendChild(fxScript);

  /* ---- Smooth navigation to a section (support.html#help / #support / #about / #contact) ------------
     Arriving from another page (footer, notification, ...): the page opens at the top, waits until
     its layout has finished loading (content is fetched and rendered after load), then glides
     down to the section. Waiting matters: scrolling while content is still being inserted would stop
     short. Any wheel / touch / key press by the visitor cancels it. */
  const NAV_OFFSET = 70; // sticky navbar height; must match scroll-padding-top in style.css
  const glideTo = id => {
    const t = id && document.getElementById(id);
    if (t) scrollTo({ top: Math.max(0, t.getBoundingClientRect().top + scrollY - NAV_OFFSET), behavior: 'smooth' });
    else scrollTo({ top: 0, behavior: 'smooth' });
  };
  const instantTop = () => { const r = document.documentElement, p = r.style.scrollBehavior; r.style.scrollBehavior = 'auto'; scrollTo(0, 0); r.style.scrollBehavior = p; };
  let arrival = null;
  const glideOnArrival = () => {
    if (arrival) arrival.cancel();
    if (!location.hash || location.hash.length < 2) return;
    let id; try { id = decodeURIComponent(location.hash.slice(1)); } catch { return; }
    if (!document.getElementById(id)) return;
    if ('scrollRestoration' in history) history.scrollRestoration = 'manual';
    const events = ['wheel', 'touchstart', 'mousedown', 'keydown'];
    let ro, quiet, hard, finished = false;
    const cancel = () => { if (finished) return; finished = true; clearTimeout(quiet); clearTimeout(hard); ro && ro.disconnect(); events.forEach(e => removeEventListener(e, cancel, true)); };
    const go = () => { if (finished) return; cancel(); glideTo(id); };
    const tick = () => { if (finished) return; instantTop(); clearTimeout(quiet); quiet = setTimeout(go, 450); }; // layout still changing: stay at top, restart the wait
    events.forEach(e => addEventListener(e, cancel, { capture: true, passive: true }));
    hard = setTimeout(go, 2500); // never wait longer than this
    if (window.ResizeObserver) { ro = new ResizeObserver(tick); ro.observe(document.body); }
    tick();
    arrival = { cancel };
  };
  glideOnArrival();
  addEventListener('pageshow', e => { if (e.persisted) glideOnArrival(); });

  // Anchors to a section of the page you are already on (support.html#about ...) glide instead of jumping or reloading.
  document.addEventListener('click', e => {
    const a = e.target.closest && e.target.closest('a[href]');
    if (!a || e.defaultPrevented || e.metaKey || e.ctrlKey || e.shiftKey || e.button !== 0 || a.target === '_blank') return;
    let u; try { u = new URL(a.getAttribute('href'), location.href); } catch { return; }
    const here = location.pathname.replace(/\/+$/, '') || '/';
    const there = u.pathname.replace(/\/+$/, '') || '/';
    if (u.origin !== location.origin || there !== here || u.search !== location.search || u.hash.length < 2) return; // only #section links on this same page
    e.preventDefault();
    if (arrival) arrival.cancel();
    const id = u.hash.length > 1 ? decodeURIComponent(u.hash.slice(1)) : '';
    glideTo(id);
    history.pushState(null, '', u.pathname + u.search + u.hash);
    document.querySelector('.navbar-collapse.show')?.classList.remove('show');
  });

  addEventListener('scroll', () => $('#toTop').classList.toggle('show', scrollY > 300));
  $('#toTop').onclick = () => scrollTo({ top: 0, behavior: 'smooth' });
  const f = JSON.parse(sessionStorage.getItem('flash') || 'null');
  if (f) { sessionStorage.removeItem('flash'); toast(f[0], f[1]); }
  if (role === 'STUDENT') { // balance chip in the navbar: loads once, then refreshes after any top-up or wallet payment
    const paint = () => api('/wallet').then(w => { const el = $('#walletN'); if (el) el.textContent = new Intl.NumberFormat('vi-VN').format(w.balance || 0) + ' ₫'; }).catch(() => $('#walletChip')?.remove());
    paint(); document.addEventListener('walletchange', paint);
  }
  if (u) {
    api('/notifications/me').then(l => {
      const n = l.filter(x => !x.read).length; if (n) { $('#bellN').textContent = n; $('#bellN').classList.remove('d-none'); }
      $('#bellList').innerHTML = l.length ? l.map(x => `<a class="notif d-block text-reset text-decoration-none${x.read ? '' : ' unread'}" href="${esc(x.link || '#')}">${esc(x.message)}<div class="text-secondary small">${fmt(x.createdAt)}</div></a>`).join('') : '<div class="notif text-secondary">No notifications</div>';
    }).catch(() => { });
    $('#bell').addEventListener('show.bs.dropdown', () => { if (!$('#bellN').classList.contains('d-none')) { $('#bellN').classList.add('d-none'); api('/notifications/read', 'POST').catch(() => { }); } });
  }
})();

/* ===== ADD-ON: shopping cart =====
   Appended after the shared layout so nothing above is modified. It (1) adds a cart icon with a count badge to the navbar,
   and (2) adds an "Add to cart" button next to "Buy now" on course.html. */
async function refreshCartBadge() {
  const b = document.getElementById('cartN'), link = document.getElementById('cartLink'); if (!b || !link) return;
  try {
    const c = await api('/cart'); link.classList.remove('d-none');
    b.textContent = c.count; b.classList.toggle('d-none', !c.count);
  } catch (e) { link.classList.add('d-none'); } // live API without /cart: hide the icon instead of showing errors
}
document.addEventListener('cartchange', refreshCartBadge);
(function cartNav() {
  const u = state.user, role = u?.role, here = location.pathname.split('/').pop() || 'index.html';
  if (!u || !document.querySelector('#nav .navbar-nav')) return;
  if (role !== 'ADMIN') { // admins enroll without payment, so no cart
    const anchor = document.getElementById('bell')?.parentElement;
    if (anchor) anchor.insertAdjacentHTML('beforebegin',
      `<a id="cartLink" href="cart.html" class="btn btn-outline-light btn-sm position-relative me-2 d-none${here === 'cart.html' ? ' active' : ''}" aria-label="Shopping cart"><i class="bi bi-cart3"></i><span id="cartN" class="badge bg-danger rounded-pill position-absolute top-0 start-100 translate-middle d-none"></span></a>`);
    refreshCartBadge();
  }
})();
(function addToCartButton() {
  if (!/\/course\.html$/.test(location.pathname) || !state.user || state.user.role === 'ADMIN') return;
  const id = +new URLSearchParams(location.search).get('id'); if (!id) return;
  let busy = false, mark = '';
  const inject = async () => {
    const buy = document.querySelector('#page [data-act="enroll"]'); // only exists for a non-enrolled visitor
    if (!buy || document.getElementById('cartBtn') || busy) return;
    if (/Enroll for free/i.test(buy.textContent)) return; // free courses enroll in one click, no cart needed
    busy = true;
    try {
      const inCart = (await api('/cart')).items.some(c => c.courseId === id);
      if (document.getElementById('cartBtn') || !document.body.contains(buy)) return;
      buy.insertAdjacentHTML('afterend', inCart
        ? '<a id="cartBtn" href="cart.html" class="btn btn-outline-light w-100 mt-2"><i class="bi bi-cart-check"></i> Go to cart</a>'
        : '<button id="cartBtn" type="button" class="btn btn-outline-light w-100 mt-2"><i class="bi bi-cart-plus"></i> Add to cart</button>');
      const btn = document.getElementById('cartBtn');
      if (btn.tagName === 'BUTTON') btn.onclick = async () => {
        btn.disabled = true;
        try { await api('/cart/' + id, 'POST'); toast('Added to your cart'); document.dispatchEvent(new Event('cartchange')); btn.outerHTML = '<a id="cartBtn" href="cart.html" class="btn btn-outline-light w-100 mt-2"><i class="bi bi-cart-check"></i> Go to cart</a>'; }
        catch (x) { toast(x.message || 'Could not add to cart', 'danger'); btn.disabled = false; }
      };
    } catch (e) { /* cart not available: leave the page as it was */ } finally { busy = false; }
  };
  const page = document.getElementById('page'); if (!page) return;
  new MutationObserver(() => { const k = page.innerHTML.length + ':' + !!document.getElementById('cartBtn'); if (k !== mark) { mark = k; inject(); } }).observe(page, { childList: true, subtree: true });
  inject();
})();


/* =====================================================================================================
   Week 5 additions (appended, nothing above is modified except the Feedback link in the navbar)
   (1) page tracking for the admin dashboard   (2) the SkillTrail chatbot widget
   ===================================================================================================== */
(function trackPage() {
  const keep = new URLSearchParams(location.search).get('id'); // never send tokens or codes from the query string, only ?id=
  const url = location.pathname + (keep && /^\d{1,9}$/.test(keep) ? '?id=' + keep : '');
  const send = () => api('/track/page', 'POST', { url, title: document.title }).catch(() => { });
  if (document.readyState === 'complete') send(); else window.addEventListener('load', send, { once: true });
})();

(function chatbot() {
  if (document.getElementById('stChat')) return;
  const history = []; // last turns sent back to the server so follow-up questions work
  const SUGGEST = ['Which courses are free?', 'How do I enroll?', 'How do I reset my password?', 'How do I pay for a course?'];
  const WELCOME = 'Hi! I am Trail, the SkillTrail assistant. Ask me about courses, enrolling, payment, quizzes or your account.';

  // Look and feel reuse the site's own tokens (--grad, --brand1/2, Poppins, glass panels), dark by default with a light-theme override.
  document.head.insertAdjacentHTML('beforeend', `<style>
#stChatBtn{position:fixed;right:20px;bottom:20px;z-index:1080;width:60px;height:60px;border:0;border-radius:50%;display:grid;place-items:center;
  background:var(--grad);color:#fff;font-size:26px;cursor:pointer;box-shadow:0 10px 28px rgba(109,93,252,.55);transition:transform .25s,box-shadow .25s}
#stChatBtn:hover{transform:translateY(-3px) scale(1.06);box-shadow:0 14px 34px rgba(255,95,162,.5)}
#stChatBtn::after{content:'';position:absolute;inset:0;border-radius:50%;border:2px solid var(--brand2);opacity:0;animation:stPulse 2.8s ease-out infinite;pointer-events:none}
#stChatBtn.open::after{display:none}
@keyframes stPulse{0%{transform:scale(1);opacity:.6}100%{transform:scale(1.6);opacity:0}}

#stChat{position:fixed;right:20px;bottom:92px;z-index:1080;width:380px;max-width:calc(100vw - 24px);height:560px;max-height:calc(100vh - 116px);
  display:flex;flex-direction:column;overflow:hidden;border-radius:22px;color:var(--bs-body-color);font-family:inherit;
  background:rgba(18,20,44,.95);-webkit-backdrop-filter:blur(18px);backdrop-filter:blur(18px);
  border:1px solid rgba(255,255,255,.1);box-shadow:0 28px 70px rgba(0,0,0,.55),0 0 0 1px rgba(109,93,252,.18);
  opacity:0;visibility:hidden;pointer-events:none;transform:translateY(14px) scale(.97);transform-origin:bottom right;
  transition:opacity .22s,transform .22s,visibility .22s}
#stChat.open{opacity:1;visibility:visible;pointer-events:auto;transform:none}

#stChat .ch-head{position:relative;display:flex;align-items:center;gap:12px;padding:14px 16px;background:var(--grad);color:#fff}
#stChat .ch-head::after{content:'';position:absolute;inset:0;background:radial-gradient(circle at 88% -10%,rgba(255,255,255,.32),transparent 55%);pointer-events:none}
#stChat .ch-av{position:relative;z-index:1;flex:none;width:42px;height:42px;border-radius:14px;display:grid;place-items:center;font-size:22px;
  background:rgba(255,255,255,.2);box-shadow:inset 0 0 0 1px rgba(255,255,255,.35)}
#stChat .ch-t{position:relative;z-index:1;flex:1;min-width:0;line-height:1.25}
#stChat .ch-t b{display:block;font-size:16px;font-weight:700;letter-spacing:.2px}
#stChat .ch-t small{display:flex;align-items:center;gap:6px;font-size:12px;opacity:.92}
#stChat .ch-dot{width:8px;height:8px;border-radius:50%;background:#4ade80;box-shadow:0 0 0 3px rgba(74,222,128,.28)}
#stChat .ch-head button{position:relative;z-index:1;flex:none;width:32px;height:32px;border:0;border-radius:10px;display:grid;place-items:center;
  background:rgba(255,255,255,.18);color:#fff;font-size:15px;cursor:pointer;transition:background .2s}
#stChat .ch-head button:hover{background:rgba(255,255,255,.32)}

#stChatLog{flex:1;overflow-y:auto;display:flex;flex-direction:column;gap:12px;padding:16px 14px 8px;scroll-behavior:smooth;
  scrollbar-width:thin;scrollbar-color:rgba(109,93,252,.55) transparent}
#stChat .mrow{display:flex;align-items:flex-end;gap:8px;animation:stIn .25s ease-out}
#stChat .mrow.u{justify-content:flex-end}
@keyframes stIn{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:none}}
#stChat .mav{flex:none;width:28px;height:28px;border-radius:10px;display:grid;place-items:center;background:var(--grad);color:#fff;font-size:14px;box-shadow:0 4px 12px rgba(109,93,252,.4)}
#stChat .m{max-width:80%;padding:10px 14px;border-radius:18px;font-size:14px;line-height:1.5;overflow-wrap:anywhere}
#stChat .m.b{background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.09);border-bottom-left-radius:6px}
#stChat .m.u{background:var(--grad);color:#fff;border-bottom-right-radius:6px;box-shadow:0 6px 18px rgba(109,93,252,.38)}
#stChat .m.x{background:rgba(255,95,162,.12);border:1px solid rgba(255,95,162,.5);border-bottom-left-radius:6px}
#stChat .m.x i{color:var(--brand2)}
#stChat .m.e{background:rgba(220,53,69,.14);border:1px solid rgba(220,53,69,.45);color:#ff8a96;border-bottom-left-radius:6px}
#stChat .dots span{display:inline-block;width:7px;height:7px;margin:0 2px;border-radius:50%;background:var(--brand2);opacity:.35;animation:stDot 1s infinite}
#stChat .dots span:nth-child(2){animation-delay:.15s;background:var(--brand1)}#stChat .dots span:nth-child(3){animation-delay:.3s;background:var(--brand3)}
@keyframes stDot{0%,100%{opacity:.3;transform:translateY(0)}50%{opacity:1;transform:translateY(-3px)}}

#stChat .chips{flex:none;display:flex;gap:8px;padding:8px 14px 10px;overflow-x:auto;scrollbar-width:none;
  -webkit-mask-image:linear-gradient(90deg,#000 90%,transparent);mask-image:linear-gradient(90deg,#000 90%,transparent)}
#stChat .chips::-webkit-scrollbar{display:none}
#stChat .chips button{flex:none;white-space:nowrap;padding:6px 13px;border-radius:999px;font-family:inherit;font-size:12.5px;font-weight:500;cursor:pointer;color:inherit;
  border:1px solid rgba(109,93,252,.55);background:rgba(109,93,252,.14);transition:background .2s,color .2s,transform .2s,border-color .2s}
#stChat .chips button:hover:not(:disabled){background:var(--grad);border-color:transparent;color:#fff;transform:translateY(-1px)}
#stChat .chips button:disabled{opacity:.45;cursor:default}

#stChat form{flex:none;display:flex;align-items:center;gap:8px;padding:10px 14px 6px;border-top:1px solid rgba(255,255,255,.08)}
#stChat #stChatIn{flex:1;min-width:0;height:42px;padding:0 16px;border-radius:999px;font-family:inherit;font-size:14px;color:inherit;outline:0;
  background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.14);transition:border-color .2s,box-shadow .2s}
#stChat #stChatIn::placeholder{color:rgba(255,255,255,.45)}
#stChat #stChatIn:focus{border-color:var(--brand1);box-shadow:0 0 0 3px rgba(109,93,252,.28)}
#stChat #stChatSend{flex:none;width:42px;height:42px;border:0;border-radius:50%;display:grid;place-items:center;background:var(--grad);color:#fff;font-size:16px;cursor:pointer;
  box-shadow:0 6px 16px rgba(109,93,252,.45);transition:transform .2s,box-shadow .2s,opacity .2s}
#stChat #stChatSend:hover:not(:disabled){transform:scale(1.08);box-shadow:0 8px 20px rgba(255,95,162,.5)}
#stChat #stChatSend:disabled{opacity:.5;cursor:default}
#stChat .ch-foot{flex:none;padding:0 14px 10px;text-align:center;font-size:11px;opacity:.55}

html[data-bs-theme="light"] #stChat{background:rgba(255,255,255,.97);border-color:rgba(26,31,61,.12);box-shadow:0 24px 60px rgba(60,60,120,.25),0 0 0 1px rgba(109,93,252,.12)}
html[data-bs-theme="light"] #stChat .m.b{background:rgba(109,93,252,.07);border-color:rgba(26,31,61,.1)}
html[data-bs-theme="light"] #stChat .m.x{background:rgba(255,95,162,.1)}
html[data-bs-theme="light"] #stChat .m.e{background:rgba(220,53,69,.08);color:#b42336}
html[data-bs-theme="light"] #stChat .chips button{background:rgba(109,93,252,.08)}
html[data-bs-theme="light"] #stChat form{border-top-color:rgba(26,31,61,.1)}
html[data-bs-theme="light"] #stChat #stChatIn{background:#fff;border-color:rgba(26,31,61,.18)}
html[data-bs-theme="light"] #stChat #stChatIn::placeholder{color:rgba(26,31,61,.45)}

@media (max-width:480px){#stChat{right:12px;bottom:84px;width:calc(100vw - 24px)}#stChatBtn{right:12px;bottom:14px}}
@media (prefers-reduced-motion:reduce){#stChat,#stChat .mrow,#stChatBtn,#stChatBtn::after,#stChat .dots span{animation:none;transition:none}}
</style>`);

  document.body.insertAdjacentHTML('beforeend', `
<button id="stChatBtn" type="button" aria-label="Open the SkillTrail assistant" title="Ask Trail"><i class="bi bi-chat-dots-fill"></i></button>
<div id="stChat" role="dialog" aria-label="SkillTrail assistant">
  <div class="ch-head">
    <span class="ch-av"><i class="bi bi-mortarboard-fill"></i></span>
    <div class="ch-t"><b>Trail</b><small><i class="ch-dot"></i>SkillTrail assistant</small></div>
    <button type="button" id="stChatReset" aria-label="Start a new chat" title="New chat"><i class="bi bi-arrow-counterclockwise"></i></button>
    <button type="button" id="stChatX" aria-label="Close chat" title="Close"><i class="bi bi-x-lg"></i></button>
  </div>
  <div id="stChatLog" role="log" aria-live="polite"></div>
  <div class="chips" id="stChatChips">${SUGGEST.map(q => `<button type="button">${esc(q)}</button>`).join('')}</div>
  <form id="stChatForm" autocomplete="off">
    <input id="stChatIn" maxlength="500" placeholder="Ask about SkillTrail..." aria-label="Your question">
    <button id="stChatSend" aria-label="Send"><i class="bi bi-send-fill"></i></button>
  </form>
  <div class="ch-foot">Trail only answers questions about SkillTrail</div>
</div>`);

  const btn = document.getElementById('stChatBtn'), box = document.getElementById('stChat'), log = document.getElementById('stChatLog'),
    chips = document.getElementById('stChatChips'), input = document.getElementById('stChatIn'), send = document.getElementById('stChatSend');
  const AV = '<span class="mav"><i class="bi bi-mortarboard-fill"></i></span>';

  // kind: u = visitor, b = Trail, x = Trail refused (off topic), e = error
  function add(kind, text) {
    const row = document.createElement('div'); row.className = 'mrow ' + (kind === 'u' ? 'u' : 'b');
    const bub = document.createElement('div'); bub.className = 'm ' + kind;
    bub.innerHTML = (kind === 'x' ? '<i class="bi bi-shield-exclamation me-1"></i>' : '') + esc(text).replace(/\n/g, '<br>');
    if (kind !== 'u') row.insertAdjacentHTML('afterbegin', AV);
    row.appendChild(bub); log.appendChild(row); log.scrollTop = log.scrollHeight; return row;
  }
  function typing() {
    const row = document.createElement('div'); row.className = 'mrow b';
    row.innerHTML = AV + '<div class="m b"><span class="dots"><span></span><span></span><span></span></span></div>';
    log.appendChild(row); log.scrollTop = log.scrollHeight; return row;
  }
  const busy = on => { send.disabled = on; chips.querySelectorAll('button').forEach(b => b.disabled = on); };

  function open() {
    box.classList.add('open'); btn.classList.add('open'); btn.innerHTML = '<i class="bi bi-chevron-down"></i>'; btn.setAttribute('aria-label', 'Close the SkillTrail assistant');
    if (!log.children.length) add('b', WELCOME);
    setTimeout(() => input.focus(), 250);
  }
  function close() {
    box.classList.remove('open'); btn.classList.remove('open'); btn.innerHTML = '<i class="bi bi-chat-dots-fill"></i>'; btn.setAttribute('aria-label', 'Open the SkillTrail assistant');
  }
  btn.onclick = () => box.classList.contains('open') ? close() : open();
  document.getElementById('stChatX').onclick = close;
  document.getElementById('stChatReset').onclick = () => { log.innerHTML = ''; history.length = 0; add('b', WELCOME); input.focus(); };
  box.addEventListener('keydown', e => { if (e.key === 'Escape') { close(); btn.focus(); } });

  // the suggestions stay visible all the time: clicking one asks it and leaves the chip in place
  chips.addEventListener('click', e => { const b = e.target.closest('button'); if (b && !b.disabled) ask(b.textContent); });
  chips.addEventListener('wheel', e => { if (Math.abs(e.deltaY) > Math.abs(e.deltaX)) { chips.scrollLeft += e.deltaY; e.preventDefault(); } }, { passive: false });
  document.getElementById('stChatForm').onsubmit = e => { e.preventDefault(); ask(input.value); };

  async function ask(text) {
    text = text.trim(); if (!text || send.disabled) return;
    input.value = ''; add('u', text); busy(true);
    const wait = typing();
    try {
      const r = await api('/chat', 'POST', { message: text, history: history.slice(-6) });
      wait.remove(); add(r.blocked ? 'x' : 'b', r.reply);
      history.push({ role: 'user', text }, { role: 'assistant', text: r.reply });
    } catch (x) { wait.remove(); add('e', x.message || 'The assistant is not available right now.'); }
    finally { busy(false); input.focus(); }
  }
})();