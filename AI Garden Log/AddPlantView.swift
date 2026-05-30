import SwiftUI

struct AddPlantView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var plantStore: PlantStore

    @State private var name = ""
    @State private var type = ""
    @State private var plantedDate = Date()
    @State private var growthStage = ""
    @State private var location = ""
    @State private var notes = ""

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !type.trimmingCharacters(in: .whitespaces).isEmpty &&
        !growthStage.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("植物信息") {
                    TextField("植物名称，例如：贝贝南瓜", text: $name)
                    TextField("植物类型，例如：瓜果类", text: $type)
                    DatePicker("种植日期", selection: $plantedDate, displayedComponents: .date)
                    TextField("当前生长阶段，例如：幼苗期", text: $growthStage)
                    TextField("种植地点，例如：阳台南侧", text: $location)
                }

                Section("备注") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("添加植物")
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
                            await savePlant()
                        }
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private func savePlant() async {
        await plantStore.addPlant(
            name: name,
            type: type,
            plantedDate: plantedDate,
            growthStage: growthStage,
            location: location,
            notes: notes
        )
        dismiss()
    }
}

#Preview {
    AddPlantView()
        .environmentObject(PlantStore())
}
