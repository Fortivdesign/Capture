import SwiftUI
import SwiftData

struct NewTripView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\Friend.name)]) private var allFriends: [Friend]

    @State private var title: String = ""
    @State private var destination: String = ""
    @State private var emoji: String = "✈️"
    @State private var startDate: Date = .now
    @State private var hasEndDate: Bool = false
    @State private var endDate: Date = .now.addingTimeInterval(60 * 60 * 24 * 7)
    @State private var notes: String = ""
    @State private var selectedFriendIDs: Set<UUID> = []
    @State private var showingFriendPicker = false

    private let emojiOptions = ["✈️", "🏖️", "🗻", "🏛️", "🏝️", "🎒", "🚗", "🚂", "🌅", "🌃", "🍝", "🍣"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Vad ska du kalla resan?", text: $title)
                        .font(.bodyEmphasized)
                    TextField("Vart bär det av?", text: $destination)

                    HStack {
                        Text("Symbol")
                        Spacer()
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(emojiOptions, id: \.self) { e in
                                    Button {
                                        emoji = e
                                    } label: {
                                        Text(e)
                                            .font(.title2)
                                            .frame(width: 40, height: 40)
                                            .background(
                                                Circle().fill(
                                                    emoji == e ? Theme.accentSoft : Color.clear
                                                )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Resa")
                }

                Section("När?") {
                    DatePicker("Start", selection: $startDate, displayedComponents: .date)
                    Toggle("Lägg till slutdatum", isOn: $hasEndDate.animation())
                    if hasEndDate {
                        DatePicker("Slut", selection: $endDate, in: startDate..., displayedComponents: .date)
                    }
                }

                Section("Vänner med på resan") {
                    if selectedFriendIDs.isEmpty {
                        Button {
                            showingFriendPicker = true
                        } label: {
                            Label("Bjud in vänner", systemImage: "person.crop.circle.badge.plus")
                                .foregroundStyle(Theme.accent)
                        }
                    } else {
                        let selectedFriends = allFriends.filter { selectedFriendIDs.contains($0.id) }
                        ForEach(selectedFriends) { friend in
                            HStack {
                                AvatarView(friend: friend, size: 32)
                                Text(friend.name)
                                Spacer()
                                Button {
                                    selectedFriendIDs.remove(friend.id)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red.opacity(0.7))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Button {
                            showingFriendPicker = true
                        } label: {
                            Label("Bjud in fler", systemImage: "plus")
                                .foregroundStyle(Theme.accent)
                        }
                    }
                }

                Section("Anteckningar") {
                    TextField("Något kul att minnas?", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Ny resa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Avbryt") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skapa", action: save)
                        .font(.bodyEmphasized)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .sheet(isPresented: $showingFriendPicker) {
                FriendPickerView(selected: $selectedFriendIDs)
            }
        }
    }

    private func save() {
        let trip = Trip(
            title: title.trimmingCharacters(in: .whitespaces),
            destination: destination.trimmingCharacters(in: .whitespaces),
            emoji: emoji,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil,
            notes: notes
        )
        let chosen = allFriends.filter { selectedFriendIDs.contains($0.id) }
        trip.friends = chosen
        context.insert(trip)
        try? context.save()
        dismiss()
    }
}
