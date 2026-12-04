// 提醒设置页：餐次时间 / 喝水 / 测试
import SwiftUI

struct RemindersView: View {
    @EnvironmentObject var store: AppStore
    @State private var pendingCount = 0

    var body: some View {
        Form {
            Section {
                Toggle("开启提醒", isOn: Binding(
                    get: { store.remindersEnabled },
                    set: { store.remindersEnabled = $0
                        NotificationManager.shared.rescheduleAll(store: store) }))
            } footer: {
                Text("iOS 系统限制每个 App 最多 64 条待推送，当前已排 \(pendingCount) 条。")
            }

            Section("饭点提醒（\(store.profile.wakeType.rawValue)）") {
                ForEach(DietPlanData.slots(for: store.profile.wakeType), id: \.id) { meta in
                    let time = Binding(
                        get: { store.effectiveTime(metaId: meta.id, defaultTime: meta.defaultTime) },
                        set: { store.slotTimes[meta.id] = $0
                            NotificationManager.shared.rescheduleAll(store: store) })
                    HStack {
                        Text(meta.title)
                        Spacer()
                        TextField("HH:mm", text: time)
                            .keyboardType(.numbersAndPunctuation)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
            } footer: {
                Text("格式 HH:mm，如 12:30。主要餐次（早/午/晚）会按星期播报当天具体菜品，加餐为固定提醒。")
            }

            Section("喝水提醒") {
                Stepper("每天 \(store.waterCount) 次", value: Binding(
                    get: { store.waterCount },
                    set: { store.waterCount = $0
                        NotificationManager.shared.rescheduleAll(store: store) }), in: 3...12)
                Picker("每日目标", selection: Binding(
                    get: { store.waterGoalMl },
                    set: { store.waterGoalMl = $0
                        NotificationManager.shared.rescheduleAll(store: store) })) {
                    ForEach([1500.0, 2000.0, 2500.0, 3000.0], id: \.self) {
                        Text("\(Int($0)) ml").tag($0)
                    }
                }
            } footer: {
                Text("从早 9:00 到晚 22:30 均匀分配提醒时间。")
            }

            Section {
                Button("发一条测试通知") {
                    Task { await NotificationManager.shared.sendTest() }
                }
            }
        }
        .navigationTitle("提醒设置")
        .onAppear {
            Task {
                pendingCount = await NotificationManager.shared.pendingCount()
            }
        }
    }
}
