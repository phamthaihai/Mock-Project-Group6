/* Review prompt: asks a learner who just finished a course to rate it from 0.5 to 5 stars (half stars allowed) and add an optional comment.
   Used by congrats.html right after the certificate is shown. Needs common.js first (api, esc, toast).

     const r = await ReviewPrompt.open({ courseId: 3, title: 'Intro to Web Development' });
     r.status === 'submitted'  -> r.review is the saved review ({reviewId, rating, comment, ...})
     r.status === 'later'      -> the learner closed it ("Maybe later", the X, Escape or a click outside)

   It saves with the existing POST /api/courses/{id}/reviews, so the server still decides who may review (finished courses only). */
const ReviewPrompt = (() => {
  const LABELS = ['', 'Poor', 'Fair', 'Good', 'Very good', 'Excellent'];
  const MAX = 1000;

  const CSS = `
.rvp-back{position:fixed;inset:0;z-index:2100;display:grid;place-items:center;padding:1rem;background:rgba(5,8,22,.7);backdrop-filter:blur(4px);animation:rvpFade .2s ease both}
.rvp-card{position:relative;width:100%;max-width:500px;max-height:calc(100vh - 2rem);overflow:auto;padding:1.6rem 1.5rem 1.3rem;text-align:center;border-radius:20px;color:#e8ecff;background:#14172f;border:1px solid rgba(255,255,255,.14);box-shadow:0 24px 70px rgba(0,0,0,.55);animation:rvpUp .28s cubic-bezier(.2,.9,.3,1.1) both}
html[data-bs-theme="light"] .rvp-card{color:#1a1f3d;background:#fff;border-color:rgba(26,31,61,.14)}
.rvp-x{position:absolute;top:.6rem;right:.7rem;width:34px;height:34px;border:0;border-radius:50%;background:transparent;color:inherit;font-size:1.4rem;line-height:1;opacity:.65}
.rvp-x:hover{opacity:1;background:rgba(127,127,170,.18)}
.rvp-ico{width:56px;height:56px;margin:0 auto .7rem;border-radius:16px;display:grid;place-items:center;font-size:1.6rem;color:#fff;background:linear-gradient(135deg,#6d5dfc,#ff5fa2)}
.rvp-card h3{margin:0 0 .2rem;font-size:1.35rem}
.rvp-sub{margin:0 0 1rem;opacity:.75;font-size:.92rem}
.rvp-stars{display:flex;justify-content:center;gap:.25rem}
.rvp-stars{border-radius:14px}
.rvp-stars button{width:52px;height:52px;border:0;border-radius:12px;background:transparent;font-size:2.1rem;line-height:1;transition:transform .12s}
.rvp-stars .g{color:transparent;-webkit-text-fill-color:transparent;background:linear-gradient(90deg,#f5b301 var(--f,0%),#8b93b8 var(--f,0%));-webkit-background-clip:text;background-clip:text}
.rvp-stars button:hover{transform:scale(1.12)}
.rvp-stars:focus-visible,.rvp-card textarea:focus-visible,.rvp-actions button:focus-visible,.rvp-x:focus-visible{outline:3px solid rgba(34,211,238,.7);outline-offset:2px}
.rvp-label{min-height:1.5rem;margin:.15rem 0 .8rem;font-weight:500;color:#9aa3c7}
.rvp-card textarea{width:100%;resize:vertical;min-height:92px;padding:.65rem .8rem;border-radius:12px;border:1px solid rgba(127,127,170,.4);background:rgba(127,127,170,.1);color:inherit;font:inherit;font-size:.92rem}
.rvp-count{margin:.2rem 0 .6rem;text-align:right;font-size:.74rem;opacity:.6}
.rvp-err{margin:0 0 .7rem;padding:.5rem .7rem;border-radius:10px;font-size:.86rem;text-align:left;color:#fecaca;background:rgba(239,68,68,.18);border:1px solid rgba(239,68,68,.5)}
html[data-bs-theme="light"] .rvp-err{color:#991b1b}
.rvp-actions{display:flex;gap:.6rem;justify-content:flex-end;flex-wrap:wrap}
.rvp-actions button{padding:.55rem 1.1rem;border-radius:50rem;font-weight:600;font-size:.92rem;border:1px solid transparent}
.rvp-later{background:transparent;color:inherit;border-color:rgba(127,127,170,.5)!important}
.rvp-later:hover{background:rgba(127,127,170,.16)}
.rvp-send{color:#fff;background:linear-gradient(135deg,#6d5dfc,#ff5fa2)}
.rvp-send:disabled{opacity:.45;cursor:not-allowed}
.rvp-thanks{padding:.6rem 0 .4rem}
.rvp-thanks .big{font-size:2rem;letter-spacing:.2rem}
@keyframes rvpFade{from{opacity:0}to{opacity:1}}
@keyframes rvpUp{from{opacity:0;transform:translateY(18px) scale(.97)}to{opacity:1;transform:none}}
@media (max-width:420px){.rvp-stars button{width:46px;height:46px;font-size:1.9rem}}
@media (prefers-reduced-motion:reduce){.rvp-back,.rvp-card{animation:none}.rvp-stars button{transition:none}}`;

  let open_ = false; // one dialog at a time

  function open({ courseId, title }) {
    if (open_) return Promise.resolve({ status: 'later' });
    open_ = true;
    return new Promise(resolve => {
      if (!document.getElementById('rvpCss')) { const st = document.createElement('style'); st.id = 'rvpCss'; st.textContent = CSS; document.head.append(st); }
      const before = document.activeElement, overflow = document.body.style.overflow;
      const back = document.createElement('div');
      back.className = 'rvp-back';
      back.innerHTML = `<div class="rvp-card" role="dialog" aria-modal="true" aria-labelledby="rvpTitle">
        <button type="button" class="rvp-x" data-later aria-label="Close">&times;</button>
        <div class="rvp-ico"><i class="bi bi-chat-heart-fill"></i></div>
        <h3 id="rvpTitle">How was your course?</h3>
        <p class="rvp-sub">${esc(title || 'This course')}</p>
        <div class="rvp-stars" role="slider" tabindex="0" aria-label="Rating from 0.5 to 5 stars, in half steps" aria-valuemin="0.5" aria-valuemax="5" aria-valuenow="0" aria-valuetext="No rating yet">${[1, 2, 3, 4, 5].map(i => `<button type="button" tabindex="-1" aria-hidden="true" data-star="${i}"><span class="g">★</span></button>`).join('')}</div>
        <div class="rvp-label" aria-live="polite">Tap to rate</div>
        <textarea maxlength="${MAX}" placeholder="What did you like? What could be better? (optional)" aria-label="Your comment (optional)"></textarea>
        <div class="rvp-count"><span>0</span>/${MAX}</div>
        <div class="rvp-err" role="alert" hidden></div>
        <div class="rvp-actions"><button type="button" class="rvp-later" data-later>Maybe later</button><button type="button" class="rvp-send" disabled>Submit review</button></div>
      </div>`;
      document.body.append(back);
      document.body.style.overflow = 'hidden';

      const card = back.querySelector('.rvp-card'), starBtns = [...back.querySelectorAll('[data-star]')], label = back.querySelector('.rvp-label'),
        box = back.querySelector('textarea'), pad = back.querySelector('.rvp-stars'), count = back.querySelector('.rvp-count span'), err = back.querySelector('.rvp-err'), send = back.querySelector('.rvp-send');
      let rating = 0, hover = 0, busy = false, done = false;

      const fill = (v, i) => v >= i ? 100 : v >= i - 0.5 ? 50 : 0;
      const paint = () => {
        const shown = hover || rating;
        starBtns.forEach((b, i) => b.firstElementChild.style.setProperty('--f', fill(shown, i + 1) + '%'));
        pad.setAttribute('aria-valuenow', String(rating)); pad.setAttribute('aria-valuetext', rating ? rating + ' out of 5 stars' : 'No rating yet');
        label.textContent = shown ? shown + ' of 5 · ' + LABELS[Math.ceil(shown)] : 'Tap to rate';
        send.disabled = !rating || busy;
      };
      const pick = n => { rating = Math.max(0.5, Math.min(5, n)); err.hidden = true; paint(); pad.focus(); };
      const valueAt = (e, b, i) => { const r = b.getBoundingClientRect(); return i + 1 - (e.clientX - r.left < r.width / 2 ? 0.5 : 0); };

      const close = result => {
        if (done) return; done = true; open_ = false;
        document.removeEventListener('keydown', onKey, true);
        back.remove(); document.body.style.overflow = overflow;
        if (before && before.focus) try { before.focus(); } catch (_) { }
        resolve(result);
      };
      const later = () => { if (!busy) close({ status: 'later' }); };

      async function submit() {
        if (!rating || busy) return;
        busy = true; send.disabled = true; send.textContent = 'Sending...'; err.hidden = true;
        try {
          const review = await api('/courses/' + courseId + '/reviews', 'POST', { rating, comment: box.value.trim() });
          card.innerHTML = `<div class="rvp-thanks"><div class="rvp-ico"><i class="bi bi-heart-fill"></i></div><h3>Thank you!</h3><div class="big">${stars(rating)}</div><p class="rvp-sub mt-2 mb-0">Your review helps other learners choose their next course.</p></div>`;
          busy = false; setTimeout(() => close({ status: 'submitted', review }), 1700);
        } catch (x) {
          busy = false; send.textContent = 'Submit review'; paint();
          err.textContent = (x && x.message) || 'Could not save your review. Please try again.'; err.hidden = false;
        }
      }

      function onKey(e) {
        if (done) return;
        if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); return later(); }
        if (e.key === 'Tab') { // keep focus inside the dialog
          const f = [...card.querySelectorAll('button:not([disabled]),textarea,.rvp-stars')].filter(el => el.tabIndex >= 0 || el.tagName === 'TEXTAREA');
          if (!f.length) return;
          const first = f[0], last = f[f.length - 1];
          if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
          else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
          else if (!card.contains(document.activeElement)) { e.preventDefault(); first.focus(); }
          return;
        }
        if (e.target === box) return; // typing a comment: leave the keys alone
        if (/^[1-5]$/.test(e.key)) { e.preventDefault(); return pick(+e.key); }
        if (e.target.closest && e.target.closest('.rvp-stars')) {
          if (e.key === 'ArrowRight' || e.key === 'ArrowUp') { e.preventDefault(); pick((rating || 0) + 0.5); }
          else if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') { e.preventDefault(); pick((rating || 1) - 0.5); }
          else if (e.key === 'Home') { e.preventDefault(); pick(0.5); }
          else if (e.key === 'End') { e.preventDefault(); pick(5); }
        }
      }

      starBtns.forEach((b, i) => {
        b.addEventListener('click', e => pick(valueAt(e, b, i)));
        b.addEventListener('mousemove', e => { hover = valueAt(e, b, i); paint(); });
        b.addEventListener('mouseleave', () => { hover = 0; paint(); });
      });
      box.addEventListener('input', () => { count.textContent = box.value.length; });
      send.addEventListener('click', submit);
      back.addEventListener('click', e => { if (e.target === back || e.target.closest('[data-later]')) later(); });
      document.addEventListener('keydown', onKey, true);
      paint();
      pad.focus();
    });
  }

  return { open };
})();
