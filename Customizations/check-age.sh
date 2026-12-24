#!/bin/bash
set -eu
file=Loop/Loop/Views/SettingsView.swift
{
echo 'import Foundation'
sed -n '/^    struct PodClock {/,/^    }$/p' "$file"
sed -n '/^    enum Level:/,/^        var dia: String {/p' "$file" | sed '$d'
echo '}'
cat <<'SWIFT'
var clock = PodClock()
for invalid in [nil, -1, Double.nan, 81] as [Double?] {
    clock.seek(invalid)
    precondition(clock.seconds == 0 && clock.anchor == nil)
}
clock.anchor = 10
clock.advance(to: 34)
precondition(clock.seconds == 86400)
clock.anchor = nil
clock.advance(to: 35)
precondition(clock.seconds == 86400)
clock.anchor = 35
clock.advance(to: 150)
precondition(clock.seconds == 288000 && clock.anchor == nil)
clock.seek(0)
precondition(clock.seconds == PodClock().seconds)
for start in [0, 24] {
    for level in [Level.light, .heavy] {
        var s = Scenario(level: level, start: start)
        for hour in [0, 12, 23, 24, 25, 36, 48, 59, 60, 61, 72, 80] {
            s.hours = hour
            s.enabled = false
            precondition(s.weight == 0)
            s.enabled = true
            precondition((s.weight > 0) == (hour > start))
            precondition((s.weight == level.factor) == (hour >= 72))
        }
    }
}
print("Clock and scenario checks passed")
SWIFT
} | xcrun swift -
