import SwiftUI

struct ContentView: View {
    var body: some View {
        PlantListView()
    }
}

#Preview {
    ContentView()
        .environmentObject(PlantStore())
}
