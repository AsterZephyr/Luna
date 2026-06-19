import SwiftUI
import SwiftData

struct MilestonesView: View {
    @Query private var settings: [UserSettings]

    private var userSettings: UserSettings {
        settings.first ?? UserSettings()
    }

    private var babyMonths: Int {
        guard let birthDate = userSettings.babyBirthDate else { return 0 }
        return Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(0..<min(babyMonths + 2, 12), id: \.self) { month in
                            monthMilestoneCard(month: month)
                        }

                        if babyMonths == 0 {
                            EmptyStateView(
                                icon: "star.circle",
                                title: "发育里程碑",
                                subtitle: "设置宝宝出生日期后\n即可查看各月龄发育目标"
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
                    Text("发育里程碑")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private func monthMilestoneCard(month: Int) -> some View {
        let isCurrent = month == babyMonths
        let isPast = month < babyMonths
        let items = milestonesForMonth(month)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(month) 个月")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(isCurrent ? LunaTheme.primary : LunaTheme.textPrimary)

                if isCurrent {
                    Text("当前")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(LunaTheme.primary)
                        .clipShape(Capsule())
                }

                Spacer()

                if isPast {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(LunaTheme.safeGreen)
                }
            }

            ForEach(items, id: \.self) { item in
                HStack(spacing: 8) {
                    Image(systemName: isPast ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 12))
                        .foregroundColor(isPast ? LunaTheme.safeGreen : LunaTheme.textTertiary)
                    Text(item)
                        .font(.system(size: 13))
                        .foregroundColor(LunaTheme.textSecondary)
                }
            }
        }
        .padding(16)
        .background(isCurrent ? LunaTheme.primary.opacity(0.05) : LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(isCurrent ? LunaTheme.primary.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func milestonesForMonth(_ month: Int) -> [String] {
        switch month {
        case 0: return ["注视人脸", "对声音有反应", "俯卧抬头"]
        case 1: return ["追视物体", "社交微笑", "抬头45度"]
        case 2: return ["发出咕咕声", "认识照护者", "手能握物"]
        case 3: return ["翻身", "伸手抓物", "大笑出声"]
        case 4: return ["独坐片刻", "认生反应", "发音增多"]
        case 5: return ["独坐稳定", "双手传递", "理解简单词"]
        case 6: return ["开始爬行", "拇食指对捏", "叫妈妈爸爸"]
        case 7: return ["扶站", "模仿动作", "理解不"]
        case 8: return ["扶走", "指物表意", "再见手势"]
        case 9: return ["独站", "说1-2个词", "用杯喝水"]
        case 10: return ["独走几步", "配合穿衣", "涂鸦"]
        case 11: return ["独走稳定", "说简单句", "用勺吃饭"]
        default: return ["持续发育中", "定期体检"]
        }
    }
}
