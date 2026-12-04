// 首次启动引导：录入身体情况
import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore

    @State private var name = ""
    @State private var gender = "男"
    @State private var heightCm: Double = 170
    @State private var weightText = "50"
    @State private var targetText = "60"
    @State private var wakeType: WakeType = .morning
    @State private var experience: Experience = .beginner
    @State private var place: TrainingPlace = .home
    @State private var requesting = false

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("昵称（选填）", text: $name)
                    Picker("性别", selection: $gender) {
                        ForEach(["男", "女"], id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                    HStack {
                        Text("身高")
                        Slider(value: $heightCm, in: 140...210, step: 1)
                        Text("\(Int(heightCm)) cm").monospacedDigit()
                    }
                }
                Section("体重目标") {
                    HStack {
                        Text("当前体重")
                        Spacer()
                        TextField("50", text: $weightText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Text("kg")
                    }
                    HStack {
                        Text("目标体重")
                        Spacer()
                        TextField("60", text: $targetText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Text("kg")
                    }
                    let w = Double(weightText) ?? 50
                    let h = heightCm / 100
                    if h > 0 {
                        Text("当前 BMI：\(String(format: "%.1f", w / (h * h)))")
                            .foregroundColor(.secondary)
                            .font(.footnote)
                    }
                }
                Section("作息与训练") {
                    Picker("起床时间", selection: $wakeType) {
                        ForEach(WakeType.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Picker("运动基础", selection: $experience) {
                        ForEach(Experience.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("训练场地", selection: $place) {
                        ForEach(TrainingPlace.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                Section {
                    Button {
                        Task { await start() }
                    } label: {
                        if requesting {
                            ProgressView()
                        } else {
                            Text("🚀 开始增重之旅").frame(maxWidth: .infinity).bold()
                        }
                    }
                    .disabled(requesting)
                } footer: {
                    Text("开启后 App 会申请通知权限，到点提醒你吃饭、喝水、训练、称重。饮食计划按你选的起床时间自动轮换。")
                }
            }
            .navigationTitle("创建我的增重档案")
        }
    }

    private func start() async {
        requesting = true
        let granted = await NotificationManager.shared.requestAuthorization()
        store.profile = UserProfile(
            name: name, gender: gender, heightCm: heightCm,
            startWeightKg: Double(weightText) ?? 50,
            targetWeightKg: Double(targetText) ?? 60,
            wakeType: wakeType, experience: experience, place: place)
        store.onboardingDone = true
        NotificationManager.shared.rescheduleAll(store: store)
        if granted {
            await NotificationManager.shared.sendTest()
        }
        requesting = false
    }
}
