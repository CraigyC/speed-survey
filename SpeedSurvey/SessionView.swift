import SwiftUI
import UIKit

struct SessionView: View {
    let config: SessionConfig
    let onFinish: (Survey) -> Void
    let onDiscard: () -> Void

    private struct PendingTiming {
        let wallClock: Date
        let uptime: TimeInterval
    }

    @State private var startedAt = Date()
    @State private var records: [VehicleRecord] = []
    @State private var pending: PendingTiming?
    @State private var isPressed = false
    @State private var message: String?
    @State private var showEndOptions = false

    /// Second taps closer together than this are treated as an accidental double tap.
    private let minimumElapsed: TimeInterval = 0.1

    private var surveySoFar: Survey {
        Survey(title: "",
               startedAt: startedAt,
               endedAt: Date(),
               distance: config.distance,
               distanceUnit: config.distanceUnit,
               speedUnit: config.speedUnit,
               records: records)
    }

    var body: some View {
        VStack(spacing: 16) {
            header
            statusLine
            timingButton
            deleteButton
        }
        .padding()
        .background(Color(.systemBackground))
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .confirmationDialog("End survey?", isPresented: $showEndOptions, titleVisibility: .visible) {
            Button("End & Show Results") { finish() }
            Button("Discard Survey", role: .destructive) { onDiscard() }
            Button("Keep Surveying", role: .cancel) {}
        } message: {
            if pending != nil {
                Text("The vehicle currently being timed will not be recorded.")
            }
        }
    }

    // MARK: - Subviews

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Vehicles")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(records.count)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Button {
                    showEndOptions = true
                } label: {
                    Text("End Session")
                        .font(.headline)
                }
                .buttonStyle(.bordered)
                Text("Distance \(Fmt.number(config.distance)) \(config.distanceUnit.symbol)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statusLine: some View {
        VStack(spacing: 4) {
            if let last = records.last {
                Text("Last: \(Fmt.speed(surveySoFar.speed(of: last))) \(config.speedUnit.symbol)")
                    .font(.title2.bold())
                    .monospacedDigit()
            } else {
                Text("No vehicles yet")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            Text(message ?? " ")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var timingButton: some View {
        let timing = pending != nil
        let colour: Color = timing ? .orange : .green

        return ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(colour.gradient)
                .opacity(isPressed ? 0.7 : 1)

            VStack(spacing: 12) {
                Text(timing ? "POINT 2" : "POINT 1")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                Text(timing ? "Tap when the vehicle\ncrosses the second point"
                            : "Tap when a vehicle\ncrosses the first point")
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                if let pending {
                    TimelineView(.periodic(from: .now, by: 0.1)) { _ in
                        Text(Fmt.seconds(ProcessInfo.processInfo.systemUptime - pending.uptime) + " s")
                            .font(.system(size: 34, weight: .bold, design: .monospaced))
                    }
                }
            }
            .foregroundStyle(.white)
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scaleEffect(isPressed ? 0.98 : 1)
        .animation(.easeOut(duration: 0.08), value: isPressed)
        .contentShape(Rectangle())
        // Register on touch-down (not release) so timing is as accurate as possible.
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isPressed else { return }
                    isPressed = true
                    handleTap()
                }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { handleTap() }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            deleteLast()
        } label: {
            Label(pending != nil ? "Cancel Current Vehicle" : "Delete Last Record",
                  systemImage: pending != nil ? "xmark.circle" : "arrow.uturn.backward")
                .font(.title3.bold())
                .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.bordered)
        .tint(.red)
        .disabled(pending == nil && records.isEmpty)
    }

    // MARK: - Actions

    private func handleTap() {
        let now = ProcessInfo.processInfo.systemUptime

        if let start = pending {
            let elapsed = now - start.uptime
            guard elapsed >= minimumElapsed else { return }
            let record = VehicleRecord(timestamp: start.wallClock, elapsed: elapsed)
            records.append(record)
            pending = nil
            message = "Vehicle \(records.count): \(Fmt.seconds(elapsed)) s"
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            pending = PendingTiming(wallClock: Date(), uptime: now)
            message = "Timing vehicle \(records.count + 1)…"
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }

    private func deleteLast() {
        if pending != nil {
            pending = nil
            message = "Timing cancelled"
        } else if let last = records.popLast() {
            let speed = Fmt.speed(surveySoFar.speed(of: last))
            message = "Deleted vehicle \(records.count + 1) (\(speed) \(config.speedUnit.symbol))"
        }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    private func finish() {
        var survey = surveySoFar
        survey.endedAt = Date()
        survey.title = "Speed Survey " + Fmt.dateTime.string(from: startedAt)
        onFinish(survey)
    }
}
