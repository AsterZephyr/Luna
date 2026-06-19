import SwiftUI
import SwiftData

struct BabyProfileView: View {
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var babyAge: (months: Int, days: Int)? {
        guard let birthDate = userSettings.babyBirthDate else { return nil }
        let components = Calendar.current.dateComponents([.month, .day], from: birthDate, to: Date())
        guard let months = components.month, let days = components.day else { return nil }
        return (months: months, days: days)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        if let age = babyAge {
                            ageCard(age)
                            quickActionsCard
                            quickStatsCard
                            recentMilestonesCard(months: age.months)
                        } else {
                            EmptyStateView(
                                icon: "figure.and.child.holdinghands",
                                title: "添加宝宝信息",
                                subtitle: "在设置中录入宝宝出生日期\n开始记录成长历程"
                            )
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
                    Text("宝宝")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private func ageCard(_ age: (months: Int, days: Int)) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "face.smiling.fill")
                .font(.system(size: 48))
                .foregroundColor(LunaTheme.fertileOrange)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(age.months)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(LunaTheme.primary)
                Text("个月")
                    .font(.system(size: 16))
                    .foregroundColor(LunaTheme.textSecondary)
                Text("\(age.days)")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.primary.opacity(0.7))
                Text("天")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private var quickActionsCard: some View {
        HStack(spacing: 12) {
            NavigationLink(destination: GrowthCurveView()) {
                babyActionItem(icon: "chart.xyaxis.line", label: "生长曲线", color: LunaTheme.primary)
            }
            NavigationLink(destination: VaccineView()) {
                babyActionItem(icon: "syringe.fill", label: "疫苗记录", color: LunaTheme.safeGreen)
            }
            NavigationLink(destination: WeightTrackerView()) {
                babyActionItem(icon: "scalemass.fill", label: "体重", color: LunaTheme.ovulationPurple)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func babyActionItem(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var quickStatsCard: some View {
        HStack(spacing: 0) {
            statBox(icon: "scalemass", value: "--", label: "体重(kg)")
            Divider().frame(height: 40)
            statBox(icon: "ruler", value: "--", label: "身长(cm)")
            Divider().frame(height: 40)
            statBox(icon: "circle.circle", value: "--", label: "头围(cm)")
        }
        .padding(.vertical, 16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func statBox(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.primary)
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func recentMilestonesCard(months: Int) -> some View {
        let milestones = milestonesForMonth(months)

        return VStack(alignment: .leading, spacing: 12) {
            Text("本月发育里程碑")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            ForEach(milestones, id: \.self) { milestone in
                HStack(spacing: 10) {
                    Image(systemName: "circle")
                        .font(.system(size: 12))
                        .foregroundColor(LunaTheme.textTertiary)
                    Text(milestone)
                        .font(.system(size: 14))
                        .foregroundColor(LunaTheme.textSecondary)
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func milestonesForMonth(_ month: Int) -> [String] {
        switch month {
        case 0: return ["注视人脸", "对声音有反应", "俯卧抬头片刻"]
        case 1: return ["追视移动物体", "社交性微笑", "俯卧抬头45度"]
        case 2: return ["发出咕咕声", "认识主要照护者", "手能握住物品"]
        case 3: return ["翻身（仰卧→俯卧）", "伸手抓物", "大笑出声"]
        case 4: return ["独坐片刻", "认生", "babbling发音"]
        case 5: return ["独坐稳定", "双手传递物品", "理解简单词汇"]
        case 6: return ["爬行", "拇食指对捏", "会叫妈妈/爸爸"]
        case 7...8: return ["扶站", "理解\"不\"", "模仿动作"]
        case 9...11: return ["独站", "说1-2个词", "用杯子喝水"]
        case 12...14: return ["独走", "说简单句", "用勺子吃饭"]
        case 15...17: return ["跑步", "叠积木", "脱简单衣物"]
        case 18...23: return ["上下楼梯", "说短句", "假装游戏"]
        case 24...35: return ["双脚跳", "画圆形", "穿脱衣服"]
        default: return ["持续观察发育", "定期体检", "保持互动游戏"]
        }
    }
}
