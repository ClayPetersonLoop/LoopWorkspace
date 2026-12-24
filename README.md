# LoopWorkspace · clay-dev

## Optional Lyumjev aging experiment for iOS Simulator

Use a fresh recursive clone on a Mac. Before applying any other patch, run `bash Customizations/build-aging-simulator.sh` from the workspace root. This applies the three patches in order, parses both changed files and builds for the generic iOS Simulator without installing or launching. For a repeat build use Xcode directly. Local edits from other checkouts are outside this clone.

Only launch on an isolated simulator with outbound connections blocked, synthetic history, Pump Simulator and CGM Simulator. Choose Lyumjev in the mock pump. Use Settings → Simulator → Lyumjev pod aging · simulation. The separate comparison graph remains independent.

The standard model is the default. Apply selects the curve used on subsequent eligible LoopDataManager model lookups. Reopen after a cycle and check the lookup count. Zero means there is no evidence the adjusted model ran. A positive count confirms a lookup only. It does not establish that every IOB display, cache, prediction, historical dose or recommendation used that curve. No cycle is forced. Restore or relaunch resets the selection.

The simulated age is manual and fixed for each trial. It applies to all explicitly tagged Lyumjev doses resolved by this path while the mock pump is set to Lyumjev. Other types, missing types and Fiasp keep their original behavior. There is no automatic pod clock or per-dose age history. For comparisons use identical synthetic inputs, including time, at 0, 24, 48 and 72 hours and compare with Off. Check for effects beyond the original forecast window.

At 72 h, Medium shifts the preset peak by 5 minutes and duration by 30 minutes. The offsets scale linearly from zero, with Light at 0.5× and Heavy at 1.5×. Delay stays fixed. These are experimental sensitivity scenarios without clinical validation. The code is excluded from physical-device builds. Do not use outputs for treatment.

## First checkout on a Mac

Use a new folder to keep other builds intact. Run the following block once in Terminal. It stops on any failed step. The recursive clone fetches the pinned repositories. The first patch adds the three customizations. The second adds the simulator preview. No Build Select, patch downloader, or Xcode build hook is involved.

```bash
git clone --branch clay-dev --recurse-submodules https://github.com/ClayPetersonLoop/LoopWorkspace.git Loop-Clay &&
cd Loop-Clay &&
git apply --check Customizations/Loop.patch &&
git apply Customizations/Loop.patch &&
git apply --reverse --check Customizations/Loop.patch &&
git apply --check Customizations/ModelPreview.patch &&
git apply Customizations/ModelPreview.patch &&
git apply --reverse --check Customizations/ModelPreview.patch &&
open LoopWorkspace.xcworkspace
```

Choose the **LoopWorkspace** scheme and an **iPhone Simulator**. Use Product → Build, then Run. This is a development checkout. Patch compatibility has been checked against source files, but the Xcode build, migration and pump behavior need independent testing. Keep a working installation available. Do not use this checkout for live insulin delivery on the strength of a successful compile.

## Later builds

Reopen `LoopWorkspace.xcworkspace` directly. Do not reapply the patch. A recursive clone alone gives the unmodified baseline. Download ZIP omits the submodules. The personal Loop and LoopKit forks are pinned by commit, regardless of their default branches.

The modified submodule working trees and three untracked .loopcustomization markers are expected. Git status at the workspace root does not capture edits inside submodules. Save any personal edits in their respective repositories before updating. Use a fresh sibling checkout for a new baseline. Avoid submodule update --remote, reset and clean on a customized checkout.

Verify from the workspace root with `git apply --reverse --check Customizations/Loop.patch`. This only checks reversibility. For a clean comparison, clone the branch to another folder and omit the patch.

## Simulator model preview

With both Pump Simulator and CGM Simulator configured, open Settings → Simulator → Insulin Model Comparison. The Sliding Model switch starts off. The blue curve uses the selected default. Turn it on to overlay the dashed orange preview. Change the manual age or starting delay, peak and duration. Changing presets replaces the starting values. At 60 h the illustrative adjustments are +5, +12 and +60 minutes respectively. Fractional adjustments are included. With the switch off the graph returns to the unchanged default. The time axis spans both curves including delay. Leaving the screen resets the preview. The preview never changes pairing, predictions, IOB or delivery.

