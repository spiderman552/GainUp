// 数据模型
import Foundation

// MARK: - 起床类型
enum WakeType: String, CaseIterable, Codable, Identifiable {
    case morning = "早上起床"
    case noon = "中午起床"
    case evening = "晚上起床"
    var id: String { rawValue }
}

// MARK: - 运动基础
enum Experience: String, CaseIterable, Codable, Identifiable {
    case beginner = "新手"
    case someBase = "有一定基础"
    case advanced = "经常健身"
    var id: String { rawValue }
}

// MARK: - 训练场地
enum TrainingPlace: String, CaseIterable, Codable, Identifiable {
    case home = "在家练"
    case gym = "健身房"
    var id: String { rawValue }
}

// MARK: - 用户身体档案
struct UserProfile: Codable {
    var name: String = ""
    var gender: String = "男"
    var heightCm: Double = 170
    var startWeightKg: Double = 50
    var targetWeightKg: Double = 60
    var wakeType: WakeType = .morning
    var experience: Experience = .beginner
    var place: TrainingPlace = .home
}

// MARK: - 体重记录
struct WeightRecord: Codable, Identifiable, Equatable {
    let dateKey: String   // yyyy-MM-dd
    let kg: Double
    var id: String { dateKey }

    var date: Date {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: dateKey) ?? Date()
    }
}

// MARK: - 餐次
struct MealSlot: Identifiable {
    let id: String
    let title: String
    let timeText: String
    let defaultTime: String
    let isMain: Bool
    let refName: String
    let items: [String]
    let note: String?
}

// MARK: - 一天的饮食计划
struct DayPlan {
    let id: String
    let wakeType: WakeType
    let refIndex: Int
    let refName: String
    let meals: [String: (items: [String], note: String?)]
}

// MARK: - 训练
struct WorkoutExercise: Codable, Identifiable {
    let name: String
    let sets: Int
    let reps: String
    let restSec: Int
    let note: String
    var id: String { name }
}

struct WorkoutDay: Codable, Identifiable {
    let weekday: Int        // 1=周日 2=周一 ...
    let title: String
    let exercises: [WorkoutExercise]
    var id: Int { weekday }

    var weekdayName: String {
        ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][weekday - 1]
    }
    var isRest: Bool { exercises.isEmpty }
}
