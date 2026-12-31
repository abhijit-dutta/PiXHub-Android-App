# PiXHub Mobile UI — Updated Stitch Sync & WebApp Gap Audit

**Date:** 2027-01-01  
**Stitch Project:** `PiXHub Mobile App` (`18427297065425856618`)  
**Comparison Baseline:** `D:\My Project\PiXelance WebApp` (15 pages, 7 JS modules, Python REST API + Supabase migrations `001–026`)  
**Status:** All **9 Stitch screens + `DESIGN.md` + `tailwind.config.js`** updated locally (`0` missing relative asset refs across all 14 `../../` references).

---

## 1. What Changed in This Stitch Update (11 Modified Files)

| File | Size Change | Key Changes Detected |
|---|---:|---|
| `DESIGN.md` | `9,006 → 9,017 B` (+11) | Switched palette from electric lime (`#B6F52B`) to **monochrome obsidian/white** (`#18181B` light / `#FFFFFF` dark); upgraded fonts to **Plus Jakarta Sans** + **Inter** + **JetBrains Mono** |
| `tailwind.config.js` | `6,217 → 6,209 B` (-8) | `accent-lime` changed to `#18181B` (`on-accent-lime: #FFFFFF`), `dark-primary: #FFFFFF`, tighter display letter-spacing |
| `screens/launch-login/LaunchLogin.html` | `97,284 → 98,097 B` (+813) | Monochrome buttons, updated reset-sent alert styling, **floating glassmorphic guest nav bar** (`#guest-nav-sliding-pill`) |
| `screens/home/Home.html` | `29,585 → 30,750 B` (+1,165) | Pulsing unread notification dot, monochrome pills, **floating glassmorphic sliding-pill bottom nav** (`#nav-sliding-pill`), `active:scale-95` micro-interactions |
| `screens/events/Events.html` | `46,857 → 51,199 B` (+4,342) | Added **empty state** (`No matching events` + `Reset filters`), monochrome status pills, sliding-pill glass bottom nav |
| `screens/highlights/Highlights.html` | `44,981 → 47,349 B` (+2,368) | Monochrome styling, sliding-pill glass bottom nav, refined hover/tap states |
| `screens/creators/Creators.html` | `38,722 → 44,251 B` (+5,529) | Added **empty state** (`No matching profiles` + `Clear search`), refined Creator Portfolio modal + Email Contact subject validation (`3–120 chars`), sliding-pill glass bottom nav |
| `screens/profile/Profile.html` | `55,342 → 58,640 B` (+3,298) | Pulsing notification dot, monochrome `Save` CTA (`#btn-save-profile`), sliding-pill glass bottom nav |
| `screens/notifications/Notifications.html` | `16,134 → 16,526 B` (+392) | Pulsing unread indicator dots in monochrome |
| `screens/admin/Admin.html` | `32,883 → 33,712 B` (+829) | Monochrome active role badge (`#active-role-badge`) and button states |
| `screens/event-detail/EventDetail.html` | `37,520 → 38,755 B` (+1,235) | Monochrome status badges, pulsing live dot, monochrome `Confirm RSVP` / `Show Pass` / `Copy Pass` CTAs |
| `docs/PROJECT_SUMMARY.md` | `5,215 B` (unchanged) | **Stale** — still describes old `#B6F52B` lime & `Alatsi` / `Instrument Sans` / `Spline Sans Mono`! |

> **Token Naming Cleanup Recommended:** Both `DESIGN.md` and `tailwind.config.js` kept the key name **`accent-lime`** even though its hex is now `#18181B` (black). Rename it to **`accent-mono`** or **`accent-primary`** (and update `docs/PROJECT_SUMMARY.md`) before handing off to developers.

---

## 2. Screen-by-Screen Comparison: Updated Stitch UI vs. `PiXelance WebApp`

