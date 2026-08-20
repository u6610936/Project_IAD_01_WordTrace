import SwiftUI

struct DifficultyView: View {
    let onSelect: (Difficulty) -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            Theme.screenBackground

            VStack(spacing: 16) {
                Text("Choose your challenge")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)

                ForEach(Array(Difficulty.allCases.enumerated()), id: \.element) { index, difficulty in
                    card(for: difficulty)
                        .padding(.horizontal, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 24)
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.08),
                            value: appeared
                        )
                }

                Spacer()
            }
        }
        .navigationTitle("Difficulty")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { appeared = true }
    }

    private func card(for difficulty: Difficulty) -> some View {
        Button {
            onSelect(difficulty)
        } label: {
            HStack(spacing: 16) {
                Image(systemName: difficulty.systemImage)
                    .font(.title2)
                    .foregroundStyle(Theme.tint(for: difficulty))
                    .frame(width: 46, height: 46)
                    .background(Theme.slotEmpty, in: Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(difficulty.summaryLine)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                    Label(difficulty.starLine, systemImage: "star.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.present)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Theme.stroke, lineWidth: 1)
            }
        }
        .buttonStyle(PressableCardStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(difficulty.title)
        .accessibilityValue("\(difficulty.summaryLine). \(difficulty.starLine)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Starts a \(difficulty.title.lowercased()) round")
    }
}

struct PressableCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack {
        DifficultyView { _ in }
    }
}
