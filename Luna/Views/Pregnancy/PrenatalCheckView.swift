import SwiftUI
import SwiftData

struct PrenatalCheckView: View {
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var currentWeek: Int {
        let days = Calendar.current.dateComponents([.day], from: userSettings.lastPeriodStart, to: Date()).day ?? 0
        return max(0, days / 7)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(Array(prenatalChecks.enumerated()), id: \.offset) { index, check in
                            checkCard(check, index: index)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("产检时间表")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private func checkCard(_ check: PrenatalCheck, index: Int) -> some View {
        let isPast = currentWeek >= check.week
        let isCurrent = currentWeek >= check.week && currentWeek < (prenatalChecks.indices.contains(index + 1) ? prenatalChecks[index + 1].week : 42)

        return HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Circle()
                    .fill(isCurrent ? LunaTheme.primary : (isPast ? LunaTheme.safeGreen : LunaTheme.border))
                    .frame(width: 12, height: 12)

                if index < prenatalChecks.count - 1 {
                    Rectangle()
                        .fill(isPast ? LunaTheme.safeGreen.opacity(0.3) : LunaTheme.border)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("第 \(check.week) 周")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(isCurrent ? LunaTheme.primary : LunaTheme.textSecondary)

                    if isCurrent {
                        Text("当前")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(LunaTheme.primary)
                            .clipShape(Capsule())
                    }
                }

                Text(check.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(LunaTheme.textPrimary)

                Text(check.items.joined(separator: " / "))
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textSecondary)
                    .lineSpacing(3)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isCurrent ? LunaTheme.primary.opacity(0.05) : LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isCurrent ? LunaTheme.primary.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
    }
}

struct PrenatalCheck {
    let week: Int
    let title: String
    let items: [String]
}

private let prenatalChecks: [PrenatalCheck] = [
    PrenatalCheck(week: 6, title: "首次产检", items: ["确认宫内妊娠", "B超检查", "血常规", "尿常规"]),
    PrenatalCheck(week: 8, title: "建档", items: ["建立围产保健手册", "量血压", "体重"]),
    PrenatalCheck(week: 12, title: "NT检查", items: ["NT超声", "唐筛抽血", "肝肾功能"]),
    PrenatalCheck(week: 16, title: "唐氏筛查", items: ["唐筛结果", "血常规", "尿常规"]),
    PrenatalCheck(week: 20, title: "大排畸", items: ["四维/三维超声", "胎儿结构筛查"]),
    PrenatalCheck(week: 24, title: "糖耐量", items: ["OGTT糖耐量测试", "血常规"]),
    PrenatalCheck(week: 28, title: "常规产检", items: ["胎位检查", "血压", "体重", "宫高腹围"]),
    PrenatalCheck(week: 30, title: "常规产检", items: ["胎心监护开始", "血常规"]),
    PrenatalCheck(week: 32, title: "B超复查", items: ["超声评估胎儿大小", "羊水量", "胎盘位置"]),
    PrenatalCheck(week: 34, title: "常规产检", items: ["胎心监护", "血压", "尿常规"]),
    PrenatalCheck(week: 36, title: "GBS筛查", items: ["B族链球菌", "骨盆评估", "胎位确认"]),
    PrenatalCheck(week: 38, title: "待产评估", items: ["胎心监护", "宫颈评估", "入院准备指导"]),
]
