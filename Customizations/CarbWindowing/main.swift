// Offline experiment. Run with swift Customizations/CarbWindowing/main.swift
// Model a single meal at one start time. Never save the components as extra meals.
import Foundation

struct CarbWindowing {
    enum Window: CaseIterable { case fast, medium, long }
    struct Component {
        let window: Window
        let grams: Double
        let duration: TimeInterval
    }
    enum InputError: Error { case invalidMeal, invalidDurations }

    // Supply the active profile's absorption presets. Long maps to Loop's slow preset.
    static func preview(grams: Double, fast: TimeInterval, medium: TimeInterval,
                        slow: TimeInterval) throws -> [Component]? {
        guard grams.isFinite, grams > 0 else { throw InputError.invalidMeal }
        guard grams >= 25 else { return nil } // Preserve the original meal and duration.
        guard fast > 0, fast < medium, medium < slow, slow.isFinite else {
            throw InputError.invalidDurations
        }
        let fastGrams = grams * (grams >= 40 ? 0.70 : 0.80)
        let mediumGrams = grams * 0.15
        let longGrams = grams - (fastGrams + mediumGrams)
        return [
            Component(window: .fast, grams: fastGrams, duration: fast),
            Component(window: .medium, grams: mediumGrams, duration: medium),
            Component(window: .long, grams: longGrams, duration: slow)
        ]
    }
}

// Synthetic seconds exercise the preset mapping only.
func sample(_ grams: Double) throws -> [CarbWindowing.Component]? {
    try CarbWindowing.preview(grams: grams, fast: 100, medium: 200, slow: 400)
}

for grams in [0.1, 24.99, Double(25).nextDown] {
    let result = try sample(grams)
    precondition(result == nil)
}
for grams in [0, -1, Double.nan, .infinity, -.infinity] {
    do {
        _ = try sample(grams)
        fatalError("Invalid grams accepted")
    } catch CarbWindowing.InputError.invalidMeal {}
}
for slow in [0, 199, 200, Double.nan, .infinity] {
    do {
        _ = try CarbWindowing.preview(grams: 40, fast: 100, medium: 200, slow: slow)
        fatalError("Invalid duration accepted")
    } catch CarbWindowing.InputError.invalidDurations {}
}

func check(_ grams: Double, expected: [Double]) throws {
    guard let parts = try sample(grams) else { fatalError("Missing windows") }
    precondition(parts.map { $0.window } == CarbWindowing.Window.allCases)
    precondition(parts.map { $0.duration } == [100, 200, 400])
    for (part, value) in zip(parts, expected) {
        precondition(abs(part.grams - value) < 1e-10)
    }
    precondition(abs(parts.reduce(0) { $0 + $1.grams } - grams) < 1e-10)
}
try check(25, expected: [20, 3.75, 1.25])
try check(39.99, expected: [31.992, 5.9985, 1.9995])
try check(Double(40).nextDown, expected: [32, 6, 2])
try check(40, expected: [28, 6, 6])
try check(80, expected: [56, 12, 12])
for i in 2500...30000 {
    let grams = Double(i) / 100
    let percentages = i < 4000 ? [80, 15, 5] : [70, 15, 15]
    try check(grams, expected: percentages.map { grams * Double($0) / 100 })
}
print("PASS: 18 focused cases and 27,501 meal sizes from 25 through 300 g")