If the original preview from f7c9417 is already applied, use only this upgrade once from the workspace root.

```bash
git pull --ff-only origin clay-dev &&
git apply --check Customizations/SlidingUpgrade.patch &&
git apply Customizations/SlidingUpgrade.patch &&
git apply --reverse --check Customizations/ModelPreview.patch
```

For an existing customized checkout at 1f6bc00, update the workspace and apply only the preview patch once from the workspace root.

```bash
git pull --ff-only origin clay-dev &&
git apply --check Customizations/ModelPreview.patch &&
git apply Customizations/ModelPreview.patch &&
git apply --reverse --check Customizations/ModelPreview.patch
```

## Included features and checks

- The base app's carb list already requests yesterday and today. Verify both days and today's total.
- Profiles includes manual switching and recurring weekly starts. In the simulator use a simulated pump and two test profiles. Check the active name, scheduled transitions, manual changes and what happens when switching is unavailable. Check migration separately against test data. No schedules or therapy values are set by this branch.
- Basal Lock and Negative Insulin Damper are the upstream customization implementations. Verify preference visibility and persistence using simulated data. Both can affect delivery. Existing settings may carry over.
- This branch adds no custom meal minimum, recovery calculator, forecast weighting, pod-age adjustment, or alert suppression.

## Provenance

Workspace base [b5bcc626](https://github.com/LoopKit/LoopWorkspace/commit/b5bcc6269ddf55b05da0c703ebaebc4a76e96b00). The patch rebases the following [Loop and Learn customization](https://github.com/loopandlearn/customization/tree/817af0147828a5267028b95bf16c72f695fedb6a) files onto this workspace, retaining both sets of LoopKit Xcode project references.

1. `profiles/dev_profiles.patch`
2. `basal_lock/dev_basal_lock.patch`
3. `negative_insulin/dev_negative_insulin.patch`

SHA-256 of Customizations/Loop.patch is `33f531117e0c3101560158a656c6185276cae125e92e018567eff2ff02a2a643`.

| Repository | Base commit |
| --- | --- |
| Loop | `85558f84e14ef7e7b8c95bf84a8ef405f179c474` |
| LoopKit | `13d19ee313c378dee5633267d0ca6d4114a111b0` |
| LoopAlgorithm | `aa0be3e36a9d0095368c6112ef87482ad22e09d6` |
| LoopOnboarding | `591338b7ad355e8f5caf846ad909ad7339b78ad5` |
| NightscoutService | `00276930cecd849bc0683e8719804cc61d06f94d` |
| TidepoolService | `68ba95fc298d717f973c3e69eadd84c504c6bd95` |

---

## Original upstream instructions

# LoopWorkspace

The Loop app can be built using GitHub in a browser on any computer or using a Mac with Xcode.

* Non-developers may prefer the GitHub method
* Developers or Loopers who want full build control may prefer the Mac/Xcode method

## GitHub Build Instructions

The GitHub Build Instructions are at this [link](fastlane/testflight.md) and further expanded in [LoopDocs: Browser Build](https://loopkit.github.io/loopdocs/gh-actions/gh-overview/).

## Mac/Xcode Build Instructions

The rest of this README contains information needed for Mac/Xcode build. Additonal instructions are found in [LoopDocs: Mac/Xcode Build](https://loopkit.github.io/loopdocs/build/overview/).

### Clone

This repository uses git submodules to pull in the various workspace dependencies.

To clone this repo:

```
git clone --branch=<branch> --recurse-submodules https://github.com/LoopKit/LoopWorkspace
```

Replace `<branch>` with the initial LoopWorkspace repository branch you wish to checkout.

### Open

Change to the cloned directory and open the workspace in Xcode:

```
cd LoopWorkspace
xed .
```

### Input your development team

You should be able to build to a simulator without changing anything. But if you wish to build to a real device, you'll need a developer account, and you'll need to tell Xcode about your team id, which you can find at https://developer.apple.com/.

Select the LoopConfigOverride file in Xcode's project navigator, uncomment the `LOOP_DEVELOPMENT_TEAM`, and replace the existing team id with your own id.

### Build

Select the "LoopWorkspace" scheme (not the "Loop" scheme) and Build, Run, or Test.
