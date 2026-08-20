import SwiftUI

struct HomeView: View {
    let onPlay: () -> Void
    let onSettings: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            Theme.screenBackground

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: onSettings) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.textSecondary)
                            .padding(10)
                            .background(Theme.surface, in: Circle())
                    }
                    .accessibilityLabel("Settings")
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Spacer()

                titleBlock

                Spacer()

                Button(action: onPlay) {
                    Text("Play")
                        .font(.title2.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                }
                .buttonStyle(.plain)
                .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.bottom, 46)
                .scaleEffect(appeared ? 1 : 0.9)
                .opacity(appeared ? 1 : 0)
                .accessibilityHint("Choose a difficulty and start a round")
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.1)) {
                appeared = true
            }
        }
    }

    private var titleBlock: some View {
        VStack(spacing: 14) {
            HStack(spacing: 7) {
                ForEach(Array("TRACE".enumerated()), id: \.offset) { index, letter in
                    let state: LetterState = index == 1 ? .correct : (index == 3 ? .present : .pending)

                    Text(String(letter))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.ink(on: state))
                        .frame(width: 46, height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous)
                                .fill(state == .pending ? Theme.surfaceRaised : Theme.colour(for: state))
                        )
                        .rotation3DEffect(
                            .degrees(appeared ? 0 : 90),
                            axis: (x: 1, y: 0, z: 0),
                            perspective: 0.4
                        )
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.07),
                            value: appeared
                        )
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Word Trace")
            .accessibilityAddTraits(.isHeader)

            Text("Word Trace")
                .font(.largeTitle.weight(.heavy))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityHidden(true)

            Text("Guess the hidden word,\none letter at a time.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)
        }
        .opacity(appeared ? 1 : 0)
    }
}

#Preview {
    NavigationStack {
        HomeView(onPlay: {}, onSettings: {})
    }
}
