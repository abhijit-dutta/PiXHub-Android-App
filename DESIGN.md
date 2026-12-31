---
name: "PiXHub Editorial Studio"
description: "A crisp, photography-first mobile design system for the PiXHub club companion app, pairing obsidian black and pure studio white monochrome accents with airy tonal surfaces."
---

## Overview

PiXHub is the mobile companion for the PiXelance photography and creators club. The design system balances editorial gallery restraint with fluid motion: clean, airy light-mode canvases let photography and creator portfolios breathe, while high-contrast obsidian black and pure studio white monochrome pills, glassmorphic navigation docks, and tactile micro-animations anchor primary actions.

The target audience includes student and independent photographers, visual creators, and club executives managing events, galleries, and member profiles on the go.

## Colors

The palette pairs deep obsidian black (`#18181B`) and pure studio white (`#FFFFFF`) with clean alabaster surfaces (`#FDF8F8`, `#F7F3F2`) so photography remains the dominant color source. Primary CTAs, featured badges, and active navigation pills use high-contrast monochrome black in light mode and crisp studio white in dark mode, while a studio blush tone (`#F5B8C8`) supports the launch and onboarding hero.

```yaml
colors:
  accent-mono: "#18181B"
  on-accent-mono: "#FFFFFF"
  hero-blush: "#F5B8C8"
  hero-scrim: "#2A1F24"
  success: "#15803D"
  on-success: "#FFFFFF"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  light:
    primary: "#18181B"
    on-primary: "#FFFFFF"
    primary-container: "#303033"
    on-primary-container: "#F4F0EF"
    secondary: "#5F5E5F"
    on-secondary: "#FFFFFF"
    secondary-container: "#E5E1E3"
    on-secondary-container: "#1C1B1C"
    tertiary: "#47464B"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#E4E1E7"
    on-tertiary-container: "#1B1B1F"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FDF8F8"
    on-background: "#1C1B1C"
    surface: "#FDF8F8"
    surface-dim: "#DDD9D9"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F7F3F2"
    surface-container: "#F1EDED"
    surface-container-high: "#EBE7E7"
    surface-container-highest: "#E5E2E1"
    on-surface: "#1C1B1C"
    surface-variant: "#E4E1E7"
    on-surface-variant: "#47464B"
    outline: "#77767B"
    outline-variant: "#C8C5CB"
    inverse-surface: "#18181B"
    inverse-on-surface: "#F4F0EF"
    inverse-primary: "#C8C5CA"
    shadow: "#000000"
    scrim: "#000000"
  dark:
    primary: "#FFFFFF"
    on-primary: "#18181B"
    primary-container: "#303033"
    on-primary-container: "#F4F0EF"
    secondary: "#C9C6C7"
    on-secondary: "#1C1B1D"
    secondary-container: "#474648"
    on-secondary-container: "#E5E1E3"
    tertiary: "#CBC6BD"
    on-tertiary: "#1D1B16"
    tertiary-container: "#33302A"
    on-tertiary-container: "#E8E2D9"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#141313"
    on-background: "#E5E2E1"
    surface: "#141313"
    surface-dim: "#141313"
    surface-bright: "#3A3939"
    surface-container-lowest: "#0E0E0E"
    surface-container-low: "#1C1B1C"
    surface-container: "#201F20"
    surface-container-high: "#2B2A2A"
    surface-container-highest: "#353435"
    on-surface: "#E5E2E1"
    surface-variant: "#47464B"
    on-surface-variant: "#C8C5CB"
    outline: "#919095"
    outline-variant: "#47464B"
    inverse-surface: "#E5E2E1"
    inverse-on-surface: "#1C1B1C"
    inverse-primary: "#5F5E61"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

PiXHub pairs **Plus Jakarta Sans** (`700`) for crisp, modern geometric headlines and greetings with **Inter** for ultra-clean body copy, metadata, and navigation labels. **JetBrains Mono** is used for event dates, registration codes, and camera EXIF metadata.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.8px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.6px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.6px
  headline-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.5px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.3px
  title-lg:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: -0.1px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontWeight: 400
    fontSize: 14px
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.1px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile screens use a fluid single-column layout (`390px` viewport baseline) with `20px` horizontal page margins and a `4px`/`8px` spacing scale. Bottom-docked floating navigation leaves `104px` of bottom clearance so scrollable feeds never collide with the dock.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 28px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy relies on tonal surface stepping (`surface` -> `surface-container-lowest` -> `surface-container-low`) and soft ambient shadows on floating elements (such as the bottom navigation pill and overlaid media action buttons). Avoid heavy borders; use subtle `outline-variant` hairlines only on secondary input fields and social sign-in buttons.

## Shapes

Generous, friendly pill and squircle radii define the interface. Action buttons, filter chips, and the floating bottom navigation dock use full pill rounding (`9999px`). Photo cards, event cards, and bottom sheets use large `24px`–`28px` corners.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 24px
  xl: 28px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp and tactile. Button presses and chip selections respond immediately (`100ms`), while bottom sheets and detail transitions glide in with a decelerating curve (`250ms`). Respect `prefers-reduced-motion` and animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 250ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

Copy is warm, concise, and creator-focused. Use sentence case for headings, buttons, and navigation labels. Action labels name the outcome ("Create new account", "RSVP for Event", "Explore Gallery"). Time-based greetings ("Good morning, Maya") adapt naturally to the member's local clock.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Avatar** → `@components/avatar.html` — `avatar-image`, `avatar-editable`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`

## Do's and Don'ts

- **Do** use `-mobile` typography tokens (`display-lg-mobile`, `headline-lg-mobile`) on mobile screens.
- **Do** keep photography unobstructed with clean scrims only where white text overlays media.
- **Don't** use generic Tailwind color or size utilities; always use named design tokens.
- **Don't** stack multiple competing primary CTAs in the same viewport.
