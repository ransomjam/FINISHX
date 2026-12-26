---
name: Obsidian Emerald Precision
colors:
  surface: '#021714'
  surface-dim: '#021714'
  surface-bright: '#283d3a'
  surface-container-lowest: '#00110f'
  surface-container-low: '#091f1c'
  surface-container: '#0d2320'
  surface-container-high: '#182e2a'
  surface-container-highest: '#233935'
  on-surface: '#cfe8e2'
  on-surface-variant: '#bccac1'
  inverse-surface: '#cfe8e2'
  inverse-on-surface: '#1f3431'
  outline: '#87948c'
  outline-variant: '#3d4943'
  surface-tint: '#6adbae'
  primary: '#96ffd2'
  on-primary: '#003827'
  primary-container: '#72e3b6'
  on-primary-container: '#006448'
  inverse-primary: '#006c4e'
  secondary: '#9dd1c3'
  on-secondary: '#00382e'
  secondary-container: '#1a4f44'
  on-secondary-container: '#8cbfb2'
  tertiary: '#cdf2eb'
  on-tertiary: '#123631'
  tertiary-container: '#b1d6cf'
  on-tertiary-container: '#3c5e58'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#87f8c9'
  primary-fixed-dim: '#6adbae'
  on-primary-fixed: '#002115'
  on-primary-fixed-variant: '#00513a'
  secondary-fixed: '#b8eddf'
  secondary-fixed-dim: '#9dd1c3'
  on-secondary-fixed: '#00201a'
  on-secondary-fixed-variant: '#1a4f44'
  tertiary-fixed: '#c5eae3'
  tertiary-fixed-dim: '#a9cec7'
  on-tertiary-fixed: '#00201c'
  on-tertiary-fixed-variant: '#2b4d47'
  background: '#021714'
  on-background: '#cfe8e2'
  surface-variant: '#233935'
typography:
  display:
    fontFamily: Manrope
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.03em
  headline-lg:
    fontFamily: Manrope
    fontSize: 30px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  title-lg:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Manrope
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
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
    lineHeight: 18px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 10px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.04em
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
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

This design system expresses a focused, cinematic, and high-discipline aesthetic tailored for high-stakes accountability and habit execution. The visual mood evokes deep quietude, unwavering focus, and kinetic vitality. It pairs an obsidian forest-green base with controlled, luminous teal and mint atmospheric lighting—drawing directly from ethereal ambient light ribbons on dark obsidian canvases.

The personality balances executive luxury with athletic precision:
- **Atmospheric & Immersive:** Surfaces emerge softly out of deep forest shades rather than harsh, flat blacks.
- **Cinematic Clarity:** Pure, bright white typography commands attention over glass-morphic containers, while high-energy mint accents trigger momentum and reward completion.
- **Controlled Restraint:** Clean geometric silhouettes, ultra-fine frosted borders, and intentional ambient glows eliminate decorative noise, prioritizing daily ritual and progress metrics.

## Colors

The color architecture is built exclusively around deep dark-mode values, anchored by obsidian forest greens and energized by Kinetic Mint accents.

### Palette Roles
- **Primary Accent (`#72E3B6` - Kinetic Mint):** High-energy interactive elements, primary CTAs, completion checkmarks, active tab indicators, and progress ring heads. Pairs exclusively with `#041613` text for contrast compliance.
- **Secondary (`#285B50` - Deep Spruce):** Secondary buttons, progress track fill, active state chips, and subtle focus halos.
- **Tertiary Surface (`#183B36` - Translucent Glass):** Background container for glass cards and modal sheets, layered at varying opacities (`rgba(24, 59, 54, 0.55)` to `rgba(24, 59, 54, 0.85)`).
- **Neutral Canvas (`#061C19` - Obsidian Forest):** The deep root canvas across all views, overlaid with directional ambient radial blurs (`#12483E` and `#72E3B6` at 8% opacity).
- **Text & Feedback Hierarchies:**
  - **Text Primary:** `#FFFFFF` (pure optical white for crisp headings and metrics).
  - **Text Secondary:** `#A8C1B8` (soft muted celadon for labels, subheadings, and secondary metadata).
  - **Border / Stroke Highlight:** `rgba(114, 227, 182, 0.18)` on card boundaries and input fields.
  - **Surface Deep / Inset:** `#153B35` (Forest Ink) for input wells, unchecked states, and disabled containers.

## Typography

The typographic hierarchy establishes swift scannability and structural elegance on mobile OLED screens.

- **Headings & Key Metrics (`Manrope`):** Delivers geometric confidence, open apertures, and crisp readability at tight line-heights. Display and headline levels feature slight negative letter spacing to give commitments, numbers, and streak counts a chiseled presence.
- **Body & Functional UI (`Inter`):** Neutral, utilitarian, and optimized for mobile interfaces. Inter handles body narrative, microcopy, data tables, and input values with maximum legibility.
- **Monetary/Streak Callouts:** Primary numbers (e.g., "Day 48", "94% Completed") inherit `display` or `headline-lg` styles in `#FFFFFF`, with trailing metrics in `#72E3B6`.

## Layout & Spacing

This design system is tailored for an edge-to-edge mobile app viewport (393 × 852pt standard canvas) with fluid responsiveness down to 360pt and up to 430pt.

