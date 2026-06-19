import SwiftUI
import SwiftData

struct GrowthTimelineView: View {
    @Query(sort: \GrowthRecord.date, order: .reverse) private var records: [GrowthRecord]
    @Environment(\.modelContext) private var modelContext
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                if records.isEmpty {
                    EmptyStateView(
                        icon: "photo.on.rectangle.angled",
                        title: "成长时间轴",
                        subtitle: "记录宝宝的每一个精彩瞬间\n点击右上角添加记录"
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(records) { record in
                                recordCard(record)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("成长记录")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(LunaTheme.primary)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddGrowthRecordSheet(modelContext: modelContext)
            }
        }
    }

    private func recordCard(_ record: GrowthRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(formatDate(record.date))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(LunaTheme.primary)
                Spacer()
            }

            HStack(spacing: 16) {
                if let w = record.weight {
                    measureItem(icon: "scalemass", value: String(format: "%.1f", w), unit: "kg")
                }
                if let h = record.height {
                    measureItem(icon: "ruler", value: String(format: "%.1f", h), unit: "cm")
                }
                if let hc = record.headCircumference {
                    measureItem(icon: "circle.circle", value: String(format: "%.1f", hc), unit: "cm")
                }
            }

            if let notes = record.notes, !notes.isEmpty {
                Text(notes)
                    .font(.system(size: 13))
                    .foregroundColor(LunaTheme.textSecondary)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func measureItem(icon: String, value: String, unit: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(LunaTheme.primary)
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(LunaTheme.textPrimary)
            Text(unit)
                .font(.system(size: 11))
                .foregroundColor(LunaTheme.textTertiary)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}

struct AddGrowthRecordSheet: View {
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var weightStr = ""
    @State private var heightStr = ""
    @State private var headStr = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("日期", selection: $date, displayedComponents: .date)

                Section("测量数据") {
                    HStack {
                        Text("体重 (kg)")
                        Spacer()
                        TextField("0.0", text: $weightStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("身长 (cm)")
                        Spacer()
                        TextField("0.0", text: $heightStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("头围 (cm)")
                        Spacer()
                        TextField("0.0", text: $headStr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("备注") {
                    TextField("记录宝宝的变化...", text: $notes)
                }
            }
            .navigationTitle("添加记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(weightStr.isEmpty && heightStr.isEmpty && headStr.isEmpty)
                }
            }
        }
    }

    private func save() {
        let record = GrowthRecord(
            date: date,
            weight: Double(weightStr),
            height: Double(heightStr),
            headCircumference: Double(headStr),
            notes: notes.isEmpty ? nil : notes
        )
        modelContext.insert(record)
        dismiss()
    }
}
