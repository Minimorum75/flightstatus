import Foundation
import Combine
import AppKit

@MainActor
class FlightViewModel: ObservableObject {
    @Published var trackedItems: [TrackedItem] = []
    @Published var isRefreshing = false

    private let service: FlightServiceProtocol = MockFlightService()
    private var refreshTimer: Timer?
    private let persistenceKey = "trackedItems"
    private static let refreshInterval: TimeInterval = 60

    init() {
        load()
        startTimer()
        if !trackedItems.isEmpty {
            Task { await refreshAll() }
        }
    }

    // MARK: - CRUD

    func add(flightNumber: String) async {
        let q = flightNumber.uppercased().trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty, !trackedItems.contains(where: { $0.query == q && $0.type == .flightNumber }) else { return }
        var item = TrackedItem(type: .flightNumber, query: q)
        item.isLoading = true
        trackedItems.append(item)
        await refresh(&trackedItems[trackedItems.count - 1])
    }

    func add(origin: String, destination: String) async {
        let q = "\(origin.uppercased())-\(destination.uppercased())"
        guard !trackedItems.contains(where: { $0.query == q && $0.type == .route }) else { return }
        var item = TrackedItem(type: .route, query: q)
        item.isLoading = true
        trackedItems.append(item)
        await refresh(&trackedItems[trackedItems.count - 1])
    }

    func remove(_ item: TrackedItem) {
        trackedItems.removeAll { $0.id == item.id }
        save()
    }

    func refreshAll() async {
        isRefreshing = true
        await withTaskGroup(of: Void.self) { group in
            for i in trackedItems.indices {
                group.addTask { [weak self] in
                    guard let self else { return }
                    await self.refresh(&self.trackedItems[i])
                }
            }
        }
        isRefreshing = false
    }

    // MARK: - Status bar icon hint

    var overallWorstStatus: FlightStatus {
        let statuses = trackedItems.map { $0.worstStatus }
        if statuses.contains(.cancelled) { return .cancelled }
        if statuses.contains(.delayed) { return .delayed }
        if statuses.contains(.active) { return .active }
        if statuses.contains(.landed) { return .landed }
        if statuses.contains(.scheduled) { return .scheduled }
        return .unknown
    }

    // MARK: - Private

    private func refresh(_ item: inout TrackedItem) async {
        let id = item.id
        guard let idx = trackedItems.firstIndex(where: { $0.id == id }) else { return }
        trackedItems[idx].isLoading = true
        trackedItems[idx].error = nil
        do {
            let flights: [Flight]
            if trackedItems[idx].type == .flightNumber {
                flights = try await service.fetchFlight(number: trackedItems[idx].query)
            } else {
                let parts = trackedItems[idx].query.split(separator: "-")
                guard parts.count == 2 else { throw FetchError.invalidQuery }
                flights = try await service.fetchRoute(origin: String(parts[0]), destination: String(parts[1]))
            }
            guard let i = trackedItems.firstIndex(where: { $0.id == id }) else { return }
            trackedItems[i].flights = flights
            trackedItems[i].lastRefreshed = Date()
            trackedItems[i].isLoading = false
        } catch {
            guard let i = trackedItems.firstIndex(where: { $0.id == id }) else { return }
            trackedItems[i].error = error.localizedDescription
            trackedItems[i].isLoading = false
        }
        save()
    }

    private func startTimer() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: Self.refreshInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in await self.refreshAll() }
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(trackedItems) else { return }
        UserDefaults.standard.set(data, forKey: persistenceKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: persistenceKey),
              let items = try? JSONDecoder().decode([TrackedItem].self, from: data) else { return }
        trackedItems = items
    }

    enum FetchError: Error {
        case invalidQuery
    }
}
