---
name: Calm Horizon POS
colors:
  surface: '#f6faff'
  surface-dim: '#d6dadf'
  surface-bright: '#f6faff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f0f4f9'
  surface-container: '#eaeef3'
  surface-container-high: '#e4e9ed'
  surface-container-highest: '#dfe3e8'
  on-surface: '#171c20'
  on-surface-variant: '#414750'
  inverse-surface: '#2c3135'
  inverse-on-surface: '#edf1f6'
  outline: '#727782'
  outline-variant: '#c1c7d2'
  surface-tint: '#1960a3'
  primary: '#015699'
  on-primary: '#ffffff'
  primary-container: '#2f6fb3'
  on-primary-container: '#e9f0ff'
  inverse-primary: '#a2c9ff'
  secondary: '#325f9e'
  on-secondary: '#ffffff'
  secondary-container: '#91baff'
  on-secondary-container: '#174987'
  tertiary: '#7b4900'
  on-tertiary: '#ffffff'
  tertiary-container: '#9d5e00'
  on-tertiary-container: '#ffecdd'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d3e4ff'
  primary-fixed-dim: '#a2c9ff'
  on-primary-fixed: '#001c38'
  on-primary-fixed-variant: '#004881'
  secondary-fixed: '#d6e3ff'
  secondary-fixed-dim: '#a8c8ff'
  on-secondary-fixed: '#001b3d'
  on-secondary-fixed-variant: '#134684'
  tertiary-fixed: '#ffdcbc'
  tertiary-fixed-dim: '#ffb86b'
  on-tertiary-fixed: '#2c1700'
  on-tertiary-fixed-variant: '#683d00'
  background: '#f6faff'
  on-background: '#171c20'
  surface-variant: '#dfe3e8'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  display-md:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-md:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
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
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 0.75rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
---

## Brand & Style

This design system is engineered specifically for modern Android point-of-sale (POS) interactions. It serves retail associates, café baristas, and small-business operators who spend hours processing high-volume transactions under fast-paced, high-pressure conditions.

The brand personality centers on calm precision, dependable ergonomics, and unhurried clarity. The visual language mitigates register fatigue by rejecting abrasive accents in favor of a soothing maritime palette and deliberate negative space. 

Rooted in Material 3 principles, the aesthetic balances functional utility with gentle tactile surfacing. It avoids overly flat or harsh brutalist metaphors; instead, it relies on soft elevation, structured card containment, and generous touch targets to foster effortless physical operation on Android handhelds and counter-docked terminals.

## Colors

The palette establishes an airy, calm environment optimized for outdoor sunlight legibility and long indoor shifts without visual strain:

- **Primary (`#2F6FB3`):** Primary action buttons, active navigation markers, key toggles, and total balance highlights.
- **Secondary / Heading Blue (`#1E4E8C`):** High-prominence semantic headers, modal titles, and dominant numeric checkout values.
- **Page Background (`#F3F7FC`):** A soft, cool ambient wash that differentiates structural card containers from the canvas.
- **Surface / Card (`#FFFFFF`):** High-clarity white surfaces used for order lines, transaction summaries, tender selectors, and bottom sheets.
- **Content Primary (`#1F2937`):** High-legibility neutral dark tone for body copy, item names, and critical transaction figures.
- **Content Secondary (`#6B7280`):** Subdued gray for metadata, SKU indicators, timestamps, and input placeholders.
- **Input Fill (`#F0F3F8`):** Low-contrast resting state for search queries, customer phone pads, and discount inputs.
- **Error / Danger (`#DC2626`):** Reserved strictly for payment declines, item voiding, refund confirmations, and validation alerts.

## Typography

The type system is built on **Inter**, chosen for its neutral grotesque proportions, open apertures, tall x-height, and robust clarity on lower-DPI mobile screens. 

### Usage Rules:
- **Headings & Total Figures:** Apply `display-lg` and `display-md` strictly for transaction amounts, order grand totals, and payment completion states using `#1E4E8C`.
- **Cart & Line Items:** Use `title-lg` or `headline-sm` for product titles in combination with `body-sm` for modifier notes or unit descriptions.
- **Form Controls & Keypads:** Numeric pin entry and keypad integers utilize `display-md` or `headline-lg` with `fontWeight: 600`.
- **Labels & Microcopy:** Badges, status chips, and button labels employ `label-lg` through `label-sm` with slight positive tracking for instantaneous recognition.

## Layout & Spacing

Designed for the standard target Android viewport of **360 × 800 dp**, layout construction prioritizes thumb-reach ergonomics, persistent bottom actions, and single-hand operability.

