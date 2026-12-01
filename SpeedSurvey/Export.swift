import Foundation
import SwiftUI
import UIKit

enum Export {
    static func summaryText(for survey: Survey) -> String {
        var lines: [String] = []
        lines.append(survey.title)
        lines.append("Date: \(Fmt.dateTime.string(from: survey.startedAt))")
        lines.append("Measured distance: \(survey.distanceText)")
        let unit = survey.speedUnit.symbol
        if let s = survey.stats {
            lines.append("Vehicles: \(s.count)")
            lines.append("Average speed: \(Fmt.speed(s.mean)) \(unit)")
            lines.append("15th percentile: \(Fmt.speed(s.p15)) \(unit)")
            lines.append("85th percentile: \(Fmt.speed(s.p85)) \(unit)")
            lines.append("Minimum: \(Fmt.speed(s.minimum)) \(unit)")
            lines.append("Maximum: \(Fmt.speed(s.maximum)) \(unit)")
        } else {
            lines.append("Vehicles: 0")
        }
        lines.append("")
        lines.append("Per-vehicle speeds are in the attached CSV file.")
        return lines.joined(separator: "\n")
    }

    static func csv(for survey: Survey) -> String {
        let unit = survey.speedUnit.symbol
        var rows: [[String]] = [
            ["Title", survey.title],
            ["Date", Fmt.dateTime.string(from: survey.startedAt)],
            ["Measured distance", survey.distanceText],
        ]
        if let s = survey.stats {
            rows += [
                ["Vehicles", "\(s.count)"],
                ["Average (\(unit))", Fmt.speed(s.mean)],
                ["15th percentile (\(unit))", Fmt.speed(s.p15)],
                ["85th percentile (\(unit))", Fmt.speed(s.p85)],
                ["Minimum (\(unit))", Fmt.speed(s.minimum)],
                ["Maximum (\(unit))", Fmt.speed(s.maximum)],
            ]
        } else {
            rows.append(["Vehicles", "0"])
        }
        rows.append([])
        rows.append(["Vehicle", "Time", "Elapsed (s)", "Speed (\(unit))"])
        for (index, record) in survey.records.enumerated() {
            rows.append([
                "\(index + 1)",
                Fmt.time.string(from: record.timestamp),
                Fmt.seconds(record.elapsed),
                Fmt.speed(survey.speed(of: record)),
            ])
        }
        return rows.map { $0.map(escape).joined(separator: ",") }.joined(separator: "\n") + "\n"
    }

    /// Writes the CSV to a temporary file named after the survey title.
    static func csvFile(for survey: Survey) -> URL? {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(safeFileName(survey.title))
            .appendingPathExtension("csv")
        do {
            try csv(for: survey).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    private static func escape(_ field: String) -> String {
        if field.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" }) {
            return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return field
    }

    private static func safeFileName(_ title: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\?%*|\"<>:")
        let cleaned = title.components(separatedBy: invalid).joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Speed Survey" : cleaned
    }
}

/// Text item that also supplies an email subject line.
final class SummaryItemSource: NSObject, UIActivityItemSource {
    let subject: String
    let text: String

    init(subject: String, text: String) {
        self.subject = subject
        self.text = text
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        text
    }

    func activityViewController(_ activityViewController: UIActivityViewController,
                                itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        text
    }

    func activityViewController(_ activityViewController: UIActivityViewController,
                                subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        subject
    }
}

/// Wraps the standard iOS share sheet (Mail, Messages, Save to Files, AirDrop...).
struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
