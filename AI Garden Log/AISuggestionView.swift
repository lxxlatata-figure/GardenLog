import SwiftUI

struct AISuggestionView: View {
    @EnvironmentObject private var plantStore: PlantStore

    let plant: Plant

    @State private var suggestion = "正在生成建议..."
    @State private var weatherReminder: WeatherReminder?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("AI 种植建议", systemImage: "sparkles")
                    .font(.headline)

                Spacer()

                Text("DeepSeek + 天气")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(suggestion)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineSpacing(4)

            if let weatherReminder {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Label(weatherReminder.wateringReminder, systemImage: "drop.fill")
                    Label(weatherReminder.fertilizingReminder, systemImage: "leaf.fill")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [
                    Color.green.opacity(0.16),
                    Color(.secondarySystemGroupedBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .task(id: plant.id) {
            async let aiText = plantStore.aiSuggestion(for: plant)
            async let reminder = plantStore.weatherReminder(for: plant)

            suggestion = await aiText
            weatherReminder = await reminder
        }
    }
}

enum AISuggestionEngine {
    static func suggestion(for plant: Plant) -> String {
        let name = plant.name
        let type = plant.type
        let stage = plant.growthStage

        if name.contains("贝贝南瓜") && stage.contains("移栽") {
            return "贝贝南瓜移栽后应保持土壤微湿，前几天避免强光直晒，不建议马上施浓肥，等缓苗恢复后再少量追肥。"
        }

        if name.contains("番茄") && stage.contains("幼苗") {
            return "番茄幼苗需要充足光照，但要避免突然暴晒。保持土壤湿润但不要积水，防止徒长和烂根。"
        }

        if name.contains("水仙") {
            return "水仙适合明亮散射光环境。水培时注意定期换水，保持根系清洁，避免水位长期没过球根底部。"
        }

        if name.contains("玫瑰") {
            return "玫瑰需要充足光照和良好通风。进入孕蕾期后可以适量补充磷钾肥，并及时观察蚜虫、白粉病等问题。"
        }

        if type.contains("花") {
            return "\(name) 当前处于\(stage)，建议保持良好通风和稳定光照。浇水前先观察盆土干湿，避免长期积水。"
        }

        if type.contains("瓜") || type.contains("果") {
            return "\(name) 当前处于\(stage)，建议保证光照、控制浇水节奏，并在植株恢复旺盛生长后少量多次追肥。"
        }

        return "\(name) 当前处于\(stage)，建议持续记录浇水、光照和叶片变化。先保持环境稳定，再根据生长状态微调养护方式。"
    }
}

#Preview {
    let store = PlantStore()

    AISuggestionView(plant: store.plants[0])
        .environmentObject(store)
        .padding()
        .background(Color(.systemGroupedBackground))
}
