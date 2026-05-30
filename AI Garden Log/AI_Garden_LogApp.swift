import SwiftUI

@main
struct AI_Garden_LogApp: App {
    @StateObject private var plantStore = PlantStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(plantStore)
        }
    }
}
