import SwiftUI

struct GameView: View {
    let difficulty: Difficulty
    let onFinish: (GameSummary) -> Void

    @Environment(AppSettings.self) private var settings

    @State private var game: GameState
    @State private var slotFrames: [SlotID: CGRect] = [:]
    @State private var drag: DragPayload?
    @State private var hoveredSlot: Int?

    @State private var revealingRow: Int?
    @State private var revealedCount = 0
    @State private var flippingIndex: Int?
    @State private var isRevealing = false

    @State private var startDate = Date()

    @State private var pickUpTicks = 0
    @State private var dropTicks = 0

    private let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")

    init(difficulty: Difficulty, onFinish: @escaping (GameSummary) -> Void) {
        self.difficulty = difficulty
        self.onFinish = onFinish
        _game = State(initialValue: GameState(difficulty: difficulty))
    }

    var body: some View {
        GeometryReader { proxy in
            let bank = bankTileSize(in: proxy.size)

            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                    GeometryReader { boardProxy in
                        guessBoard(slotSize: boardSlotSize(in: boardProxy.size))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                    actionRow
                        .padding(.horizontal, 20)
                        .padding(.bottom, 14)

                    letterBank(tileSize: bank)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                }

                if let drag {
                    DraggingTile(letter: drag.letter, size: bank * 1.25)
                        .position(drag.location)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .coordinateSpace(.named(BoardSpace.name))
        }
        .background { Theme.screenBackground }
        .sensoryFeedback(trigger: pickUpTicks) { _, _ in
            settings.hapticsEnabled ? .selection : nil
        }
        .sensoryFeedback(trigger: dropTicks) { _, _ in
            settings.hapticsEnabled ? .impact(weight: .medium) : nil
        }
        .navigationBarBackButtonHidden(isRevealing)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .task { await runTimer() }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text(game.hint)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .accessibilityLabel("Hint. \(game.hint)")

            HStack(spacing: 10) {
                pill(
                    icon: "target",
                    text: "\(game.guessesLeft) left",
                    tint: game.guessesLeft <= 1 ? Theme.present : Theme.textSecondary
                )
                .accessibilityLabel("\(game.guessesLeft) guesses remaining")

                pill(icon: "clock", text: game.elapsed.clockText, tint: Theme.textSecondary)
                    .accessibilityLabel("Time \(game.elapsed.clockText)")

                Spacer()

                Text(difficulty.title.uppercased())
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(Theme.accent)
                    .accessibilityLabel("Difficulty \(difficulty.title)")
            }
        }
    }

