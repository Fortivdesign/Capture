import SwiftUI

struct TripCard: View {
    let trip: Trip

    private var coverPhoto: Photo? { trip.photosByNewest.first }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                cover
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                Text(trip.emoji)
                    .font(.system(size: 28))
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
                    .padding(12)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(trip.title)
                    .font(.displaySmall)
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.caption)
                    Text(trip.destination)
                        .font(.system(.subheadline, design: .rounded))
                }
                .foregroundStyle(Theme.inkSecondary)

                HStack {
                    Text(trip.dateRangeLabel)
                        .font(.captionEmphasized)
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    if !trip.friends.isEmpty {
                        AvatarStack(friends: trip.friends, size: 24, maxVisible: 4)
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 4)
            .padding(.top, 14)
            .padding(.bottom, 4)
        }
        .card(padding: 12, cornerRadius: 26)
    }

    @ViewBuilder
    private var cover: some View {
        if let image = coverPhoto?.uiImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            LinearGradient(
                colors: gradientForDestination(),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private func gradientForDestination() -> [Color] {
        let palette: [[Color]] = [
            [Theme.accent, Theme.sunshine],
            [Theme.sky, Theme.lavender],
            [Theme.mint, Theme.sky],
            [Theme.blush, Theme.accent],
            [Theme.lavender, Theme.blush]
        ]
        let index = abs(trip.destination.hashValue) % palette.count
        return palette[index]
    }
}
