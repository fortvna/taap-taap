import SwiftUI
#if os(iOS)
import CoreHaptics
#endif

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("taap.theme") private var selectedTheme: GameTheme = .studio
    @AppStorage(TapFeedback.soundKey) private var soundEnabled = true
    @AppStorage(TapFeedback.hapticsKey) private var hapticsEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Theme") {
                    ForEach(GameTheme.allCases) { candidate in
                        Button {
                            selectedTheme = candidate
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: candidate.symbol).foregroundStyle(candidate.accent)
                                Text(candidate.title)
                                Spacer()
                                if selectedTheme == candidate { Image(systemName: "checkmark") }
                            }.frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selectedTheme == candidate ? .isSelected : [])
                        .accessibilityIdentifier("theme.\(candidate.rawValue)")
                    }
                }
                Section("Game feedback") {
                    Toggle("Sound effects", isOn: $soundEnabled)
                    #if os(iOS)
                    if CHHapticEngine.capabilitiesForHardware().supportsHaptics {
                        Toggle("Haptics", isOn: $hapticsEnabled)
                    }
                    #endif
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.accessibilityIdentifier("settings.done")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
