import SwiftUI

struct EmptyStateView: View {
    let emoji: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            Text(emoji)
                .font(.system(size: 56))
                .padding(.bottom, 4)

            Text(title)
                .font(.displaySmall)
                .foregroundStyle(Theme.inkPrimary)
                .multilineTextAlignment(.center)

            Text(message)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.bodyEmphasized)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 22)
                        .background(Theme.accent, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
        }
        .padding(28)
    }
}
