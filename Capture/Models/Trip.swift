import Foundation
import SwiftData

@Model
final class Trip {
    @Attribute(.unique) var id: UUID
    var title: String
    var destination: String
    var emoji: String
    var startDate: Date
    var endDate: Date?
    var notes: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Photo.trip)
    var photos: [Photo] = []

    @Relationship(deleteRule: .nullify, inverse: \Friend.trips)
    var friends: [Friend] = []

    init(
        title: String,
        destination: String,
        emoji: String = "✈️",
        startDate: Date = .now,
        endDate: Date? = nil,
        notes: String = ""
    ) {
        self.id = UUID()
        self.title = title
        self.destination = destination
        self.emoji = emoji
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.createdAt = .now
    }

    var photosByNewest: [Photo] {
        photos.sorted { $0.takenAt > $1.takenAt }
    }

    var dateRangeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: startDate)
        guard let endDate else { return start }
        let yearFormatter = DateFormatter()
        yearFormatter.dateFormat = "MMM d, yyyy"
        return "\(start) – \(yearFormatter.string(from: endDate))"
    }
}
