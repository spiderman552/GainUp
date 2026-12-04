// 首页：下一餐 / 喝水 / 体重 / 今日训练
import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var weightInput = ""
    @State private var pushing = false
    @State private var pushResult: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    header
                    nextMealCard
                    waterCard
                    weightCard
                    workoutCard
                    wechatCard
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("增重打卡")
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting).font(.headline)
                Text("已连续称重 \(store.weightStreak()) 天 · 今日食谱：\(store.plan().refName)")
                    .font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            NavigationLink {
                WeightView()
            } label: {
                VStack(spacing: 2) {
                    Text(String(format: "%.1f", store.currentWeight)).font(.title2.bold())
                    Text("当前 kg").font(.caption2).foregroundColor(.secondary)
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = store.profile.name.isEmpty ? "" : "，\(store.profile.name)"
        switch hour {
        case 5..<11: return "早上好\(name)"
        case 11..<14: return "中午好\(name)"
        case 14..<19: return "下午好\(name)"
        default: return "晚上好\(name)"
        }
    }

    // MARK: 下一餐
    private var nextMealCard: some View {
        card {
            VStack(alignment: .leading, spacing: 10) {
                if let slot = store.nextMeal() {
                    HStack {
                        Text("🕐 下一餐：\(slot.title)").font(.headline)
                        Spacer()
                        Text(store.effectiveTime(metaId: slot.id, defaultTime: slot.defaultTime))
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                    ForEach(slot.items, id: \.self) { item in
                        HStack(spacing: 8) {
                            Circle().fill(Color(red: 0.72, green: 0.16, blue: 0.15)).frame(width: 6, height: 6)
                            Text(item).font(.subheadline)
                        }
                    }
                    if let note = slot.note {
                        Text(note).font(.caption).foregroundColor(.secondary)
                    }
                    HStack(spacing: 10) {
                        Button {
                            store.toggleMeal(slot.id)
                        } label: {
                            Label(store.isMealChecked(slot.id) ? "已打卡" : "吃完打卡",
                                  systemImage: store.isMealChecked(slot.id) ? "checkmark.circle.fill" : "checkmark.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(store.isMealChecked(slot.id))
                        NavigationLink {
                            DeliveryView()
                        } label: {
                            Label("点外卖", systemImage: "scooter")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    Text("今天的餐次都安排完啦，好好休息 💤").font(.subheadline)
                }
            }
        }
    }

    // MARK: 喝水
    private var waterCard: some View {
        let current = store.todayWater()
        let goal = store.waterGoalMl
        return card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("💧 今日饮水").font(.headline)
                    Spacer()
                    Text("\(Int(current)) / \(Int(goal)) ml").font(.subheadline).foregroundColor(.secondary)
                }
                ProgressView(value: min(current, goal), total: goal)
                    .tint(.blue)
                HStack {
                    Button("＋250ml") { store.addWater(250) }.buttonStyle(.bordered)
                    Button("＋500ml") { store.addWater(500) }.buttonStyle(.bordered)
                    Spacer()
                    Text("还差 \(max(0, Int(goal - current))) ml").font(.caption).foregroundColor(.secondary)
                }
            }
        }
    }

    // MARK: 体重
    private var weightCard: some View {
        card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("⚖️ 今日体重").font(.headline)
                    Spacer()
                    Text("目标 \(String(format: "%.1f", store.profile.targetWeightKg)) kg")
                        .font(.caption).foregroundColor(.secondary)
                }
                HStack {
                    TextField("输入今天体重", text: $weightInput)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    Button("记录") {
                        if let w = Double(weightInput), w > 20, w < 200 {
                            store.addWeight(w)
                            weightInput = ""
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                ProgressView(value: store.gainProgress)
                Text("已增重 \(String(format: "%.1f", max(0, store.currentWeight - store.profile.startWeightKg))) kg · 进度 \(Int(store.gainProgress * 100))%")
                    .font(.caption).foregroundColor(.secondary)
            }
        }
    }

    // MARK: 今日训练
    private var workoutCard: some View {
        let weekday = Calendar.current.component(.weekday, from: Date())
        let day = WorkoutGenerator.generate(profile: store.profile).first { $0.weekday == weekday }
        return card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("🏋️ 今日训练").font(.headline)
                    Spacer()
                    if let day {
                        NavigationLink("查看全部") { WorkoutView() }.font(.caption)
                    }
                }
                if let day, !day.isRest {
                    Text(day.title).font(.subheadline)
                    ForEach(day.exercises.prefix(3)) { ex in
                        HStack {
                            Text(ex.name).font(.subheadline)
                            Spacer()
                            Text("\(ex.sets) × \(ex.reps)").font(.caption).foregroundColor(.secondary)
                        }
                    }
                    if day.exercises.count > 3 {
                        Text("…共 \(day.exercises.count) 个动作").font(.caption).foregroundColor(.secondary)
                    }
                    Button(store.workoutChecks[AppStore.dateKey()]?.contains("\(day.weekday)") == true
                           ? "✅ 已练完" : "练完打卡") {
                        store.toggleWorkout(day.weekday)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(store.workoutChecks[AppStore.dateKey()]?.contains("\(day.weekday)") == true)
                } else {
                    Text("休息日：好好吃饭，肌肉在休息时生长 🛌").font(.subheadline).foregroundColor(.secondary)
                }
            }
        }
    }

    // MARK: 微信推送
    private var wechatCard: some View {
        card {
            VStack(alignment: .leading, spacing: 10) {
                Text("💬 推送今日计划到微信").font(.headline)
                if store.pushPlusToken.isEmpty {
                    Text("在「我的 → 微信推送」配置 pushplus token 后，可把今天的食谱一键发到微信。")
                        .font(.caption).foregroundColor(.secondary)
                }
                Button {
                    pushing = true
                    Task {
                        let ok = await PushPlusService.send(
                            token: store.pushPlusToken,
                            title: "今日增重食谱",
                            content: store.todayPlanText())
                        pushResult = ok ? "✅ 已发送到微信" : "❌ 发送失败，请检查 token"
                        pushing = false
                    }
                } label: {
                    if pushing { ProgressView() } else { Text("发送今日食谱") }
                }
                .buttonStyle(.bordered)
                .disabled(store.pushPlusToken.isEmpty || pushing)
                if let pushResult {
                    Text(pushResult).font(.caption).foregroundColor(.secondary)
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
