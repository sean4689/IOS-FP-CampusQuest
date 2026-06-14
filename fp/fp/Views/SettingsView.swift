import SwiftUI

// MARK: - SettingsView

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
            ZStack {
                MagicTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        settingsHeader
                        appearanceCard
                        dataCard
                        aboutCard
                    }
                    .padding(16)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Header

    private var settingsHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("魔法偏好")
                .font(.system(.title2, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.lightText)

            Text("調整外觀與資料卷宗設定。")
                .font(.subheadline)
                .foregroundStyle(MagicTheme.lightTextMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Appearance

    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("外觀", systemImage: "wand.and.stars")
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.ink)

            Picker("主題", selection: themeBinding) {
                ForEach(AppTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }
            .pickerStyle(.segmented)
            .animation(.easeInOut(duration: 0.25), value: settingsViewModel.selectedTheme)
        }
        .parchmentCard()
    }

    // MARK: - Data

    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("資料卷宗", systemImage: "folder")
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.ink)

            settingsRow(title: "儲存方式", value: "本地 JSON")
            settingsRow(title: "地點來源", value: "中原校園地圖")
            settingsRow(title: "地圖素材", value: "image1.webp")
        }
        .parchmentCard()
    }

    // MARK: - About

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("關於", systemImage: "sparkles")
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.ink)

            settingsRow(title: "風格", value: "羊皮紙明亮風")
            settingsRow(title: "架構", value: "SwiftUI MVVM")
        }
        .parchmentCard()
    }

    private func settingsRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(MagicTheme.mutedInk)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(MagicTheme.ink)
        }
        .font(.subheadline)
    }
}

// MARK: - Parchment Card Modifier

private extension View {
    func parchmentCard() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MagicTheme.parchment, in: RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(MagicTheme.gold.opacity(0.45), lineWidth: 1.2)
            )
            .shadow(color: MagicTheme.cardShadow, radius: 10, x: 0, y: 5)
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
