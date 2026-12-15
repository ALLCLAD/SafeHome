---
name: Sérénité Connectée
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#444652'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#747683'
  outline-variant: '#c4c6d4'
  surface-tint: '#3c59b0'
  primary: '#002b82'
  on-primary: '#ffffff'
  primary-container: '#25449a'
  on-primary-container: '#a3b7ff'
  inverse-primary: '#b5c4ff'
  secondary: '#006591'
  on-secondary: '#ffffff'
  secondary-container: '#39b8fd'
  on-secondary-container: '#004666'
  tertiary: '#003c27'
  on-tertiary: '#ffffff'
  tertiary-container: '#005539'
  on-tertiary-container: '#3dd197'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dce1ff'
  primary-fixed-dim: '#b5c4ff'
  on-primary-fixed: '#00164d'
  on-primary-fixed-variant: '#214096'
  secondary-fixed: '#c9e6ff'
  secondary-fixed-dim: '#89ceff'
  on-secondary-fixed: '#001e2f'
  on-secondary-fixed-variant: '#004c6e'
  tertiary-fixed: '#6ffbbe'
  tertiary-fixed-dim: '#4edea3'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
typography:
  headline-xl:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 38px
  headline-xl-mobile:
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 32px
  headline-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  headline-md:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
  numerical-display:
    fontFamily: Inter
    fontSize: 36px
    fontWeight: '600'
    lineHeight: 40px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.25rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes a high-precision, trustworthy, and calm interface tailored for next-generation smart home surveillance and automation. Designed primarily for mobile-first surfaces (iOS and Android flutter-grade experiences), the environment radiates reliability, technological precision, and effortless domestic peace of mind.

The design philosophy combines **Modern Tactility** with **Clean Minimalism**:
- **Reassuring Solidity:** Deep architectural blues anchor the sensory feeling of fortified domestic safety, avoiding clinical sterility in favor of a polished, inviting finish.
- **Micro-Tactile Controls:** Hardware-inspired toggles, radial thermostat rings, and physical sliders translate real-world home appliances into low-latency digital equivalents.
- **Instant Semantic Readability:** Visual signals (e.g., *Sécurisé*, *En alerte*, *Détection active*) use distinct color cues so users can parse home security status in milliseconds.
- **Editorial French Localization:** Built specifically to accommodate longer French text strings without visual cramping, prioritizing generous touch targets and balanced proportions.

## Colors

The palette balances institutional defense-grade blues with clean domestic utility colors.

### Core Palette
- **Primary (`#25449A` - Royal Cobalt Blue):** The foundational anchor for navigation headers, primary trigger buttons, and authenticated states.
- **Secondary (`#0EA5E9` - Sky Blue):** Interactive accents, active slider thumbs, active control states, and highlighted automation nodes.
- **Tertiary (`#10B981` - Mint Emerald):** Status indicators denoting safe, armed, locked, and fully functional operational conditions (*Système armé*, *Porte verrouillée*).
- **Neutral Dark (`#0F172A` - Slate Black):** High-contrast display typography, numerical sensor values, and primary icons.

### Supporting Semantics & Surfaces
- **Canvas (`#F8FAFC` - Light Slate Fog):** Soft, anti-glare mobile canvas.
- **Card Surface (`#FFFFFF` - Pure White):** Elevated layers creating stark contrast against `#F8FAFC`.
- **Text Muted (`#64748B` - Slate Grey):** Secondary labels, device count subtitles, and timestamps.
- **Border / Divider (`#E2E8F0` - Subtle Cloud):** Hairline separators and inactive outlines.
- **Warning (`#F59E0B` - Warm Amber):** Low-battery warnings, perimeter bypass notifications, or open windows.
- **Alert / Danger (`#EF4444` - Coral Red):** Intrusions, active alarms, smoke detection alerts, and emergency contact triggers.

## Typography

Typography uses **Inter** throughout, calibrated for high-density smartphone screens and varied ambient lighting conditions.

- **Sensor and Temperature Readouts (`numerical-display`):** Tabular numbers ensure real-time temperature fluctuations, camera timestamps, and power consumption numbers do not jump horizontally during live refresh.
- **French Morphological Considerations:** Labels feature tight letter tracking (`-0.01em`) on larger headings and neutral tracking on body copy to accommodate frequent compound words (*Verrouillage centralisé*, *Détecteur de mouvement*).
- **Visual Hierarchy:** Employs a crisp distinction between `#0F172A` (values, device names, and critical states) and `#64748B` (units, room tags, timestamps).

## Layout & Spacing

The layout is built for hand-held, thumb-driven mobile ergonomics with strict defensive spacing.

