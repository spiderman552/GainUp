// 我的：档案 / 提醒 / 微信推送 / 关于
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var pushing = false
    @State private var pushResult: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("我的档案") {
                    TextField("昵称", text: Binding(
                        get: { store.profile.name },
                        set: { store.profile.name = $0 }))
                    Picker("性别", selection: Binding(
                        get: { store.profile.gender },
                        set: { store.profile.gender = $0 })) {
                        ForEach(["男", "女"], id: \.self) { Text($0) }
                    }
                    HStack {
                        Text("身高")
                        Slider(value: Binding(
                            get: { store.profile.heightCm },
                            set: { store.profile.heightCm = $0 }), in: 140...210, step: 1)
                        Text("\(Int(store.profile.heightCm)) cm").monospacedDigit()
                    }
                    HStack {
                        Text("起始体重")
                        Spacer()
                        TextField("", value: Binding(
                            get: { store.profile.startWeightKg },
                            set: { store.profile.startWeightKg = $0 }), format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Text("kg")
                    }
                    HStack {
                        Text("目标体重")
                        Spacer()
                        TextField("", value: Binding(
                            get: { store.profile.targetWeightKg },
                            set: { store.profile.targetWeightKg = $0 }), format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Text("kg")
                    }
                }

                Section("作息与训练") {
                    Picker("起床时间", selection: Binding(
                        get: { store.profile.wakeType },
                        set: { store.profile.wakeType = $0
                            NotificationManager.shared.rescheduleAll(store: store) })) {
                        ForEach(WakeType.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("运动基础", selection: Binding(
                        get: { store.profile.experience },
                        set: { store.profile.experience = $0
                            NotificationManager.shared.rescheduleAll(store: store) })) {
                        ForEach(Experience.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("训练场地", selection: Binding(
                        get: { store.profile.place },
                        set: { store.profile.place = $0
                            NotificationManager.shared.rescheduleAll(store: store) })) {
                        ForEach(TrainingPlace.allCases) { Text($0.rawValue).tag($0) }
                    }
                }

                Section {
                    NavigationLink("提醒设置（饭点/喝水/称重）") { RemindersView() }
                }

                Section("微信推送") {
                    TextField("pushplus token（pushplus.plus 免费获取）", text: Binding(
                        get: { store.pushPlusToken },
                        set: { store.pushPlusToken = $0 }))
                    Button {
                        pushing = true
                        Task {
                            let ok = await PushPlusService.send(
                                token: store.pushPlusToken,
                                title: "今日增重食谱",
                                content: store.todayPlanText())
                            pushResult = ok ? "✅ 已发送到微信，记得去公众号查看" : "❌ 发送失败，请检查 token 或网络"
                            pushing = false
                        }
                    } label: {
                        if pushing { ProgressView() } else { Text("发送今日食谱测试") }
                    }
                    .disabled(store.pushPlusToken.isEmpty || pushing)
                    if let pushResult {
                        Text(pushResult).font(.caption).foregroundColor(.secondary)
                    }
                } footer: {
                    Text("关注 pushplus 公众号并获取 token 后填写。也可用仓库自带的 GitHub Actions 定时任务每天自动推送。")
                }

                Section {
                    Button("重置全部数据（谨慎）", role: .destructive) {
                        store.resetAll()
                    }
                }
            }
            .navigationTitle("我的")
        }
    }
}
