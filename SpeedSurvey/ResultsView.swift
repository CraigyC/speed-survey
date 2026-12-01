import SwiftUI

struct ResultsView: View {
    @EnvironmentObject private var store: SurveyStore

    @State private var survey: Survey
    /// True when shown straight after a session (offers a Done button).
    let isNewSurvey: Bool
    let onDone: (() -> Void)?

    @State private var shareItems: ShareItems?
    @State private var showDiscardConfirm = false
    @State private var savedBanner = false

    init(survey: Survey, isNewSurvey: Bool = false, onDone: (() -> Void)? = nil) {
        _survey = State(initialValue: survey)
        self.isNewSurvey = isNewSurvey
        self.onDone = onDone
    }

    private struct ShareItems: Identifiable {
        let id = UUID()
        let items: [Any]
    }

    private var unit: String { survey.speedUnit.symbol }

    private var hasUnsavedChanges: Bool {
        guard let saved = store.surveys.first(where: { $0.id == survey.id }) else { return true }
        return saved != survey
    }

    var body: some View {
        Form {
            Section("Title") {
                TextField("Survey title", text: $survey.title)
                    .font(.headline)
            }

            Section("Results") {
                if let s = survey.stats {
                    statRow("Vehicles", "\(s.count)")
                    statRow("Average speed", "\(Fmt.speed(s.mean)) \(unit)", bold: true)
                    statRow("15th percentile", "\(Fmt.speed(s.p15)) \(unit)", bold: true)
                    statRow("85th percentile", "\(Fmt.speed(s.p85)) \(unit)", bold: true)
                    statRow("Minimum", "\(Fmt.speed(s.minimum)) \(unit)")
                    statRow("Maximum", "\(Fmt.speed(s.maximum)) \(unit)")
                } else {
                    Text("No vehicles were recorded.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Survey") {
                statRow("Date", Fmt.dateTime.string(from: survey.startedAt))
                statRow("Measured distance", survey.distanceText)
            }

            if !survey.records.isEmpty {
                Section("Speed per vehicle") {
                    HStack {
                        Text("#").frame(width: 36, alignment: .leading)
                        Text("Time")
                        Spacer()
                        Text("Elapsed").frame(width: 70, alignment: .trailing)
                        Text(unit).frame(width: 70, alignment: .trailing)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                    ForEach(Array(survey.records.enumerated()), id: \.element.id) { index, record in
                        HStack {
                            Text("\(index + 1)").frame(width: 36, alignment: .leading)
                            Text(Fmt.time.string(from: record.timestamp))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(Fmt.seconds(record.elapsed)) s")
                                .frame(width: 70, alignment: .trailing)
                                .foregroundStyle(.secondary)
                            Text(Fmt.speed(survey.speed(of: record)))
                                .bold()
                                .frame(width: 70, alignment: .trailing)
                        }
                        .monospacedDigit()
                    }
                }
            }
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isNewSurvey {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        if hasUnsavedChanges {
                            showDiscardConfirm = true
                        } else {
                            onDone?()
                        }
                    }
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button {
                    save()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .labelStyle(.titleAndIcon)
                }
                .disabled(!hasUnsavedChanges)

                Spacer()

                Button {
                    share()
                } label: {
                    Label("Send", systemImage: "square.and.arrow.up")
                        .labelStyle(.titleAndIcon)
                }
            }
        }
        .overlay(alignment: .top) {
            if savedBanner {
                Text("Saved")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(.thinMaterial, in: Capsule())
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .confirmationDialog("Results not saved", isPresented: $showDiscardConfirm, titleVisibility: .visible) {
            Button("Save & Close") {
                save()
                onDone?()
            }
            Button("Close Without Saving", role: .destructive) { onDone?() }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(item: $shareItems) { share in
            ActivityView(items: share.items)
                .presentationDetents([.medium, .large])
        }
    }

    private func statRow(_ label: String, _ value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .fontWeight(bold ? .bold : .regular)
                .monospacedDigit()
        }
    }

    private func normaliseTitle() {
        let trimmed = survey.title.trimmingCharacters(in: .whitespacesAndNewlines)
        survey.title = trimmed.isEmpty ? "Speed Survey " + Fmt.dateTime.string(from: survey.startedAt) : trimmed
    }

    private func save() {
        normaliseTitle()
        store.save(survey)
        withAnimation { savedBanner = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { savedBanner = false }
        }
    }

    private func share() {
        normaliseTitle()
        var items: [Any] = [SummaryItemSource(subject: survey.title, text: Export.summaryText(for: survey))]
        if let file = Export.csvFile(for: survey) {
            items.append(file)
        }
        shareItems = ShareItems(items: items)
    }
}
