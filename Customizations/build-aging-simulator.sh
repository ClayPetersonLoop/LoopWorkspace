#!/bin/bash
# Fresh clone only. Never boots, installs or launches an app.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "$(uname -s)" == Darwin ]] || { echo "Requires a Mac with Xcode."; exit 1; }
[[ -d LoopWorkspace.xcworkspace ]] || exit 1
git rev-parse HEAD
df -h .
xcodebuild -version
if [[ -n "$(git status --porcelain --ignore-submodules=none --untracked-files=all)" ]]; then
  echo "Use a fresh recursive clone. This checkout has local changes."
  exit 1
fi
if git submodule status --recursive | grep -E '^[-+U]' >/dev/null; then
  echo "Missing or mismatched submodule. Check the recursive clone."
  exit 1
fi
for name in Loop ModelPreview LyumjevAgeLab; do
  file="Customizations/$name.patch"
  git apply --check "$file"
  git apply "$file"
  git apply --reverse --check "$file"
done
xcrun swiftc -frontend -parse -target arm64-apple-ios17.0-simulator Loop/Loop/Managers/LoopDataManager.swift Loop/Loop/Views/SettingsView.swift
results="$(mktemp -d "$HOME/Loop-Aging-Results.XXXXXX")"
echo "Build output in $results"
xcodebuild -workspace LoopWorkspace.xcworkspace -scheme LoopWorkspace -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath "$results/DerivedData" \
  -onlyUsePackageVersionsFromResolvedFile -scmProvider system \
  -resultBundlePath "$results/Build.xcresult" CODE_SIGNING_ALLOWED=NO build 2>&1 | tee "$results/build.log"
echo "Build completed. Open LoopWorkspace.xcworkspace and select an isolated iOS Simulator for manual testing."