    private func pill(icon: String, text: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Theme.surface, in: Capsule())
    }

    private func guessBoard(slotSize: CGFloat) -> some View {
        VStack(spacing: 8) {
            ForEach(0..<game.rowCount, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(0..<game.wordLength, id: \.self) { index in
                        slotView(row: row, index: index, size: slotSize)
                    }
                }
                .opacity(row > game.currentRow ? 0.45 : 1)
            }
        }
    }

    @ViewBuilder
    private func slotView(row: Int, index: Int, size: CGFloat) -> some View {
        let isActive = game.isActive(row: row)
        let letter = game.rows[row][index]

        LetterSlot(
            letter: letter,
            state: displayState(row: row, index: index),
            isActiveRow: isActive,
            isHighlighted: isActive && !isRevealing && hoveredSlot == index && drag != nil,
            isFlipping: revealingRow == row && flippingIndex == index,
            size: size
        )
        .reportSlotFrame(SlotID(row: row, index: index), into: $slotFrames)
        .contentShape(Rectangle())
        .onTapGesture {
            guard isActive, !isRevealing, letter != nil else { return }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                game.removeLetter(at: index)
            }
            pickUpTicks += 1
            settings.playTap()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Row \(row + 1), position \(index + 1)")
        .accessibilityValue(slotAccessibilityValue(row: row, index: index))
        .accessibilityHint(isActive && letter != nil ? "Double tap to take this letter back" : "")
    }

    private func displayState(row: Int, index: Int) -> LetterState {
        if row == revealingRow {
            return index < revealedCount ? game.states[row][index] : .pending
        }
        return game.states[row][index]
    }

    private func slotAccessibilityValue(row: Int, index: Int) -> String {
        guard let letter = game.rows[row][index] else { return "Empty" }
        let state = displayState(row: row, index: index)
        return state == .pending ? String(letter) : "\(letter), \(state.accessibilityDescription)"
    }

    private var checkButton: some View {
        Button {
            Task { await check() }
        } label: {
            Text("Check")
                .font(.title3.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.plain)
        .background(canCheck ? Theme.accent : Theme.surface,
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .foregroundStyle(canCheck ? Color.white : Theme.textSecondary)
        .disabled(!canCheck)
        .animation(.easeOut(duration: 0.2), value: canCheck)
        .accessibilityHint(canCheck ? "Checks your guess" : "Fill every slot first")
    }

    private var canCheck: Bool { game.isCurrentRowFull && !isRevealing }

    private var actionRow: some View {
        HStack(spacing: 10) {
            iconButton(
                systemImage: "arrow.uturn.backward",
                title: "Undo",
                hint: "Takes back the last letter you placed",
                enabled: canEditRow
            ) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    game.undoLastLetter()
                }
                pickUpTicks += 1
                settings.playTap()
            }

            iconButton(
                systemImage: "trash",
                title: "Clear",
                hint: "Empties this guess so you can start it over",
                enabled: canEditRow
            ) {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                    game.clearCurrentRow()
                }
                pickUpTicks += 1
                settings.playTap()
            }

            checkButton
        }
    }

    private var canEditRow: Bool {
        game.phase == .playing && !isRevealing && game.hasLettersInCurrentRow
    }

    private func iconButton(
        systemImage: String,
        title: String,
        hint: String,
        enabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: systemImage)
                    .font(.headline)
                Text(title)
                    .font(.caption2.weight(.semibold))
            }
            .frame(width: 64, height: 56)
        }
        .buttonStyle(.plain)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Theme.stroke, lineWidth: 1)
        }
        .foregroundStyle(enabled ? Theme.textPrimary : Theme.textSecondary.opacity(0.4))
        .disabled(!enabled)
        .animation(.easeOut(duration: 0.2), value: enabled)
        .accessibilityLabel(title)
        .accessibilityHint(hint)
    }

    private func check() async {
        guard canCheck else { return }

        let row = game.currentRow
        isRevealing = true
        revealingRow = row
        revealedCount = 0

        let solved = game.scoreCurrentRow()

        for index in 0..<game.wordLength {
            withAnimation(.easeIn(duration: 0.17)) { flippingIndex = index }
            try? await Task.sleep(for: .milliseconds(170))
            revealedCount = index + 1
            withAnimation(.easeOut(duration: 0.17)) { flippingIndex = nil }
            try? await Task.sleep(for: .milliseconds(110))
        }

        try? await Task.sleep(for: .milliseconds(220))

        game.elapsed = Date().timeIntervalSince(startDate)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            game.finishTurn(solved: solved)
        }
        isRevealing = false

        if game.phase == .finished {
            onFinish(game.summary)
        } else {
            revealingRow = nil
            revealedCount = 0
        }
    }

    private func letterBank(tileSize: CGFloat) -> some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
            spacing: 8
        ) {
            ForEach(alphabet, id: \.self) { letter in
                bankTile(letter, size: tileSize)
            }
        }
    }

    private func bankTile(_ letter: Character, size: CGFloat) -> some View {
        LetterTile(
            letter: letter,
            isBeingDragged: drag?.letter == letter,
            size: size
        )
        .gesture(dragGesture(for: letter))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Letter \(letter)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Drag onto a slot, or double tap to fill the next empty slot")
        .accessibilityAction {
            guard canInteract else { return }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                game.placeInFirstEmptySlot(letter)
            }
            dropTicks += 1
            settings.playTap()
        }
    }

    private func dragGesture(for letter: Character) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: BoardSpace.coordinateSpace)
            .onChanged { value in
                guard canInteract else { return }
                if drag == nil {
                    pickUpTicks += 1
                    settings.playTap()
                }
                drag = DragPayload(letter: letter, location: value.location)
                hoveredSlot = SlotHitTesting.slot(at: value.location, inRow: game.currentRow, frames: slotFrames)
            }
            .onEnded { value in
                defer {
                    drag = nil
                    hoveredSlot = nil
                }
                guard canInteract else { return }
                guard let index = SlotHitTesting.slot(at: value.location, inRow: game.currentRow, frames: slotFrames) else { return }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.68)) {
                    game.place(letter, at: index)
                }
                dropTicks += 1
                settings.playTap()
            }
    }

    private var canInteract: Bool { game.phase == .playing && !isRevealing }

    private func runTimer() async {
        startDate = Date()
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(200))
            guard game.phase == .playing else { continue }
            game.elapsed = Date().timeIntervalSince(startDate)
        }
    }

    private func boardSlotSize(in size: CGSize) -> CGFloat {
        let spacing: CGFloat = 8
        let rows = CGFloat(game.rowCount)
        let columns = CGFloat(game.wordLength)

        let byHeight = (size.height - spacing * (rows - 1)) / rows
        let byWidth = (size.width - spacing * (columns - 1)) / columns
        return max(24, min(58, min(byWidth, byHeight)))
    }

    private func bankTileSize(in size: CGSize) -> CGFloat {
        let spacing: CGFloat = 8
        let rows: CGFloat = 4

        let byWidth = (size.width - 40 - spacing * 6) / 7
        let byHeight = (size.height * 0.24 - spacing * (rows - 1)) / rows
        return max(28, min(48, min(byWidth, byHeight)))
    }
}
#Preview {
    NavigationStack {
        GameView(difficulty: .medium) { _ in }
    }
    .environment(AppSettings())
}
