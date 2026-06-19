import SwiftUI
import SwiftData

struct DailyRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var logs: [DailyLog]
    @State private var selectedDate = Date()
    @State private var selectedMood: Mood?
    @State private var selectedSymptoms: Set<Symptom> = []
    @State private var weight: String = ""
    @State private var temperature: String = ""
    @State private var notes: String = ""
    @State private var painLevel: Int = 0
    @State private var showSavedToast = false

    private var todayLog: DailyLog? {
        let startOfDay = Calendar.current.startOfDay(for: selectedDate)
        return logs.first { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        dateSelector
                        moodSection
                        symptomSection
                        painSection
                        bodyDataSection
                        notesSection
                        saveButton
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }

                if showSavedToast {
                    VStack {
                        Spacer()
                        toast
                            .padding(.bottom, 32)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("每日记录")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
            .onAppear { loadExistingLog() }
            .onChange(of: selectedDate) { _, _ in loadExistingLog() }
        }
    }

    private var dateSelector: some View {
        HStack {
            Button(action: { selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(LunaTheme.textSecondary)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(formattedDate)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                if Calendar.current.isDateInToday(selectedDate) {
                    Text("今天")
                        .font(.caption)
                        .foregroundColor(LunaTheme.primary)
                }
            }

            Spacer()

            Button(action: { selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(LunaTheme.textSecondary)
            }
            .disabled(Calendar.current.isDateInToday(selectedDate))
            .opacity(Calendar.current.isDateInToday(selectedDate) ? 0.3 : 1)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("心情")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    moodItem(mood)
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func moodItem(_ mood: Mood) -> some View {
        let isSelected = selectedMood == mood
        return VStack(spacing: 6) {
            Image(systemName: mood.icon)
                .font(.system(size: 24))
                .foregroundColor(isSelected ? Color(hex: mood.color) : LunaTheme.textTertiary)
            Text(mood.displayName)
                .font(.system(size: 11))
                .foregroundColor(isSelected ? Color(hex: mood.color) : LunaTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(isSelected ? Color(hex: mood.color).opacity(0.1) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(isSelected ? Color(hex: mood.color).opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
        .onTapGesture { selectedMood = isSelected ? nil : mood }
    }

    private var symptomSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("症状")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            FlowLayout(spacing: 8) {
                ForEach(Symptom.allCases, id: \.self) { symptom in
                    symptomChip(symptom)
                }
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func symptomChip(_ symptom: Symptom) -> some View {
        let isSelected = selectedSymptoms.contains(symptom)
        return HStack(spacing: 6) {
            Image(systemName: symptom.icon)
                .font(.system(size: 12))
                .foregroundColor(isSelected ? LunaTheme.primary : LunaTheme.textTertiary)
            Text(symptom.displayName)
                .font(.system(size: 13))
                .foregroundColor(isSelected ? LunaTheme.primary : LunaTheme.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? LunaTheme.primary.opacity(0.1) : LunaTheme.border)
        .clipShape(Capsule())
        .overlay(
            Capsule().strokeBorder(isSelected ? LunaTheme.primary.opacity(0.4) : Color.clear, lineWidth: 1)
        )
        .onTapGesture {
            if isSelected { selectedSymptoms.remove(symptom) }
            else { selectedSymptoms.insert(symptom) }
        }
    }

    private var bodyDataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("身体数据")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            HStack(spacing: 12) {
                dataField(icon: "scalemass", placeholder: "体重 kg", text: $weight)
                dataField(icon: "thermometer.medium", placeholder: "体温 °C", text: $temperature)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var painSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("疼痛程度")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(LunaTheme.textPrimary)
                Spacer()
                Text(painLevel == 0 ? "无" : "\(painLevel)/10")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(painLevel == 0 ? LunaTheme.textTertiary : painColor)
            }

            HStack(spacing: 4) {
                ForEach(1...10, id: \.self) { level in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            painLevel = painLevel == level ? 0 : level
                        }
                    } label: {
                        Circle()
                            .fill(level <= painLevel ? painColor : LunaTheme.border)
                            .frame(width: 28, height: 28)
                            .overlay {
                                if level <= painLevel {
                                    Text("\(level)")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }

            if painLevel > 0 {
                Text(painDescription)
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textTertiary)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var painColor: Color {
        switch painLevel {
        case 1...3: return LunaTheme.safeGreen
        case 4...6: return LunaTheme.fertileOrange
        case 7...10: return LunaTheme.periodRed
        default: return LunaTheme.textTertiary
        }
    }

    private var painDescription: String {
        switch painLevel {
        case 1...2: return "轻微不适，不影响日常"
        case 3...4: return "中度疼痛，可忍受"
        case 5...6: return "明显疼痛，影响注意力"
        case 7...8: return "严重疼痛，建议服药"
        case 9...10: return "剧烈疼痛，建议就医"
        default: return ""
        }
    }

    private func dataField(icon: String, placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(LunaTheme.primary)
            TextField(placeholder, text: text)
                .font(.system(size: 14))
                .keyboardType(.decimalPad)
        }
        .padding(12)
        .background(LunaTheme.border)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("备注")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)

            TextEditor(text: $notes)
                .font(.system(size: 14))
                .frame(minHeight: 80)
                .padding(8)
                .background(LunaTheme.border)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .scrollContentBackground(.hidden)
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("保存记录")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(LunaTheme.gradientPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: LunaTheme.primary.opacity(0.3), radius: 8, y: 4)
        }
    }

    private var toast: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(LunaTheme.safeGreen)
            Text("已保存")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(LunaTheme.textPrimary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        return formatter.string(from: selectedDate)
    }

    private func loadExistingLog() {
        guard let log = todayLog else {
            selectedMood = nil
            selectedSymptoms = []
            weight = ""
            temperature = ""
            painLevel = 0
            notes = ""
            return
        }
        selectedMood = log.mood
        selectedSymptoms = Set(log.symptoms)
        weight = log.weight.map { String($0) } ?? ""
        temperature = log.temperature.map { String($0) } ?? ""
        painLevel = log.painLevel ?? 0
        notes = log.notes ?? ""
    }

    private func save() {
        let log = todayLog ?? DailyLog(date: selectedDate)
        if todayLog == nil { modelContext.insert(log) }

        log.mood = selectedMood
        log.symptoms = Array(selectedSymptoms)
        log.weight = Double(weight)
        log.temperature = Double(temperature)
        log.painLevel = painLevel > 0 ? painLevel : nil
        log.notes = notes.isEmpty ? nil : notes

        withAnimation(.spring(duration: 0.3)) { showSavedToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showSavedToast = false }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(in: proposal.width ?? 0, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(in: bounds.width, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(in width: CGFloat, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: width, height: y + rowHeight), positions)
    }
}
