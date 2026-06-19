import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var settings: [UserSettings]
    @Query private var cycles: [Cycle]
    @State private var selectedTab = 0

    private var appMode: AppMode {
        settings.first?.appMode ?? .period
    }

    private var isPeriodDay: Bool {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let periodLength = settings.first?.periodLength ?? 5
        return cycles.contains { cycle in
            let start = cal.startOfDay(for: cycle.startDate)
            let end: Date
            if let endDate = cycle.endDate {
                end = cal.startOfDay(for: endDate)
            } else {
                end = cal.date(byAdding: .day, value: periodLength, to: start) ?? start
            }
            return today >= start && today <= end
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            switch appMode {
            case .period:
                periodTabs
            case .fertility:
                fertilityTabs
            case .pregnancy:
                pregnancyTabs
            case .parenting:
                parentingTabs
            }
        }
        .tint(isPeriodDay ? LunaTheme.periodRed : LunaTheme.primary)
        .onChange(of: appMode) { _, _ in
            selectedTab = 0
        }
    }

    @ViewBuilder
    private var periodTabs: some View {
        CalendarView()
            .tabItem {
                Image(systemName: selectedTab == 0 ? "calendar.circle.fill" : "calendar.circle")
                Text("日历")
            }
            .tag(0)

        DailyRecordView()
            .tabItem {
                Image(systemName: selectedTab == 1 ? "plus.circle.fill" : "plus.circle")
                Text("记录")
            }
            .tag(1)

        AnalysisView()
            .tabItem {
                Image(systemName: selectedTab == 2 ? "chart.line.uptrend.xyaxis.circle.fill" : "chart.line.uptrend.xyaxis.circle")
                Text("分析")
            }
            .tag(2)

        SettingsView()
            .tabItem {
                Image(systemName: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                Text("设置")
            }
            .tag(3)
    }

    @ViewBuilder
    private var fertilityTabs: some View {
        FertilityCalendarView()
            .tabItem {
                Image(systemName: selectedTab == 0 ? "heart.circle.fill" : "heart.circle")
                Text("备孕")
            }
            .tag(0)

        DailyRecordView()
            .tabItem {
                Image(systemName: selectedTab == 1 ? "plus.circle.fill" : "plus.circle")
                Text("记录")
            }
            .tag(1)

        BBTChartView()
            .tabItem {
                Image(systemName: selectedTab == 2 ? "waveform.path.ecg.rectangle.fill" : "waveform.path.ecg.rectangle")
                Text("体温")
            }
            .tag(2)

        SettingsView()
            .tabItem {
                Image(systemName: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                Text("设置")
            }
            .tag(3)
    }

    @ViewBuilder
    private var pregnancyTabs: some View {
        PregnancyHomeView()
            .tabItem {
                Image(systemName: selectedTab == 0 ? "figure.stand.dress.fill" : "figure.stand.dress")
                Text("孕期")
            }
            .tag(0)

        FoodSafetyView()
            .tabItem {
                Image(systemName: selectedTab == 1 ? "fork.knife.circle.fill" : "fork.knife.circle")
                Text("饮食")
            }
            .tag(1)

        PrenatalCheckView()
            .tabItem {
                Image(systemName: selectedTab == 2 ? "list.clipboard.fill" : "list.clipboard")
                Text("产检")
            }
            .tag(2)

        SettingsView()
            .tabItem {
                Image(systemName: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                Text("设置")
            }
            .tag(3)
    }

    @ViewBuilder
    private var parentingTabs: some View {
        BabyProfileView()
            .tabItem {
                Image(systemName: selectedTab == 0 ? "figure.and.child.holdinghands" : "figure.and.child.holdinghands")
                Text("宝宝")
            }
            .tag(0)

        GrowthTimelineView()
            .tabItem {
                Image(systemName: selectedTab == 1 ? "photo.on.rectangle.fill" : "photo.on.rectangle")
                Text("成长")
            }
            .tag(1)

        MilestonesView()
            .tabItem {
                Image(systemName: selectedTab == 2 ? "star.circle.fill" : "star.circle")
                Text("里程碑")
            }
            .tag(2)

        SettingsView()
            .tabItem {
                Image(systemName: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                Text("设置")
            }
            .tag(3)
    }
}
