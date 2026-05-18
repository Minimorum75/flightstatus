import SwiftUI

struct FlightRowView: View {
    let flight: Flight

    private let timeFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Airline + flight number + status badge
            HStack(alignment: .center, spacing: 6) {
                Text(flight.flightNumber)
                    .font(.system(.callout, design: .monospaced).bold())
                Text(flight.airline)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                StatusBadge(status: flight.status)
            }

            // Route
            HStack(spacing: 4) {
                Text(flight.origin.iataCode)
                    .font(.system(.caption, design: .monospaced).bold())
                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(flight.destination.iataCode)
                    .font(.system(.caption, design: .monospaced).bold())
                Text("·")
                    .foregroundStyle(.tertiary)
                Text("\(flight.origin.city) → \(flight.destination.city)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            // Times row
            HStack(spacing: 16) {
                timeBlock(label: "Dep", scheduled: flight.scheduledDeparture,
                          actual: flight.actualDeparture, delay: flight.delayMinutes)
                timeBlock(label: "Arr", scheduled: flight.scheduledArrival,
                          actual: flight.actualArrival, delay: nil)
                Spacer()
                if let gate = flight.departureGate {
                    infoTag("Gate", gate)
                }
                if let ac = flight.aircraft {
                    infoTag("", ac)
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.leading, 4)
    }

    private func timeBlock(label: String, scheduled: Date?, actual: Date?, delay: Int?) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(width: 24, alignment: .leading)
            if let t = actual ?? scheduled {
                Text(timeFmt.string(from: t))
                    .font(.system(.caption, design: .monospaced))
            } else {
                Text("--:--")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }
            if let d = delay, d > 0 {
                Text("+\(d)m")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
    }

    private func infoTag(_ label: String, _ value: String) -> some View {
        HStack(spacing: 2) {
            if !label.isEmpty {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Text(value)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 2)
        .background(Color(.quaternaryLabelColor).opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

// MARK: - Status badge

struct StatusBadge: View {
    let status: FlightStatus

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: status.systemImage)
                .font(.caption2)
            Text(status.rawValue)
                .font(.caption2.weight(.medium))
        }
        .foregroundStyle(status.color)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(status.color.opacity(0.12))
        .clipShape(Capsule())
    }
}
