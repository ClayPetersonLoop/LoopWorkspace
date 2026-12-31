import SwiftUI

struct MacroFields {
    var protein = ""
    var fat = ""
    var expanded = false
    var reviewing: Bool {
        MacroMeal.grams(protein) != 0 || MacroMeal.grams(fat) != 0
    }

    mutating func reviewed(protein: Double, fat: Double) {
        self.protein = String(protein)
        self.fat = String(fat)
        expanded = true
    }
}

struct MacroPanel: View {
    @Binding var fields: MacroFields
    let carbs: Double?
    let date: Date
    let duration: TimeInterval

    private func row(_ title: String, _ value: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: value)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .accessibilityLabel(title + " in grams")
            Text("g").foregroundColor(.secondary)
        }
    }

    var body: some View {
        DisclosureGroup(isExpanded: $fields.expanded) {
            VStack(alignment: .leading, spacing: 10) {
                row("Protein", $fields.protein)
                row("Fat", $fields.fat)
                if let p = MacroMeal.grams(fields.protein), let f = MacroMeal.grams(fields.fat) {
                    if let meal = MacroMeal(start: date, carbs: carbs ?? 0, protein: p, fat: f, duration: duration), meal.hasMacros {
                        Text("FPU \(meal.score.formatted(.number.precision(.fractionLength(2)))) • Simulation only").bold()
                        if meal.carbs > 0 {
                            Text("\(meal.carbs.formatted()) g carbs over \((duration / 60).formatted()) min")
                        } else {
                            Text("No primary carbs")
                        }
                        if let tail = meal.preview().parts.last, tail.delay > 0 {
                            Text("\(tail.grams.formatted()) g equivalent at \(date.addingTimeInterval(tail.delay), style: .time) (+1 h) over 6 h")
                        } else {
                            Text("Below 1 g equivalent • No delayed effect")
                        }
                        Text("PowerPack comparison at 50% coverage. No windowing or save.").font(.footnote)
                    } else {
                        Text("Carbs only • Standard absorption").foregroundColor(.secondary)
                    }
                } else {
                    Text("Enter nonnegative grams without thousands separators.").foregroundColor(.red)
                }
            }.padding(.top, 8)
        } label: {
            Text(fields.reviewing ? "Protein & fat • Preview only" : "Add protein & fat")
        }
    }
}
