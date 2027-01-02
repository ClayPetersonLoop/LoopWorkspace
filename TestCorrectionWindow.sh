#!/bin/bash
# Mac only. Run from a recursive checkout with bash TestCorrectionWindow.sh.
set -euo pipefail
cd "$(dirname "$0")"
pin=aa0be3e36a9d0095368c6112ef87482ad22e09d6
test "$(git -C LoopAlgorithm rev-parse HEAD)" = "$pin" || { echo "Unexpected LoopAlgorithm revision"; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Apply only the workspace's LoopAlgorithm customizations to the temporary copy.
mkdir "$tmp/tree"
git -C LoopAlgorithm archive "$pin" --prefix=LoopAlgorithm/ | tar -x -C "$tmp/tree"
patchfile="$PWD/Customizations/Loop.patch"
cd "$tmp/tree"
git apply --include='LoopAlgorithm/*' "$patchfile"
cd LoopAlgorithm
cat > Tests/LoopAlgorithmTests/CorrectionWindowTests.swift <<'SWIFT'
import XCTest
import Foundation
@testable import LoopAlgorithm

final class CorrectionWindowTests: XCTestCase {
    // Synthetic timing fixture, with the observed fractional second reconstructed
    // from ISF end. No device connection, actual therapy data or dose calculation.
    func testSparseForecast() {
        let start = Date(timeIntervalSince1970: 1798903986.736569)
        let terminal = InsulinMath.defaultInsulinActivityDuration
        XCTAssertEqual(terminal, 22200)
        for minutes in [345, 370, 380] {
            let duration = Double(minutes) * 60
            let coverage = Algorithm.timelineIntervalForSensitivity(
                doses: [FixtureInsulinDose](), glucoseHistoryStart: start,
                recommendationEffectInterval: DateInterval(start: start, duration: duration)
            ).end.timeIntervalSince(start)
            // Model the two checks with a fixed, sparse forecast. Do not invoke
            // a fatal precondition or assume this is a complete Loop replay.
            let result = duration > terminal ? "short-prediction" :
                (coverage < terminal ? "sensitivity-gap" : "covered")
            print("model_min=\(minutes) coverage_s=\(coverage) final_s=\(terminal) result=\(result)")
            switch minutes {
            case 345:
                XCTAssertEqual(coverage, 20813.263431, accuracy: 0.001)
                XCTAssertEqual(result, "sensitivity-gap")
            case 370: XCTAssertEqual(result, "covered")
            default: XCTAssertEqual(result, "short-prediction")
            }
        }
    }
}
SWIFT
xcrun swift test --filter CorrectionWindowTests
