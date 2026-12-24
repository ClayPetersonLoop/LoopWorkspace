# Isolated UI candidate

The reproducible source commit is `a7af134bcd2e0baac45f8b3fba0732a1b6b4e046` on `integration/burner-dec24`. Later status and handoff commits change documentation only. Use `git rev-parse HEAD` for the documentation tip. Base is `95b4613`. No deployment or real devices were used.

## Open the prepared copy

Open `/private/tmp/Loop-Burner-Candidate/LoopWorkspace.xcworkspace`. The customization script has already run there. Use **LoopWorkspace**, **Debug**, an isolated iOS simulator, and only the simulated pump and CGM. Use a new simulator without synced health data. If either simulated manager is missing, stop. No production accounts, remote commands or real peripherals.

The prepared directory is temporary. For a durable copy, run these commands from a directory with no existing Loop-Burner-Candidate folder.

```bash
git clone --branch integration/burner-dec24 --recurse-submodules https://github.com/ClayPetersonLoop/LoopWorkspace.git Loop-Burner-Candidate
cd Loop-Burner-Candidate
git rev-parse HEAD
git submodule status --recursive
bash Customizations/apply-review-baseline.sh
bash Customizations/check-age.sh
bash Customizations/check-dashboard.sh
bash Customizations/check-suspend.sh
open LoopWorkspace.xcworkspace
```

Apply exactly once on a clean recursive checkout before opening Xcode or editing overrides. Modified submodules and three empty customization markers are expected. Do not run the older aging build script afterwards. Package.resolved and submodule pins are unchanged. Check that the script reports 62 baseline matches and exits successfully. Those checksums precede the four integrated layers. A separate checkout reproduced all ten affected Swift files byte-for-byte.

## Signing and availability

No signing changes are required for the simulator. Before any later phone build, review the existing local LoopConfigOverride.xcconfig and its optional include two directories above the checkout. The prepared fresh copy does not inherit the review checkout’s private team settings automatically. Use your existing team, app groups and bundle settings locally after the patch step. Verify resolved signing across app and extensions. Do not commit overrides. Unsigned verification builds cannot be installed.

The committed configuration enables the simulated pump and CGM pickers on the phone. Dashboard status, history timer, profile features and bolus notices are compiled for the phone. Actual appearance and mock-manager behavior still need confirmation. A mock pump without matching Omni cannula-prime history cannot prove placement. The simulated clock, age controls and adjusted Lyumjev calculation are restricted to the simulator. The age lab link also needs Debug and both testing managers. No phone override was added.

## Regression inventory

| Area | Evidence | Remaining work |
|---|---|---|
| Negative Insulin Damper | Present, four synthetic host checks of the extracted algorithm block | Full prediction pipeline |
| Basal Lock | Present, five host checks of the threshold predicate | Full recommendation and scheduling pipeline |
| Manual therapy profiles and settings persistence | Present, static settings and restoration paths | Save, switch and relaunch |
| Weekday and weekend switches | Present, three host checks covering serialization, order and pause | In-app trigger, time zone and persistence |
| Meal bolus and notices | Present, intentionally changed | All UI and error cases below |
| Meal and delivery histories, retrospective correction | Baseline files retained, static verification only | Verify screens and outputs |
| Sliding model and age preview | Host clock and scenario script passed | Mock calculation and UI |
| Dashboard | Placement script passed | Confirmed model, missing history, appearance |
| Continuous timer | 11 host interval checks passed | Pump-state integration, restart and stale data |
| Local signing | Original override retained, include present | Verify team locally before signing |

No unexpected change to dosing constants, baseline patches, dependency pins or bundle identifiers was identified. No patient fixtures were used. Host checks are isolated Swift executions, not simulator tests. No screenshot evidence.

## Prioritized manual checks

1. On a fresh simulator select both testing managers and confirm no real services are connected. Test a routine mock meal and correction. Compare in-range, predicted low, threshold equality, stale and missing glucose. Verify limits, changed recommendations, cancellation, authentication, failed saves and uncertain delivery in both units. Check history before any further action after an error. Never assume an unconfirmed bolus failed. Verify no duplicate request or duplicate saved entry.
2. Confirm DIA is unavailable until a fresh successful cycle, then change the selected model. Test stale data, replacement and missing cannula records, light and dark appearance, large text and narrow screens.
3. Renew zero temps twice. At 18 minutes into the third uninterrupted half hour expect 1h 18m. Test explicit suspension, cancellation, positive resumption, unknown source, gaps and restart. History lookup is limited to seven days.
4. In simulator Settings → Model & dashboard review test both start options and the 0, 24, 60, 72 and 80 hour checkpoints. Compare isolated results and applied snapshots, reset and relaunch.
5. Test profile switching, weekday/weekend transitions, persistence, meal and basal history, retrospective correction, damper and basal lock against the baseline with identical synthetic inputs.

## Recovery

Keep this checkout for diagnostics. To return to the review baseline, make a separate recursive clone, check out 95b4613 in that new clone, initialize the recorded submodules and apply its review baseline once. Do not change an existing working copy or apply one patch series over another. Keep the original four PRs open for independent review.

## Build and test record

**BLOCKED — BUILD FAILURE** until a complete build succeeds. The initial combined Xcode build failed at the bolus notice modifier. The source commit above fixes the view structure. The following Xcode build was cancelled. Both sandboxed clean simulator and generic unsigned iOS builds stopped at workspace detection with exit 66. A simulator retry with normal Xcode service access reached package resolution. No device binary was verified.

The five selected Xcode tests were discovered but did not run. The recovered result reports a cancelled dependency graph, 0 executed, 0 passed, 0 failed, 0 skipped and 5 blocked. The three customization scripts passed on macOS. Schedule, damper and lock checks above used extracted production snippets in a local test harness. UI, delivery-failure presentation and full app persistence remain unverified.
