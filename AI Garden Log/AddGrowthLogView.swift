import SwiftUI

struct AddGrowthLogView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var plantStore: PlantStore

    let plant: Plant

    @State private var date = Date()
    @State private var recordType: RecordType = .observation
    @State private var description = ""
    @State private var imagePlaceholder = "photo"
    @State private var notes = ""

    private var canSave: Bool {
        !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("记录对象") {
                    LabeledContent("植物", value: plant.name)
                    DatePicker("日期", selection: $date, displayedComponents: .date)

                    Picker("记录类型", selection: $recordType) {
                        ForEach(RecordType.allCases) { type in
                            Label(type.rawValue, systemImage: type.iconName)
                                .tag(type)
                        }
                    }
                }

                Section("记录内容") {
                    TextField("描述，例如：今天少量浇水", text: $description, axis: .vertical)
                        .lineLimit(3...6)

                    TextField("图片占位字段，例如：photo", text: $imagePlaceholder)

                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("添加生长记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            await saveLog()
                        }
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private func saveLog() async {
        await plantStore.addGrowthLog(
            plantId: plant.id,
            date: date,
            recordType: recordType,
            description: description,
            imagePlaceholder: imagePlaceholder,
            notes: notes
        )
        dismiss()
    }
}

#Preview {
    AddGrowthLogView(plant: PlantStore().plants[0])
        .environmentObject(PlantStore())
}
