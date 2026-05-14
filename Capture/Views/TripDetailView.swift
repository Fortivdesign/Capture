import SwiftUI
import SwiftData
import PhotosUI

struct TripDetailView: View {
    @Bindable var trip: Trip
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var presentingPhoto: Photo?
    @State private var showingFriendPicker = false
    @State private var showingDeleteConfirm = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    friendsRow

                    if trip.photos.isEmpty {
                        EmptyStateView(
                            emoji: "📸",
                            title: "Inga minnen än",
                            message: "Lägg till bilder och fånga roliga citat från resan."
                        )
                        .padding(.top, 8)
                    } else {
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(trip.photosByNewest) { photo in
                                Button {
                                    presentingPhoto = photo
                                } label: {
                                    PolaroidTile(photo: photo)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }

            VStack {
                Spacer()
                addPhotoButton
            }
        }
        .navigationTitle(trip.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showingFriendPicker = true
                    } label: {
                        Label("Bjud in vänner", systemImage: "person.crop.circle.badge.plus")
                    }
                    Button(role: .destructive) {
                        showingDeleteConfirm = true
                    } label: {
                        Label("Radera resa", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(item: $presentingPhoto) { photo in
            PhotoDetailView(photo: photo)
        }
        .sheet(isPresented: $showingFriendPicker) {
            FriendPickerView(
                selected: Binding(
                    get: { Set(trip.friends.map(\.id)) },
                    set: { newSet in
                        let descriptor = FetchDescriptor<Friend>()
                        if let all = try? context.fetch(descriptor) {
                            trip.friends = all.filter { newSet.contains($0.id) }
                            try? context.save()
                        }
                    }
                )
            )
        }
        .confirmationDialog("Radera resan?", isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button("Radera", role: .destructive) {
                context.delete(trip)
                try? context.save()
                dismiss()
            }
            Button("Avbryt", role: .cancel) {}
        } message: {
            Text("Det här tar bort resan och alla bilder i albumet.")
        }
        .onChange(of: pickerItems) { _, newItems in
            Task { await handlePicked(newItems) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(trip.emoji).font(.largeTitle)
                VStack(alignment: .leading, spacing: 2) {
                    Text(trip.destination.isEmpty ? trip.title : trip.destination)
                        .font(.displayMedium)
                        .foregroundStyle(Theme.inkPrimary)
                    Text(trip.dateRangeLabel)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            if !trip.notes.isEmpty {
                Text(trip.notes)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.inkSecondary)
                    .padding(.top, 4)
            }
        }
        .padding(.top, 4)
    }

    private var friendsRow: some View {
        HStack(spacing: 10) {
            if trip.friends.isEmpty {
                Button {
                    showingFriendPicker = true
                } label: {
                    Label("Bjud in vänner", systemImage: "person.crop.circle.badge.plus")
                        .font(.bodyEmphasized)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(Theme.accentSoft, in: Capsule())
                        .foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
            } else {
                AvatarStack(friends: trip.friends, size: 34, maxVisible: 6)
                Text("\(trip.friends.count) på resan")
                    .font(.captionEmphasized)
                    .foregroundStyle(Theme.inkSecondary)
                Spacer()
                Button {
                    showingFriendPicker = true
                } label: {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.title3)
                        .foregroundStyle(Theme.accent)
                }
            }
        }
    }

    private var addPhotoButton: some View {
        PhotosPicker(
            selection: $pickerItems,
            maxSelectionCount: 10,
            matching: .images
        ) {
            HStack(spacing: 8) {
                Image(systemName: "camera.fill")
                Text("Lägg till minne")
            }
            .font(.bodyEmphasized)
            .foregroundStyle(.white)
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .background(Theme.accent, in: Capsule())
            .shadow(color: Theme.accent.opacity(0.4), radius: 18, x: 0, y: 10)
        }
        .padding(.bottom, 18)
    }

    private func handlePicked(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self) {
                let photo = Photo(imageData: data)
                photo.trip = trip
                context.insert(photo)
            }
        }
        try? context.save()
        await MainActor.run { pickerItems = [] }
    }
}
