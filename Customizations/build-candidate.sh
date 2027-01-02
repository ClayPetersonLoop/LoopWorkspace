#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
lane=$(cat Customizations/lane.txt)
case "$lane" in
  Testing|Display) ;;
  *) exit 2 ;;
esac
overlay="Customizations/$lane.patch"
if ! git apply --reverse --check "$overlay" 2>/dev/null; then
    if [[ -n "$(git status --porcelain --ignore-submodules=none --untracked-files=all)" ]]; then
        echo "Use a new recursive checkout. No files changed." >&2
        exit 1
    fi
    modules=$(git submodule status --recursive)
    if [[ -z "$modules" ]] || grep -Eq '^[-+U]' <<< "$modules"; then echo 'Initialize pinned submodules first.' >&2; exit 1; fi
    if [[ "$lane" == Testing ]]; then
        bash Customizations/apply-review-baseline.sh
    else
        git apply --check Customizations/Loop.patch
        git apply Customizations/Loop.patch
    fi
    git apply --check "$overlay"
    git apply "$overlay"
    git apply --check Customizations/CompareProfiles.patch
    git apply Customizations/CompareProfiles.patch
fi
git apply --reverse --check "$overlay"
# Never silently build an older prepared checkout without the profile tools.
if ! git apply --reverse --check Customizations/CompareProfiles.patch; then
    echo "Profile tools missing or modified. Prepare a fresh recursive checkout." >&2
    exit 1
fi
case "${1:-build}" in
  prepare) echo "Prepared $lane. Open LoopWorkspace.xcworkspace." ;;
  build)
    xcodebuild -workspace LoopWorkspace.xcworkspace -scheme LoopWorkspace -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath "$PWD/.derived-$lane" -onlyUsePackageVersionsFromResolvedFile CODE_SIGNING_ALLOWED=NO build ;;
  *) exit 2 ;;
esac
