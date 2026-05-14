import Foundation
import SwiftData
import SwiftUI

@Model
final class Photo {
    @Attribute(.unique) var id: UUID
    @Attribute(.externalStorage) var imageData: Data
    var caption: String
    var quote: String
    var takenAt: Date
    var rotationSeed: Double
    var addedByName: String

    var trip: Trip?

    init(
        imageData: Data,
        caption: String = "",
        quote: String = "",
        takenAt: Date = .now,
        addedByName: String = "You"
    ) {
        self.id = UUID()
        self.imageData = imageData
        self.caption = caption
        self.quote = quote
        self.takenAt = takenAt
        self.rotationSeed = Double.random(in: -2.5...2.5)
        self.addedByName = addedByName
    }

    var uiImage: UIImage? {
        UIImage(data: imageData)
    }
}
