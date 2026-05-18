import Foundation
import SwiftUI

enum FlightStatus: String, Codable, CaseIterable {
    case scheduled = "Scheduled"
    case active = "En Route"
    case landed = "Landed"
    case cancelled = "Cancelled"
    case delayed = "Delayed"
    case unknown = "Unknown"

    var color: Color {
        switch self {
        case .scheduled: return .blue
        case .active: return .green
        case .landed: return Color(.systemGray)
        case .cancelled: return .red
        case .delayed: return .orange
        case .unknown: return Color(.systemGray)
        }
    }

    var systemImage: String {
        switch self {
        case .scheduled: return "clock"
        case .active: return "airplane"
        case .landed: return "airplane.arrival"
        case .cancelled: return "xmark.circle.fill"
        case .delayed: return "clock.badge.exclamationmark.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

struct Airport: Codable, Equatable {
    var iataCode: String
    var city: String

    var display: String { "\(iataCode) – \(city)" }
}

struct Flight: Identifiable, Codable, Equatable {
    var id: String
    var flightNumber: String
    var airline: String
    var origin: Airport
    var destination: Airport
    var status: FlightStatus
    var scheduledDeparture: Date?
    var actualDeparture: Date?
    var scheduledArrival: Date?
    var actualArrival: Date?
    var departureGate: String?
    var arrivalGate: String?
    var delayMinutes: Int?
    var aircraft: String?
    var lastUpdated: Date

    var effectiveDeparture: Date? { actualDeparture ?? scheduledDeparture }
    var effectiveArrival: Date? { actualArrival ?? scheduledArrival }

    var delayText: String? {
        guard let mins = delayMinutes, mins > 0 else { return nil }
        if mins < 60 { return "+\(mins)m" }
        let h = mins / 60, m = mins % 60
        return m == 0 ? "+\(h)h" : "+\(h)h\(m)m"
    }
}

enum TrackingType: String, Codable {
    case flightNumber
    case route
}

struct TrackedItem: Identifiable, Codable {
    var id: UUID
    var type: TrackingType
    var query: String       // e.g. "AA123" or "JFK-LAX"
    var flights: [Flight]
    var isLoading: Bool
    var error: String?
    var lastRefreshed: Date?

    init(type: TrackingType, query: String) {
        self.id = UUID()
        self.type = type
        self.query = query.uppercased().trimmingCharacters(in: .whitespaces)
        self.flights = []
        self.isLoading = false
    }

    enum CodingKeys: String, CodingKey {
        case id, type, query, flights, lastRefreshed
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        type = try c.decode(TrackingType.self, forKey: .type)
        query = try c.decode(String.self, forKey: .query)
        flights = (try? c.decode([Flight].self, forKey: .flights)) ?? []
        lastRefreshed = try? c.decode(Date.self, forKey: .lastRefreshed)
        isLoading = false
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(type, forKey: .type)
        try c.encode(query, forKey: .query)
        try c.encode(flights, forKey: .flights)
        try c.encodeIfPresent(lastRefreshed, forKey: .lastRefreshed)
    }

    var displayTitle: String {
        if type == .flightNumber { return query }
        let parts = query.split(separator: "-")
        return parts.count == 2 ? "\(parts[0]) → \(parts[1])" : query
    }

    var worstStatus: FlightStatus {
        let statuses = flights.map { $0.status }
        if statuses.contains(.cancelled) { return .cancelled }
        if statuses.contains(.delayed) { return .delayed }
        if statuses.contains(.active) { return .active }
        if statuses.contains(.landed) { return .landed }
        if statuses.contains(.scheduled) { return .scheduled }
        return .unknown
    }
}
