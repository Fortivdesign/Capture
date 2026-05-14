import SwiftUI
import SwiftData

struct TripsListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Trip.startDate, order: .reverse)]) private var trips: [Trip]
    @State private var showingNewTrip = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if trips.isEmpty {
                    EmptyStateView(
                        emoji: "🗺️",
                        title: "Dags att börja resa",
                        message: "Skapa din första resa och samla minnen med dina vänner.",
                        actionTitle: "Skapa resa",
                        action: { showingNewTrip = true }
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 18) {
                            ForEach(trips) { trip in
                                NavigationLink(value: trip) {
                                    TripCard(trip: trip)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                        .padding(.bottom, 28)
                    }
                }
            }
            .navigationTitle("Mina resor")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewTrip = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
            .navigationDestination(for: Trip.self) { trip in
                TripDetailView(trip: trip)
            }
            .sheet(isPresented: $showingNewTrip) {
                NewTripView()
            }
        }
    }
}
