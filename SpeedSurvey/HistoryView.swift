import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: SurveyStore

    var body: some View {
        List {
            if store.surveys.isEmpty {
                Text("No saved surveys yet.")
                    .foregroundStyle(.secondary)
            }
            ForEach(store.surveys) { survey in
                NavigationLink {
                    ResultsView(survey: survey)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(survey.title)
                            .font(.headline)
                        HStack {
                            Text(Fmt.dateTime.string(from: survey.startedAt))
                            Spacer()
                            if let s = survey.stats {
                                Text("\(s.count) vehicles · 85th \(Fmt.speed(s.p85)) \(survey.speedUnit.symbol)")
                            } else {
                                Text("0 vehicles")
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { store.delete(at: $0) }
        }
        .navigationTitle("Saved Surveys")
        .toolbar {
            if !store.surveys.isEmpty {
                EditButton()
            }
        }
    }
}
