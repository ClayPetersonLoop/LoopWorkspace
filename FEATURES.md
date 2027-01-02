# Loop feature register

Yes means present in the prepared source, not tested or cleared for therapy.
All four tracks start with the same Loop and Learn selections. Their preferences may affect dosing.

| Feature | 1 Clay-Base-Dev | 2 Clay-Display | 3 Clay-Testing | 4 Clay-Mission |
|---|---|---|---|---|
| Stock diagnostic report and Critical Event Logs | Yes | Yes | Yes | Yes |
| Loop and Learn profiles, basal lock and negative insulin damper | Yes | Yes | Yes | Yes |
| Local feature JSON recorder | No | Yes | Yes | No |
| Confirmed DIA, pod placement and age display | No | Yes | Yes | No |
| Continuous zero-basal timer | No | Yes | Yes | No |
| Inline meal notice with no slide transition | No | Yes | Yes | No |
| Additional delivery error handling from PR 7 | No | No | Yes | No |
| Testing manager filter | No | No | Yes | No |
| Sliding Lyumjev and accelerated age lab (simulator gates apply) | No | No | Yes | No |
| Recovery carbohydrate calculator | No | No | No | No |
| Meal minimum or predicted-low bypass | No | No | No | No |

## Promotion ledger

No feature has passed promotion. Mission remains at baseline. Record a test revision, reproducible inputs, observed vs expected results, regression evidence and review before promoting one feature at a time. Keep test restrictions in Testing. Never merge the entire test branch into Mission. Branch merges do not install an app.

## Build

Use fresh, separate recursive checkouts. The inherited README describes an older branch. For Display and Testing run `bash Customizations/build-candidate.sh` to prepare and build for the iOS simulator, or add `prepare` to only prepare sources. Open LoopWorkspace.xcworkspace with the LoopWorkspace scheme. Do not run other patch scripts afterward. For Base and Mission use only `git apply --check Customizations/Loop.patch && git apply Customizations/Loop.patch` once. Keep signing credentials local. Do not install Testing over an existing therapy app. Test with isolated simulated devices only.

## Diagnostics

Settings → Support → Feature diagnostics. Turn on recording before reproducing. Return to dashboard for a new cycle. Keep the dashboard visible for timer updates. Export feature log saves local JSON through Files. Also save the built-in Critical Event Logs ZIP for history. No automatic upload. Files contain sensitive data.

Each row has UTC Unix seconds, a launch ID and branch label. Match basalRequest and commandResult by id. Compare cycle recommendations, schedule, pumpUpdate and cyclePumpStatus by time. Schedule is the configured schedule at observation time. Active does not measure delivery. A returned command does not confirm delivery. Unknown fields may be absent. UI messages are observations only. Recording is opt-in, persists across launches, and rotates at about 2 MiB. Clearing stops recording and removes local copies, excluding exported files.

Test with recording off and on using identical mock data. Verify no duplicate requests, unchanged recommendations and matching pump records. Check renewed zero temps, schedule changes, cancellation, positive resumption, stale data and relaunch. Test export and deletion. No runtime test has yet been certified.

## Display review • forecast timing and future meals

These controls are in Settings → Support → Feature diagnostics on the prepared Display checkout. They are local to the app, independent of therapy profiles.

| Control | Initial state | Scope |
|---|---|---|
| Last calculated DIA | On | Visibility only |
| Pod age | On | Hiding age preserves replacement reminders |
| Zero basal and suspension timer | On | Does not change delivery or fix the renewal timing issue |
| Time of forecast minimum | Off | Clock time of the lowest future sample in the first six hours of the last successful cycle, before the separate chart refresh |
| Meal notice beyond 30 minutes | Off | Informational text on the standard meal bolus screen. This cannot delay insulin |

When feature recording is enabled, cycle events may include forecast0to2h, forecast2to4h and forecast4to6h fields with MinMgdl and MinAtUnix suffixes. Intervals exclude the left boundary and include the right. Missing windows are omitted. Minima are observations and do not establish the reason for a dosing decision.

### Acceptance checks with isolated mock devices

- Prepare a clean checkout and build the unsigned simulator. Compare identical inputs against the previous Display revision. Recommendations, pump commands and glucose alerts must remain unchanged.
- Verify initial settings, persistence after relaunch and independent switches. Check stale pump data, uncertain delivery and pod reminders with optional lines hidden.
- Check meals dated 29, 30 and 31 minutes ahead. Only the last should show the optional notice. Leave the screen open past the boundary and check again after the next 15-second refresh. Verify the notice never replaces existing warnings.
- Compare exported minima with the original cycle forecast at 2, 4 and 6 hours. Check empty windows, ties, failed cycles, stale glucose and recording disabled. Confirm no new forecast records when recording is off.
- Keep the prior zero-basal renewal discrepancy open. Repeat with a single synthetic glucose source and verify the timer separately.