- **Primary Canvas Shell:** `1.25rem` (20px) outer padding on phone viewports ensures elements remain comfortably within the hardware safe area.
- **Grid Structure:** A 4-column layout on mobile devices transitioning to an 8-column layout on foldable devices and small tablets. Quick-access smart tiles (Cameras, Locks, Climate) sit on a 2-column symmetric layout with a `1rem` (16px) gutter.
- **Touch Targets:** Interactive zones conform to a minimum size of 48×48px. Compact elements like status chips and small icon toggles feature invisible extended hitboxes to eliminate misclicks during transit or stress.

## Elevation & Depth

Visual hierarchy relies on clean white cards floating over a soft cool canvas (`#F8FAFC`), utilizing subtle, low-contrast shadows rather than heavy drop shadows.

- **Level 0 (Flat Ground):** Canvas background `#F8FAFC`.
- **Level 1 (Card & Module Resting State):** Solid `#FFFFFF` surfaces with `0px 4px 12px rgba(15, 23, 42, 0.05)` and an optional hairline border (`1px solid #F1F5F9`).
- **Level 2 (Active Focus & Dragged Tiles):** `0px 8px 24px rgba(15, 23, 42, 0.08)`, applied to held quick-action tiles and expanded device drawers.
- **Level 3 (Overlays & Bottom Sheets):** `0px -4px 32px rgba(15, 23, 42, 0.12)` paired with a soft scrim backdrop of `rgba(15, 23, 42, 0.40)`.
- **Inner Depth (Well / Inset):** Subtle indented switch channels and slider tracks use `#F1F5F9` background fills with an inset touch: `inset 0px 1px 2px rgba(15, 23, 42, 0.06)`.

## Shapes

The geometric architecture pairs softened rectangular containers with pill-form touch triggers.

- **Container Cards:** Standard cards use an outer radius of `1rem` (16px), scaling to `1.25rem` (20px) for hero security status dashboards.
- **Pills & Toggles:** Pill form (`9999px`) is reserved for state chips, arming toggles, quick-action room chips, and the floating navigation indicator.
- **Inner Elements:** Internal camera preview windows, graph zones, and input fields use `0.75rem` (12px) to nest harmoniously inside parent cards.

## Components

### Buttons
- **Primary Action (e.g., "Activer l'alarme", "Sauvegarder"):** Filled Royal Cobalt (`#25449A`), text pure white, rounded to `0.75rem` or full pill, height 52px. Active feedback triggers a slight scale reduction (0.98).
- **Secondary / Ghost (e.g., "Différer", "Paramètres"):** Crisp `#FFFFFF` card face with `1px solid #E2E8F0`, text `#0F172A`.
- **Destructive Action (e.g., "Désarmer immédiatement", "Urgence SOS"):** `#EF4444` background or `#FEE2E2` tint with bold `#DC2626` text.

### Tactile Toggles & Switches
- Base track dimension: 52px width × 30px height, corner radius 15px.
- **Inactive:** Track `#E2E8F0` with a smooth white circular thumb (`#FFFFFF`) casting a light 2px elevation shadow.
- **Active:** Track transitions to `#0EA5E9` (Sky Blue) or `#25449A` (Royal Cobalt).

### Status Badges & Pills
- Compact indicator badges combining an 8px circular status ping with uppercase label-sm typography.
  - *Sécurisé:* `#ECFDF5` background, `#065F46` label, `#10B981` dot.
  - *En Attente / Attention:* `#FFFBEB` background, `#92400E` label, `#F59E0B` dot.
  - *Alerte Détectée:* `#FEF2F2` background, `#991B1B` label, `#EF4444` dot.

### Cards & Security Dashboard Tiles
- Base background `#FFFFFF`, corner radius 16px to 20px, elevation Level 1.
- Layout: Icon top-left inside a 40×40px tinted rounded square (e.g., `#EFF6FF` for blue icon), state toggle or badge top-right, title and subtitle stacked cleanly bottom-left.

### Dial & Slider Controls
- **Thermostat Radial Dial:** 220px circular arc with segmented ticks in `#E2E8F0`. Active arc fill in gradient `#0EA5E9` to `#25449A`. Center displays `numerical-display` temperature reading accompanied by mode indicator (*Chauffage actif*).
- **Horizontal Linear Slider (Dimmers & Blinds):** 12px tall pill track with `#0EA5E9` progression and a 28px circular white thumb with a floating shadow.

### Bottom Sheet Modals
- Top corners rounded to 24px (`rounded-t-[24px]`), background `#FFFFFF`. Features a centered drag handle (36×4px, `#CBD5E1`) placed 12px from the top edge.

### Floating Mobile Navigation Bar
- Elevated glassmorphic or solid `#FFFFFF` bar with rounded corners (28px pill or rounded-top dock). Active tab indicated via a filled circular tint (`#EFF6FF`) with Royal Cobalt icon and micro-dot beneath.