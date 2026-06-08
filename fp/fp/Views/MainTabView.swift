import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel

    var body: some View {
        TabView {
            MapView()
                .tabItem {
                    Label("地圖", systemImage: "map")
                }

            TaskListView()
                .tabItem {
                    Label("任務", systemImage: "checklist")
                }

            HistoryView()
                .tabItem {
                    Label("收藏", systemImage: "archivebox")
                }

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
        }
        .animation(.easeInOut(duration: 0.25), value: taskViewModel.activeTasks)
        .animation(.easeInOut(duration: 0.25), value: taskViewModel.archivedTasks)
    }
}

#Preview {
    MainTabView()
        .environmentObject(TaskViewModel())
        .environmentObject(SettingsViewModel())
}
