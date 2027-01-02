// Appended only to the Testing lane's Debug view. No access to stores or delivery.
import LoopAlgorithm
import SwiftUI

enum ClayWindowGate {
    static var allowed: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        switch Bundle.main.bundleIdentifier {
        case "org.claypeterson.burner.clayall", "org.claypeterson.burner.clayall.Loop": return true
        default: return false
        }
        #endif
    }
}

extension CarbWindowing {
    // Static comparison at meal +60 min, independent of current glucose or insulin.
    static func remaining(_ grams: Double, _ duration: TimeInterval) -> Double {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        let entry = FixtureCarbEntry(absorptionTime: duration, startDate: start, grams: grams)
        return entry.carbsOnBoard(at: start.addingTimeInterval(3600),
                                  defaultAbsorptionTime: duration, delay: 600,
                                  absorptionModel: PiecewiseLinearAbsorption())
    }
}

private struct ClayWindowPanel: View {
    let grams: Double
    let original: TimeInterval
    let times: (fast: TimeInterval, medium: TimeInterval, slow: TimeInterval)

    private func amount(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...4))) + " g"
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Carb windowing · Preview only").font(.headline)
            if grams < 25 {
                Text("Below 25 g · Standard absorption")
            } else if original.isFinite, original > 0,
                      let result = try? CarbWindowing.route(grams: grams, fast: times.fast,
                                                           medium: times.medium, slow: times.slow),
                      case let .windows(parts) = result {
                ForEach(parts.indices, id: \.self) { index in
                    let part = parts[index]
                    let percent = Int((part.grams / grams * 100).rounded())
                    let minutes = (part.duration / 60).rounded().formatted()
                    row("\(String(describing: part.window).capitalized) · \(percent)%",
                        "\(amount(part.grams)) · \(minutes) min")
                }
                Divider()
                let standard = CarbWindowing.remaining(grams, original)
                let split = parts.reduce(0.0) { $0 + CarbWindowing.remaining($1.grams, $1.duration) }
                Text("Estimated carbs remaining after 1 hour").bold()
                row("Standard", amount(standard))
                row("Windowed", amount(split))
                Text("Static model with a 10-minute delay. Continue uses standard absorption.").foregroundColor(.secondary)
            } else {
                Text("Preview unavailable. Check absorption times.")
            }
        }
        .font(.subheadline)
        .padding()
        .background(CardBackground())
        .padding(.horizontal)
        .accessibilityIdentifier("clay_carb_windows")
    }
}
