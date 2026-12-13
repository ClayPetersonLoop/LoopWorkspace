# LoopWorkspace · clay-dev

## First checkout on a Mac

Use a new folder to keep other builds intact. Run the following block once in Terminal. It stops on any failed step. The recursive clone fetches the pinned repositories. The single local patch adds the three customizations together. No Build Select, patch downloader, or Xcode build hook is involved.

```bash
git clone --branch clay-dev --recurse-submodules https://github.com/culdeus/LoopWorkspace.git Loop-Clay &&
cd Loop-Clay &&
git apply --check Customizations/Loop.patch &&
git apply Customizations/Loop.patch &&
git apply --reverse --check Customizations/Loop.patch &&
open LoopWorkspace.xcworkspace
```

Choose the **LoopWorkspace** scheme and an **iPhone Simulator**. Use Product → Build, then Run. This is a development checkout. Patch compatibility has been checked against source files, but the Xcode build, migration and pump behavior need independent testing. Keep a working installation available. Do not use this checkout for live insulin delivery on the strength of a successful compile.

## Later builds

Reopen `LoopWorkspace.xcworkspace` directly. Do not reapply the patch. A recursive clone alone gives the unmodified baseline. Download ZIP omits the submodules. The personal Loop and LoopKit forks are pinned by commit, regardless of their default branches.

The modified submodule working trees and three untracked .loopcustomization markers are expected. Git status at the workspace root does not capture edits inside submodules. Save any personal edits in their respective repositories before updating. Use a fresh sibling checkout for a new baseline. Avoid submodule update --remote, reset and clean on a customized checkout.

Verify from the workspace root with `git apply --reverse --check Customizations/Loop.patch`. This only checks reversibility. For a clean comparison, clone the branch to another folder and omit the patch.

## Included features and checks

- The base app's carb list already requests yesterday and today. Verify both days and today's total.
- Profiles includes manual switching and recurring weekly starts. In the simulator use a simulated pump and two test profiles. Check the active name, scheduled transitions, manual changes and what happens when switching is unavailable. Check migration separately against test data. No schedules or therapy values are set by this branch.
- Basal Lock and Negative Insulin Damper are the upstream customization implementations. Verify preference visibility and persistence using simulated data. Both can affect delivery. Existing settings may carry over.
- This branch adds no custom meal minimum, recovery calculator, forecast weighting, pod-age adjustment, or alert suppression.

## Provenance

Workspace base [5c657132](https://github.com/LoopKit/LoopWorkspace/commit/5c657132992fda7670f0843f3a4b2b6428d49cf2). The patch concatenates the following [Loop and Learn customization](https://github.com/loopandlearn/customization/tree/817af0147828a5267028b95bf16c72f695fedb6a) files in order, without source edits.

1. `profiles/dev_profiles.patch`
2. `basal_lock/dev_basal_lock.patch`
3. `negative_insulin/dev_negative_insulin.patch`

SHA-256 of Customizations/Loop.patch is `290f6c95587e57a66ed79d890ba30092b37e9f39370c37c30e04647ca19a03ea`.

| Repository | Base commit |
| --- | --- |
| Loop | `ed1e894b38be3c0ad746e8b77b11f71005478cf5` |
| LoopKit | `48aeb98bfa0e31bac65fb9c9dca6d4109f2f5903` |
| LoopAlgorithm | `aa0be3e36a9d0095368c6112ef87482ad22e09d6` |
| LoopOnboarding | `591338b7ad355e8f5caf846ad909ad7339b78ad5` |
| NightscoutService | `00276930cecd849bc0683e8719804cc61d06f94d` |
| TidepoolService | `7885117189bc75f0a7cb4343d9bf2c155753ff26` |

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
