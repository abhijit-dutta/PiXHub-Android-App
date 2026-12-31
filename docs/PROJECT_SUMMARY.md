# PiXHub (PiXelance) — Project Summary & Changelog

## 1. Design System & Component Kit
- **Design System (`DESIGN.md` & `tailwind.config.js`)**:
  - **Brand & Accent Tokens**: `accent-lime` (`#B6F52B`), `on-accent-lime` (`#18181B`), `hero-blush` (`#F5B8C8`), `hero-scrim` (`#2A1F24`), `success` (`#15803D`), `warning` (`#B45309`).
  - **Android Material 3 Light & Dark Polarity**: Configured via `darkMode: 'class'` with full `light-*` and `dark-*` M3 surface container hierarchies (`surface`, `surface-container-lowest/low/default/high/highest`, `on-surface`, `on-surface-variant`, `outline-variant`, `error`).
  - **Typography**: `Alatsi` for display/headlines, `Instrument Sans` for titles, body, and labels, and `Spline Sans Mono` for metadata, timestamps, and badges.
  - **Spacing Scale**: `page-margin` (`20px`), `section` (`28px`), and `gutter-xs/sm/md/lg/xl` (`4px` / `8px` / `12px` / `16px` / `24px`).
- **Component Kit (`components/`)**:
  - Reusable sticker sheets for `avatar.html`, `button.html`, `card.html`, `chip.html`, `searchbar.html`, and `typography.html`.

---

## 2. Screens Implemented (9 Mobile Screens — `390px` Viewport)

| Screen | File | Highlights |
| :--- | :--- | :--- |
| **Launch & Login** | `LaunchLogin.html` | Scrollable (`min-h-dvh`), *"We Capture to Conquer"* tagline, **Browse as Guest** (`pixhub-session=guest` → public `Home.html`), member sign-in (`pixhub-session=member`), in-page pre-login Legal bottom sheet, 2-step **Create Account**, Google completion, Email OTP, and Forgot Password (only on Sign In). |
| **Home** | `Home.html` | Guest-aware header (`Explore PiXHub` + `Sign in` vs. `Good ..., Maya`), removed redundant destination chips, Featured Event prioritizes `Show pass` for registered members, Gallery & Clicks, Featured Creators, stats, `About PiXelance & Socials` link to `Creators.html?tab=team`, and edge-safe Material 3 bottom Navigation Bar. |
| **Events** | `Events.html` | Guest-aware header, wrapped Event Status tabs (`All`, `Upcoming`, `Past`), `Filters` bottom sheet (`Reset`/`Apply`, all modes & 7 categories), confirmed events show `Show pass` + `Details`, Luma destination confirmation sheet, and Material 3 bottom Navigation Bar. |
| **Event Detail & Pass** | `EventDetail.html` | State-driven action (`guest`, `unregistered` → RSVP, `pending`, `confirmed` → `Show Pass` + `Cancel Registration`, `checkedin` → 6-digit OTP `Verify Completion`, `feedback` → 1–5 ratings), full-screen Pass view (`?view=pass`) with centered high-contrast QR SVG (`PIX-2026-084`), copyable code, and flat M3 schedule. |
| **Gallery** | `Highlights.html` | Guest-aware header, 48dp category chips, photographic Weekly Portfolios covers with full-screen project detail view (Back restores scroll) and separate creator profile link, Community Clicks grid with lightbox modal (`Copy credit`, `Follow`, `View Post`), and Material 3 bottom Navigation Bar. |
| **Members & Creators** | `Creators.html` | Guest-aware header, `Creators`, `Members`, and `About Team` (`?tab=team`) tabs, structured `Mentor & Founders`, `Current Team`, `Former Leadership`, and PiXelance social links, wrapped member names with second-line role badges, and Creator Portfolio modal with **Email Contact** form. |
| **User Profile** | `Profile.html` | Guest-mode sign-in card hiding private member data & Admin Console; member identity card, `My Event Passes`, `My Portfolio` & `Events Attended`, full-screen **Edit Profile** (`Back`/`Save` restoring scroll), and **Settings** gear button opening full-screen Settings (`Appearance`, `Verification & Security`, `Privacy` including gender toggle, `Notification Preferences`, `Admin Console`, `Help & Legal`, `Log out`). |
| **Notifications** | `Notifications.html` | 48dp+ Back & `Mark read` pill button, 48dp filter chips, tap-to-mark-read cards, non-underlined `View Pass` pill linking to `EventDetail.html?view=pass`, and guest-aware notice. |
| **Admin Console** | `Admin.html` | Read-only active role header (`Core Member`), explicitly labeled `Role Preview (Demo Only)` simulation switcher, dedicated **Check-In Desk** (event dropdown, QR scan preview, manual pass lookup), separate **Completion OTP** panel, wrapped module titles, and full-screen sub-views for all 5 management modules with scroll restoration. |

---

## 3. Key Enhancements & Fixes Applied

### A. Android Material 3 Craft & Ergonomics
- Standardized `48dp` (`min-h-[48px]` / `w-12 h-12`) interactive touch targets, edge-safe bottom navigation (`pb-[env(safe-area-inset-bottom)]`), and full-screen editors/sub-views that restore `window.scrollY` on Back.
- Reduced nested boxes, underlined web links, and duplicate navigation across all 9 screens.
- Preserved lime branding (`#B6F52B`), `Alatsi` / `Instrument Sans` / `Spline Sans Mono` typography, photography, and automatic `System` / `Light` / `Dark` Material 3 themes.

### B. Guest vs. Member Session & Flow Separation
- `Browse as Guest` sets `localStorage.getItem('pixhub-session') === 'guest'`, showing public views with `Sign in` CTAs while hiding Maya's identity, member passes, and Admin Console.
- Verified with `design-checker` (`--viewport mobile`): **0 rendered errors, 0 code errors**.
