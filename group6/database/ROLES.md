# Roles and permissions

SkillTrail has three kinds of caller. Only STUDENT and ADMIN are stored in `Users.Role`.
**GUEST is not an account**: it is any request without a valid login token (`Auth.current()` returns `null`, `Role.of()` gives `GUEST`).
`GET /api/roles` (public) returns the caller's role and the list below.

## Role–function matrix

| Function | Guest | Student | Admin |
|---|:--:|:--:|:--:|
| View home, about, contact, course list | ✅ | ✅ | ✅ |
| View course details and reviews | ✅ | ✅ | ✅ |
| Watch free preview lessons | ✅ | ✅ | ✅ |
| Study all lessons of a **free** course (progress not saved) | ✅ | ✅ | ✅ |
| Send a support ticket | ✅ | ✅ | ✅ |
| Sign up / log in (email, Google) / forgot password | ✅ | – | – |
| Enroll, track progress, take quizzes | ❌ (401) | ✅ | ✅ (free) |
| Open full lessons of a **paid** course | ❌ (401) | ✅ if enrolled | ✅ |
| Cart and checkout | ❌ (401) | ✅ | ❌ (no cart) |
| Write / edit / delete own reviews | ❌ (401) | ✅ | ✅ |
| Profile, password, Google link, notifications | ❌ (401) | ✅ | ✅ |
| See own support tickets | ❌ (401) | ✅ | ✅ |
| Create and manage **personal (private) courses** for own study | ❌ (401) | ✅ | ❌ (403, students only) |
| Manage public courses, sections, lessons, quizzes, categories | ❌ | ❌ (403) | ✅ |
| Approve / reject courses | ❌ | ❌ (403) | ✅ |
| Manage users (ban, make admin), tickets, reviews, logs, stats | ❌ | ❌ (403) | ✅ |
| Demote or ban another admin | ❌ | ❌ (403) | Original admin only; the original admin can never be demoted or banned |
| Ask to make a personal course public | ❌ (401) | ✅ (admin approves or rejects with a reason) | – |

## What differs a guest from a normal (student) account
- A guest has no identity: no token, no row in `Users`, so nothing can be saved for them (no progress, cart, enrollment, reviews or notifications).
- A guest can only read public content. Any action that needs an identity returns **401 "Please log in or sign up to continue"**; the pages call `guard()` and redirect to `login.html`.
- A student is blocked from admin features with **403 "Admin only"**; a guest is blocked earlier, with 401.
- A guest can open preview lessons and every lesson of a free course; paid courses need login (and enrollment or purchase). Progress, cart, reviews and quizzes still need an account.
- A guest becomes a student by signing up (email verification) or with Google sign-in, which creates a STUDENT account.
