#!/bin/bash
set -euo pipefail
file="Loop/Loop/View Controllers/StatusTableViewController.swift"
{
cat <<'SWIFT'
import Foundation
enum Target { case cannula, tubing }
struct Prime { let target: Target }
struct Component { let componentIdentifier: String; let primes: [Prime] }
struct Event { let date: Date; let componentReplacement: Component? }
let now = Date(timeIntervalSince1970: 1800000000)
func placement(_ events: [Event]?, id: String) -> Date? {
SWIFT
sed -n '/let start = events?.filter {/,/}.map(.*date).max()/p' "$file"
cat <<'SWIFT'
    guard let start, start <= now else { return nil }
    return start
}
func event(_ id: String, _ offset: Double, _ target: Target) -> Event {
    Event(date: now.addingTimeInterval(offset), componentReplacement: Component(componentIdentifier: id, primes: [Prime(target: target)]))
}
let old = event("old", -7200, .cannula)
let current = event("new", -60, .cannula)
precondition(placement(nil, id: "new") == nil)
precondition(placement([old], id: "new") == nil)
precondition(placement([event("new", -30, .tubing)], id: "new") == nil)
precondition(placement([event("new", 1, .cannula)], id: "new") == nil)
precondition(placement([current, old], id: "new") == current.date)
print("Placement checks passed")
SWIFT
} | xcrun swift -
