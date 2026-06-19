import SwiftUI

struct VaccineView: View {
    @State private var completedVaccines: Set<Int> = []

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        progressCard
                        ForEach(Array(vaccineSchedule.enumerated()), id: \.offset) { index, vaccine in
                            vaccineCard(vaccine, index: index)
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
                    Text("疫苗接种")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var progressCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("接种进度")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                Spacer()
                Text("\(completedVaccines.count)/\(vaccineSchedule.count)")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(LunaTheme.primary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LunaTheme.border)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LunaTheme.safeGreen)
                        .frame(width: geo.size.width * CGFloat(completedVaccines.count) / CGFloat(max(vaccineSchedule.count, 1)), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func vaccineCard(_ vaccine: VaccineEntry, index: Int) -> some View {
        let isCompleted = completedVaccines.contains(index)

        return HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    if isCompleted {
                        completedVaccines.remove(index)
                    } else {
                        completedVaccines.insert(index)
                    }
                }
            } label: {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(isCompleted ? LunaTheme.safeGreen : LunaTheme.textTertiary)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(vaccine.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isCompleted ? LunaTheme.textTertiary : LunaTheme.textPrimary)
                        .strikethrough(isCompleted)

                    if vaccine.isRequired {
                        Text("免费")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(LunaTheme.safeGreen)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(LunaTheme.safeGreen.opacity(0.1))
                            .clipShape(Capsule())
                    } else {
                        Text("自费")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(LunaTheme.fertileOrange)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(LunaTheme.fertileOrange.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }

                Text("\(vaccine.ageRange) · \(vaccine.doses)")
                    .font(.system(size: 11))
                    .foregroundColor(LunaTheme.textTertiary)
            }

            Spacer()
        }
        .padding(12)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.02), radius: 3, y: 1)
    }
}

struct VaccineEntry {
    let name: String
    let ageRange: String
    let doses: String
    let isRequired: Bool
}

private let vaccineSchedule: [VaccineEntry] = [
    VaccineEntry(name: "乙肝疫苗", ageRange: "出生24h内", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "卡介苗", ageRange: "出生24h内", doses: "1剂", isRequired: true),
    VaccineEntry(name: "乙肝疫苗", ageRange: "1月龄", doses: "第2剂", isRequired: true),
    VaccineEntry(name: "脊灰灭活疫苗", ageRange: "2月龄", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "脊灰灭活疫苗", ageRange: "3月龄", doses: "第2剂", isRequired: true),
    VaccineEntry(name: "百白破疫苗", ageRange: "3月龄", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "百白破疫苗", ageRange: "4月龄", doses: "第2剂", isRequired: true),
    VaccineEntry(name: "百白破疫苗", ageRange: "5月龄", doses: "第3剂", isRequired: true),
    VaccineEntry(name: "乙肝疫苗", ageRange: "6月龄", doses: "第3剂", isRequired: true),
    VaccineEntry(name: "A群流脑疫苗", ageRange: "6月龄", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "麻腮风疫苗", ageRange: "8月龄", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "乙脑减毒疫苗", ageRange: "8月龄", doses: "第1剂", isRequired: true),
    VaccineEntry(name: "甲肝减毒疫苗", ageRange: "18月龄", doses: "1剂", isRequired: true),
    VaccineEntry(name: "百白破疫苗", ageRange: "18月龄", doses: "第4剂", isRequired: true),
    VaccineEntry(name: "麻腮风疫苗", ageRange: "18月龄", doses: "第2剂", isRequired: true),
    VaccineEntry(name: "手足口疫苗(EV71)", ageRange: "6月龄起", doses: "2剂", isRequired: false),
    VaccineEntry(name: "水痘疫苗", ageRange: "12月龄", doses: "2剂", isRequired: false),
    VaccineEntry(name: "13价肺炎疫苗", ageRange: "2月龄起", doses: "4剂", isRequired: false),
    VaccineEntry(name: "轮状病毒疫苗", ageRange: "2月龄起", doses: "3剂", isRequired: false),
    VaccineEntry(name: "流感疫苗", ageRange: "6月龄起", doses: "每年1剂", isRequired: false),
]
