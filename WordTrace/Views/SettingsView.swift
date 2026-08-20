import SwiftUI

struct SettingsView: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        ZStack {
            Theme.screenBackground

            ScrollView {
                VStack(spacing: 18) {
                    SettingsSection("Feedback") {
                        SwitchRow(
                            title: "Sound",
                            systemImage: "speaker.wave.2.fill",
                            hint: "A soft tap when a letter moves",
                            isOn: $settings.soundEnabled
                        )
                        SettingsDivider()
                        SwitchRow(
                            title: "Haptics",
                            systemImage: "iphone.radiowaves.left.and.right",
                            hint: "Vibration when you pick up and drop a letter",
                            isOn: $settings.hapticsEnabled
                        )
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: settings.snapshot) { settings.persist() }
    }
}

struct SwitchRow: View {
    let title: String
    let systemImage: String
    let hint: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
        }
        .tint(Theme.accent)
        .accessibilityHint(hint)
    }
}

struct SettingsSection<Content: View>: View {
    private let title: String
    private let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 14) {
                content
            }
            .padding(16)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Theme.stroke, lineWidth: 1)
            }
        }
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.stroke)
            .frame(height: 1)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environment(AppSettings())
}
