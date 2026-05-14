import SwiftUI
import SwiftData

struct PhotoDetailView: View {
    @Bindable var photo: Photo
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var editingCaption: String = ""
    @State private var editingQuote: String = ""
    @State private var isEditing: Bool = false
    @State private var showingDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let img = photo.uiImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        if isEditing {
                            captionEditor
                        } else {
                            captionDisplay
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(formattedDate)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Klar") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            startEditing()
                        } label: {
                            Label(isEditing ? "Sluta redigera" : "Redigera", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Radera bild", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .confirmationDialog("Radera bilden?", isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
                Button("Radera", role: .destructive) {
                    context.delete(photo)
                    try? context.save()
                    dismiss()
                }
                Button("Avbryt", role: .cancel) {}
            }
        }
    }

    private var captionDisplay: some View {
        VStack(alignment: .leading, spacing: 16) {
            if photo.caption.isEmpty && photo.quote.isEmpty {
                Button {
                    startEditing()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "text.bubble")
                        Text("Lägg till caption eller citat")
                    }
                    .font(.bodyEmphasized)
                    .foregroundStyle(Theme.accent)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            } else {
                if !photo.caption.isEmpty {
                    Text(photo.caption)
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(Theme.inkPrimary)
                }
                if !photo.quote.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "quote.opening")
                            .foregroundStyle(Theme.accent)
                        Text(photo.quote)
                            .font(.system(.title3, design: .serif).italic())
                            .foregroundStyle(Theme.inkPrimary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Theme.sunshine.opacity(0.18))
                    )
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "person.fill")
                Text("Tillagd av \(photo.addedByName)")
            }
            .font(.captionEmphasized)
            .foregroundStyle(Theme.inkSecondary)
        }
    }

    private var captionEditor: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Caption")
                    .font(.captionEmphasized)
                    .foregroundStyle(Theme.inkSecondary)
                TextField("Vad hände i den här bilden?", text: $editingCaption, axis: .vertical)
                    .lineLimit(1...3)
                    .padding(12)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Citat")
                    .font(.captionEmphasized)
                    .foregroundStyle(Theme.inkSecondary)
                TextField("Sa nån nått kul?", text: $editingQuote, axis: .vertical)
                    .lineLimit(1...3)
                    .padding(12)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
            }

            HStack {
                Button("Avbryt") {
                    isEditing = false
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.inkSecondary)
                Spacer()
                Button {
                    photo.caption = editingCaption
                    photo.quote = editingQuote
                    try? context.save()
                    isEditing = false
                } label: {
                    Text("Spara")
                        .font(.bodyEmphasized)
                        .foregroundStyle(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 18)
                        .background(Theme.accent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func startEditing() {
        editingCaption = photo.caption
        editingQuote = photo.quote
        isEditing = true
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: photo.takenAt)
    }
}
