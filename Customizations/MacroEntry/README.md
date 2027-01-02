# Macro Entry & FPU • offline review

Source [LoopPowerPack/Loop 0.3.26](https://github.com/LoopPowerPack/Loop/tree/667f8b952e6fdf7fc93de9616069d960528ff4f6/Loop), BolusPro. Idea by Taylor Patterson, coded by Claude Code. Copyright © 2026 LoopKit Authors and Taylor Patterson. See Services/BolusPro/BolusPro_FPUCalculator.swift, Resources/BolusPro/BolusPro_FeatureFlags.swift, Models/BolusPro/BolusPro_Models.swift and Views/BolusPro (SettingsView, CarbEntrySection and ManualMacroFields).

## Reference behavior under review

Master off, onboarding incomplete, manual fields and FoodFinder detection on. CarbEntryViewModel applies detected macros and auto-selects at 1.5 FPU, with separate per-meal controls. Score = (9 × fat + 4 × protein) / 100, in units of 100 kcal. The calculator separately scales (0.9 × fat + 0.4 × protein) by 50% coverage and a slider initially at 100%, rounds to tenths, and skips results below 1 g. With the toggle on and positive macros, the secondary 🥩 entry starts 60 minutes later and absorbs over six hours. These are comparison fixtures only, without clinical validation or adoption as therapy settings.

BolusEntryViewModel saves the secondary with no replacement after saving the primary. A failure alert, analytics and DataLayerHook do not provide atomic edit/delete semantics. Omit those writes, HealthKit, alerts, onboarding, automatic detection and analytics. Derive components from a single identified meal instead. Positive macros always reserve the FPU path, including below threshold, suppressed tails and zero-carb simulations. No recursive windowing.

Food Finder #12 at ccb1af42011e36a7eaabae8d572eb0f4a541607d targets Clay-Development and copies only reviewed carbs. Carb Windowing #15 at d30c85ece7d958ef9c0885b5fefd406b924f1243 has a standalone Swift model that requires positive carbs. Keep both independent. Reconcile shared input ownership and route selection before integration.
