import SwiftUI

struct SetupView: View {
    @EnvironmentObject private var store: SurveyStore

    @AppStorage("distance") private var distance: Double = 30
    @AppStorage("distanceUnit") private var distanceUnit: DistanceUnit = .metres
    @AppStorage("speedUnit") private var speedUnit: SpeedUnit = .mph

    @State private var activeSession: SessionConfig?
    @FocusState private var distanceFocused: Bool

    private var distanceIsValid: Bool { distance > 0 && distance.isFinite }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Distance")
                        Spacer()
                        TextField("Distance", value: $distance, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused($distanceFocused)
                            .frame(maxWidth: 120)
                        Text(distanceUnit.symbol)
                            .foregroundStyle(.secondary)
                    }
                    Picker("Distance unit", selection: $distanceUnit) {
                        ForEach(DistanceUnit.allCases) { unit in
                            Text(unit.label).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Distance between the two points")
                } footer: {
                    if !distanceIsValid {
                        Text("Enter a distance greater than zero.")
                            .foregroundStyle(.red)
                    }
                }

                Section("Report speeds in") {
                    Picker("Speed unit", selection: $speedUnit) {
                        ForEach(SpeedUnit.allCases) { unit in
                            Text(unit.symbol).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button {
                        distanceFocused = false
                        activeSession = SessionConfig(distance: distance,
                                                      distanceUnit: distanceUnit,
                                                      speedUnit: speedUnit)
                    } label: {
                        Label("Start Survey", systemImage: "play.fill")
                            .font(.title3.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!distanceIsValid)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section("How it works") {
                    Text("Tap the big button the moment a vehicle crosses the first point, then tap it again when it crosses the second point. Each pair of taps records one vehicle.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Section {
                    NavigationLink {
                        HistoryView()
                    } label: {
                        Label("Saved Surveys (\(store.surveys.count))", systemImage: "folder")
                    }
                }
            }
            .navigationTitle("Speed Survey")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { distanceFocused = false }
                }
            }
            .fullScreenCover(item: $activeSession) { config in
                SessionFlowView(config: config) {
                    activeSession = nil
                }
                .environmentObject(store)
            }
        }
    }
}

/// Runs the timing session, then shows its results inside the same full-screen cover.
struct SessionFlowView: View {
    let config: SessionConfig
    let onClose: () -> Void

    @State private var finishedSurvey: Survey?

    var body: some View {
        if let survey = finishedSurvey {
            NavigationStack {
                ResultsView(survey: survey, isNewSurvey: true, onDone: onClose)
            }
        } else {
            SessionView(config: config,
                        onFinish: { finishedSurvey = $0 },
                        onDiscard: onClose)
        }
    }
}
