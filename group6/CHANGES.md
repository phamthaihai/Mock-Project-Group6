# 2 Dec changes

1. **Half-star ratings** (0.5 to 5): `course.html` review form, `review-prompt.js` dialog, `stars()` in `common.js`,
   `LearnService.rating()`; `Reviews.Rating` becomes NUMERIC(2,1) (see `database/dec2.sql`, also applied by `support/Dec2Schema` at startup).
2. **All courses button**: bigger pill button on the course banner, goes to `courses.html` (was `index.html#courses`). Same fix in cart.html and my-courses.html.
3. **Card expiry**: `cardExpiryError()` in `common.js` rejects past dates (12/03 in 2026) and years too far ahead; used by checkout, cart and top-up, live while typing.
4. **Dark mode grey text**: lighter muted colours in `theme.css` (+ a few in `learn.css`).
5. **Guests and quizzes**: `guestQuizPrompt()` in `common.js` ("You must be logged in to do the quiz": Log in / Create account / Skip the quiz). Used by `course.html`, `learn.html` and `quiz.html`.
6. **Top-up**: new `topup.html`, `WalletService`, `WalletController`, `TopUpMailService` (thank-you email), balance chip in the navbar, balance card on the profile page,
   "My balance" payment option in checkout and cart.
