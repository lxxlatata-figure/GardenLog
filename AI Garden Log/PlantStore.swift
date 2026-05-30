import Foundation
import Combine

@MainActor
final class PlantStore: ObservableObject {
    @Published var plants: [Plant] = []
    @Published var growthLogs: [GrowthLog] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiClient = APIClient.shared

    init() {
        loadSampleData()
    }

    func loadPlantsFromBackend() async {
        isLoading = true
        defer { isLoading = false }

        do {
            plants = try await apiClient.fetchPlants()
            errorMessage = nil

            var allLogs: [GrowthLog] = []
            for plant in plants {
                let logs = try await apiClient.fetchLogs(plantId: plant.id)
                allLogs.append(contentsOf: logs)
            }
            growthLogs = allLogs
        } catch {
            errorMessage = "暂时无法连接后端，当前显示本地示例数据。"
        }
    }

    func addPlant(
        name: String,
        type: String,
        plantedDate: Date,
        growthStage: String,
        location: String,
        notes: String
    ) async {
        let plant = Plant(
            name: name,
            type: type,
            plantedDate: plantedDate,
            growthStage: growthStage,
            location: location,
            notes: notes
        )

        do {
            let savedPlant = try await apiClient.createPlant(plant)
            plants.insert(savedPlant, at: 0)
            errorMessage = nil
        } catch {
            plants.insert(plant, at: 0)
            errorMessage = "后端保存失败，已临时保存到本地内存。"
        }
    }

    func addGrowthLog(
        plantId: UUID,
        date: Date,
        recordType: RecordType,
        description: String,
        imagePlaceholder: String = "photo",
        notes: String
    ) async {
        let log = GrowthLog(
            plantId: plantId,
            date: date,
            recordType: recordType,
            description: description,
            imagePlaceholder: imagePlaceholder,
            notes: notes
        )

        do {
            let savedLog = try await apiClient.createGrowthLog(log)
            growthLogs.insert(savedLog, at: 0)
            errorMessage = nil
        } catch {
            growthLogs.insert(log, at: 0)
            errorMessage = "后端保存失败，已临时保存到本地内存。"
        }
    }

    func aiSuggestion(for plant: Plant) async -> String {
        do {
            return try await apiClient.fetchAISuggestion(plantId: plant.id)
        } catch {
            return AISuggestionEngine.suggestion(for: plant)
        }
    }

    func weatherReminder(for plant: Plant) async -> WeatherReminder {
        do {
            return try await apiClient.fetchWeatherReminder(plantId: plant.id)
        } catch {
            return WeatherReminder(
                wateringReminder: "\(plant.name)浇水前建议先检查盆土干湿，保持见干见湿。",
                fertilizingReminder: "施肥建议少量薄肥，避免在高温、暴雨或植物状态不佳时施肥。",
                precipitationSum: nil,
                precipitationProbability: nil,
                maxTemperature: nil,
                minTemperature: nil
            )
        }
    }

    func logs(for plantId: UUID) -> [GrowthLog] {
        growthLogs
            .filter { $0.plantId == plantId }
            .sorted { $0.date > $1.date }
    }

    func plant(with id: UUID) -> Plant? {
        plants.first { $0.id == id }
    }

    private func loadSampleData() {
        let pumpkin = Plant(
            name: "贝贝南瓜",
            type: "瓜果类",
            plantedDate: .daysAgo(18),
            growthStage: "移栽后",
            location: "阳台南侧",
            notes: "叶片舒展，缓苗情况不错。"
        )

        let tomato = Plant(
            name: "番茄",
            type: "茄果类",
            plantedDate: .daysAgo(26),
            growthStage: "幼苗期",
            location: "窗边育苗架",
            notes: "需要注意光照和通风。"
        )

        let daffodil = Plant(
            name: "水仙",
            type: "观赏花卉",
            plantedDate: .daysAgo(40),
            growthStage: "生长期",
            location: "客厅窗台",
            notes: "水培，根系洁白。"
        )

        let rose = Plant(
            name: "玫瑰",
            type: "花卉",
            plantedDate: .daysAgo(70),
            growthStage: "孕蕾期",
            location: "露台花盆",
            notes: "新枝较多，留意蚜虫。"
        )

        plants = [pumpkin, tomato, daffodil, rose]

        growthLogs = [
            GrowthLog(
                plantId: pumpkin.id,
                date: .daysAgo(1),
                recordType: .watering,
                description: "早晨少量浇水，土壤保持微湿。",
                notes: "叶片状态正常。"
            ),
            GrowthLog(
                plantId: pumpkin.id,
                date: .daysAgo(5),
                recordType: .transplanting,
                description: "从育苗盆移栽到大花盆。",
                notes: "移栽后放到散射光位置。"
            ),
            GrowthLog(
                plantId: tomato.id,
                date: .daysAgo(2),
                recordType: .observation,
                description: "幼苗长出新的真叶。",
                notes: "茎秆略细，增加光照。"
            ),
            GrowthLog(
                plantId: daffodil.id,
                date: .daysAgo(3),
                recordType: .observation,
                description: "叶片继续伸长，水位正常。",
                notes: "更换清水。"
            ),
            GrowthLog(
                plantId: rose.id,
                date: .daysAgo(4),
                recordType: .pruning,
                description: "剪掉枯黄叶片和过密小枝。",
                notes: "修剪后保持通风。"
            )
        ]
    }
}
