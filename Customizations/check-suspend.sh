#!/bin/bash
set -euo pipefail
{
echo 'import Foundation'
sed -n '/^    private struct BasalSpan {/,/^    }$/p' 'Loop/Loop/View Controllers/StatusTableViewController.swift' | sed 's/private struct/struct/'
cat <<'SWIFT'
let midnight = Date(timeIntervalSince1970: 1728000000)
func date(_ m: Int) -> Date { midnight.addingTimeInterval(Double(m * 60)) }
func span(_ a: Int, _ b: Int, _ zero: Bool = true) -> BasalSpan {
    BasalSpan(start: date(a), end: date(b), zero: zero)
}
func check(_ history: [BasalSpan], _ expected: Int?) {
    precondition(BasalSpan.beginning(at: midnight, now: date(18), history: history) == expected.map(date))
}
check([], 0)
check([span(-30, 0)], -30)
let renewals = (1...8).map { span(-30 * $0, 30 - 30 * $0) }
check(renewals, -240)
check(renewals.reversed() + renewals, -240)
check([span(-60, -20), span(-30, 0)], -60)
check([span(-60, -31), span(-30, 0)], -30)
check(renewals + [span(-50, -40, false)], -40)
check(renewals + [span(-5, -5, false)], -5)
check([span(-1, 1, false)], nil)
check([span(4, 8), span(-5, -7)], 0)
precondition(BasalSpan.beginning(at: date(19), now: date(18), history: []) == nil)
print("11 continuous delivery checks passed")
SWIFT
} | xcrun swift -
