#!/bin/bash
# Run only in a disposable, clean recursive checkout.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -n "$(git status --porcelain --ignore-submodules=none --untracked-files=all)" ]]; then
    echo "Use a fresh recursive checkout. Local changes detected." >&2
    exit 1
fi
modules=$(git submodule status --recursive)
if [[ -z "$modules" ]] || grep -Eq '^[-+U]' <<< "$modules"; then
    echo "Initialize all submodules at their recorded commits first." >&2
    exit 1
fi
for name in Loop ModelPreview LyumjevAgeLab PodDashboard ReviewSource ReviewCatalogs; do
    patch="Customizations/$name.patch"
    git apply --check "$patch"
    git apply "$patch"
done
shasum -a 256 -c Customizations/review-baseline.sha256
git apply --check "Customizations/AcceleratedAge.patch"
git apply "Customizations/AcceleratedAge.patch"
git apply --check "Customizations/ModelStatus.patch"
git apply "Customizations/ModelStatus.patch"
git apply --check "Customizations/ContinuousSuspend.patch"
git apply "Customizations/ContinuousSuspend.patch"
git apply --check "Customizations/BolusNotices.patch"
git apply "Customizations/BolusNotices.patch"
if [[ "$(cat Customizations/lane.txt)" == Testing ]]; then
    git apply --check Customizations/MealTiming/Simulator.patch
    git apply Customizations/MealTiming/Simulator.patch
    git apply --reverse --check Customizations/MealTiming/Simulator.patch
fi
