import SwiftUI

struct WatchHomeView: View {
    @State private var daysUntilPeriod: Int = 14
    @State private var currentPhase: String = "安全期"
    @State private var nextMedName: String?
    @State private var nextMedTime: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                periodStatusCard
                if nextMedName != nil {
                    medicationCard
                }
                actionButtons
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("Luna")
    }

    private var periodStatusCard: some View {
        VStack(spacing: 4) {
            Image(systemName: "moon.fill")
                .font(.system(size: 20))
                .foregroundColor(Color(red: 1, green: 0.42, blue: 0.42))

            Text("\(daysUntilPeriod)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 1, green: 0.42, blue: 0.42))

            Text("天后来经期")
                .font(.system(size: 12))
                .foregroundColor(.secondary)

            Text(currentPhase)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(red: 1, green: 0.96, blue: 0.96).opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var medicationCard: some View {
        VStack(spacing: 4) {
            Image(systemName: "pill.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(.red)

            if let med = nextMedName, let time = nextMedTime {
                Text(med)
                    .font(.system(size: 13, weight: .medium))
                Text(time)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.red.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var actionButtons: some View {
        VStack(spacing: 8) {
            Button {
                // Mark period started
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 12))
                    Text("来了")
                        .font(.system(size: 13, weight: .medium))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.94, green: 0.27, blue: 0.27))

            Button {
                // Mark period ended
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12))
                    Text("结束了")
                        .font(.system(size: 13, weight: .medium))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            if nextMedName != nil {
                Button {
                    // Mark medication taken
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "pill.fill")
                            .font(.system(size: 12))
                        Text("已服药")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.purple)
            }
        }
    }
}