| Stitch Screen | Matching WebApp Page(s) | Already Covered in Stitch | Missing vs. WebApp |
|---|---|---|---|
| **1. Launch & Login** | `signup.html`, `onboarding.html` | Guest browse, Sign In, 2-step Create Account, Google button, Email OTP, Forgot Password, Resend verification, Legal links | **P0/P1 gaps:**<br>• **Personal email branching:** "Are you a college student?" → "Are you at Sharda University?"<br>• **4 affiliation-specific forms:**<br>&nbsp;&nbsp;– Sharda Student: `10-digit System ID` (locked if from email), `Year (1–6)`, `Course`, `School`<br>&nbsp;&nbsp;– Sharda Employee: `Employee ID (3–30)`, `Designation`<br>&nbsp;&nbsp;– Other College: `Institution`, `Enrollment ID (3–40)`, `Year (1–6)`, `Course`<br>&nbsp;&nbsp;– General Member: `Employed / Student / Freelancer`<br>• **DOB & Gender** fields (Male / Female / Other / Prefer not to say)<br>• **Searchable country dial code** for phone<br>• **Live password strength checklist** + breach check (`/api/auth/check-password`)<br>• **Locked email & optional password** step for first-time Google login (`onboarding.html`)<br>• **Duplicate email & live username availability** error UI (`/api/auth/classify-email`, `/api/username/check`)<br>• **Return-to-event** after guest clicks RSVP → signs in<br>• **Full Privacy Policy & Terms reader** (not just summary text) |
| **2. Home** | `index.html` | Greeting, Guest mode, Search bar, Announcement card, Featured Event (`Show pass`), Gallery & Clicks, Featured Creators, Stats card, About link | **P1/P2 gaps:**<br>• **Dismissible Live Event Popup** (from `/api/billboard` when `popupEnabled` is true)<br>• **Scheduled Custom Billboard** CTA & image support<br>• **Saved / Favorite Events destination** (heart toggle exists, no "Saved" tab/list to view favorites!)<br>• **Cinematic 35mm Film Strip / Artwork Viewer** (signature WebApp showcase)<br>• **Real-time empty state** when `events` / `highlights` count is `0` (currently prod DB has 0 events) |
| **3. Events** | `events.html` | Website Hosted / Luma toggle, Search, Filters sheet (Mode + all 7 categories!), Upcoming / Ongoing / My RSVPs / Past, Luma confirm modal, **Empty state + Reset filters** | **P1/P2 gaps:**<br>• **Organizer search** & clear filter indicator badges above list<br>• **Past Events Archive** view with pagination (`Load more`)<br>• **Closed / Cancelled / Full** event card states with clear reason badge<br>• **Active filter count badge** on the `Filters` button |
| **4. Event Detail & Pass** | `events.html`, `verify.html` | Guest gate, RSVP form, Waitlist state, Confirmed QR Pass, Cancel RSVP, Checked-In OTP verify, Completed 1–5 feedback, Schedule | **P0/P1 gaps:**<br>• **Custom registration questions UI** (`text`, `multiline`, `number`, `dropdown`, `radio`, `checkbox` from `events.customQuestions`)<br>• **Manual approval (`pending`)** state UI (separate from `waitlisted` — **no QR shown while pending!**)<br>• **Cancelled / Rejected / Full / Deadline-closed** states<br>• **Event Completion OTP edge states:** closed window, expired/rotating countdown, invalid OTP retry, already completed timestamp (`GET /api/events/verify-info`, `/api/events/verification-status`)<br>• **Optional Feedback Comments box** (`comments` textarea, max 2000 chars) + **separate custom feedback questions**<br>• **Missing phone prompt** inside RSVP form if user profile lacks phone |
| **5. Gallery** | `gallery.html`, `portfolios.html`, `community-clicks.html` | All / Portfolios / Community Clicks / Instagram tabs, Weekly Portfolios grid, Project detail page, Community Clicks lightbox (`Copy credit`, `Follow`, `View Post`), `Load more` buttons | **P1/P2 gaps:**<br>• **Pinch-to-zoom & swipe carousel** in full-screen photo lightbox<br>• **Related frames strip** inside click lightbox<br>• **Instagram Latest Post banner** + Reels video indicator badge (`VIDEO` vs `IMAGE` / `CAROUSEL_ALBUM`)<br>• **Separate external project link button** (`project_url`) inside Portfolio Project Detail<br>• **Empty state** when prod DB has `0` portfolios/highlights |
| **6. Members & Creators** | `creator-zone.html`, `team.html` | Creators / Members / About Team tabs, Mentor & Founders, Current Team, Former Leadership, Social links, **Empty state + Clear search**, Creator modal + Email Contact (`3–120` char subject) | **P1/P2 gaps:**<br>• **Verified Blue-Tick badge** next to verified creators<br>• **Sort dropdown (`Latest` / `A–Z`)** + **Pagination (`See more`)**<br>• **Full Creator Profile screen** showing their **portfolio grid, skills, allowed academic details, and all social links** (Instagram, LinkedIn, GitHub, Pinterest, Website)<br>• **Contact message textarea counter (`10–2000 chars`)** + sender auth gate notice<br>• **Team quotes, department & tenure portraits** in `About Team`<br>• **Club Documents section** (`GET /api/documents` — Official Notices, Certificates, Reports PDFs) |
| **7. User Profile & Settings** | `profile.html` | Guest gate, Identity card, Stats strip, My Event Passes, My Portfolio (`Add`/`Delete`), Events Attended, Edit Profile screen, Settings (System/Light/Dark, Security, Privacy incl. gender toggle, Notifications, Admin Console, Help & Legal, Log out) | **P0/P1 gaps:**<br>• **Add / Edit Portfolio Project Form Modal** (missing real fields!):<br>&nbsp;&nbsp;– `Title (140 chars)`, `Category` (`Photography`, `Cinematography`, `Documentary`, `Color Grading`, `Direction`, `Design`, `Other`), `External URL (optional)`, `Description (800 chars)`, **Required Cover Upload (JPG/PNG/WebP ≤ 1.5 MB)** + Preview + Delete confirmation dialog!<br>• **Remove Profile Photo** button (`DELETE /api/profile/avatar`)<br>• **Blue-Tick Verification Request** card (`Request` → `Pending` → `Verified` via `/api/profile/verification-status` & `/api/profile/request-verification`)<br>• **Social links missing in Edit Profile:** `LinkedIn`, `GitHub`, `Pinterest`, `Other link`<br>• **Role-based visibility:** Hide **Admin Console** row for non-admin members (`isAdmin || isOwner`)<br>• **In-app App Updates row** (`Check for App Updates` + current version label `v1.0.1`)<br>• **Unsaved changes discard prompt** on Back in Edit Profile<br>• **Device permissions row** (Notification / Camera Android Settings shortcut) + **Clear image cache** option<br>• **Full Password Strength Checklist** inside Settings → Verification & Password |
| **8. Notifications** | *(App-specific)* | Back, `Mark read`, filter chips (`All`, `Events`, `Club`, `Account`), pulsing unread dots, `View Pass` pill, guest gate | **P2 gaps:**<br>• **Empty inbox state** (`You're all caught up!`)<br>• **Unavailable / deleted event fallback** when tapping old pass alert<br>• **Per-category push toggle mapping** (RSVP decisions, Waitlist promotion, Reminders, Club updates) |
| **9. Admin Console** | `admin.html`, `checkin.html` | Active role badge, Role Preview chips, KPI cards, Check-In Desk, Event dropdown, Pass Detected preview, Completion OTP, 5 Management module cards | **P0/P1/P2 gaps (biggest surface area):**<br>• **Live Camera QR Scanner overlay** (start/stop camera, torch toggle, duplicate/wrong-event/invalid scan feedback banners!)<br>• **Searchable Attendee List** inside Check-In Desk (`GET /api/checkin/attendees`) with quick manual Check-In buttons<br>• **Completion OTP Rotation Controls** (`5s` / `10s` toggle, live countdown ring, window open/close toggle via `/api/events/:id/completion/state`)<br>• **Production warning on Role Switcher:** Keep Demo Preview strictly hidden in production — live permissions come from signed-in account<br>• **Full Sub-Views needed for the 5 Management Modules:**<br>&nbsp;&nbsp;1. **Events & Registrations:** Create/Edit/Delete Event, Luma import, Poster upload, Custom Questions builder, Staff assignment, RSVP approvals/reject/promote/bulk actions, CSV export, Feedback analytics<br>&nbsp;&nbsp;2. **Billboard & Gallery:** Billboard scheduler, custom banner CRUD, live popup toggle, Highlight upload/credit/delete, Instagram refresh<br>&nbsp;&nbsp;3. **Documents & Inquiries:** Notice/Certificate/Report PDF upload (≤ 5 MB), draft/publish/archive, Coverage/Audition inbox, **Blue-Tick Verification Approve/Reject UI** (`/api/admin/verifications/:id/decision`)<br>&nbsp;&nbsp;4. **Members & Leadership:** Internal member directory search, CSV export, Team/Founders/Former Presidents CRUD<br>&nbsp;&nbsp;5. **Roles, Permissions & Activity:** Role assignment (protected Owner rules), Activity History log viewer, Developer/Owner diagnostics (hidden from Core/Executive) |

