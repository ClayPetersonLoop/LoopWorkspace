import Foundation
import LoopAlgorithm

let start = Date(timeIntervalSince1970: 1_800_000_000)
func meal(_ c: Double, _ p: Double = 0, _ f: Double = 0, id: UUID = UUID()) -> MacroMeal {
    MacroMeal(id: id, start: start, carbs: c, protein: p, fat: f, duration: 10800)!
}

precondition(MacroMeal.grams("") == 0 && MacroMeal.grams("0") == 0)
precondition(MacroMeal.grams("1,5", locale: Locale(identifier: "fr_FR")) == 1.5)
for invalid in ["-1", "1.2.3", "inf", "NaN", "1e2"] { precondition(MacroMeal.grams(invalid) == nil) }
precondition(MacroMeal(start: start, carbs: 0, protein: 0, fat: 0, duration: 10800) == nil)
precondition(meal(24.99).preview(windowing: true).route == .standard)
precondition(meal(25).preview(windowing: true).parts.map(\.grams) == [20,3.75,1.25])
precondition(meal(40).preview(windowing: true).parts.map(\.grams) == [28,6,6])
precondition(meal(40,1).preview(windowing: true).parts.count == 1)
precondition(meal(40,5).preview().parts.last!.grams == 1)
precondition(meal(40,20,10).score == 1.7 && meal(40,20,10).equivalent == 8.5)
precondition(meal(0,1).preview(windowing: true).parts.isEmpty)

struct History: Codable {
    var meals: [UUID: MacroMeal] = [:]
    mutating func save(_ meal: MacroMeal) { meals[meal.id] = meal }
    mutating func delete(_ id: UUID) { meals[id] = nil }
}
var history = History()
let original = meal(40,20,10)
history.save(original)
history.save(original)
let data = try JSONEncoder().encode(history)
history = try JSONDecoder().decode(History.self, from: data)
precondition(history.meals.count == 1 && history.meals[original.id] == original)
history.save(meal(25, id: original.id))
precondition(history.meals.count == 1 && history.meals[original.id]!.preview(windowing: true).route == .windows)
history.delete(original.id)
precondition(history.meals.isEmpty)

func schedule(_ value: Double) -> [AbsoluteScheduleValue<Double>] {
    [.init(startDate: start.addingTimeInterval(-86400), endDate: start.addingTimeInterval(86400), value: value)]
}
let glucose = (0...6).map { FixtureGlucoseSample(startDate: start.addingTimeInterval(Double($0-6)*300), mgdl: 100) }
var missing = 0
print("C/P/F route   static COB at 0/60/120/240 min (g)   forecast at 120/240 min (mg/dL)")
for m in [meal(0,25,10), meal(40,80), meal(40,0,80), meal(25,20,10), meal(40,1)] {
    let control = m.carbs > 0 ? meal(m.carbs) : nil
    let fpu = m.preview(windowing: true)
    precondition(fpu.route == .fpu && fpu.parts == m.preview().parts)
    precondition(fpu.parts.filter { $0.delay > 0 }.count <= 1)
    if m.carbs > 0 { precondition(fpu.parts.first!.grams == m.carbs) }
    for (label, parts) in [("standard", control?.preview().parts ?? []),
                           ("windows", control?.preview(windowing: true).parts ?? []),
                           ("FPU", fpu.parts)] {
        let entries = parts.map { FixtureCarbEntry(absorptionTime: $0.seconds, startDate: start.addingTimeInterval($0.delay), grams: $0.grams) }
        let cob = [0,60,120,240].map { minute in
            entries.reduce(0.0) { $0 + $1.carbsOnBoard(at: start.addingTimeInterval(Double(minute)*60), defaultAbsorptionTime: 10800, delay: 600, absorptionModel: PiecewiseLinearAbsorption()) }
        }
        precondition(abs(cob[0] - m.carbs) < 0.00001)
        func forecast(_ irc: Bool) -> [Double?] {
            let prediction = Algorithm.generatePrediction(start: start, glucoseHistory: glucose,
                doses: [FixtureInsulinDose](), carbEntries: entries, basal: schedule(0),
                sensitivityMgdlPerUnit: schedule(40), carbRatio: schedule(10),
                useIntegralRetrospectiveCorrection: irc)
            return [120,240].map { minute -> Double? in
                let t = start.addingTimeInterval(Double(minute)*60)
                guard let value = prediction.glucose.first(where: { $0.startDate == t })?.mgdl else {
                    print("Missing", label, minute, "min, IRC", irc, "samples", prediction.glucose.count,
                          "last offset seconds", prediction.glucose.last?.startDate.timeIntervalSince(start) as Any)
                    missing += 1
                    return nil
                }
                precondition(value.isFinite)
                return value
            }
        }
        let values = forecast(false)
        let withIRC = forecast(true)
        print("\(m.carbs)/\(m.protein)/\(m.fat)", label, cob, "IRC off", values, "IRC on", withIRC)
    }
}
if missing > 0 {
    print("INCOMPLETE: \(missing) unavailable forecast samples")
    exit(1)
}
