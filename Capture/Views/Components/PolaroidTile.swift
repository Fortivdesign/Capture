import SwiftUI

struct PolaroidTile: View {
    let photo: Photo

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Rectangle()
                    .fill(Theme.inkPrimary.opacity(0.05))
                if let image = photo.uiImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "photo")
                        .font(.title)
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .clipped()

            VStack(spacing: 2) {
                if !photo.caption.isEmpty {
                    Text(photo.caption)
                        .font(.system(.footnote, design: .rounded).weight(.medium))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(1)
                }
                if !photo.quote.isEmpty {
                    Text("“\(photo.quote)”")
                        .font(.system(.caption2, design: .serif).italic())
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 6)
            .padding(.bottom, 6)
        }
        .padding(6)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 6)
        .rotationEffect(.degrees(photo.rotationSeed))
    }
}
