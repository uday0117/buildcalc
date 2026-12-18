# BuildCalc – Online UI/UX Design Research

## Research Scope & Methodology
This document records accessible UI/UX research across Material Design 3, official Flutter performance documentation, and industry-leading construction, floor-planning, and estimating applications (Autodesk Construction Cloud, magicplan, Planner 5D, and construction estimating dashboards).

> Note: Platforms requiring authentication (e.g., private Mobbin collections) were not inspected behind login walls; all findings below come from publicly accessible documentation and product UX analyses.

---

## 1. Material Design 3 (M3) Navigation & Surfaces
**Reference:** [Material Design 3 – Navigation Bar](https://m3.material.io/components/navigation-bar/overview)

### What We Learned
- **3 to 5 Top-Level Destinations:** M3 recommends 3–5 top-level destinations of equal importance in a compact bottom Navigation Bar.
- **Icon State Differentiation:** Use **outlined** icons for unselected destinations and **filled** icons with a pill-shaped active indicator for the selected destination.
- **Flat Surface Hierarchy:** Instead of heavy drop shadows, M3 separates surfaces via subtle tonal elevation and clean borders rather than wrapping every item in heavy cards.
- **Re-tapping Active Tab:** Tapping an already-active tab should scroll back to the top or reset the sub-view cleanly.

### How We Apply It to BuildCalc
- Replace the old 4-tab layout (`Home`, `History`, `Saved`, `Settings`—where 2 tabs were empty on first launch) with a **5-destination M3 NavigationBar**:
  1. **Home** – Focused command center (greeting, search, featured 2D/3D & Cost workspace, quick tools, recent activity/projects, daily engineering tip).
  2. **Tools** – Dedicated calculator & engineering tool discovery (search, category filter chips, favorites, recently used, all 12+ calculators + engineering tools).
  3. **Planner** – Direct gateway to 2D Floor Plan Studio, Templates (1–4 BHK), Saved Plans, 3D Viewer, and Elevation Studio.
  4. **Projects** – Active construction projects, budget utilization charts, expenses, site notes, and milestones.
  5. **More** – Clean hub for **History**, **Saved / Bookmarks**, **Engineering Knowledge & Formulas**, **Unit Converter**, **Material Prices**, and **Settings**.
- Use `IndexedStack` (or preserved tab state) so switching tabs never loses scroll position or user context.

---

## 2. Flutter Animation & Rendering Performance
**Reference:** [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices) & [Flutter Animations Tutorial](https://docs.flutter.dev/ui/animations/tutorial)

### What We Learned
- **Isolate Rebuilds:** Avoid calling `setState()` high in the tree during animations; use `AnimatedBuilder`, `FadeTransition`, `SlideTransition`, and `TweenAnimationBuilder` so only the animated leaf rebuilds.
- **Avoid Layout Passes in Animations:** Animate compositor-friendly properties (`Transform.translate`, `Transform.scale`, `Opacity`) rather than `width`/`height`/`padding` on heavy subtrees.
- **Minimize `saveLayer()`:** Avoid wrapping complex subtrees in dynamic `Opacity` or excessive `ClipRRect`/`ShaderMask` layers during scroll.
- **Respect Reduced Motion:** Honor `MediaQuery.of(context).disableAnimations` for accessibility.

### How We Apply It to BuildCalc
- Build a centralized `lib/theme/app_motion.dart` with consistent durations (`fast: 160ms`, `normal: 260ms`, `emphasis: 420ms`) and curves (`Curves.easeOutCubic`, `Curves.easeInOutCubic`).
- Use `TweenAnimationBuilder<double>` for **animated result counters** on calculator screens (e.g., bags of cement, bricks, total cost) without rebuilding the input form.
- Keep the **2D CAD Canvas** and **3D Viewer** completely free of decorative animations or ads so pan/zoom/orbit stays locked at 60/120fps.

---

## 3. Spatial & Field-First Patterns (magicplan, Planner 5D, Autodesk Construction Cloud)
**References:**
- [magicplan](https://www.magicplan.app/)
- [Planner 5D](https://planner5d.com/)
- [Autodesk Construction Cloud](https://construction.autodesk.com/)

### What We Learned
- **2D-to-3D Mode Switching:** Leading floor planners keep 2D orthographic drafting clean and fast, with a prominent, uncluttered toggle to preview in 3D or Elevation.
- **Contextual Toolbars over Permanent Sidebars:** Show editing controls (room dimensions, doors, windows, delete) contextually when an element is selected, giving maximum screen real estate to the canvas.
- **Template-Driven Onboarding:** Combat blank-canvas anxiety by surfacing ready-made 1–4 BHK templates immediately in the Planner hub.
- **Progressive Disclosure on Dashboards:** Field apps show only what the user needs next—search, primary workspace actions, active projects, and quick tools—rather than dumping 20 equal-weight cards on the home screen.
- **High-Contrast Outdoor Readability:** Light mode needs crisp contrast (`#0F172A` on `#FFFFFF` / `#F5F7FB`) for outdoor job-site use; dark mode (`#121820` canvas, `#1E2631` surface) reduces glare indoors/at dusk.

### How We Apply It to BuildCalc
- **Planner Hub Tab:** Gives users immediate access to "New Blank Plan", "1–4 BHK Ready Templates", and "Recent Saved Plans" before dropping into the full-screen 2D CAD workspace.
- **2D CAD Canvas Priority:** Top bar stays compact (Back, Plan Name, Undo/Redo, 3D/Elevation/BOQ quick jump, Save/Export); bottom bar houses clean tool modes without overlapping the drawing grid.
- **Calculator Ergonomics:** Group inputs logically, show an engineering/visual diagram or formula summary, validate inline, and highlight the primary calculated result in a dedicated hero result summary with animated numbers and 1-tap Save / Share / Export.

---

## 4. Construction Estimating Dashboards & Empty States
### What We Learned
- **Never Leave Empty States Bare:** Blank screens with a single grey icon look broken. Empty states (History, Saved, Projects) should explain *what* will appear there, *why* it helps, and offer a clear primary CTA ("Explore Calculators", "Create Project").
- **Compact Settings:** Utility apps should not waste 25% of the Settings screen on a giant gradient brand banner. Group settings into clean, scannable sections (Appearance, Preferences, App, Legal, Support) with a compact version footer.
- **Non-Intrusive AdMob Monetization:** Keep banners anchored cleanly above the navigation bar on discovery/home screens, hide them when the keyboard is open, and never place ads over calculator results, inside input forms, or inside 2D/3D canvases.
