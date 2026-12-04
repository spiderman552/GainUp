// 全局状态与本地持久化
import SwiftUI
import Combine

final class AppStore: ObservableObject {

    // MARK: - 持久化快照
    struct Snapshot: Codable {
        var profile: UserProfile = UserProfile()
        var weights: [WeightRecord] = []
        var water: [String: Double] = [:]
        var mealChecks: [String: Set<String>] = [:]
        var workoutChecks: [String: Set<String>] = [:]
        var slotTimes: [String: String] = [:]
        var remindersEnabled: Bool = true
        var waterCount: Int = 6
        var waterGoalMl: Double = 2000
        var pushPlusToken: String = ""
        var onboardingDone: Bool = false
    }

    @Published var profile: UserProfile {
        didSet { save() }
    }
    @Published var weights: [WeightRecord] {
        didSet { save() }
    }
    @Published var water: [String: Double] {
        didSet { save() }
    }
    @Published var mealChecks: [String: Set<String>] {
        didSet { save() }
    }
    @Published var workoutChecks: [String: Set<String>] {
        didSet { save() }
    }
    @Published var slotTimes: [String: String] {
        didSet { save() }
    }
    @Published var remindersEnabled: Bool {
        didSet { save() }
    }
    @Published var waterCount: Int {
        didSet { save() }
    }
    @Published var waterGoalMl: Double {
        didSet { save() }
    }
    @Published var pushPlusToken: String {
        didSet { save() }
    }
    @Published var onboardingDone: Bool {
        didSet { save() }
    }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("gainup_store.json")
    }

        init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = dir.appendingPathComponent("gainup_store.json")
        let snapshot: Snapshot
        if let data = try? Data(contentsOf: url),

           let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            snapshot = decoded
        } else {
            snapshot = Snapshot()
        }
        profile = snapshot.profile
        weights = snapshot.weights.sorted { $0.dateKey < $1.dateKey }
        water = snapshot.water
        mealChecks = snapshot.mealChecks
        workoutChecks = snapshot.workoutChecks
        slotTimes = snapshot.slotTimes
        remindersEnabled = snapshot.remindersEnabled
        waterCount = snapshot.waterCount
        waterGoalMl = snapshot.waterGoalMl
        pushPlusToken = snapshot.pushPlusToken
        onboardingDone = snapshot.onboardingDone
    }

    private func save() {
        let s = Snapshot(profile: profile, weights: weights, water: water,
                         mealChecks: mealChecks, workoutChecks: workoutChecks,
                         slotTimes: slotTimes, remindersEnabled: remindersEnabled,
                         waterCount: waterCount, waterGoalMl: waterGoalMl,
                         pushPlusToken: pushPlusToken, onboardingDone: onboardingDone)
        if let data = try? JSONEncoder().encode(s) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    func resetAll() {
        try? FileManager.default.removeItem(at: fileURL)
        profile = UserProfile()
        weights = []
        water = [:]
        mealChecks = [:]
        workoutChecks = [:]
        slotTimes = [:]
        remindersEnabled = true
        waterCount = 6
        waterGoalMl = 2000
        pushPlusToken = ""
        onboardingDone = false
    }

    // MARK: - 日期工具
    static func dateKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    /// 食谱按 3 天轮换：返回 0/1/2
    func dayIndex(for date: Date = Date()) -> Int {
        let base = Calendar.current.startOfDay(for: Date(timeIntervalSinceReferenceDate: 0))
        let days = Calendar.current.dateComponents([.day],
                                                   from: base,
                                                   to: Calendar.current.startOfDay(for: date)).day ?? 0
        return ((days % 3) + 3) % 3
    }

    func plan(for date: Date = Date()) -> DayPlan {
        DietPlanData.plans(for: profile.wakeType)[dayIndex(for: date)]
    }

    func metaSlots() -> [DietPlanData.SlotMeta] {
        DietPlanData.slots(for: profile.wakeType)
    }

    /// 某餐次实际提醒时间（用户改过的优先）
    func effectiveTime(metaId: String, defaultTime: String) -> String {
        slotTimes[metaId] ?? defaultTime
    }

    static func minutes(of time: String) -> Int? {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, parts[0] >= 0, parts[0] < 24, parts[1] >= 0, parts[1] < 60 else { return nil }
        return parts[0] * 60 + parts[1]
    }

    /// 今天该吃的下一餐
    func nextMeal(now: Date = Date()) -> MealSlot? {
        let plan = self.plan(for: now)
        let comps = Calendar.current.dateComponents([.hour, .minute], from: now)
        let nowMinutes = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        for meta in metaSlots() {
            guard let slot = slot(from: meta, in: plan) else { continue }
            let t = minutes(of: effectiveTime(metaId: meta.id, defaultTime: meta.defaultTime)) ?? nowMinutes
            if t >= nowMinutes - 30 && t <= nowMinutes + 240 {
                return slot
            }
        }
        return nil
    }

    func slot(from meta: DietPlanData.SlotMeta, in plan: DayPlan) -> MealSlot? {
        guard let meal = plan.meals[meta.id] else { return nil }
        return MealSlot(id: meta.id, title: meta.title, timeText: meta.timeText,
                        defaultTime: meta.defaultTime, isMain: meta.isMain,
                        refName: plan.refName, items: meal.items, note: meal.note)
    }

    /// 今天全部餐次（带实际时间）
    func todaySlots() -> [MealSlot] {
        let plan = self.plan()
        return metaSlots().compactMap { slot(from: $0, in: plan) }
    }

    // MARK: - 打卡
    func toggleMeal(_ slotId: String, dateKey: String = AppStore.dateKey()) {
        var set = mealChecks[dateKey] ?? []
        if set.contains(slotId) { set.remove(slotId) } else { set.insert(slotId) }
        mealChecks[dateKey] = set
    }

    func isMealChecked(_ slotId: String, dateKey: String = AppStore.dateKey()) -> Bool {
        (mealChecks[dateKey] ?? []).contains(slotId)
    }

    func toggleWorkout(_ weekday: Int, dateKey: String = AppStore.dateKey()) {
        var set = workoutChecks[dateKey] ?? []
        if set.contains("\(weekday)") { set.remove("\(weekday)") } else { set.insert("\(weekday)") }
        workoutChecks[dateKey] = set
    }

    // MARK: - 喝水
    func addWater(_ ml: Double = 250) {
        let key = Self.dateKey()
        water[key, default: 0] += ml
    }

    func todayWater() -> Double { water[Self.dateKey(), default: 0] }

    // MARK: - 体重
    var currentWeight: Double {
        weights.last?.kg ?? profile.startWeightKg
    }

    var bmi: Double {
        let h = profile.heightCm / 100
        guard h > 0 else { return 0 }
        return currentWeight / (h * h)
    }

    /// 增重进度 0~1
    var gainProgress: Double {
        let total = profile.targetWeightKg - profile.startWeightKg
        guard total > 0 else { return 0 }
        return min(max((currentWeight - profile.startWeightKg) / total, 0), 1)
    }

    func addWeight(_ kg: Double) {
        let key = Self.dateKey()
        weights.removeAll { $0.dateKey == key }
        weights.append(WeightRecord(dateKey: key, kg: kg))
        weights.sort { $0.dateKey < $1.dateKey }
    }

    /// 连续称重打卡天数
    func weightStreak() -> Int {
        let cal = Calendar.current
        var day = Date()
        var streak = 0
        // 今天没称不算断，从昨天往前数
        if weights.first(where: { $0.dateKey == Self.dateKey(day) }) == nil {
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        while true {
            if weights.first(where: { $0.dateKey == Self.dateKey(day) }) != nil {
                streak += 1
                day = cal.date(byAdding: .day, value: -1, to: day) ?? day
            } else {
                break
            }
            if streak > 3650 { break }
        }
        return streak
    }

    // MARK: - 饮食计划文本（微信推送用）
    func todayPlanText() -> String {
        let slots = todaySlots()
        let plan = self.plan()
        var lines = ["📅 今日增重食谱（\(profile.wakeType.rawValue) · \(plan.refName)）", ""]
        for s in slots {
            let time = effectiveTime(metaId: s.id, defaultTime: s.defaultTime)
            lines.append("🍽 \(s.title)（\(time)）")
            lines.append(s.items.joined(separator: "、"))
            if let note = s.note { lines.append(note) }
            lines.append("")
        }
        lines.append("每日碳水、肉食摄入量应不低于食谱推荐量。")
        return lines.joined(separator: "\n")
    }
}
