import SwiftUI
import SwiftData

struct MedicationReminderView: View {
    @Query(sort: \Medication.createdAt) private var medications: [Medication]
    @Query(sort: \MedicationLog.takenAt, order: .reverse) private var allLogs: [MedicationLog]
    @Environment(\.modelContext) private var modelContext

    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        if medications.isEmpty {
                            emptyState
                        } else {
                            activeMedicationsSection
                            recentHistorySection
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
                    Text("用药提醒")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(LunaTheme.primary)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddMedicationSheet()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "pill.circle")
                .font(.system(size: 56))
                .foregroundColor(LunaTheme.textTertiary)

            Text("暂无用药提醒")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(LunaTheme.textSecondary)

            Text("添加常用药物，按时提醒服药\n支持止痛药续服、避孕药定时等场景")
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.textTertiary)
                .multilineTextAlignment(.center)

            Button { showAddSheet = true } label: {
                Text("添加用药")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(LunaTheme.primary)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    private var activeMedicationsSection: some View {
        VStack(spacing: 12) {
            ForEach(medications.filter(\.isActive)) { med in
                medicationCard(med)
            }
        }
    }

    private func medicationCard(_ medication: Medication) -> some View {
        let lastLog = allLogs.first { $0.medicationId == medication.id }
        let nextDoseInfo = nextDoseTime(medication: medication, lastLog: lastLog)

        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(categoryColor(medication.category).opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: medication.category.icon)
                        .font(.system(size: 20))
                        .foregroundColor(categoryColor(medication.category))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(medication.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(LunaTheme.textPrimary)

                    HStack(spacing: 8) {
                        if !medication.dosage.isEmpty {
                            Text(medication.dosage)
                                .font(.system(size: 12))
                                .foregroundColor(LunaTheme.textTertiary)
                        }
                        Text("每 \(formatInterval(medication.intervalHours))")
                            .font(.system(size: 12))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }

                Spacer()

                Button {
                    deleteMedication(medication)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(LunaTheme.textTertiary.opacity(0.5))
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(nextDoseInfo.label)
                        .font(.system(size: 13))
                        .foregroundColor(nextDoseInfo.isOverdue ? LunaTheme.periodRed : LunaTheme.textSecondary)
                    if let lastLog {
                        Text("上次服药: \(timeAgoText(lastLog.takenAt))")
                            .font(.system(size: 11))
                            .foregroundColor(LunaTheme.textTertiary)
                    }
                }

                Spacer()

                Button {
                    recordDose(medication)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                        Text("已服药")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(categoryColor(medication.category))
                    .clipShape(Capsule())
                }
            }

            if lastLog != nil {
                progressBar(medication: medication, lastLog: lastLog)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }

    private func progressBar(medication: Medication, lastLog: MedicationLog?) -> some View {
        let progress = elapsedProgress(medication: medication, lastLog: lastLog)

        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(LunaTheme.border)
                    .frame(height: 6)

                RoundedRectangle(cornerRadius: 3)
                    .fill(progress >= 1.0 ? LunaTheme.periodRed : categoryColor(medication.category))
                    .frame(width: geo.size.width * min(progress, 1.0), height: 6)
            }
        }
        .frame(height: 6)
    }

    private var recentHistorySection: some View {
        let recentLogs = Array(allLogs.prefix(10))

        return VStack(alignment: .leading, spacing: 12) {
            Text("服药记录")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(LunaTheme.textTertiary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            if recentLogs.isEmpty {
                Text("暂无服药记录")
                    .font(.system(size: 14))
                    .foregroundColor(LunaTheme.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(20)
            } else {
                VStack(spacing: 0) {
                    ForEach(recentLogs, id: \.id) { log in
                        historyRow(log)
                        if log.id != recentLogs.last?.id {
                            Divider().padding(.leading, 44)
                        }
                    }
                }
                .padding(12)
                .background(LunaTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            }
        }
    }

    private func historyRow(_ log: MedicationLog) -> some View {
        let med = medications.first { $0.id == log.medicationId }

        return HStack(spacing: 12) {
            Image(systemName: med?.category.icon ?? "pill.fill")
                .font(.system(size: 14))
                .foregroundColor(categoryColor(med?.category ?? .custom))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(med?.name ?? "未知药物")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(LunaTheme.textPrimary)
                Text(formatDate(log.takenAt))
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textTertiary)
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }

    private func recordDose(_ medication: Medication) {
        let log = MedicationLog(medicationId: medication.id)
        modelContext.insert(log)
        NotificationService.shared.scheduleMedicationReminder(medication: medication, lastTakenAt: Date())
    }

    private func deleteMedication(_ medication: Medication) {
        NotificationService.shared.cancelMedicationReminder(medicationId: medication.id)
        medication.isActive = false
    }

    private func nextDoseTime(medication: Medication, lastLog: MedicationLog?) -> (label: String, isOverdue: Bool) {
        guard let lastLog else { return ("尚未服药 — 服药后开始计时", false) }

        let nextTime = lastLog.takenAt.addingTimeInterval(medication.intervalHours * 3600)
        let remaining = nextTime.timeIntervalSince(Date())

        if remaining <= 0 {
            return ("已超时 — 建议立即服药", true)
        }

        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60

        if hours > 0 {
            return ("距下次服药: \(hours)小时\(minutes)分钟", false)
        }
        return ("距下次服药: \(minutes)分钟", false)
    }

    private func elapsedProgress(medication: Medication, lastLog: MedicationLog?) -> Double {
        guard let lastLog else { return 0 }
        let elapsed = Date().timeIntervalSince(lastLog.takenAt)
        let total = medication.intervalHours * 3600
        return elapsed / total
    }

    private func timeAgoText(_ date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 0 { return "\(hours)小时\(minutes)分钟前" }
        return "\(minutes)分钟前"
    }

    private func formatInterval(_ hours: Double) -> String {
        if hours == Double(Int(hours)) {
            return "\(Int(hours))小时"
        }
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        return "\(h)小时\(m)分"
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM/dd HH:mm"
        return formatter.string(from: date)
    }

    private func categoryColor(_ category: MedicationCategory) -> Color {
        switch category {
        case .painkiller: return LunaTheme.periodRed
        case .contraceptive: return LunaTheme.ovulationPurple
        case .supplement: return LunaTheme.safeGreen
        case .custom: return LunaTheme.primary
        }
    }
}

struct AddMedicationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedCategory: MedicationCategory = .painkiller
    @State private var name = ""
    @State private var dosage = ""
    @State private var intervalHours: Double = 8
    @State private var reminderMinutes: Double = 30

    private let presets: [(name: String, category: MedicationCategory, dosage: String, interval: Double)] = [
        ("布洛芬", .painkiller, "1粒 (200mg)", 8),
        ("对乙酰氨基酚", .painkiller, "1粒 (500mg)", 6),
        ("优思明", .contraceptive, "1粒", 24),
        ("妈富隆", .contraceptive, "1粒", 24),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        presetsSection
                        customSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("添加用药")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundColor(LunaTheme.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save() }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(name.isEmpty ? LunaTheme.textTertiary : LunaTheme.primary)
                        .disabled(name.isEmpty)
                }
            }
        }
    }

    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速添加")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(LunaTheme.textTertiary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(presets, id: \.name) { preset in
                    Button {
                        applyPreset(preset)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: preset.category.icon)
                                .font(.system(size: 16))
                            Text(preset.name)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(name == preset.name ? .white : LunaTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(name == preset.name ? categoryColor(preset.category) : LunaTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(name == preset.name ? Color.clear : LunaTheme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var customSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("自定义设置")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(LunaTheme.textTertiary)
                .textCase(.uppercase)
                .padding(.leading, 4)

            VStack(spacing: 16) {
                fieldRow(label: "药物名称", icon: "textformat") {
                    TextField("输入药名", text: $name)
                        .font(.system(size: 15))
                }

                Divider()

                fieldRow(label: "剂量", icon: "scalemass") {
                    TextField("如: 1粒 / 200mg", text: $dosage)
                        .font(.system(size: 15))
                }

                Divider()

                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 14))
                            .foregroundColor(LunaTheme.primary)
                            .frame(width: 24)
                        Text("服药间隔")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Text("\(formatInterval(intervalHours))")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(LunaTheme.primary)
                    }
                    Slider(value: $intervalHours, in: 1...48, step: 0.5)
                        .tint(LunaTheme.primary)
                }

                Divider()

                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "bell.badge")
                            .font(.system(size: 14))
                            .foregroundColor(LunaTheme.fertileOrange)
                            .frame(width: 24)
                        Text("提前提醒")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(LunaTheme.textPrimary)
                        Spacer()
                        Text("\(Int(reminderMinutes))分钟")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(LunaTheme.fertileOrange)
                    }
                    Slider(value: $reminderMinutes, in: 5...120, step: 5)
                        .tint(LunaTheme.fertileOrange)
                }

                Divider()

                HStack {
                    Image(systemName: "tag")
                        .font(.system(size: 14))
                        .foregroundColor(LunaTheme.ovulationPurple)
                        .frame(width: 24)
                    Text("分类")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(LunaTheme.textPrimary)
                    Spacer()
                    Picker("", selection: $selectedCategory) {
                        ForEach(MedicationCategory.allCases, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .tint(LunaTheme.textSecondary)
                }
            }
            .padding(16)
            .background(LunaTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
        }
    }

    private func fieldRow(label: String, icon: String, @ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.primary)
                .frame(width: 24)
            content()
        }
    }

    private func applyPreset(_ preset: (name: String, category: MedicationCategory, dosage: String, interval: Double)) {
        name = preset.name
        dosage = preset.dosage
        intervalHours = preset.interval
        selectedCategory = preset.category
    }

    private func save() {
        let medication = Medication(
            name: name,
            dosage: dosage,
            intervalHours: intervalHours,
            reminderMinutesBefore: Int(reminderMinutes),
            category: selectedCategory
        )
        modelContext.insert(medication)
        dismiss()
    }

    private func formatInterval(_ hours: Double) -> String {
        if hours == Double(Int(hours)) {
            return "\(Int(hours))小时"
        }
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        return "\(h)小时\(m)分"
    }

    private func categoryColor(_ category: MedicationCategory) -> Color {
        switch category {
        case .painkiller: return LunaTheme.periodRed
        case .contraceptive: return LunaTheme.ovulationPurple
        case .supplement: return LunaTheme.safeGreen
        case .custom: return LunaTheme.primary
        }
    }
}
