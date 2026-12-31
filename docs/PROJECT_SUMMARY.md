# PiXHub (PiXelance) — Project Summary & Changelog

## 1. Design System & Component Kit
- **Design System (`DESIGN.md` & `tailwind.config.js`)**:
  - **Brand & Accent Tokens**: `accent-mono` (`#18181B`), `on-accent-mono` (`#FFFFFF`), `hero-blush` (`#F5B8C8`), `hero-scrim` (`#2A1F24`), `success` (`#15803D`), `warning` (`#B45309`).
  - **Android Material 3 Light & Dark Polarity**: Configured via `darkMode: 'class'` with full `light-*` and `dark-*` M3 surface container hierarchies (`surface`, `surface-container-lowest/low/default/high/highest`, `on-surface`, `on-surface-variant`, `outline-variant`, `error`).
  - **Typography**: `Plus Jakarta Sans` (`700`) for display/headlines, `Inter` for titles, body, and labels, and `JetBrains Mono` for metadata, timestamps, and registration codes.
  - **Spacing Scale**: `page-margin` (`20px`), `section` (`28px`), and `gutter-xs/sm/md/lg/xl` (`4px` / `8px` / `12px` / `16px` / `24px`).
- **Component Kit (`components/`)**:
  - Reusable sticker sheets for `avatar.html`, `button.html`, `card.html`, `chip.html`, `searchbar.html`, and `typography.html`.

---

## 2. Screens Implemented (9 Mobile Screens — `390px` Viewport)

| Screen | File | Highlights |
| :--- | :--- | :--- |
| **Launch & Login** | `LaunchLogin.html` | Scrollable (`min-h-dvh`), *"We Capture to Conquer"* tagline, **Browse as Guest** (in-screen full-screen guest Home with floating glassmorphic nav `#guest-nav-sliding-pill`), member sign-in, in-page pre-login Legal bottom sheet, 2-step **Create Account**, Google completion, Email OTP, and Forgot Password (only on Sign In). |
| **Home** | `Home.html` | Guest-aware header, Featured Event prioritizing `Show pass` for registered members, Gallery & Clicks, Featured Creators, stats, `About PiXelance & Socials`, and floating glassmorphic sliding-pill bottom nav (`#nav-sliding-pill`). |
| **Events** | `Events.html` | Website Hosted / Luma segmented toggle, search & `Filters` bottom sheet (`Reset`/`Apply`, all modes & 7 categories), empty state + `Reset filters`, Luma confirmation sheet, and floating sliding-pill bottom nav. |
| **Event Detail & Pass** | `EventDetail.html` | State-driven action (`guest`, `unregistered` → RSVP with custom questions, `pending` approval without QR, `waitlisted`, `confirmed` → `Show Pass` + `Cancel Registration`, `cancelled`/`rejected`/`full`/`closed`, `checkedin` → 6-digit OTP `Verify Completion`, `feedback` → 1–5 ratings + comments), full-screen Pass view (`?view=pass`) with QR SVG (`PIX-2026-084`), copyable code, and schedule. |
| **Gallery** | `Highlights.html` | Guest-aware header, 48dp category chips, Weekly Portfolios grid with full-screen project detail view, Community Clicks grid with **Submit Frame** bottom sheet (title, category chips, camera/EXIF note, image upload) & lightbox modal (`Copy credit`, `Follow`, `View Post`), and floating sliding-pill bottom nav. |
| **Members & Creators** | `Creators.html` | `Creators`, `Members`, and `About Team` (`?tab=team`) sliding-pill tabs, Mentor & Founders, Current Team, Former Leadership, PiXelance social links, **Club Documents** reader modal (`Constitution & Bylaws`, `Field Safety Guidelines`, `Media Attribution Policy`), empty search state, and Creator Full Profile & Portfolio sheet (verified badge, chapter affiliation, social links, **Email Contact** form). |
| **User Profile** | `Profile.html` | Guest gate, Identity card with Blue-Tick Verification status/request, `My Event Passes`, `My Portfolio` (full Add/Edit/Delete modal with cover upload), `Events Attended`, full-screen **Edit Profile** (including LinkedIn, GitHub, Pinterest & Remove Photo), **Settings** (System/Light/Dark, Verification & Security, Privacy, Notifications, role-gated `Admin Console`, Help & Legal, Log out), and floating sliding-pill bottom nav. |
| **Notifications** | `Notifications.html` | 48dp Back & `Mark read` pill button, 48dp filter chips (`All`, `Unread`, `Events`, `Club`, `Account`, `Exec`), executive verification alert linking to Admin Console, tap-to-mark-read cards with pulsing unread dots, empty state, `View Pass` pill linking to `EventDetail.html?view=pass`, and guest-aware notice. |
| **Admin Console** | `Admin.html` | Active role badge, dev/preview-only Role Switcher, non-admin restricted/hidden state & volunteer-only Check-In Desk entry, Check-In Desk (event dropdown, live QR scanner viewfinder with auto-detect pass confirmation, manual pass lookup), live 60s **Completion OTP** countdown & auto-rotation, and full-screen sub-views for all 5 management modules. |

---

## 3. Key Enhancements & Craft
- Standardized `48dp` (`min-h-[48px]` / `w-12 h-12`) interactive touch targets, floating glassmorphic sliding-pill bottom navigation (`pb-28` clearance), and full-screen editors/sub-views that lock background scroll, support `Escape` close, and restore `window.scrollY` on Back.
- Monochrome obsidian (`#18181B`) and pure studio white (`#FFFFFF`) accents with `Plus Jakarta Sans`, `Inter`, and `JetBrains Mono` typography across Light and Dark Material 3 themes.
- Full P0, P1, and P2 WebApp parity items verified with `design-checker` (`--viewport mobile`): **0 rendered errors, 0 code errors**.
