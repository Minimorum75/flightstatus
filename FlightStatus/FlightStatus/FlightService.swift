import Foundation

// MARK: - Protocol

protocol FlightServiceProtocol {
    func fetchFlight(number: String) async throws -> [Flight]
    func fetchRoute(origin: String, destination: String) async throws -> [Flight]
}

// MARK: - Mock Service

class MockFlightService: FlightServiceProtocol {

    private static let airports: [Airport] = [
        Airport(iataCode: "JFK", city: "New York"),
        Airport(iataCode: "LAX", city: "Los Angeles"),
        Airport(iataCode: "ORD", city: "Chicago"),
        Airport(iataCode: "ATL", city: "Atlanta"),
        Airport(iataCode: "DFW", city: "Dallas"),
        Airport(iataCode: "DEN", city: "Denver"),
        Airport(iataCode: "SFO", city: "San Francisco"),
        Airport(iataCode: "SEA", city: "Seattle"),
        Airport(iataCode: "MIA", city: "Miami"),
        Airport(iataCode: "BOS", city: "Boston"),
        Airport(iataCode: "LHR", city: "London"),
        Airport(iataCode: "CDG", city: "Paris"),
        Airport(iataCode: "FRA", city: "Frankfurt"),
        Airport(iataCode: "NRT", city: "Tokyo"),
        Airport(iataCode: "SYD", city: "Sydney"),
        Airport(iataCode: "DXB", city: "Dubai"),
        Airport(iataCode: "AMS", city: "Amsterdam"),
        Airport(iataCode: "YYZ", city: "Toronto"),
    ]

    private static let airlines: [String: String] = [
        "AA": "American Airlines", "UA": "United Airlines",
        "DL": "Delta Air Lines",   "WN": "Southwest Airlines",
        "AS": "Alaska Airlines",   "B6": "JetBlue Airways",
        "NK": "Spirit Airlines",   "F9": "Frontier Airlines",
        "BA": "British Airways",   "AF": "Air France",
        "LH": "Lufthansa",         "EK": "Emirates",
        "QF": "Qantas",            "AC": "Air Canada",
        "KL": "KLM",               "SQ": "Singapore Airlines",
    ]

    func fetchFlight(number: String) async throws -> [Flight] {
        try await Task.sleep(nanoseconds: 400_000_000)
        let upper = number.uppercased()
        let prefix = String(upper.prefix(while: { $0.isLetter }))
        let airline = Self.airlines[prefix] ?? "Unknown Airline"
        let airport = Self.airports.randomElement()!
        var pool = Self.airports.filter { $0.iataCode != airport.iataCode }
        let dest = pool.randomElement()!
        return [makeFlight(id: upper, number: upper, airline: airline, origin: airport, destination: dest)]
    }

    func fetchRoute(origin: String, destination: String) async throws -> [Flight] {
        try await Task.sleep(nanoseconds: 500_000_000)
        let originAirport = Self.airports.first { $0.iataCode == origin.uppercased() }
            ?? Airport(iataCode: origin.uppercased(), city: origin.uppercased())
        let destAirport = Self.airports.first { $0.iataCode == destination.uppercased() }
            ?? Airport(iataCode: destination.uppercased(), city: destination.uppercased())

        let airlineKeys = Array(Self.airlines.keys)
        let count = Int.random(in: 2...5)
        return (0..<count).map { i in
            let key = airlineKeys[i % airlineKeys.count]
            let num = "\(key)\(Int.random(in: 100...999))"
            return makeFlight(id: "\(num)-\(i)", number: num,
                              airline: Self.airlines[key]!,
                              origin: originAirport, destination: destAirport)
        }
    }

    private func makeFlight(id: String, number: String, airline: String,
                             origin: Airport, destination: Airport) -> Flight {
        let now = Date()
        let depOffset = TimeInterval.random(in: -7200...3600)
        let duration = TimeInterval.random(in: 3600...18000)
        let sched = now.addingTimeInterval(depOffset)
        let schedArr = sched.addingTimeInterval(duration)
        let status = randomStatus(depOffset: depOffset)
        let delay: Int? = status == .delayed ? Int.random(in: 20...180) : nil

        return Flight(
            id: id,
            flightNumber: number,
            airline: airline,
            origin: origin,
            destination: destination,
            status: status,
            scheduledDeparture: sched,
            actualDeparture: status == .active || status == .landed ? sched.addingTimeInterval(Double(delay ?? 0) * 60) : nil,
            scheduledArrival: schedArr,
            actualArrival: status == .landed ? schedArr.addingTimeInterval(Double(delay ?? 0) * 60) : nil,
            departureGate: "\(["A","B","C","D"].randomElement()!)\(Int.random(in: 1...40))",
            arrivalGate: "\(["A","B","C","D"].randomElement()!)\(Int.random(in: 1...40))",
            delayMinutes: delay,
            aircraft: ["Boeing 737", "Airbus A320", "Boeing 777", "Airbus A380",
                       "Boeing 787", "Airbus A350", "Embraer 175"].randomElement(),
            lastUpdated: now
        )
    }

    private func randomStatus(depOffset: TimeInterval) -> FlightStatus {
        // departed >2h ago → likely landed
        if depOffset < -7200 { return [.landed, .landed, .landed, .delayed].randomElement()! }
        // departed recently → en route or delayed
        if depOffset < 0 { return [.active, .active, .delayed].randomElement()! }
        // future departure
        let pool: [FlightStatus] = [.scheduled, .scheduled, .scheduled, .delayed, .cancelled]
        return pool.randomElement()!
    }
}

// MARK: - Real API stub (AviationStack)
//
// To use a real API, replace MockFlightService with AviationStackService below,
// set your API key in FlightViewModel, and update FlightService in FlightViewModel.
//
// class AviationStackService: FlightServiceProtocol {
//     private let apiKey: String
//     private let session = URLSession.shared
//     private let base = URL(string: "http://api.aviationstack.com/v1")!
//
//     init(apiKey: String) { self.apiKey = apiKey }
//
//     func fetchFlight(number: String) async throws -> [Flight] {
//         var url = base.appendingPathComponent("flights")
//         url.append(queryItems: [
//             URLQueryItem(name: "access_key", value: apiKey),
//             URLQueryItem(name: "flight_iata", value: number),
//         ])
//         let (data, _) = try await session.data(from: url)
//         let resp = try JSONDecoder().decode(AviationStackResponse.self, from: data)
//         return resp.data.map { $0.toFlight() }
//     }
//
//     func fetchRoute(origin: String, destination: String) async throws -> [Flight] {
//         var url = base.appendingPathComponent("flights")
//         url.append(queryItems: [
//             URLQueryItem(name: "access_key", value: apiKey),
//             URLQueryItem(name: "dep_iata", value: origin),
//             URLQueryItem(name: "arr_iata", value: destination),
//         ])
//         let (data, _) = try await session.data(from: url)
//         let resp = try JSONDecoder().decode(AviationStackResponse.self, from: data)
//         return resp.data.map { $0.toFlight() }
//     }
// }
