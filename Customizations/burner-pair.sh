#!/bin/bash
# Prepare two isolated, unsigned Debug builds. No signing, installation or distribution.
set -euo pipefail
mkdir -p "$HOME/Developer/Loop"
root=$(mktemp -d "$HOME/Developer/Loop/BurnerPair-XXXXXXXX")
echo "New disposable checkouts: $root"
repo=https://github.com/ClayPetersonLoop/LoopWorkspace.git
prepare() (
    set -euo pipefail
    branch=$1
    pin=$2
    name=$3
    git clone --single-branch --branch "$branch" --recurse-submodules "$repo" "$root/$name"
    cd "$root/$name"
    [[ "$(git rev-parse HEAD)" == "$pin" ]] || { echo "Branch moved. Review the new revision before building."; exit 1; }
    bash Customizations/build-candidate.sh prepare
    python3 - "$name" <<'PY'
import sys
from pathlib import Path
name = sys.argv[1]
assert name in ("ClayDev", "ClayAll")
dev = name == "ClayDev"
folder = Path("Loop/Loop")
def edit(file, old, new):
    p = folder / file
    src = p.read_text()
    if src.count(old) != 1:
        raise SystemExit("Unexpected source in " + file)
    p.write_text(src.replace(old, new))
manager = "Managers/DeviceDataManager.swift"
if dev:
    # Reuse the Testing discovery and restoration filters only, without its treatment changes.
    for kind, var in (("Pump", "pumpManagers"), ("CGM", "availableCGMManagers")):
        lookup = kind.lower() + "ManagerTypeByIdentifier"
        edit(manager, "        return " + var + "\n",
             "        return " + var + ".filter { " + lookup + "($0.identifier) != nil }\n")
        expression = f"pluginManager.get{kind}ManagerTypeByIdentifier(identifier) ?? static{kind}ManagersByIdentifier[identifier]"
        if kind == "CGM":
            expression += " as? CGMManagerUI.Type"
        edit(manager, "        return " + expression + "\n",
             "        let manager = " + expression + "\n" +
             f"        guard let manager, manager is Testing{kind}Manager.Type else {{ return nil }}\n        return manager\n")
    edit(manager, "let cgmManager = pumpManager as? CGMManager else {",
         "let cgmManager = pumpManager as? CGMManager, cgmManager is TestingCGMManager else {")
src = (folder / manager).read_text()
for token in ("manager is TestingPumpManager.Type", "manager is TestingCGMManager.Type",
              "cgmManager is TestingCGMManager else", "return pumpManagers.filter", "return availableCGMManagers.filter"):
    if token not in src:
        raise SystemExit("Missing mock restriction: " + token)
lane = "Clay-Development" if dev else "Clay-All-Features"
old = "Clay-Display" if dev else "Clay-Testing"
edit("Views/SettingsView.swift", f'static let lane = "{old}"', f'static let lane = "{lane} burner"')
status = "View Controllers/StatusTableViewController.swift"
if not dev:
    edit(status, '        lines.insert("TEST ONLY · simulated devices", at: 0)\n', '')
edit(status, "        guard !lines.isEmpty else {",
     f'        lines.insert("TEST ONLY · {name} · simulated devices", at: 0)\n        guard !lines.isEmpty else {{')
# Set identity only inside this fresh checkout. Do not set team, certificates or provisioning.
with Path("LoopConfigOverride.xcconfig").open("a") as config:
    config.write(f"\n// Isolated burner copy only\nMAIN_APP_BUNDLE_IDENTIFIER = org.claypeterson.burner.{name.lower()}\nMAIN_APP_DISPLAY_NAME = {name}\nURL_SCHEME_NAME = {name}\n")
PY
)
prepare Clay-All-Features cd9fcc4770cfeb390ad4dfacfaa8babcd487c46c ClayAll
prepare Clay-Development 82980b17d4a1401b11dae575b1482cb0b0dcade8 ClayDev
echo "Prepared both sources. Keep Apple Health glucose, insulin and carbohydrate sharing disabled for both apps."
build() (
    set -euo pipefail
    cd "$root/$1"
    opts=(-workspace LoopWorkspace.xcworkspace -scheme LoopWorkspace -configuration Debug
          -destination 'generic/platform=iOS' -derivedDataPath "$root/$1-derived"
          -clonedSourcePackagesDirPath "$root/$1-packages"
          -disablePackageRepositoryCache -onlyUsePackageVersionsFromResolvedFile -scmProvider system
          CODE_SIGNING_ALLOWED=NO)
    xcodebuild -resolvePackageDependencies "${opts[@]}"
    xcodebuild "${opts[@]}" -skipPackageUpdates build
    app="$root/$1-derived/Build/Products/Debug-iphoneos/Loop.app"
    bid=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
    case "$bid" in
        "$2"|"$2.Loop") echo "$1 unsigned build verified: $bid";;
        *) echo "Unexpected app ID: $bid. Stop before signing."; exit 1;;
    esac
)
failed=0
for name in ClayAll ClayDev; do
    id=$(echo "$name" | tr '[:upper:]' '[:lower:]')
    set +e
    build "$name" "org.claypeterson.burner.$id"
    rc=$?
    set -e
    if ((rc != 0)); then echo "$name did not pass. Review Xcode output."; failed=1; fi
done
echo "Workspaces under $root. No device installation performed."
exit "$failed"
