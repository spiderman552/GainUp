// 本地推送通知管理：吃饭 / 喝水 / 称重 / 训练
import UserNotifications
import Foundation

final class NotificationManager {

    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func sendTest() async {
        let content = UNMutableNotificationContent()
        content.title = "✅ 通知测试成功"
        content.body = "增重打卡的提醒已经就绪，到点会叫你吃饭喝水～"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "test", content: content, trigger: trigger)
        try? await center.add(request)
    }

    /// 依据当前设置重排全部提醒（iOS 每个应用最多 64 条待推送，本方案约 35 条以内）
    func rescheduleAll(store: AppStore) {
        center.removeAllPendingNotificationRequests()
        guard store.remindersEnabled else { return }

        let plans = DietPlanData.plans(for: store.profile.wakeType)
        let metas = DietPlanData.slots(for: store.profile.wakeType)
        let cal = Calendar.current

        // ---- 吃饭提醒 ----
        for weekday in 1...7 {
            guard let date = cal.nextDate(after: Date(),
                                          matching: DateComponents(weekday: weekday),
                                          direction: .forward) else { continue }
            let plan = plans[store.dayIndex(for: date)]
            for meta in metas {
                let timeStr = store.effectiveTime(metaId: meta.id, defaultTime: meta.defaultTime)
                guard let mins = AppStore.minutes(of: timeStr) else { continue }
                // 非主要餐次（加餐）内容固定，只排一条每日重复的
                if !meta.isMain && weekday != 1 { continue }

                let slot = store.slot(from: meta, in: plan)
                let content = UNMutableNotificationContent()
                content.title = "🍽 \(meta.title)时间到"
                if let slot = slot {
                    content.body = slot.items.joined(separator: "、") + (slot.note.map { "\n\($0)" } ?? "")
                } else {
                    content.body = "记得按食谱吃东西哦"
                }
                content.sound = .default
                content.userInfo["slotId"] = meta.id

                var comps = DateComponents()
                comps.hour = mins / 60
                comps.minute = mins % 60
                if meta.isMain { comps.weekday = weekday }
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let id = meta.isMain ? "meal-\(meta.id)-w\(weekday)" : "meal-\(meta.id)"
                let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
                center.add(request)
            }
        }

        // ---- 喝水提醒 ----
        let count = max(1, min(store.waterCount, 12))
        let start = 9 * 60, end = 22 * 60 + 30
        let step = (end - start) / max(1, count - 1)
        for i in 0..<count {
            let mins = start + step * i
            let content = UNMutableNotificationContent()
            content.title = "💧 喝水时间"
            content.body = "喝 250ml 水，向今日 \(Int(store.waterGoalMl))ml 目标前进！"
            content.sound = .default
            var comps = DateComponents()
            comps.hour = mins / 60
            comps.minute = mins % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            center.add(UNNotificationRequest(identifier: "water-\(i)", content: content, trigger: trigger))
        }

        // ---- 称重提醒 ----
        let weighHour: Int
        switch store.profile.wakeType {
        case .morning: weighHour = 7
        case .noon: weighHour = 11
        case .evening: weighHour = 17
        }
        let weighContent = UNMutableNotificationContent()
        weighContent.title = "⚖️ 称重打卡"
        weighContent.body = store.profile.wakeType == .morning
            ? "起床先上秤，空腹晨重最准！"
            : "起床了就记录一下体重吧～"
        weighContent.sound = .default
        var weighComps = DateComponents()
        weighComps.hour = weighHour
        weighComps.minute = store.profile.wakeType == .morning ? 0 : 30
        center.add(UNNotificationRequest(
            identifier: "weigh",
            content: weighContent,
            trigger: UNCalendarNotificationTrigger(dateMatching: weighComps, repeats: true)))

        // ---- 训练提醒 ----
        let workoutDays = WorkoutGenerator.generate(profile: store.profile).filter { !$0.isRest }
        for day in workoutDays {
            let content = UNMutableNotificationContent()
            content.title = "🏋️ 今日训练：\(day.title)"
            let names = day.exercises.prefix(3).map { "\($0.name) \($0.sets)×\($0.reps)" }
            content.body = names.joined(separator: "；") + "……详见App"
            content.sound = .default
            var comps = DateComponents()
            comps.hour = 19
            comps.minute = 0
            comps.weekday = day.weekday
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            center.add(UNNotificationRequest(identifier: "workout-w\(day.weekday)", content: content, trigger: trigger))
        }
    }

    /// 当前待推送数量（调试用）
    func pendingCount() async -> Int {
        await center.pendingNotificationRequests().count
    }
}
