import SwiftUI

struct ContentView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()

    var body: some View {
        MainTabView()
            .environmentObject(taskViewModel)
            .environmentObject(settingsViewModel)
            .preferredColorScheme(settingsViewModel.selectedTheme.colorScheme)
    }
}

#Preview {
    ContentView()
}
