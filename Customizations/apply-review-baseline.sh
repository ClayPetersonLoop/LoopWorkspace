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
# PR 06 is display-only. Pin the reviewed dashboard diff before applying it.
# No treatment switch or carb absorption modifier ships with this timer.
echo '473f15eb3ddc4c408623ad048b8065beff00b97791ae72fecc91186beb93bf1a  Customizations/ContinuousSuspend.patch' | shasum -a 256 -c -
git apply --check "Customizations/ContinuousSuspend.patch"
git apply "Customizations/ContinuousSuspend.patch"
