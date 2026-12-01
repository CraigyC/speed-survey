import Foundation

/// Persists saved surveys as JSON in the app's Documents folder.
final class SurveyStore: ObservableObject {
    @Published private(set) var surveys: [Survey] = []

    private let fileURL: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = docs.appendingPathComponent("surveys.json")
        load()
    }

    func isSaved(_ survey: Survey) -> Bool {
        surveys.contains { $0.id == survey.id }
    }

    func save(_ survey: Survey) {
        if let index = surveys.firstIndex(where: { $0.id == survey.id }) {
            surveys[index] = survey
        } else {
            surveys.insert(survey, at: 0)
        }
        persist()
    }

    func delete(at offsets: IndexSet) {
        surveys.remove(atOffsets: offsets)
        persist()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode([Survey].self, from: data) {
            surveys = decoded.sorted { $0.startedAt > $1.startedAt }
        }
    }

    private func persist() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        do {
            let data = try encoder.encode(surveys)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            print("Failed to save surveys: \(error)")
        }
    }
}
