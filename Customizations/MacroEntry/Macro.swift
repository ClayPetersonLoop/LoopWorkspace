import Foundation

// Offline adaptation of LoopPowerPack/Loop BolusPro_FPUCalculator (667f8b9).
// Copyright © 2026 LoopKit Authors and Taylor Patterson.
struct MacroMeal: Codable, Equatable, Identifiable {
    let id: UUID
    let start: Date
    let carbs, protein, fat, duration: Double

    init?(id: UUID = UUID(), start: Date, carbs: Double, protein: Double,
          fat: Double, duration: TimeInterval) {
        guard [carbs, protein, fat].allSatisfy({ (0...10000).contains($0) }),
              duration.isFinite, duration > 0, carbs + protein + fat > 0 else { return nil }
        self.id = id
        self.start = start
        self.carbs = carbs
        self.protein = protein
        self.fat = fat
        self.duration = duration
    }

    static func grams(_ text: String, locale: Locale = .current) -> Double? {
        let input = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if input.isEmpty { return 0 }
        let normalized = input.replacingOccurrences(of: locale.decimalSeparator ?? ".", with: ".")
        guard normalized.allSatisfy({ "0123456789.".contains($0) }),
              let value = Double(normalized), (0...10000).contains(value) else { return nil }
        return value
    }

    var score: Double { (9 * fat + 4 * protein) / 100 }
    var hasMacros: Bool { protein > 0 || fat > 0 }
    var equivalent: Double { ((0.9 * fat + 0.4 * protein) * 0.5 * 10).rounded() / 10 }

    enum Route { case standard, windows, fpu }
    struct Part: Equatable {
        let grams, delay, seconds: Double
    }

    // Durations for #15 are synthetic fixtures. Only a whole meal can be routed.
    func preview(windowing: Bool = false) -> (route: Route, parts: [Part]) {
        var parts = carbs > 0 ? [Part(grams: carbs, delay: 0, seconds: duration)] : []
        if hasMacros {
            if equivalent >= 1 {
                parts.append(Part(grams: equivalent, delay: 3600, seconds: 21600))
            }
            return (.fpu, parts)
        }
        guard windowing, carbs >= 25 else { return (.standard, parts) }
        let fast = carbs * (carbs >= 40 ? 0.70 : 0.80)
        let medium = carbs * 0.15
        return (.windows, [
            Part(grams: fast, delay: 0, seconds: 7200),
            Part(grams: medium, delay: 0, seconds: 10800),
            Part(grams: carbs - fast - medium, delay: 0, seconds: 14400)
        ])
    }
}
