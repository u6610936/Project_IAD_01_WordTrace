import Foundation

enum LetterState: Hashable {
    case pending
    case correct
    case present
    case absent

    var accessibilityDescription: String {
        switch self {
        case .pending: "not checked"
        case .correct: "correct position"
        case .present: "in the word, wrong position"
        case .absent: "not in the word"
        }
    }
}
