import SwiftUI

@main
struct LoopLab: App {
    var body: some Scene {
        WindowGroup { LabDashboard() }
    }
}

struct LabDashboard: View {
    @State private var saved = Scenario()
    @State private var draft = Scenario()
    @State private var running = false
    @State private var origin = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("Simulation only · No insulin delivery", systemImage: "testtube.2").font(.headline)
                    if let message = Self.reminder(at: saved.hours) {
                        Text(message).font(saved.hours >= 72 ? .title2.weight(.bold) : .headline)
                            .frame(maxWidth: .infinity).multilineTextAlignment(.center)
                            .foregroundStyle(saved.hours >= 72 ? Color.white : Color.black)
                            .padding().background(saved.hours >= 72 ? Color(red: 0.68, green: 0.06, blue: 0.12) : Color.yellow)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    LabeledContent("Mock cannula age", value: "\(saved.hours) h")
                    LabeledContent("Applied simulation", value: saved.phase)
                    LabeledContent("Current DIA", value: saved.dia)
                    LabeledContent("Final DIA at 72 h", value: saved.finalDIA)
                }
                Section("Mock suspension") {
                    Toggle("Simulate suspension", isOn: $running)
                        .onChange(of: running) { active in if active { origin = Date() } }
                    if running {
                        HStack {
                            Text("Suspended for")
                            Spacer()
                            Text(origin, style: .timer).monospacedDigit().multilineTextAlignment(.trailing)
                        }
                    }
                }
                Section("Fixed age · preview") {
                    Stepper("Age: \(draft.hours) h", value: $draft.hours, in: 0...96)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                        ForEach([0, 23, 24, 25, 48, 59, 60, 71, 72], id: \.self) { hour in
                            Button("\(hour) h") { draft.hours = hour }.buttonStyle(.bordered)
                        }
                    }
                Toggle("Sliding model", isOn: $draft.enabled)
                if draft.enabled {
                    Picker("Start", selection: $draft.start) {
                        Text("Pod start").tag(0)
                        Text("After 24 h").tag(24)
                    }.pickerStyle(.segmented)
                    Text("Decay rate · total DIA increase by 72 h")
                    Picker("Decay rate", selection: $draft.level) {
                        Text("+15 min").tag(Level.light)
                        Text("+30 min").tag(Level.medium)
                        Text("+45 min").tag(Level.heavy)
                    }.pickerStyle(.segmented)
                    Text("Linear from start to 72 h. Illustrative peak shift: \(5 * draft.level.factor, specifier: "%.1f") min at 72 h.").font(.footnote)
                }
                if draft != saved {
                    Text("Not applied · \(draft.phase)").bold()
                    Text("Preview DIA · \(draft.dia) → \(draft.finalDIA) at 72 h")
                }
                Button("Apply simulation") { saved = draft }.disabled(draft == saved)
                Button("Reset lab") {
                    saved = Scenario()
                    draft = saved
                    running = false
                }
            }
            Text("Fixed test age. No live pod, glucose or delivery data. Model values are illustrative. Relaunch resets this lab.").font(.footnote)
        }
        .navigationTitle("Loop Lab")
        }
    }
    enum Level: String, CaseIterable, Hashable {
        case off = "Off", light = "Light", medium = "Medium", heavy = "Heavy"
        var factor: Double {
            switch self {
            case .off: return 0
            case .light: return 0.5
            case .medium: return 1
            case .heavy: return 1.5
            }
        }
    }
    struct Scenario: Equatable {
        var level: Level = .medium
        var enabled = false
        var start = 0
        var hours = 0
        var weight: Double {
            guard enabled else { return 0 }
            return level.factor * Double(max(0, min(hours, 72) - start)) / Double(72 - start)
        }
        var phase: String {
            if !enabled { return "Off" }
            if hours < start { return "Waiting until 24 h" }
            if hours == start { return "At start · standard DIA" }
            return hours >= 72 ? "Final DIA reached" : "Sliding"
        }
        var dia: String {
            let seconds = 21600.0 + 1800 * weight
            let minutes = Int((seconds / 60).rounded())
            return "\(minutes / 60) h \(minutes % 60) min"
        }
        var finalDIA: String {
            var end = self
            end.hours = 72
            return end.dia
        }
    }
    static func reminder(at hours: Int) -> String? {
        if hours >= 72 { return "CHANGE POD NOW · \(hours) h" }
        if hours >= 60 { return "Change pod soon · \(hours) h\nModeled DIA may be less reliable." }
        return nil
    }
}
