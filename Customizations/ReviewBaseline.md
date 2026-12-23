# Review baseline at 42ba9c5

Use a fresh checkout for each reconstruction. From the repository root, run

```sh
git submodule update --init --recursive
bash Customizations/apply-review-baseline.sh
```

The script checks the pinned revisions, applies the four existing patches in the order used by build-aging-simulator.sh, then applies ReviewSource.patch and ReviewCatalogs.patch. It verifies 59 files across 11 submodules and three empty customization markers. Modified submodules and untracked markers are expected after application. Do not run the older build script on top of this sequence. SlidingUpgrade.patch is an alternate path and is excluded. A failure can leave earlier patches applied. Start again in a fresh clone.

## What this preserves

- Loop.patch supplies therapy profiles, preference editors, import and service integration, basal lock and optional negative insulin damping. These include existing algorithm changes. This snapshot does not validate their clinical behavior.
- ModelPreview, LyumjevAgeLab and PodDashboard supply the earlier experiment and dashboard layers. ReviewSource preserves the subsequent edits to SettingsView, StatusTableViewController and BolusEntryView.
- The dashboard shows fixed mock ages and examples, 60/72 hour reminders, and reported pump status. The Omni path reads activation time when available. The zero basal timer covers the current dose only. Low recovery is a mock layout without a calculator.
- The Lyumjev experiment uses a manually applied integer age, starts at 0 or 24 hours and caps at 72 hours. The adjusted lookup requires the iOS Simulator, both testing devices and Lyumjev. Relaunch clears it. On a physical phone the display is a preview.
- The meal bolus view omits the in-range notice and relabels the low warnings in its bottom action area. The captured edit does not change delivery checks.
- ReviewCatalogs preserves 19 Xcode string catalogs separately, including extraction and formatting changes. No personal override, signing values, build output or device data are required for checksum verification.

Use an isolated simulator for any follow-up tests. To roll back, use a separate fresh recursive checkout of 42ba9c5 without applying this sequence. Switching the parent commit alone does not remove applied submodule edits.
