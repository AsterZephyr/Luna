import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var settings: [UserSettings]
    @Query private var cycles: [Cycle]
    @Query private var logs: [DailyLog]
    @Environment(\.modelContext) private var modelContext

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    @State private var cycleLength: Double = 28
    @State private var periodLength: Double = 5
    @State private var reminderDays: Double = 2
    @State private var privacyLockEnabled = false
    @State private var showResetAlert = false
    @State private var selectedMode: AppMode = .period
    @State private var showExportSheet = false
    @State private var exportURL: URL?
    @State private var shareImage: UIImage?
    @State private var showImageShare = false
    @AppStorage("appearanceMode") private var appearanceMode: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        modeSection
                        cycleSection
                        reminderSection
                        medicationSection
                        privacySection
                        displaySection
                        dataSection
                        aboutSection
                        dangerSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("设置")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
            .onAppear {
                loadSettings()
                applyAppearance(appearanceMode)
            }
            .alert("重置所有数据", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("确认重置", role: .destructive) { resetData() }
            } message: {
                Text("这将删除所有记录数据，此操作不可恢复。")
            }
        }
    }

    private var modeSection: some View {
        settingsCard(title: "使用模式") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(AppMode.allCases, id: \.self) { mode in
                    modeCard(mode)
                }
            }
        }
        .onChange(of: selectedMode) { _, newVal in
            userSettings.appMode = newVal
        }
    }

    private func modeCard(_ mode: AppMode) -> some View {
        let isSelected = selectedMode == mode
        let modeColor = colorForMode(mode)

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedMode = mode
            }
        } label: {
            VStack(spacing: 8) {
                Image(systemName: mode.icon)
                    .font(.system(size: 22))
                    .foregroundColor(isSelected ? .white : modeColor)

                Text(mode.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isSelected ? .white : LunaTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? modeColor : modeColor.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Color.clear : modeColor.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func colorForMode(_ mode: AppMode) -> Color {
        switch mode {
        case .period: return LunaTheme.periodRed
        case .fertility: return LunaTheme.ovulationPurple
        case .pregnancy: return LunaTheme.fertileOrange
        case .parenting: return LunaTheme.safeGreen
        }
    }

    private var cycleSection: some View {
        settingsCard(title: "周期设置") {
            VStack(spacing: 16) {
                settingsSlider(
                    label: "月经周期",
                    value: $cycleLength,
                    range: 20...40,
                    unit: "天",
                    color: LunaTheme.primary
                )
                Divider()
                settingsSlider(
                    label: "经期天数",
                    value: $periodLength,
                    range: 2...10,
                    unit: "天",
                    color: LunaTheme.periodRed
                )
            }
        }
        .onChange(of: cycleLength) { _, newVal in
            userSettings.cycleLength = Int(newVal)
        }
        .onChange(of: periodLength) { _, newVal in
            userSettings.periodLength = Int(newVal)
        }
    }

    private var reminderSection: some View {
        settingsCard(title: "提醒设置") {
            settingsSlider(
                label: "提前提醒",
                value: $reminderDays,
                range: 1...7,
                unit: "天",
                color: LunaTheme.fertileOrange
            )
        }
        .onChange(of: reminderDays) { _, newVal in
            userSettings.reminderDaysBefore = Int(newVal)
            NotificationService.shared.schedulePeriodReminder(daysFromNow: Int(newVal))
        }
    }

    private var medicationSection: some View {
        NavigationLink(destination: MedicationReminderView()) {
            settingsCard(title: "用药提醒") {
                HStack(spacing: 10) {
                    Image(systemName: "pill.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(LunaTheme.periodRed)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("用药提醒管理")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Text("止痛药续服、避孕药定时提醒")
                            .font(.system(size: 12))
                            .foregroundColor(LunaTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(LunaTheme.textTertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var privacySection: some View {
        settingsCard(title: "隐私保护") {
            Toggle(isOn: $privacyLockEnabled) {
                HStack(spacing: 10) {
                    Image(systemName: "faceid")
                        .font(.system(size: 18))
                        .foregroundColor(LunaTheme.primary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Face ID / Touch ID")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Text("启动时验证身份")
                            .font(.system(size: 12))
                            .foregroundColor(LunaTheme.textSecondary)
                    }
                }
            }
            .tint(LunaTheme.primary)
        }
        .onChange(of: privacyLockEnabled) { _, newVal in
            userSettings.isPrivacyLockEnabled = newVal
        }
    }

    private var displaySection: some View {
        settingsCard(title: "外观") {
            HStack(spacing: 0) {
                appearanceButton(icon: "iphone", label: "跟随系统", mode: 0)
                appearanceButton(icon: "sun.max.fill", label: "浅色", mode: 1)
                appearanceButton(icon: "moon.fill", label: "深色", mode: 2)
            }
        }
        .onChange(of: appearanceMode) { _, newVal in
            applyAppearance(newVal)
        }
    }

    private func appearanceButton(icon: String, label: String, mode: Int) -> some View {
        let isSelected = appearanceMode == mode
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                appearanceMode = mode
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? .white : LunaTheme.textSecondary)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? .white : LunaTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? LunaTheme.primary : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func applyAppearance(_ mode: Int) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        for window in scene.windows {
            switch mode {
            case 1: window.overrideUserInterfaceStyle = .light
            case 2: window.overrideUserInterfaceStyle = .dark
            default: window.overrideUserInterfaceStyle = .unspecified
            }
        }
    }

    private var dataSection: some View {
        settingsCard(title: "数据管理") {
            VStack(spacing: 12) {
                Button {
                    shareImage = renderSummaryCard()
                    showImageShare = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "square.and.arrow.up.on.square")
                            .font(.system(size: 16))
                            .foregroundColor(LunaTheme.primary)
                        Text("分享健康摘要")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Image(systemName: "photo")
                            .font(.system(size: 13))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }

                Divider()

                Button {
                    if let url = DataExportService.shared.exportCSV(cycles: cycles, logs: logs) {
                        exportURL = url
                        showExportSheet = true
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "tablecells")
                            .font(.system(size: 16))
                            .foregroundColor(LunaTheme.safeGreen)
                        Text("导出 CSV")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 13))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }

                Divider()

                Button {
                    if let url = DataExportService.shared.exportPDF(cycles: cycles, logs: logs, settings: userSettings) {
                        exportURL = url
                        showExportSheet = true
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "doc.richtext")
                            .font(.system(size: 16))
                            .foregroundColor(LunaTheme.periodRed)
                        Text("导出 PDF 报告")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 13))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }
            }
        }
        .sheet(isPresented: $showExportSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
        .sheet(isPresented: $showImageShare) {
            if let image = shareImage {
                ShareSheet(items: [image])
            }
        }
    }

    private var aboutSection: some View {
        settingsCard(title: "关于") {
            VStack(spacing: 12) {
                aboutRow(icon: "moon.fill", label: "版本", value: "1.0.0")
                Divider()
                aboutRow(icon: "lock.shield.fill", label: "数据存储", value: "仅本地")
                Divider()
                aboutRow(icon: "swift", label: "技术栈", value: "SwiftUI + SwiftData")
            }
        }
    }

    private var dangerSection: some View {
        Button(action: { showResetAlert = true }) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red.opacity(0.8))
                Text("重置所有数据")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.red.opacity(0.8))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textTertiary)
            }
            .padding(16)
            .background(LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
        }
    }

    private func settingsCard(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(LunaTheme.textTertiary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .padding(16)
            .background(LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
        }
    }

    private func settingsSlider(label: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(LunaTheme.textPrimary)
                Spacer()
                Text("\(Int(value.wrappedValue)) \(unit)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(color)
            }
            Slider(value: value, in: range, step: 1)
                .tint(color)
        }
    }

    private func aboutRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.primary)
                .frame(width: 24)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(LunaTheme.textPrimary)
        }
    }

    private func loadSettings() {
        cycleLength = Double(userSettings.cycleLength)
        periodLength = Double(userSettings.periodLength)
        reminderDays = Double(userSettings.reminderDaysBefore)
        privacyLockEnabled = userSettings.isPrivacyLockEnabled
        selectedMode = userSettings.appMode
    }

    private func resetData() {
        try? modelContext.delete(model: Cycle.self)
        try? modelContext.delete(model: DailyLog.self)
        try? modelContext.delete(model: UserSettings.self)
    }

    @MainActor
    private func renderSummaryCard() -> UIImage? {
        let card = CycleSummaryCardView(cycles: cycles, logs: logs, settings: userSettings)
        let renderer = ImageRenderer(content: card)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}
