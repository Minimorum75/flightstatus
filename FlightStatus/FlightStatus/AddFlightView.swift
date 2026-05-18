import SwiftUI

struct AddFlightView: View {
    @EnvironmentObject var vm: FlightViewModel
    @Environment(\.dismiss) private var dismiss

    var type: TrackingType

    @State private var flightNumber = ""
    @State private var origin = ""
    @State private var destination = ""
    @State private var isAdding = false
    @State private var errorMsg: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(type == .flightNumber ? "Track a Flight" : "Track a Route")
                .font(.headline)

            if type == .flightNumber {
                flightNumberForm
            } else {
                routeForm
            }

            if let err = errorMsg {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.escape)
                Button("Track") { submit() }
                    .keyboardShortcut(.return)
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSubmit || isAdding)
                if isAdding { ProgressView().controlSize(.small) }
            }
        }
        .padding(24)
        .frame(width: 320)
    }

    // MARK: - Forms

    private var flightNumberForm: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Flight Number")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextField("e.g. AA123, UA456, DL789", text: $flightNumber)
                .textFieldStyle(.roundedBorder)
                .onSubmit { submit() }
            Text("Enter the IATA flight code (airline prefix + number).")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private var routeForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Origin Airport")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("IATA code, e.g. JFK", text: $origin)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: origin) { origin = String($0.uppercased().filter { $0.isLetter }.prefix(3)) }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Destination Airport")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("IATA code, e.g. LAX", text: $destination)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: destination) { destination = String($0.uppercased().filter { $0.isLetter }.prefix(3)) }
                    .onSubmit { submit() }
            }
        }
    }

    // MARK: - Logic

    private var canSubmit: Bool {
        if type == .flightNumber {
            let stripped = flightNumber.trimmingCharacters(in: .whitespaces)
            return stripped.count >= 3
        } else {
            return origin.count == 3 && destination.count == 3 && origin != destination
        }
    }

    private func submit() {
        guard canSubmit else { return }
        isAdding = true
        errorMsg = nil
        Task {
            if type == .flightNumber {
                await vm.add(flightNumber: flightNumber)
            } else {
                await vm.add(origin: origin, destination: destination)
            }
            isAdding = false
            dismiss()
        }
    }
}

