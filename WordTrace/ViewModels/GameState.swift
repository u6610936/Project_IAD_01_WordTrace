import Foundation
import Observation

@Observable
final class GameState {
    enum Phase: Hashable {
        case playing
        case finished
    }

    let difficulty: Difficulty
    let targetWord: String
    let hint: String
    private let target: [Character]

    private(set) var rows: [[Character?]]
    private(set) var states: [[LetterState]]
    private(set) var currentRow = 0
    private(set) var wrongGuesses = 0
    private(set) var phase: Phase = .playing
    private(set) var didWin = false

    var elapsed: TimeInterval = 0

    init(difficulty: Difficulty, entry: WordEntry? = nil) {
        let picked = entry ?? WordBank.random(for: difficulty)
        self.difficulty = difficulty
        self.targetWord = picked.word.uppercased()
        self.target = Array(picked.word.uppercased())
        self.hint = picked.hint

        let length = difficulty.wordLength
        let rowCount = difficulty.allowedGuesses
        self.rows = Array(repeating: Array(repeating: nil, count: length), count: rowCount)
        self.states = Array(repeating: Array(repeating: .pending, count: length), count: rowCount)
    }

    var wordLength: Int { difficulty.wordLength }
    var rowCount: Int { rows.count }
    var guessesLeft: Int { max(0, rowCount - currentRow) }
    var guessesUsed: Int { min(currentRow + (didWin ? 1 : 0), rowCount) }

    var isCurrentRowFull: Bool {
        guard phase == .playing else { return false }
        return !rows[currentRow].contains(where: { $0 == nil })
    }

    func isActive(row: Int) -> Bool {
        phase == .playing && row == currentRow
    }

    func place(_ letter: Character, at index: Int) {
        guard phase == .playing, rows[currentRow].indices.contains(index) else { return }
        rows[currentRow][index] = letter
    }

    func placeInFirstEmptySlot(_ letter: Character) {
        guard phase == .playing,
              let index = rows[currentRow].firstIndex(where: { $0 == nil }) else { return }
        rows[currentRow][index] = letter
    }

    var hasLettersInCurrentRow: Bool {
        phase == .playing && rows[currentRow].contains(where: { $0 != nil })
    }

    @discardableResult
    func undoLastLetter() -> Bool {
        guard phase == .playing,
              let index = rows[currentRow].lastIndex(where: { $0 != nil }) else { return false }
        rows[currentRow][index] = nil
        return true
    }

    func clearCurrentRow() {
        guard phase == .playing else { return }
        rows[currentRow] = Array(repeating: nil, count: wordLength)
    }

    @discardableResult
    func removeLetter(at index: Int) -> Character? {
        guard phase == .playing, rows[currentRow].indices.contains(index) else { return nil }
        let letter = rows[currentRow][index]
        rows[currentRow][index] = nil
        return letter
    }

    func evaluate(_ guess: [Character]) -> [LetterState] {
        var result = [LetterState](repeating: .absent, count: guess.count)
        var unmatched: [Character: Int] = [:]

        for index in target.indices where guess[index] != target[index] {
            unmatched[target[index], default: 0] += 1
        }
        for index in guess.indices where guess[index] == target[index] {
            result[index] = .correct
        }
        for index in guess.indices where result[index] != .correct {
            let letter = guess[index]
            if let remaining = unmatched[letter], remaining > 0 {
                result[index] = .present
                unmatched[letter] = remaining - 1
            }
        }
        return result
    }

    @discardableResult
    func scoreCurrentRow() -> Bool {
        guard phase == .playing, isCurrentRowFull else { return false }
        let guess = rows[currentRow].compactMap { $0 }
        states[currentRow] = evaluate(guess)
        return guess == target
    }

    func finishTurn(solved: Bool) {
        guard phase == .playing else { return }
        if solved {
            didWin = true
            phase = .finished
            return
        }
        wrongGuesses += 1
        if currentRow + 1 >= rowCount {
            didWin = false
            phase = .finished
        } else {
            currentRow += 1
        }
    }

    var stars: Int {
        guard didWin else { return 0 }
        if wrongGuesses == 0 && elapsed <= difficulty.fastTime { return 3 }
        if elapsed <= difficulty.steadyTime || wrongGuesses <= 1 { return 2 }
        return 1
    }

    var summary: GameSummary {
        GameSummary(
            didWin: didWin,
            word: targetWord,
            hint: hint,
            stars: stars,
            elapsed: elapsed,
            guessesUsed: guessesUsed,
            wrongGuesses: wrongGuesses,
            difficulty: difficulty
        )
    }
}

struct GameSummary: Hashable {
    let didWin: Bool
    let word: String
    let hint: String
    let stars: Int
    let elapsed: TimeInterval
    let guessesUsed: Int
    let wrongGuesses: Int
    let difficulty: Difficulty
}

extension TimeInterval {
    var clockText: String {
        let total = Int(rounded())
        if total < 60 { return "\(total)s" }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
