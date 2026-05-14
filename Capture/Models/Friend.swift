import Foundation
import SwiftData

@Model
final class Friend {
    @Attribute(.unique) var id: UUID
    var name: String
    var handle: String
    var colorSeed: Int
    var createdAt: Date

    var trips: [Trip] = []

    init(name: String, handle: String = "") {
        self.id = UUID()
        self.name = name
        self.handle = handle
        self.colorSeed = Int.random(in: 0..<6)
        self.createdAt = .now
    }

    var initials: String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
}
