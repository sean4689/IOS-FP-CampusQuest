import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel

    init() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(Color(hex: 0x2B1D16))
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }

    var body: some View {
        TabView {
            MapView()
                .tabItem {
                    Label("地圖", systemImage: "map")
                }

            TaskListView()
                .tabItem {
                    Label("委託", systemImage: "scroll")
                }

            HistoryView()
                .tabItem {
                    Label("典藏", systemImage: "archivebox")
                }

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
        }
        .tint(MagicTheme.gold)
        .animation(.easeInOut(duration: 0.25), value: taskViewModel.activeTasks)
        .animation(.easeInOut(duration: 0.25), value: taskViewModel.archivedTasks)
    }
}

#Preview {
    MainTabView()
        .environmentObject(TaskViewModel())
        .environmentObject(SettingsViewModel())
}
