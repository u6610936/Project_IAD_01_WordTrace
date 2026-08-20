import SwiftUI

struct LetterSlot: View {
    let letter: Character?
    let state: LetterState
    let isActiveRow: Bool
    let isHighlighted: Bool
    let isFlipping: Bool
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous)
            .fill(Theme.colour(for: state))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous)
                    .strokeBorder(borderColour, lineWidth: isHighlighted ? 3 : 1.5)
            }
            .overlay {
                if let letter {
                    Text(String(letter))
                        .font(.system(size: size * 0.46, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(Theme.ink(on: state))
                }
            }
            .frame(width: size, height: size)
            .scaleEffect(isHighlighted ? 1.08 : 1)
            .rotation3DEffect(
                .degrees(isFlipping ? 90 : 0),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.4
            )
            .animation(.easeInOut(duration: 0.18), value: isFlipping)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: isHighlighted)
            .animation(.easeInOut(duration: 0.2), value: state)
    }

    private var borderColour: Color {
        if isHighlighted { return Theme.accent }
        if state != .pending { return .clear }
        return isActiveRow ? Theme.accent.opacity(0.45) : Theme.stroke
    }
}

struct LetterTile: View {
    let letter: Character
    let isBeingDragged: Bool
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(Theme.surfaceRaised)
            .overlay {
                Circle().strokeBorder(Theme.stroke, lineWidth: 1)
            }
            .overlay {
                Text(String(letter))
                    .font(.system(size: size * 0.44, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
            }
            .frame(width: size, height: size)
            .opacity(isBeingDragged ? 0.25 : 1)
            .animation(.easeOut(duration: 0.15), value: isBeingDragged)
    }
}

struct DraggingTile: View {
    let letter: Character
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(Theme.accent)
            .overlay {
                Text(String(letter))
                    .font(.system(size: size * 0.46, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
            .shadow(color: Theme.textPrimary.opacity(0.32), radius: 12, y: 6)
            .allowsHitTesting(false)
    }
}
