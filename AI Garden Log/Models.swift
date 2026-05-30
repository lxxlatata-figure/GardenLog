import Foundation

struct Plant: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var type: String
    var plantedDate: Date
    var growthStage: String
    var location: String
    var notes: String

    init(
        id: UUID = UUID(),
        name: String,
        type: String,
        plantedDate: Date,
        growthStage: String,
        location: String,
        notes: String
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.plantedDate = plantedDate
        self.growthStage = growthStage
        self.location = location
        self.notes = notes
    }
}

struct GrowthLog: Identifiable, Equatable, Codable {
    let id: UUID
    var plantId: UUID
    var date: Date
    var recordType: RecordType
    var description: String
    var imagePlaceholder: String
    var notes: String

    init(
        id: UUID = UUID(),
        plantId: UUID,
        date: Date,
        recordType: RecordType,
        description: String,
        imagePlaceholder: String = "photo",
        notes: String
    ) {
        self.id = id
        self.plantId = plantId
        self.date = date
        self.recordType = recordType
        self.description = description
        self.imagePlaceholder = imagePlaceholder
        self.notes = notes
    }
}

enum RecordType: String, CaseIterable, Identifiable, Codable {
    case watering = "浇水"
    case fertilizing = "施肥"
    case pruning = "修剪"
    case pestControl = "病虫害处理"
    case observation = "观察记录"
    case transplanting = "移栽"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .watering:
            return "drop.fill"
        case .fertilizing:
            return "leaf.fill"
        case .pruning:
            return "scissors"
        case .pestControl:
            return "ladybug.fill"
        case .observation:
            return "eye.fill"
        case .transplanting:
            return "arrow.triangle.branch"
        }
    }
}

extension Date {
    static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }

    var shortText: String {
        Self.shortFormatter.string(from: self)
    }

    private static let shortFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

struct AISuggestionResponse: Codable {
    let suggestion: String
}

struct WeatherReminder: Codable {
    let wateringReminder: String
    let fertilizingReminder: String
    let precipitationSum: Double?
    let precipitationProbability: Double?
    let maxTemperature: Double?
    let minTemperature: Double?
}
