import SwiftUI

enum BoardSpace {
    static let name = "wordtrace.board"
    static var coordinateSpace: NamedCoordinateSpace { .named(name) }
}

struct SlotID: Hashable {
    let row: Int
    let index: Int
}

extension View {
    func reportSlotFrame(_ id: SlotID, into frames: Binding<[SlotID: CGRect]>) -> some View {
        onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: BoardSpace.coordinateSpace)
        } action: { frame in
            frames.wrappedValue[id] = frame
        }
    }
}

struct DragPayload: Equatable {
    var letter: Character
    var location: CGPoint
}

enum SlotHitTesting {
    static let snapMargin: CGFloat = 26

    static func slot(at point: CGPoint, inRow row: Int, frames: [SlotID: CGRect]) -> Int? {
        let candidates = frames.filter { $0.key.row == row }

        if let direct = candidates.first(where: { $0.value.contains(point) })?.key {
            return direct.index
        }

        let reachable = candidates.compactMap { id, frame -> (index: Int, distance: CGFloat)? in
            let centre = CGPoint(x: frame.midX, y: frame.midY)
            let distance = hypot(point.x - centre.x, point.y - centre.y)
            let reach = max(frame.width, frame.height) / 2 + snapMargin
            return distance <= reach ? (id.index, distance) : nil
        }
        return reachable.min { $0.distance < $1.distance }?.index
    }
}