---

## 3. Priority Fix Checklist for Your Stitch / Frontend Pass

### P0 — Fix First (Security, Core Flows & Broken Expectations)
1. **Rename `accent-lime` token** in `DESIGN.md` & `tailwind.config.js` → `accent-mono` (since it's now `#18181B`, not lime) and update stale `docs/PROJECT_SUMMARY.md`.
2. **Add full Add/Edit Portfolio Project form** in `Profile.html` (Title 140, Category dropdown, URL, Description 800, Cover upload JPG/PNG/WebP ≤ 1.5 MB, delete confirmation modal).
3. **Add `Pending Approval` (no QR!) & `Cancelled / Rejected / Full / Closed` states** to `EventDetail.html`, plus **custom RSVP questions** and **feedback comments box**.
4. **Add Blue-Tick Verification request UI** (`Request` / `Pending` / `Verified`) + **Remove Photo** option + missing social links (`LinkedIn`, `GitHub`, `Pinterest`) in `Profile.html`.
5. **Mark Admin Console Role Switcher as dev/preview-only** and design **non-admin hidden state** + **volunteer-only Check-In Desk entry**.

### P1 — High-Value Member Parity with WebApp
6. **Complete 4-branch Affiliation Onboarding + DOB/Gender + Country Dial Code + Password Strength Checklist** inside `LaunchLogin.html`.
7. **Add Camera QR Scanner active view, searchable attendee list, and 5s/10s OTP countdown controls** inside `Admin.html` (`Check-In Desk`).
8. **Add dedicated Creator Full Profile screen** (verified tick, full portfolio grid, skills, social links) + **`Latest / A–Z` sort** + **Club Documents (`PDF`) section** inside `Creators.html`.
9. **Add `Check for App Updates` row** (version badge + download progress modal!) inside `Profile.html` → Settings.
10. **Add Empty States** across `Home.html` (no live events), `Highlights.html` (no portfolios/clicks), and `Notifications.html` (all caught up).

### P2 — Polish & Full Admin Sub-Views
11. **Home:** Dismissible Live Event Popup (`billboard`) + **Saved Events** list (so the Favorite heart button has a real destination!).
12. **Gallery:** Pinch-zoom swipe viewer, related frames, Video/Reel badge, external `project_url` button on Portfolio detail.
13. **Legal Readers:** Full scrollable `Privacy Policy` and `Terms of Service` views (before and after login).
14. **Admin Modules:** Mobile-friendly list/form sub-screens for **Events CRUD**, **RSVP bulk/promote**, **Billboard**, **Verification Decisions**, and **Activity Logs**.
15. **Accessibility & Edge Cases:** Test `320px`, `360px`, `390px`, `412px` widths, keyboard open on auth forms, large system font scaling, offline/retry banners, and unsaved-changes discard dialogs.

---

## 4. Flutter App Sync Note

Your **Flutter app** (`flutter_app/`) already has ALL High Priority backend logic wired (live `@username` check, `classify-email`, real Google OAuth, avatar upload, Add Portfolio sheet with cover upload, blue-tick request, Creator full profile, Club Documents, Camera QR scanner, assigned Check-In events, and Admin role-gating).

**Once you finalize this monochrome Stitch UI (or confirm if you want the new `#18181B` / `#FFFFFF` monochrome + `Plus Jakarta Sans` + `Inter` + `JetBrains Mono` + floating glassmorphic bottom nav applied to Flutter right now!)**, I can update `flutter_app/` to match 1:1 and publish **`v1.0.2`** via GitHub Actions so it installs straight through the app!
