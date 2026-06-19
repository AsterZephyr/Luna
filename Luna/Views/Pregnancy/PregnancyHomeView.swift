import SwiftUI
import SwiftData

struct PregnancyHomeView: View {
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var gestationalAge: (weeks: Int, days: Int)? {
        guard let lmp = userSettings.lastPeriodStart as Date? else { return nil }
        let totalDays = Calendar.current.dateComponents([.day], from: lmp, to: Date()).day ?? 0
        guard totalDays >= 0 && totalDays <= 300 else { return nil }
        return (weeks: totalDays / 7, days: totalDays % 7)
    }

    private var dueDate: Date? {
        Calendar.current.date(byAdding: .day, value: 280, to: userSettings.lastPeriodStart)
    }

    private var daysUntilDue: Int? {
        guard let due = dueDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: due).day
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        weekCard
                        fetalSizeCard
                        quickActionsCard
                        dueDateCard
                        weeklyTipCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("孕期")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var weekCard: some View {
        VStack(spacing: 8) {
            if let age = gestationalAge {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(age.weeks)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.fertileOrange)
                    Text("周")
                        .font(.system(size: 18))
                        .foregroundColor(LunaTheme.textSecondary)
                    Text("+\(age.days)")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.fertileOrange.opacity(0.7))
                    Text("天")
                        .font(.system(size: 14))
                        .foregroundColor(LunaTheme.textSecondary)
                }
            } else {
                Text("请设置末次月经日期")
                    .font(.system(size: 15))
                    .foregroundColor(LunaTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var fetalSizeCard: some View {
        let week = gestationalAge?.weeks ?? 0
        let info = fetalInfo(for: week)

        return VStack(spacing: 12) {
            Image(systemName: info.icon)
                .font(.system(size: 40))
                .foregroundColor(LunaTheme.fertileOrange)

            Text("宝宝现在像一个\(info.fruit)")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(LunaTheme.textPrimary)

            Text(info.description)
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var quickActionsCard: some View {
        HStack(spacing: 12) {
            NavigationLink(destination: FetalMovementView()) {
                quickActionItem(icon: "hand.tap.fill", label: "数胎动", color: LunaTheme.primary)
            }
            NavigationLink(destination: WeightTrackerView()) {
                quickActionItem(icon: "scalemass.fill", label: "体重", color: LunaTheme.ovulationPurple)
            }
            NavigationLink(destination: HabitCheckView()) {
                quickActionItem(icon: "checkmark.circle.fill", label: "打卡", color: LunaTheme.safeGreen)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func quickActionItem(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var dueDateCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("预产期")
                    .font(.system(size: 13))
                    .foregroundColor(LunaTheme.textSecondary)
                if let due = dueDate {
                    Text(formatDate(due))
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }

            Spacer()

            if let days = daysUntilDue, days > 0 {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("倒计时")
                        .font(.system(size: 13))
                        .foregroundColor(LunaTheme.textSecondary)
                    Text("\(days) 天")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.fertileOrange)
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var weeklyTipCard: some View {
        let week = gestationalAge?.weeks ?? 0
        let tip = weeklyTip(for: week)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.fertileOrange)
                Text("本周提示")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(LunaTheme.textPrimary)
            }
            Text(tip)
                .font(.system(size: 13))
                .foregroundColor(LunaTheme.textSecondary)
                .lineSpacing(4)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func fetalInfo(for week: Int) -> (icon: String, fruit: String, description: String) {
        switch week {
        case 0...4: return ("circle.fill", "芝麻", "胚胎正在着床发育")
        case 5...6: return ("oval.fill", "绿豆", "心脏开始跳动")
        case 7...8: return ("circle.grid.2x2.fill", "蓝莓", "五官开始形成")
        case 9...10: return ("leaf.fill", "葡萄", "手指和脚趾成形")
        case 11...12: return ("circle.hexagongrid.fill", "柠檬", "可以做出反射动作")
        case 13...15: return ("apple.logo", "苹果", "开始活跃运动")
        case 16...18: return ("drop.fill", "梨", "可能感受到胎动")
        case 19...21: return ("circle.grid.3x3.fill", "芒果", "听觉开始发育")
        case 22...24: return ("oval.portrait.fill", "玉米", "肺部开始发育")
        case 25...27: return ("rectangle.fill", "茄子", "眼睛可以睁开")
        case 28...30: return ("square.fill", "椰子", "体重快速增长")
        case 31...33: return ("hexagon.fill", "菠萝", "开始转为头位")
        case 34...36: return ("diamond.fill", "哈密瓜", "肺部基本成熟")
        case 37...40: return ("star.fill", "西瓜", "随时准备出生")
        default: return ("questionmark.circle", "种子", "等待新生命")
        }
    }

    private func weeklyTip(for week: Int) -> String {
        switch week {
        case 0...12: return "孕早期注意休息，补充叶酸，避免剧烈运动。如有恶心呕吐属正常妊娠反应。"
        case 13...27: return "孕中期是相对舒适的阶段，可以适当运动。注意均衡饮食，定期产检。"
        case 28...36: return "孕晚期注意监测胎动，准备待产包。如有异常宫缩或破水请立即就医。"
        case 37...40: return "足月啦！随时可能发动。注意休息，保持联系方式畅通，有规律宫缩及时去医院。"
        default: return "记录你的孕期旅程，关注身体变化。"
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}
