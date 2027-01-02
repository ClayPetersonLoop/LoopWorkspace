#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
prepare_windows() {
    if [[ "$lane" == Testing ]]; then
        /usr/bin/python3 Customizations/CarbWindowing/prepare.py
    fi
}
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
fi
git apply --reverse --check "$overlay"
case "${1:-build}" in
  prepare) prepare_windows; echo "Prepared $lane. Open LoopWorkspace.xcworkspace." ;;
  build)
    prepare_windows
    xcodebuild -workspace LoopWorkspace.xcworkspace -scheme LoopWorkspace -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath "$PWD/.derived-$lane" -onlyUsePackageVersionsFromResolvedFile CODE_SIGNING_ALLOWED=NO build ;;
  *) exit 2 ;;
esac
