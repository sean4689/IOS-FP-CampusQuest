import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settingsViewModel: SettingsViewModel

    private var themeBinding: Binding<AppTheme> {
        Binding(
            get: { settingsViewModel.selectedTheme },
            set: { settingsViewModel.selectedTheme = $0 }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("外觀") {
                    Picker("主題", selection: themeBinding) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.title).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                    .animation(.easeInOut(duration: 0.25), value: settingsViewModel.selectedTheme)
                }

                Section("資料") {
                    LabeledContent("儲存方式", value: "本地 JSON")
                    LabeledContent("地點來源", value: "內建校園清單")
                }
            }
            .navigationTitle("設定")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
