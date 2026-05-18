import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: FlightViewModel
    @State private var showAddSheet = false
    @State private var addType: TrackingType = .flightNumber

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if vm.trackedItems.isEmpty {
                emptyState
            } else {
                itemList
            }
            Divider()
            footer
        }
        .frame(width: 400)
        .sheet(isPresented: $showAddSheet) {
            AddFlightView(type: addType)
                .environmentObject(vm)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Label("Flight Tracker", systemImage: "airplane")
                .font(.headline)
            Spacer()
            Button {
                addType = .flightNumber
                showAddSheet = true
            } label: {
                Label("Flight", systemImage: "plus")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .help("Track a flight number")

            Button {
                addType = .route
                showAddSheet = true
            } label: {
                Label("Route", systemImage: "arrow.triangle.swap")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .help("Track a route")

            Button {
                Task { await vm.refreshAll() }
            } label: {
                if vm.isRefreshing {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .buttonStyle(.borderless)
            .help("Refresh all")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No flights tracked")
                .font(.headline)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                Button("+ Flight Number") {
                    addType = .flightNumber
                    showAddSheet = true
                }
                Button("+ Route") {
                    addType = .route
                    showAddSheet = true
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    // MARK: - Item list

    private var itemList: some View {
        List {
            let flights = vm.trackedItems.filter { $0.type == .flightNumber }
            let routes  = vm.trackedItems.filter { $0.type == .route }

            if !flights.isEmpty {
                Section("By Flight Number") {
                    ForEach(flights) { item in
                        TrackedItemRow(item: item)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) { vm.remove(item) } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                    }
                }
            }

            if !routes.isEmpty {
                Section("By Route") {
                    ForEach(routes) { item in
                        TrackedItemRow(item: item)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) { vm.remove(item) } label: {
                                    Label("Remove", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.inset)
        .frame(maxHeight: 440)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Text("Auto-refreshes every 60s")
                .font(.caption2)
                .foregroundStyle(.tertiary)
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
                .buttonStyle(.borderless)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }
}

// MARK: - Tracked item row (expandable)

struct TrackedItemRow: View {
    var item: TrackedItem
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack {
                    Image(systemName: item.worstStatus.systemImage)
                        .foregroundStyle(item.worstStatus.color)
                        .frame(width: 18)

                    Text(item.displayTitle)
                        .font(.system(.body, design: .monospaced).bold())

                    if item.isLoading {
                        ProgressView().controlSize(.mini).padding(.leading, 4)
                    } else if let err = item.error {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .help(err)
                    }

                    Spacer()

                    if !item.flights.isEmpty {
                        Text("\(item.flights.count) flight\(item.flights.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)
            .padding(.vertical, 4)

            if expanded {
                Divider().padding(.vertical, 4)
                if item.flights.isEmpty && !item.isLoading {
                    Text("No flight data available")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 4)
                } else {
                    ForEach(item.flights) { flight in
                        FlightRowView(flight: flight)
                        if flight.id != item.flights.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
    }
}
