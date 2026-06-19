import SwiftUI
import SwiftData

struct FoodSafetyView: View {
    @State private var searchText = ""

    private var filteredFoods: [FoodEntry] {
        if searchText.isEmpty { return allFoods }
        return allFoods.filter { $0.name.contains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunaTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        searchBar

                        if filteredFoods.isEmpty {
                            EmptyStateView(
                                icon: "magnifyingglass",
                                title: "未找到结果",
                                subtitle: "试试其他关键词"
                            )
                        } else {
                            LazyVStack(spacing: 8) {
                                ForEach(filteredFoods) { food in
                                    foodRow(food)
                                }
                            }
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
                    Text("能不能吃")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(LunaTheme.textPrimary)
                }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(LunaTheme.textTertiary)
            TextField("搜索食物...", text: $searchText)
                .font(.system(size: 15))
        }
        .padding(12)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
    }

    private func foodRow(_ food: FoodEntry) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(safetyColor(food.safety))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(food.name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(LunaTheme.textPrimary)
                Text(food.reason)
                    .font(.system(size: 12))
                    .foregroundColor(LunaTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            Text(food.safety.label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(safetyColor(food.safety))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(safetyColor(food.safety).opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(12)
        .background(LunaTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.02), radius: 3, y: 1)
    }

    private func safetyColor(_ safety: FoodSafety) -> Color {
        switch safety {
        case .safe: return LunaTheme.safeGreen
        case .limited: return LunaTheme.fertileOrange
        case .unsafe: return LunaTheme.periodRed
        }
    }
}

enum FoodSafety: String {
    case safe, limited, unsafe

    var label: String {
        switch self {
        case .safe: return "能吃"
        case .limited: return "少吃"
        case .unsafe: return "不能吃"
        }
    }
}

struct FoodEntry: Identifiable {
    let id = UUID()
    let name: String
    let category: String
    let safety: FoodSafety
    let reason: String
}

private let allFoods: [FoodEntry] = [
    FoodEntry(name: "苹果", category: "水果", safety: .safe, reason: "富含维生素和膳食纤维，孕期推荐食用"),
    FoodEntry(name: "香蕉", category: "水果", safety: .safe, reason: "含钾丰富，有助缓解孕期水肿"),
    FoodEntry(name: "西瓜", category: "水果", safety: .limited, reason: "糖分较高，适量食用，避免空腹大量食用"),
    FoodEntry(name: "山楂", category: "水果", safety: .unsafe, reason: "可能引起子宫收缩，孕早期尤其避免"),
    FoodEntry(name: "螃蟹", category: "海鲜", safety: .limited, reason: "性寒，孕早期建议避免，中晚期适量食用需充分煮熟"),
    FoodEntry(name: "生鱼片", category: "海鲜", safety: .unsafe, reason: "可能含寄生虫和细菌，孕期禁食生食"),
    FoodEntry(name: "牛奶", category: "饮品", safety: .safe, reason: "优质钙源，孕期推荐每日摄入"),
    FoodEntry(name: "咖啡", category: "饮品", safety: .limited, reason: "每日咖啡因摄入不超过200mg（约1杯），过量可能影响胎儿"),
    FoodEntry(name: "酒", category: "饮品", safety: .unsafe, reason: "酒精可通过胎盘，任何剂量都可能影响胎儿发育"),
    FoodEntry(name: "鸡蛋", category: "蛋白质", safety: .safe, reason: "优质蛋白质来源，需充分煮熟食用"),
    FoodEntry(name: "牛肉", category: "肉类", safety: .safe, reason: "富含铁和蛋白质，预防孕期贫血，需煮熟"),
    FoodEntry(name: "火腿肠", category: "加工食品", safety: .limited, reason: "含亚硝酸盐和添加剂较多，偶尔少量可以"),
    FoodEntry(name: "方便面", category: "加工食品", safety: .limited, reason: "营养单一，偶尔食用可搭配蔬菜和鸡蛋"),
    FoodEntry(name: "薏米", category: "谷物", safety: .unsafe, reason: "性寒滑利，中医认为可能导致流产，孕期避免"),
    FoodEntry(name: "红枣", category: "干果", safety: .safe, reason: "补血养气，适量食用对孕期有益"),
    FoodEntry(name: "桂圆", category: "干果", safety: .limited, reason: "性温热，孕早期不宜多食，中晚期适量"),
    FoodEntry(name: "菠菜", category: "蔬菜", safety: .safe, reason: "富含叶酸和铁，孕期推荐"),
    FoodEntry(name: "芦荟", category: "蔬菜", safety: .unsafe, reason: "可能引起子宫收缩和腹泻，孕期避免食用"),
    FoodEntry(name: "豆腐", category: "豆制品", safety: .safe, reason: "优质植物蛋白和钙质来源"),
    FoodEntry(name: "蜂蜜", category: "调味品", safety: .safe, reason: "天然甜味剂，适量使用安全"),
]
