import SwiftUI

struct PlantListView: View {
    @EnvironmentObject private var plantStore: PlantStore
    @State private var isShowingAddPlant = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    if let errorMessage = plantStore.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color.orange.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    ForEach(plantStore.plants) { plant in
                        NavigationLink(value: plant.id) {
                            PlantCardView(plant: plant)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("AI Garden Log")
            .overlay {
                if plantStore.isLoading {
                    ProgressView("正在同步后端数据...")
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddPlant = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("添加植物")
                }
            }
            .navigationDestination(for: UUID.self) { plantId in
                PlantDetailView(plantId: plantId)
            }
            .sheet(isPresented: $isShowingAddPlant) {
                AddPlantView()
            }
            .task {
                await plantStore.loadPlantsFromBackend()
            }
        }
    }
}

private struct PlantCardView: View {
    let plant: Plant

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.green.opacity(0.14))
                        .frame(width: 48, height: 48)

                    Image(systemName: "leaf.fill")
                        .font(.title2)
                        .foregroundStyle(.green)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(plant.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(plant.growthStage)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }

            HStack {
                Label(plant.plantedDate.shortText, systemImage: "calendar")
                Spacer()
                Label(plant.location, systemImage: "mappin.and.ellipse")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(plant.notes)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    PlantListView()
        .environmentObject(PlantStore())
}
