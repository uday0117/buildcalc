# BuildCalc – UI Redesign Changelog

## New Files Created
- `DESIGN_RESEARCH.md` – Accessible UI/UX research across Material Design 3, Flutter Docs, magicplan, Planner 5D, and Autodesk Construction Cloud.
- `DESIGN_SYSTEM.md` – Color tokens, typography scale, 4dp spacing grid, anti-clutter rules, motion system, and 5-tab navigation architecture.
- `IMPLEMENTATION_PROGRESS.md` – Phase-by-phase tracking.
- `lib/theme/app_motion.dart` – Centralized motion durations, curves, and `disableAnimations` accessibility helper.
- `lib/widgets/buildcalc_logo.dart` – Custom `CustomPainter` geometric architectural BuildCalc emblem.
- `lib/screens/onboarding_screen.dart` – Dedicated full-screen 3-slide first-launch onboarding with Skip & Get Started.
- `lib/screens/home_dashboard_tab.dart` – Progressive-disclosure Home Dashboard (compact header, live search, Featured Workspace, 6 Quick Calculators, Continue Working, Discover More, Daily Tip).
- `lib/screens/tools_screen.dart` – Dedicated Tools & Calculators discovery screen with search, category chips, favorites, and recently used strip.
- `lib/screens/planner_hub_screen.dart` – Dedicated Planner tab for 2D CAD Editor, 1–4 BHK Templates, Saved Plans, 3D View, and Elevation Studio.
- `lib/screens/more_hub_screen.dart` – Organized hub for History, Saved, Unit Converter, Material Prices, Formula Library, Contractor Quotations, Daily Site Report, Vastu Checker, and Settings.

## Major Screen & Component Redesigns
- `lib/theme/app_theme.dart` – Updated dark canvas (`#121820`), dark surface (`#1A222D`), elevated dark surface (`#232D3B`), and semantic colors.
- `lib/widgets/animations.dart` – Added reduced-motion accessibility support to `StaggeredEntrance`.
- `lib/screens/splash_screen.dart` – Blueprint grid backdrop, `BuildCalcLogo`, smooth entrance, and conditional routing to `OnboardingScreen` or `HomeScreen`.
- `lib/screens/home_screen.dart` – Replaced 4-tab `BottomNavigationBar` with 5-tab Material 3 `NavigationBar` (`Home`, `Tools`, `Planner`, `Projects`, `More`) backed by `IndexedStack`.
- `lib/screens/history_screen.dart` – Added rich `EmptyStateView`, search, type filters, date grouping (`Today`, `Yesterday`, `This Week`, Month), share, and per-item deletion.
- `lib/screens/saved_screen.dart` – Added rich `EmptyStateView`, search, type filters, theme-aware detail bottom sheet, and share.
- `lib/screens/settings_screen.dart` – Removed oversized gradient banner; reorganized into compact Appearance, Preferences, App, and Legal & Support sections.
- `lib/screens/project_management_screen.dart` – Added `embeddedInTab` mode, `EmptyStateView`, and budget utilization progress bars.
- `lib/services/storage_service.dart` – Added `removeFromHistory(String id)`.
- `lib/widgets/calculator_header.dart` & `lib/widgets/result_card.dart` – Flattened M3 surface styling, prevented label overflow, and added `tabular-nums` animated primary result counter.
- `lib/screens/calculators/cement_calculator.dart` – Added inline field validation errors and haptic feedback.
- `lib/screens/plan/plan_editor_screen.dart` – Improved dark-mode contrast on floating CAD zoom/fit controls.
