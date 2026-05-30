import SwiftUI

struct PlantDetailView: View {
    @EnvironmentObject private var plantStore: PlantStore
    @State private var isShowingAddLog = false

    let plantId: UUID

    private var plant: Plant? {
        plantStore.plant(with: plantId)
    }

    var body: some View {
        Group {
            if let plant {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        PlantInfoSection(plant: plant)

                        AISuggestionView(plant: plant)

                        GrowthLogView(plantId: plant.id)
                    }
                    .padding()
                }
                .background(Color(.systemGroupedBackground))
                .navigationTitle(plant.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            isShowingAddLog = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("添加生长记录")
                    }
                }
                .sheet(isPresented: $isShowingAddLog) {
                    AddGrowthLogView(plant: plant)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "leaf")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)

                    Text("植物不存在")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct PlantInfoSection: View {
    let plant: Plant

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "leaf.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.green)

                VStack(alignment: .leading, spacing: 4) {
                    Text(plant.name)
                        .font(.title2.bold())

                    Text(plant.type)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            InfoRow(icon: "calendar", title: "种植日期", value: plant.plantedDate.shortText)
            InfoRow(icon: "sparkles", title: "当前阶段", value: plant.growthStage)
            InfoRow(icon: "mappin.and.ellipse", title: "种植地点", value: plant.location.isEmpty ? "未填写" : plant.location)
            InfoRow(icon: "note.text", title: "备注", value: plant.notes.isEmpty ? "暂无备注" : plant.notes)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct InfoRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .frame(width: 22)
                .foregroundStyle(.green)

            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 72, alignment: .leading)

            Text(value)
                .foregroundStyle(.primary)

            Spacer()
        }
        .font(.subheadline)
    }
}

#Preview {
    let store = PlantStore()

    NavigationStack {
        PlantDetailView(plantId: store.plants[0].id)
            .environmentObject(store)
    }
}
