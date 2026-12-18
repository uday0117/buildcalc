# BuildCalc – Design System (`DESIGN_SYSTEM.md`)

## 1. Visual Identity & Brand Palette
BuildCalc is a professional civil engineering and construction planning tool. Its palette balances authoritative engineering navy with high-visibility safety orange on clean, high-contrast neutral surfaces.

### Light Mode Tokens
| Token | Hex | Usage |
| :--- | :--- | :--- |
| `primary` | `#1E3A5F` | Deep Engineering Navy – headers, primary identity, key icons |
| `primaryLight` | `#2C5282` | Secondary navy accents & active states |
| `primarySoft` | `#EBF1F7` | Subtle navy tint for selected chips & icon badges |
| `accent` | `#FF8C00` | Construction Safety Orange – primary CTAs, active indicators |
| `accentSoft` | `#FFF4E5` | Subtle orange tint for highlights & callouts |
| `canvas` | `#F5F7FB` | Soft cool neutral scaffold background |
| `surface` | `#FFFFFF` | Elevated cards, sheets, input fields |
| `surfaceSecondary` | `#EEF2F7` | Grouped list backgrounds, subtle dividers |
| `border` | `#E2E8F0` | Crisp 1px hairlines (used sparingly) |
| `textPrimary` | `#0F172A` | High-contrast slate ink |
| `textSecondary` | `#475569` | Secondary labels & descriptions |
| `textMuted` | `#64748B` | Hints, timestamps, captions |
| `success` | `#15803D` | Verified / within-budget / compliant states |
| `warning` | `#B45309` | Caution / wastage / near-budget states |
| `error` | `#DC2626` | Validation errors / over-budget |

### Dark Mode Tokens
| Token | Hex | Usage |
| :--- | :--- | :--- |
| `canvas` | `#121820` | Deep slate-navy dark background |
| `surface` | `#1A222D` | Primary card & sheet surface |
| `surfaceSecondary` | `#232D3B` | Elevated controls, input fills |
| `border` | `#2E3A4B` | Subtle dark hairlines |
| `textPrimary` | `#F8FAFC` | Crisp off-white text |
| `textSecondary` | `#CBD5E1` | Secondary labels |
| `textMuted` | `#94A3B8` | Captions & hints |

---

## 2. Typography Scale
Clean geometric hierarchy with `tabular-nums` for all engineering quantities, measurements, and costs so numbers align cleanly and never jitter during counter animations.

- **Display / Hero Result:** `28–32sp`, `w800`, `-0.5` letterSpacing, `tabular-nums`
- **Page Title:** `22sp`, `w700`, `-0.3` letterSpacing
- **Section Header:** `16sp`, `w700`, `-0.2` letterSpacing
- **Card / Row Title:** `15sp`, `w600`
- **Body:** `14sp`, `w400`, `1.45` height
- **Caption / Unit:** `12sp`, `w500`

---

## 3. Spacing & Shape System
- **4dp Grid:** `xs = 4`, `sm = 8`, `md = 16`, `lg = 24`, `xl = 32`
- **Screen Horizontal Padding:** `16dp`
- **Radii (Restrained & Consistent):**
  - `radiusSm = 8dp` (badges, small chips)
  - `radiusMd = 12dp` (buttons, inputs, compact tiles)
  - `radiusLg = 16dp` (cards, sections)
  - `radiusXl = 24dp` (bottom sheets, hero containers)

### Anti-Clutter Rules
1. **No Card-in-Card Nesting:** Do not wrap every list item in bordered, shadowed cards. Use clean grouped sections with subtle `1px` dividers where appropriate.
2. **Progressive Disclosure:** Never show 15+ equal-weight tools on Home. Highlight 2 featured workspaces + 6 quick tools + recent items, and route full discovery to the **Tools** tab.
3. **Zero Horizontal Clipping:** Use `Expanded`, `Flexible`, `Wrap`, and `TextOverflow.ellipsis` on all localized labels (24 languages including German, Russian, Tamil, Telugu, and RTL Arabic/Urdu/Persian).

---

## 4. Motion System (`lib/theme/app_motion.dart`)
- **Durations:** `fast = 160ms`, `normal = 260ms`, `slow = 420ms`
- **Curves:** `easeOut = Curves.easeOutCubic`, `emphasis = Curves.easeInOutCubic`
- **Patterns:**
  - Branded Splash: Blueprint grid reveal + geometric BuildCalc emblem entrance (`~1.4s` total, fast startup).
  - Staggered Entrance: Subtle fade + `12px` vertical slide for primary dashboard sections.
  - Result Counters: Smooth `TweenAnimationBuilder<double>` number roll-up on calculation.
  - Haptics: `HapticFeedback.selectionClick()` on tab switches & chips; `HapticFeedback.lightImpact()` on calculate/save.
  - Accessibility: Automatically skips non-essential motion when `MediaQuery.of(context).disableAnimations` is true.

---

## 5. Navigation Architecture (5-Tab M3 NavigationBar)
1. **Home** (`Icons.home_outlined` / `Icons.home_rounded`)
2. **Tools** (`Icons.calculate_outlined` / `Icons.calculate_rounded`)
3. **Planner** (`Icons.architecture_outlined` / `Icons.architecture_rounded`)
4. **Projects** (`Icons.folder_outlined` / `Icons.folder_rounded`)
5. **More** (`Icons.grid_view_outlined` / `Icons.grid_view_rounded`) – houses **History**, **Saved**, **Unit Converter**, **Material Prices**, **Formula Library**, **Settings**.
