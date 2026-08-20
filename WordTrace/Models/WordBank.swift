import Foundation

struct WordEntry: Hashable {
    let word: String
    let hint: String
}

enum WordBank {
    private static let fourLetter: [WordEntry] = [
        WordEntry(word: "LAMP", hint: "It gives light in a room."),
        WordEntry(word: "KITE", hint: "You fly it in the wind."),
        WordEntry(word: "FROG", hint: "A small green animal that jumps."),
        WordEntry(word: "SALT", hint: "White powder you put on food."),
        WordEntry(word: "MOON", hint: "It shines in the sky at night."),
        WordEntry(word: "CAKE", hint: "A sweet food for birthdays."),
        WordEntry(word: "SHIP", hint: "A very big boat."),
        WordEntry(word: "GOLD", hint: "A shiny yellow metal."),
        WordEntry(word: "NEST", hint: "The home a bird builds."),
        WordEntry(word: "LEAF", hint: "A green part of a tree."),
        WordEntry(word: "DESK", hint: "A table you study at."),
        WordEntry(word: "ROPE", hint: "A thick, strong string."),
        WordEntry(word: "SNOW", hint: "White and cold. It falls in winter."),
        WordEntry(word: "BELL", hint: "It rings when class ends."),
        WordEntry(word: "WOLF", hint: "A wild animal like a big dog."),
        WordEntry(word: "CORN", hint: "A yellow food you can pop."),
        WordEntry(word: "FIRE", hint: "It is hot and it burns."),
        WordEntry(word: "MASK", hint: "You wear it to cover your face."),
        WordEntry(word: "DUSK", hint: "The time when the sun goes down."),
        WordEntry(word: "JAZZ", hint: "A kind of music with trumpets."),
    ]

    private static let fiveLetter: [WordEntry] = [
        WordEntry(word: "PIANO", hint: "It has black and white keys."),
        WordEntry(word: "RIVER", hint: "Water that flows to the sea."),
        WordEntry(word: "CLOUD", hint: "It is white and floats in the sky."),
        WordEntry(word: "BREAD", hint: "You use it to make a sandwich."),
        WordEntry(word: "TIGER", hint: "A big cat with orange stripes."),
        WordEntry(word: "LEMON", hint: "A yellow fruit that tastes sour."),
        WordEntry(word: "BEACH", hint: "Sand next to the sea."),
        WordEntry(word: "GHOST", hint: "A scary white thing in stories."),
        WordEntry(word: "ROBOT", hint: "A machine that moves by itself."),
        WordEntry(word: "SMILE", hint: "You do this when you are happy."),
        WordEntry(word: "CANDY", hint: "Small sweet food in a wrapper."),
        WordEntry(word: "STORM", hint: "Bad weather with rain and thunder."),
        WordEntry(word: "KNIFE", hint: "You use it to cut food."),
        WordEntry(word: "OCEAN", hint: "A very, very big sea."),
        WordEntry(word: "PILOT", hint: "The person who flies a plane."),
        WordEntry(word: "BRUSH", hint: "You use it to clean your teeth."),
        WordEntry(word: "MAPLE", hint: "A tree. Its leaf is on Canada's flag."),
        WordEntry(word: "CHESS", hint: "A board game with a king and queen."),
        WordEntry(word: "PIXEL", hint: "One tiny dot on a screen."),
        WordEntry(word: "GLASS", hint: "You drink water from it."),
    ]

    private static let sixLetter: [WordEntry] = [
        WordEntry(word: "GARDEN", hint: "A place where you grow plants."),
        WordEntry(word: "ROCKET", hint: "It flies up into space."),
        WordEntry(word: "PENCIL", hint: "You write with it and can erase."),
        WordEntry(word: "CASTLE", hint: "A big stone home for a king."),
        WordEntry(word: "BRIDGE", hint: "You cross a river on it."),
        WordEntry(word: "WINTER", hint: "The coldest season of the year."),
        WordEntry(word: "CAMERA", hint: "You use it to take photos."),
        WordEntry(word: "ISLAND", hint: "Land with water all around it."),
        WordEntry(word: "MARKET", hint: "A place to buy and sell things."),
        WordEntry(word: "SILVER", hint: "A shiny grey metal. Second place."),
        WordEntry(word: "PUZZLE", hint: "A game where you fit pieces in."),
        WordEntry(word: "FOREST", hint: "A big place with many trees."),
        WordEntry(word: "GUITAR", hint: "An instrument with six strings."),
        WordEntry(word: "PLANET", hint: "Earth and Mars are both this."),
        WordEntry(word: "TUNNEL", hint: "A road that goes under the ground."),
        WordEntry(word: "YELLOW", hint: "The colour of a banana."),
        WordEntry(word: "DRAGON", hint: "A big animal in stories. It makes fire."),
        WordEntry(word: "MIRROR", hint: "You look in it to see your face."),
        WordEntry(word: "ORANGE", hint: "It is a fruit and a colour."),
        WordEntry(word: "TICKET", hint: "You buy one to watch a movie."),
    ]

    static func entries(for difficulty: Difficulty) -> [WordEntry] {
        switch difficulty {
        case .easy: fourLetter
        case .medium: fiveLetter
        case .hard: sixLetter
        }
    }

    static func random(for difficulty: Difficulty, excluding previous: String? = nil) -> WordEntry {
        let pool = entries(for: difficulty)
        let filtered = pool.filter { $0.word != previous?.uppercased() }
        return (filtered.isEmpty ? pool : filtered).randomElement()
            ?? WordEntry(word: "LAMP", hint: "It gives light in a room.")
    }
}
