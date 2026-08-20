import SwiftUI

enum Theme {
    static let background = Color(red: 0.933, green: 0.965, blue: 0.945)
    static let backgroundDeep = Color(red: 0.894, green: 0.941, blue: 0.914)

    static let surface = Color(red: 0.863, green: 0.922, blue: 0.890)
    static let surfaceRaised = Color(red: 0.812, green: 0.886, blue: 0.847)
    static let slotEmpty = Color(red: 0.886, green: 0.937, blue: 0.910)

    static let stroke = Color(red: 0.706, green: 0.812, blue: 0.761)

    static let textPrimary = Color(red: 0.086, green: 0.188, blue: 0.165)
    static let textSecondary = Color(red: 0.290, green: 0.420, blue: 0.373)

    static let correct = Color(red: 0.118, green: 0.620, blue: 0.373)
    static let present = Color(red: 0.961, green: 0.659, blue: 0.227)
    static let absent = Color(red: 0.925, green: 0.373, blue: 0.353)

    static let accent = Color(red: 0.173, green: 0.498, blue: 0.910)

    static let tileRadius: CGFloat = 12

    static func colour(for state: LetterState) -> Color {
        switch state {
        case .pending: slotEmpty
        case .correct: correct
        case .present: present
        case .absent: absent
        }
    }

    static func ink(on state: LetterState) -> Color {
        switch state {
        case .pending: textPrimary
        case .present: Color(red: 0.231, green: 0.141, blue: 0.000)
        case .correct, .absent: .white
        }
    }

    static func tint(for difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: Color(red: 0.059, green: 0.590, blue: 0.280)
        case .medium: Color(red: 0.950, green: 0.249, blue: 0.171)
        case .hard: Color(red: 0.680, green: 0.465, blue: 0.034)
        }
    }

    static var screenBackground: some View {
        LinearGradient(
            colors: [background, backgroundDeep],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
