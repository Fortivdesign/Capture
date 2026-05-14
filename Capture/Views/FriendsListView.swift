import SwiftUI
import SwiftData

struct FriendsListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Friend.name)]) private var friends: [Friend]
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if friends.isEmpty {
                    EmptyStateView(
                        emoji: "🧑‍🤝‍🧑",
                        title: "Inga vänner än",
                        message: "Lägg till resekompisarna så kan de följa med på äventyren.",
                        actionTitle: "Lägg till vän",
                        action: { showingAdd = true }
                    )
                } else {
                    List {
                        ForEach(friends) { friend in
                            HStack(spacing: 12) {
                                AvatarView(friend: friend, size: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(friend.name)
                                        .font(.bodyEmphasized)
                                    if !friend.handle.isEmpty {
                                        Text("@\(friend.handle)")
                                            .font(.caption)
                                            .foregroundStyle(Theme.inkSecondary)
                                    }
                                    Text("\(friend.trips.count) gemensam\(friend.trips.count == 1 ? "" : "ma") resor")
                                        .font(.caption)
                                        .foregroundStyle(Theme.inkSecondary)
                                }
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Color.white)
                        }
                        .onDelete(perform: delete)
                    }
                    .scrollContentBackground(.hidden)
                    .background(Theme.background)
                }
            }
            .navigationTitle("Vänner")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.title3)
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddFriendView()
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            context.delete(friends[index])
        }
        try? context.save()
    }
}

struct AddFriendView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var handle: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Vem är vännen?") {
                    TextField("Namn", text: $name)
                        .font(.bodyEmphasized)
                    TextField("Användarnamn (frivilligt)", text: $handle)
                        .textInputAutocapitalization(.never)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Ny vän")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Avbryt") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Lägg till") {
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        let friend = Friend(name: trimmed, handle: handle.trimmingCharacters(in: .whitespaces))
                        context.insert(friend)
                        try? context.save()
                        dismiss()
                    }
                    .font(.bodyEmphasized)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

struct FriendPickerView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\Friend.name)]) private var friends: [Friend]
    @Binding var selected: Set<UUID>

    @State private var showingAddFriend = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if friends.isEmpty {
                    EmptyStateView(
                        emoji: "👋",
                        title: "Inga vänner än",
                        message: "Lägg till en vän först, så kan du bjuda in dem.",
                        actionTitle: "Lägg till vän",
                        action: { showingAddFriend = true }
                    )
                } else {
                    List {
                        ForEach(friends) { friend in
                            Button {
                                toggle(friend)
                            } label: {
                                HStack(spacing: 12) {
                                    AvatarView(friend: friend, size: 40)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(friend.name)
                                            .font(.bodyEmphasized)
                                            .foregroundStyle(Theme.inkPrimary)
                                        if !friend.handle.isEmpty {
                                            Text("@\(friend.handle)")
                                                .font(.caption)
                                                .foregroundStyle(Theme.inkSecondary)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: selected.contains(friend.id) ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(selected.contains(friend.id) ? Theme.accent : Theme.inkSecondary.opacity(0.5))
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.white)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(Theme.background)
                }
            }
            .navigationTitle("Bjud in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Klar") { dismiss() }
                        .font(.bodyEmphasized)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddFriend = true
                    } label: {
                        Image(systemName: "person.crop.circle.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddFriend) {
                AddFriendView()
            }
        }
    }

    private func toggle(_ friend: Friend) {
        if selected.contains(friend.id) {
            selected.remove(friend.id)
        } else {
            selected.insert(friend.id)
        }
    }
}
