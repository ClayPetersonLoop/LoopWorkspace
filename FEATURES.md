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