- **Canvas Shell:** Fluid single-column mobile layout. Top content clears the system dynamic island / notch with an automatic safe area inset (`margin: 1.25rem` horizontal padding).
- **Rhythm & Grid:** A foundational 4pt/8pt spatial unit. Section cards snap to full screen width minus horizontal canvas margins (`353pt` content width on 393pt frames).
- **Bottom Navigation Dock:** Floating tab bar suspended `1rem` above the home indicator safe area, using a 68pt height frosted glass pill structure.
- **Card Internal Stacking:** Strict internal padding using `space-md` (16px) for compact items and `space-lg` (24px) for focal commitment hero modules.

## Elevation & Depth

Visual hierarchy is achieved through stacked glassmorphism, ambient emerald luminescence, and delicate light-stroke outlines rather than traditional heavy drop shadows.

- **Canvas Background:** `#061C19` base accented by dual background radial light flares—one centered top-right (`rgba(114, 227, 182, 0.08)`, 160px blur) and one deep mid-canvas (`rgba(40, 91, 80, 0.25)`, 220px blur) mimicking the ambient curvature of the visual reference.
- **Tonal Layers:**
  - **Level 0 (Canvas):** Pure `#061C19`.
  - **Level 1 (Card & Module Surfaces):** Frosted dark emerald glass: `background: rgba(24, 59, 54, 0.65)`, `backdrop-filter: blur(24px) saturate(140%)`. Top and side border: `1px solid rgba(168, 193, 184, 0.18)`.
  - **Level 2 (Active/Floating Sheets & Modals):** Elevated glass: `background: rgba(21, 59, 53, 0.85)`, `backdrop-filter: blur(32px)`. Subtle shadow: `0 16px 36px -8px rgba(0, 0, 0, 0.5)`. Inner glow: `inset 0 1px 0 0 rgba(114, 227, 182, 0.25)`.
- **Primary CTA Lighting:** Buttons styled in Kinetic Mint emit an ambient drop glow: `0 8px 24px -4px rgba(114, 227, 182, 0.35)`.

## Shapes

The design system employs a fluid, pill-infused curvature system providing an ergonomic handheld touch feel.

- **Pill Primitives (`rounded-full` / 9999px):** Standardized across all actionable triggers—primary buttons, segmented controls, status badges, and the floating navigation shell.
- **Interactive Container Cards (`20px - 24px` radius):** Matches the hardware curvature of modern edge-to-edge mobile devices. Modals and bottom sheets feature `28px` corner radii at the top edges.
- **Micro-Containers (`12px - 14px` radius):** Checkbox wells, list item icons, input fields, and metric widgets.

## Components

### Buttons
- **Primary Action (Kinetic Mint Pill):** Height `56px`, pill-shaped (`9999px`), background `#72E3B6`, label in `Manrope 16px SemiBold` colored `#041613`. Includes ambient outer glow `0 8px 24px -4px rgba(114, 227, 182, 0.35)`. Pressed state scales smoothly to `97%` opacity and `0.98` transform scale.
- **Secondary Action:** Height `52px`, pill-shaped, background `rgba(40, 91, 80, 0.4)`, border `1px solid rgba(168, 193, 184, 0.24)`, label `#FFFFFF`.
- **Ghost/Tertiary:** Height `48px`, borderless, label `#A8C1B8`, active hover text shifts to `#72E3B6`.

### Cards & Commitment Tiles
- Composed of translucent emerald glass (`rgba(24, 59, 54, 0.65)`), `20px` corner radius, `1px` subtle top-lit stroke (`rgba(114, 227, 182, 0.2)` fading to `rgba(255, 255, 255, 0.04)` on the bottom edge).
- Hero cards feature a subtle interior linear gradient overlay (`linear-gradient(135deg, rgba(114, 227, 182, 0.08) 0%, transparent 60%)`).

### Progress Rings & Accountability Indicators
- **Track:** Stroke width `6px`–`10px`, color `#153B35`.
- **Indicator:** Kinetic Mint `#72E3B6` stroke with rounded caps and a faint neon drop blur (`0 0 10px rgba(114, 227, 182, 0.5)`). Center metrics display crisp white values with label microcopy in `#A8C1B8`.

### Input Fields & Selectors
- Height `52px`, rounded `16px`, background `rgba(21, 59, 53, 0.6)`. Border `1px solid rgba(168, 193, 184, 0.16)`.
- Focused state transitions to border `1.5px solid #72E3B6` with an inner shadow `inset 0 0 8px rgba(114, 227, 182, 0.12)`.
- Input text `#FFFFFF`, placeholder `#A8C1B8` at 60% opacity.

### Checkboxes & Milestone Toggles
- `26px` circle or `10px` rounded square.
- **Unchecked:** Inset border `1.5px solid #285B50`, background `#0A231F`.
- **Checked:** Background `#72E3B6`, border none, icon is a bold checkmark in `#041613`. Includes a momentary radial pulse animation.

### Floating Bottom Navigation Bar
- Height `64px`, fully pill-shaped (`9999px`), margin `0 1.25rem 1.5rem 1.25rem`.
- Background `rgba(10, 32, 28, 0.82)` with `30px` backdrop blur and `1px` border `rgba(114, 227, 182, 0.2)`.
- Inactive icons in `#A8C1B8` (`22px` stroke); active item highlighted with `#72E3B6` icon resting above a `4px` glowing mint dot.