### Layout System:
- **Grid Structure:** 4-column fluid mobile grid anchored by a 16px (`1rem`) outer canvas margin and 12px (`0.75rem`) gutters.
- **Rhythm & Padding:** Spacing operates strictly on an 8px base rhythm with 4px sub-increments (`space-xs` = 4px, `space-sm` = 8px, `space-md` = 12px, `space-lg` = 16px, `space-xl` = 24px).
- **Cart & Checkout Zones:** The main viewport splits into a scrollable operational workspace (catalogs, scanned items, order summary) and a fixed bottom docking zone (tender buttons, grand total pill, charge trigger).
- **Touch Ergonomics:** All interactive buttons, stepper controls, and line items maintain a physical target dimension of at least 48 × 48 dp to avoid mis-taps during high-speed checkout.

## Elevation & Depth

Visual hierarchy uses a refined surface-elevation scheme that pairs tonal contrast with soft, ambient drop shadows rather than heavy borders or harsh directional light.

### Elevation Hierarchy:
- **Level 0 (Background Canvas):** Base layer rendered in `#F3F7FC`. Completely flat with zero elevation.
- **Level 1 (Cards, Product Tiles & Catalog Blocks):** Rendered in pure `#FFFFFF` resting against the background canvas. Elevated with a soft, diffused shadow: `box-shadow: 0px 2px 8px rgba(30, 78, 140, 0.06), 0px 1px 3px rgba(0, 0, 0, 0.04)`.
- **Level 2 (Persistent Bottom Bars & Keypads):** Fixed bottom billing bars and summary sheets sit above flowing content with: `box-shadow: 0px -4px 16px rgba(30, 78, 140, 0.08)`.
- **Level 3 (Modals, Overlays & Tender Drawers):** Bottom-sheet slide-ups and critical alert modals sit above a semi-transparent scrim (`rgba(31, 41, 55, 0.40)`) with: `box-shadow: 0px 8px 24px rgba(30, 78, 140, 0.12)`.

## Shapes

The design system enforces a friendly, consistent corner language to maintain visual softness across handheld hardware:

- **Cards & Surfaces:** Configured strictly with a **16px** corner radius (`rounded-lg`), producing soft visual boundaries that soften high-density information.
- **Inputs & Form Controls:** Constructed with a uniform **12px** corner radius to visually separate editable fields from containing cards.
- **Primary & Secondary Action Buttons:** Styled with a **16px** corner radius (`rounded-lg`) to echo card morphology and provide a comfortable tactile appearance.
- **Chips, Pills, & Badges:** Use fully pill-shaped contours (`rounded-full` / 9999px) to clearly differentiate inline status metadata from actionable cards or buttons.

## Components

### Buttons
- **Primary Action (Charge / Pay):** Minimum height 48px (default 52px for primary checkout triggers), 16px border-radius, `#2F6FB3` background, `#FFFFFF` text (`label-lg`), no border. Pressed state: `#1E4E8C`.
- **Secondary Action (Add Note / Discount):** Minimum height 48px, 16px border-radius, background transparent, 1.5px solid border in `#2F6FB3`, text `#2F6FB3`.
- **Destructive Button (Void / Cancel):** Minimum height 48px, 16px border-radius, `#DC2626` background, `#FFFFFF` text.

### Cards & Order Items
- **Structure:** 16px radius, `#FFFFFF` surface, ambient level 1 drop shadow, 16px internal padding.
- **Cart Line Items:** High-density horizontal rows containing quantity steppers, primary item title in `#1F2937`, modifiers in `#6B7280`, and monetary values aligned right in `#1E4E8C`. Sub-dividers between items use `#F0F3F8` at 1px thickness.

### Input Fields & Search
- **Structure:** 12px border radius, `#F0F3F8` solid fill, 48px minimum height, horizontal padding 16px.
- **States:** 
  - *Resting:* No border, placeholder text in `#6B7280`.
  - *Focused:* 1.5px outline in `#2F6FB3` with a pure `#FFFFFF` background.
  - *Error:* 1.5px outline in `#DC2626` with error helper text below in `#DC2626` (`body-sm`).

### Chips & Filters
- **Category Filter Chips:** 36px height, pill-shaped (9999px), 12px horizontal padding.
  - *Selected:* `#2F6FB3` fill with `#FFFFFF` text.
  - *Unselected:* `#FFFFFF` fill with 1px border `#E5E7EB` and `#1F2937` text.

### Checkboxes & Radio Buttons
- **Checkboxes:** 20 × 20 dp, 4px border radius. Unselected uses a 2px border in `#6B7280`. Selected displays a `#2F6FB3` fill with a white check glyph.
- **Radio Controls:** 20 × 20 dp circular container. Selected displays a `#2F6FB3` outer ring and a solid centered 10dp `#2F6FB3` dot.

### Specialized POS Components
- **Numeric Pin & Tender Pad:** Grid of 3 × 4 large tactile keys. Each key is an elevated `#FFFFFF` surface with 16px radius, minimum height 56px, centered `headline-md` typography in `#1E4E8C`.
- **Sticky Transaction Footer:** Docked permanently to the bottom 80px of the 360 × 800 dp screen. Contains the aggregated order count, real-time total in `display-md` (`#1E4E8C`), and the primary full-width "Charge" CTA button.