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

    // One result per edit. FPU review never includes windowed components.
    enum Route {
        case original
        case windows([Component])
        case fpuReview(carbs: Double, protein: Double, fat: Double, score: Double)
    }

    static func route(grams: Double, protein: Double? = nil, fat: Double? = nil,
                      fast: TimeInterval, medium: TimeInterval, slow: TimeInterval) throws -> Route {
        let p = protein ?? 0
        let f = fat ?? 0
        guard grams.isFinite, grams > 0, p.isFinite, p >= 0, f.isFinite, f >= 0 else {
            throw InputError.invalidMeal
        }
        if p > 0 || f > 0 {
            // Display score as in #12 and PowerPack BolusPro_FPUCalculator (667f8b9).
            // Delayed carb equivalents are a separate, unimplemented calculation.
            let score = (9 * f + 4 * p) / 100
            guard score.isFinite else { throw InputError.invalidMeal }
            return .fpuReview(carbs: grams, protein: p, fat: f, score: score)
        }
        guard let parts = try preview(grams: grams, fast: fast, medium: medium, slow: slow)
        else { return .original }
        return .windows(parts)
    }

    // Supply the active profile's absorption presets. Long maps to Loop's slow preset.
    private static func preview(grams: Double, fast: TimeInterval, medium: TimeInterval,
                        slow: TimeInterval) throws -> [Component]? {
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
    switch try CarbWindowing.route(grams: grams, fast: 100, medium: 200, slow: 400) {
    case .original: return nil
    case .windows(let parts): return parts
    case .fpuReview: fatalError("Unexpected FPU review")
    }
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
        _ = try CarbWindowing.route(grams: 40, fast: 100, medium: 200, slow: slow)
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
func meal(_ carbs: Double, _ protein: Double?, _ fat: Double?) throws -> CarbWindowing.Route {
    try CarbWindowing.route(grams: carbs, protein: protein, fat: fat, fast: 100, medium: 200, slow: 400)
}
for grams in [12.0, 25, 40, 80] {
    for (p, f, expected) in [(25.0, 0.0, 1.0), (0, 10, 0.9), (2.5, 10, 1)] {
        guard case let .fpuReview(c, protein, fat, score) =
            try meal(grams, p == 0 ? nil : p, f == 0 ? nil : f)
        else { fatalError("Macros must bypass windows") }
        precondition(c == grams && protein == p && fat == f && score == expected)
    }
}
guard case .windows = try meal(40, 0, 0),
      case .original = try meal(24, nil, 0) else { fatalError("Cleared macros") }
for value in [-1.0, .nan, .infinity] {
    do {
        _ = try meal(40, value, 10)
        fatalError("Invalid macro accepted")
    } catch CarbWindowing.InputError.invalidMeal {}
}
print("PASS: 17 macro routing cases")
print("PASS: 18 focused cases and 27,501 meal sizes from 25 through 300 g")
