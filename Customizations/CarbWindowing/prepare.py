"""Prepare after the Testing overlay and optional Macro Entry patch."""
from pathlib import Path

root = Path(__file__).resolve().parents[2]
folder = Path(__file__).resolve().parent
if (root / "Customizations/lane.txt").read_text().strip() != "Testing":
    raise SystemExit("Carb windowing requires the Testing lane")
views = root / "Loop/Loop/Views"
settings = views / "SettingsView.swift"
entry = views / "CarbEntryView.swift"
s, e = settings.read_text(), entry.read_text()
model, marker, _ = (folder / "main.swift").read_text().partition("// Synthetic seconds")
if not marker:
    raise SystemExit("Missing offline test boundary")
panel = (folder / "Panel.swift").read_text()
tail = "\n#if DEBUG\n" + model + panel + "\n#endif\n"
prop = '''    #if DEBUG
    @AppStorage("ClayAll.carbWindowPreview") private var clayWindowPreview = false
    #endif
'''
toggle = '''                    #if DEBUG
                    if ClayWindowGate.allowed && viewModel.pumpManagerSettingsViewModel.isTestingDevice && viewModel.cgmManagerSettingsViewModel.isTestingDevice {
                        Section {
                            Toggle("Carb windowing preview", isOn: $clayWindowPreview)
                        } header: {
                            Text("Simulated meals")
                        }
                    }
                    #endif
'''
# #16's reviewing also covers malformed input. Fail if its adapter has changed.
macro = ""
if "clayMacroPreview" in e or "MacroPanel(" in e:
    if "macroFields.reviewing" not in e:
        raise SystemExit("Review Macro Entry integration before preparing")
    macro = ", !macroFields.reviewing"
card = '''                #if DEBUG
                if ClayWindowGate.allowed, clayWindowPreview, isNewEntry,
                   viewModel.selectedFavoriteFoodIndex == -1''' + macro + ''',
                   let grams = viewModel.carbsQuantity, grams.isFinite, grams > 0 {
                    ClayWindowPanel(grams: grams, original: viewModel.absorptionTime,
                                    times: viewModel.defaultAbsorptionTimes)
                }
                #endif
'''

def insert(text, anchor, snippet):
    if text.count(anchor) != 1:
        raise SystemExit("Unexpected view layout at " + anchor)
    return text.replace(anchor, snippet + anchor)

if "clayWindowPreview" in s + e or "enum ClayWindowGate" in e:
    if not (prop in s and prop in e and toggle in s and card in e and tail in e):
        raise SystemExit("Stale windowing preview. Use a clean checkout.")
else:
    s = insert(s, "    enum Destination {", prop)
    s = insert(s, "                    if viewModel.servicesViewModel.showServices {", toggle)
    e = insert(e, "    private let isNewEntry: Bool", prop)
    e = insert(e, "                continueActionButton\n", card) + tail
    settings.write_text(s)
    entry.write_text(e)
print("Prepared Carb Windowing preview" + (" with Macro Entry" if macro else ""))
