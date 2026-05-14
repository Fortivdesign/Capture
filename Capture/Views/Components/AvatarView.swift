import SwiftUI

struct AvatarView: View {
    let friend: Friend
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Theme.avatarColor(for: friend.colorSeed),
                            Theme.avatarColor(for: friend.colorSeed + 1).opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(friend.initials.isEmpty ? "?" : friend.initials)
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(Color.white, lineWidth: 2))
    }
}

struct AvatarStack: View {
    let friends: [Friend]
    var size: CGFloat = 30
    var maxVisible: Int = 4

    var body: some View {
        let visible = Array(friends.prefix(maxVisible))
        let overflow = max(0, friends.count - maxVisible)

        HStack(spacing: -size * 0.35) {
            ForEach(visible) { friend in
                AvatarView(friend: friend, size: size)
            }
            if overflow > 0 {
                ZStack {
                    Circle()
                        .fill(Theme.inkPrimary.opacity(0.85))
                    Text("+\(overflow)")
                        .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: size, height: size)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
            }
        }
    }
}
