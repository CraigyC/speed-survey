import Foundation

// MARK: - Units

enum DistanceUnit: String, Codable, CaseIterable, Identifiable {
    case metres
    case feet

    var id: String { rawValue }
    var symbol: String { self == .metres ? "m" : "ft" }
    var label: String { self == .metres ? "Metres" : "Feet" }
    var metresPerUnit: Double { self == .metres ? 1.0 : 0.3048 }
}

enum SpeedUnit: String, Codable, CaseIterable, Identifiable {
    case mph
    case kmh
    case ms

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .mph: return "mph"
        case .kmh: return "km/h"
        case .ms: return "m/s"
        }
    }

    /// Multiply a speed in metres per second by this to convert.
    var perMetrePerSecond: Double {
        switch self {
        case .mph: return 2.236_936_292_054_402
        case .kmh: return 3.6
        case .ms: return 1.0
        }
    }
}

// MARK: - Session configuration

struct SessionConfig: Identifiable, Hashable {
    let id = UUID()
    var distance: Double
    var distanceUnit: DistanceUnit
    var speedUnit: SpeedUnit
}

// MARK: - Records

struct VehicleRecord: Codable, Identifiable, Hashable {
    var id = UUID()
    /// Wall-clock time the vehicle passed the first point.
    var timestamp: Date
    /// Seconds between passing the first and second point.
    var elapsed: TimeInterval
}

struct Survey: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var startedAt: Date
    var endedAt: Date
    var distance: Double
    var distanceUnit: DistanceUnit
    var speedUnit: SpeedUnit
    var records: [VehicleRecord]

    var distanceMetres: Double { distance * distanceUnit.metresPerUnit }

    func speed(of record: VehicleRecord) -> Double {
        guard record.elapsed > 0 else { return 0 }
        return distanceMetres / record.elapsed * speedUnit.perMetrePerSecond
    }

    var speeds: [Double] { records.map(speed(of:)) }

    var stats: SpeedStats? { SpeedStats(speeds: speeds) }

    var distanceText: String { "\(Fmt.number(distance)) \(distanceUnit.symbol)" }
}

// MARK: - Statistics

struct SpeedStats: Equatable {
    let count: Int
    let mean: Double
    let minimum: Double
    let maximum: Double
    let median: Double
    let p15: Double
    let p85: Double

    init?(speeds: [Double]) {
        guard !speeds.isEmpty else { return nil }
        let sorted = speeds.sorted()
        count = sorted.count
        mean = sorted.reduce(0, +) / Double(sorted.count)
        minimum = sorted.first!
        maximum = sorted.last!
        median = SpeedStats.percentile(sorted, 0.50)
        p15 = SpeedStats.percentile(sorted, 0.15)
        p85 = SpeedStats.percentile(sorted, 0.85)
    }

    /// Percentile using linear interpolation between closest ranks
    /// (same method as Excel's PERCENTILE / PERCENTILE.INC).
    /// `sorted` must be in ascending order; `p` is 0...1.
    static func percentile(_ sorted: [Double], _ p: Double) -> Double {
        guard !sorted.isEmpty else { return 0 }
        if sorted.count == 1 { return sorted[0] }
        let rank = p * Double(sorted.count - 1)
        let lower = Int(rank.rounded(.down))
        let upper = min(lower + 1, sorted.count - 1)
        let fraction = rank - Double(lower)
        return sorted[lower] + fraction * (sorted[upper] - sorted[lower])
    }
}

// MARK: - Formatting

enum Fmt {
    static func speed(_ value: Double) -> String { String(format: "%.1f", value) }
    static func seconds(_ value: Double) -> String { String(format: "%.2f", value) }

    static func number(_ value: Double) -> String {
        value == value.rounded() ? String(format: "%.0f", value) : String(format: "%.2f", value)
    }

    static let time: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    static let dateTime: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()
}
