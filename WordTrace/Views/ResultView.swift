import SwiftUI

struct ResultView: View {
    let summary: GameSummary
    let onPlayAgain: () -> Void
    let onHome: () -> Void

    @Environment(AppSettings.self) private var settings

    @State private var starsShown = 0
    @State private var appeared = false
    @State private var landed = false

    var body: some View {
        ZStack {
            Theme.screenBackground

            VStack(spacing: 22) {
                Spacer()

                Text(summary.didWin ? "Nice Work!" : "So Close!")
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(summary.didWin ? Theme.correct : Theme.present)
                    .scaleEffect(appeared ? 1 : 0.8)
                    .opacity(appeared ? 1 : 0)

                if summary.didWin {
                    starRow
                } else {
                    Text("Out of attempts")
                        .font(.headline)
                        .foregroundStyle(Theme.textSecondary)
                }

                revealedWord

                statLine
                    .padding(.horizontal, 20)

                Spacer()

                VStack(spacing: 12) {
                    Button(action: onPlayAgain) {
                        Text("Play Again")
                            .font(.title3.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.plain)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .foregroundStyle(.white)
                    .accessibilityHint("Returns to difficulty select for another round")

                    Button(action: onHome) {
                        Text("Home")
                            .font(.title3.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.plain)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .foregroundStyle(Theme.textPrimary)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(trigger: landed) { _, _ in
            guard settings.hapticsEnabled, landed else { return nil }
            return summary.didWin ? .success : .error
        }
        .task { await runIntro() }
    }

    private var starRow: some View {
        HStack(spacing: 14) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < starsShown ? "star.fill" : "star")
                    .font(.system(size: 40))
                    .foregroundStyle(index < starsShown ? Theme.present : Theme.stroke)
                    .scaleEffect(index < starsShown ? 1 : 0.75)
                    .animation(.spring(response: 0.4, dampingFraction: 0.55), value: starsShown)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(summary.stars) out of 3 stars")
    }

    private var revealedWord: some View {
        VStack(spacing: 8) {
            Text(summary.didWin ? "You found" : "The word was")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)

            HStack(spacing: 7) {
                ForEach(Array(summary.word.enumerated()), id: \.offset) { index, letter in
                    Text(String(letter))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(summary.didWin ? Theme.ink(on: .correct) : Theme.textPrimary)
                        .frame(width: 42, height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous)
                                .fill(summary.didWin ? Theme.correct : Theme.surfaceRaised)
                        )
                        .rotation3DEffect(
                            .degrees(appeared ? 0 : 90),
                            axis: (x: 1, y: 0, z: 0),
                            perspective: 0.4
                        )
                        .animation(
                            .spring(response: 0.45, dampingFraction: 0.7).delay(Double(index) * 0.06),
                            value: appeared
                        )
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(summary.didWin ? "You found" : "The word was") \(summary.word)")
    }

    private var statLine: some View {
        HStack(spacing: 10) {
            stat(icon: "clock", value: summary.elapsed.clockText, label: "Time")
            stat(icon: "square.grid.3x1.below.line.grid.1x2",
                 value: "\(summary.guessesUsed)/\(summary.difficulty.allowedGuesses)",
                 label: "Guesses")
            stat(icon: "xmark.circle", value: "\(summary.wrongGuesses)", label: "Misses")
        }
        .padding(.top, 4)
    }

    private func stat(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(value)")
    }

    private func runIntro() async {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { appeared = true }
        landed = true
        guard summary.didWin, summary.stars > 0 else { return }

        try? await Task.sleep(for: .milliseconds(450))
        for index in 1...summary.stars {
            starsShown = index
            try? await Task.sleep(for: .milliseconds(230))
        }
    }
}

#Preview("Win") {
    ResultView(
        summary: GameSummary(didWin: true, word: "PIANO", hint: "88 keys.", stars: 3,
                             elapsed: 41, guessesUsed: 3, wrongGuesses: 0, difficulty: .medium),
        onPlayAgain: {}, onHome: {}
    )
    .environment(AppSettings())
}

#Preview("Lose") {
    ResultView(
        summary: GameSummary(didWin: false, word: "ROCKET", hint: "It leaves the planet.", stars: 0,
                             elapsed: 154, guessesUsed: 4, wrongGuesses: 4, difficulty: .hard),
        onPlayAgain: {}, onHome: {}
    )
    .environment(AppSettings())
}
