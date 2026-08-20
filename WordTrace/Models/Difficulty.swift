import Foundation

enum Difficulty: String, CaseIterable, Identifiable, Hashable, Codable {
    case easy
    case medium
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "Easy"
        case .medium: "Medium"
        case .hard: "Hard"
        }
    }

    var wordLength: Int {
        switch self {
        case .easy: 4
        case .medium: 5
        case .hard: 6
        }
    }

    var allowedGuesses: Int {
        switch self {
        case .easy: 6
        case .medium: 5
        case .hard: 4
        }
    }

    var fastTime: TimeInterval {
        switch self {
        case .easy: 45
        case .medium: 60
        case .hard: 90
        }
    }

    var steadyTime: TimeInterval {
        switch self {
        case .easy: 90
        case .medium: 120
        case .hard: 180
        }
    }

    var systemImage: String {
        switch self {
        case .easy: "leaf.fill"
        case .medium: "flame.fill"
        case .hard: "bolt.fill"
        }
    }

    var summaryLine: String {
        "\(wordLength) letters · \(allowedGuesses) guesses"
    }

    var starLine: String {
        "3 stars: no mistakes, under \(Int(fastTime))s"
    }
}
