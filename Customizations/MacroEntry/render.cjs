// node render.cjs path/to/CarbEntryView.swift > /tmp/Preview.swift
// Use only with a disposable simulator checkout. No writes to input.
function render(original, model, panel) {
    let source = original
    function replace(old, replacement, count = 1) {
        if (source.split(old).length !== count + 1)
            throw Error("Unexpected CarbEntryView revision near " + old)
        source = source.split(old).join(replacement)
    }
    const state = "    @State private var expandedRow:"
    replace(state, "    @State private var macroFields = MacroFields()\n" + state)
    const date = "            DatePickerRow(date:"
    replace(date, [
        "            if isNewEntry && viewModel.selectedFavoriteFoodIndex == -1 {",
        "                MacroPanel(fields: $macroFields, carbs: viewModel.carbsQuantity,",
        "                           date: viewModel.time, duration: viewModel.absorptionTime)",
        "                CardSectionDivider()",
        "            }", date
    ].join("\n"))
    replace(".disabled(viewModel.continueButtonDisabled)",
            ".disabled(macroFields.reviewing || viewModel.continueButtonDisabled)", 2)
    replace("                continueActionButton\n", [
        "                if macroFields.reviewing {",
        '                    Text("Preview only. Clear macros to continue with carbs alone.").font(.footnote)',
        '                    Button("Clear macros") { macroFields = MacroFields() }',
        "                } else {",
        "                    continueActionButton",
        "                }\n"
    ].join("\n"))
    // Optional simulator copy of Food Finder #12. Keep the reviewed value precise.
    if (source.includes("ClayFoodFinder")) {
        replace("let copyGrams: (Double) -> Void", "let copyGrams: (Double, Double, Double) -> Void")
        replace("copyGrams(grams)", "copyGrams(grams, total.protein, total.fat)")
        replace(" { grams in", " { grams, protein, fat in")
        replace("viewModel.carbsQuantity = grams",
            "macroFields.reviewed(protein: protein, fat: fat)\n                            viewModel.carbsQuantity = grams")
        replace("Only carbohydrate grams transfer to Loop.", "Review all three values for the macro preview.")
        replace("Replace carbs with", "Copy reviewed macros and carbs •")
        replace("let rounded = (carbs * 10).rounded() / 10\n        return valid && carbs <= limit && rounded > 0 && rounded <= limit ? rounded : nil",
                "return valid && carbs <= limit && (carbs > 0 || protein > 0 || fat > 0) ? carbs : nil")
    }
    return ["#if DEBUG && targetEnvironment(simulator) && CLAY_MACRO_PREVIEW",
            source, model, panel, "#else", original, "#endif", ""].join("\n")
}
const fs = require("node:fs")
const read = path => fs.readFileSync(path, "utf8")
process.stdout.write(render(read(process.argv[2]), read(__dirname + "/Macro.swift"), read(__dirname + "/MacroPanel.swift")))
