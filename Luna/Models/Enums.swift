import Foundation

enum AppMode: String, Codable, CaseIterable {
    case period = "经期"
    case fertility = "备孕"
    case pregnancy = "怀孕"
    case parenting = "育儿"

    var icon: String {
        switch self {
        case .period: return "drop.fill"
        case .fertility: return "heart.fill"
        case .pregnancy: return "figure.stand"
        case .parenting: return "figure.and.child.holdinghands"
        }
    }

    var color: String {
        switch self {
        case .period: return "periodRed"
        case .fertility: return "fertilePurple"
        case .pregnancy: return "warmOrange"
        case .parenting: return "safeGreen"
        }
    }
}

enum CyclePhase: String, Codable {
    case menstrual = "经期"
    case follicular = "卵泡期"
    case ovulation = "排卵期"
    case luteal = "黄体期"

    var description: String {
        switch self {
        case .menstrual: return "注意保暖和休息"
        case .follicular: return "精力充沛，适合运动"
        case .ovulation: return "排卵期，注意身体信号"
        case .luteal: return "保持心情舒畅"
        }
    }

    var icon: String {
        switch self {
        case .menstrual: return "drop.fill"
        case .follicular: return "leaf.fill"
        case .ovulation: return "sparkles"
        case .luteal: return "moon.fill"
        }
    }
}

enum Mood: String, Codable, CaseIterable {
    case happy = "开心"
    case calm = "平静"
    case sad = "难过"
    case anxious = "焦虑"
    case angry = "生气"
    case tired = "疲惫"
    case energetic = "精力充沛"
    case romantic = "甜蜜"

    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .happy: return "face.smiling.fill"
        case .calm: return "leaf.fill"
        case .sad: return "cloud.rain.fill"
        case .anxious: return "bolt.heart.fill"
        case .angry: return "flame.fill"
        case .tired: return "moon.zzz.fill"
        case .energetic: return "bolt.fill"
        case .romantic: return "heart.fill"
        }
    }

    var color: String {
        switch self {
        case .happy: return "FBBF24"
        case .calm: return "34D399"
        case .sad: return "60A5FA"
        case .anxious: return "A78BFA"
        case .angry: return "F87171"
        case .tired: return "9CA3AF"
        case .energetic: return "F97316"
        case .romantic: return "F472B6"
        }
    }
}

enum Symptom: String, Codable, CaseIterable, Identifiable {
    case cramps = "痛经"
    case headache = "头痛"
    case breastTenderness = "乳房胀痛"
    case bloating = "腹胀"
    case acne = "痘痘"
    case backPain = "腰痛"
    case nausea = "恶心"
    case fatigue = "疲劳"
    case insomnia = "失眠"
    case moodSwings = "情绪波动"
    case dizziness = "头晕"
    case appetite = "食欲变化"
    case hotFlash = "潮热"
    case coldHands = "手脚冰凉"
    case diarrhea = "腹泻"
    case constipation = "便秘"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .cramps: return "waveform.path"
        case .headache: return "brain.head.profile"
        case .breastTenderness: return "heart.circle"
        case .bloating: return "circle.dashed"
        case .acne: return "circle.grid.3x3"
        case .backPain: return "figure.stand"
        case .nausea: return "stomach"
        case .fatigue: return "battery.25percent"
        case .insomnia: return "moon.stars"
        case .moodSwings: return "theatermasks"
        case .dizziness: return "tornado"
        case .appetite: return "fork.knife"
        case .hotFlash: return "thermometer.sun"
        case .coldHands: return "snowflake"
        case .diarrhea: return "wind"
        case .constipation: return "pause.circle"
        }
    }
}

enum DischargeType: String, Codable, CaseIterable {
    case none = "无"
    case light = "少量"
    case normal = "正常"
    case heavy = "量多"
    case sticky = "黏稠"
    case eggWhite = "蛋清状"
    case watery = "水样"
}
