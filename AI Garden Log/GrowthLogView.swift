import SwiftUI

struct GrowthLogView: View {
    @EnvironmentObject private var plantStore: PlantStore

    let plantId: UUID

    private var logs: [GrowthLog] {
        plantStore.logs(for: plantId)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("生长记录")
                    .font(.headline)

                Spacer()

                Text("\(logs.count) 条")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if logs.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.title2)
                        .foregroundStyle(.secondary)

                    Text("暂无记录")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                VStack(spacing: 12) {
                    ForEach(logs) { log in
                        GrowthLogRow(log: log)
                    }
                }
            }
        }
    }
}

private struct GrowthLogRow: View {
    let log: GrowthLog

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.14))
                    .frame(width: 42, height: 42)

                Image(systemName: log.recordType.iconName)
                    .foregroundStyle(.green)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(log.recordType.rawValue)
                        .font(.subheadline.bold())

                    Spacer()

                    Text(log.date.shortText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text(log.description)
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                if !log.notes.isEmpty {
                    Text(log.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    let store = PlantStore()

    GrowthLogView(plantId: store.plants[0].id)
        .environmentObject(store)
        .padding()
        .background(Color(.systemGroupedBackground))
}
