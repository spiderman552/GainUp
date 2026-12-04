// 体重页：曲线 + 统计
import SwiftUI
import Charts

struct WeightView: View {
    @EnvironmentObject var store: AppStore
    @State private var weightInput = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    statsGrid
                    chartCard
                    inputCard
                    historyList
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
        }
        .navigationTitle("体重趋势")
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            stat("当前体重", String(format: "%.1f kg", store.currentWeight))
            stat("目标体重", String(format: "%.1f kg", store.profile.targetWeightKg))
            stat("BMI", String(format: "%.1f", store.bmi))
            stat("增重进度", "\(Int(store.gainProgress * 100))%")
            stat("连续打卡", "\(store.weightStreak()) 天")
            stat("还需增重", String(format: "%.1f kg", max(0, store.profile.targetWeightKg - store.currentWeight)))
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(value).font(.title3.bold()).monospacedDigit()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("📈 近 30 天走势").font(.headline)
            let records = store.weights.suffix(30)
            if records.count < 2 {
                Text("至少记录 2 天后显示曲线").font(.caption).foregroundColor(.secondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 30)
            } else {
                Chart(records) { record in
                    LineMark(x: .value("日期", record.date), y: .value("kg", record.kg))
                        .foregroundStyle(Color(red: 0.72, green: 0.16, blue: 0.15))
                        .interpolationMethod(.catmullRom)
                    PointMark(x: .value("日期", record.date), y: .value("kg", record.kg))
                        .foregroundStyle(Color(red: 0.72, green: 0.16, blue: 0.15))
                }
                .frame(height: 220)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var inputCard: some View {
        HStack {
            TextField("记录今天体重 (kg)", text: $weightInput)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
            Button("保存") {
                if let v = Double(weightInput), v > 20, v < 200 {
                    store.addWeight(v)
                    weightInput = ""
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var historyList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🗂 全部记录").font(.headline)
            let records = store.weights.reversed()
            if records.isEmpty {
                Text("还没有记录").font(.caption).foregroundColor(.secondary)
            }
            ForEach(Array(records.prefix(60))) { r in
                HStack {
                    Text(r.dateKey).font(.subheadline)
                    Spacer()
                    Text(String(format: "%.1f kg", r.kg)).font(.subheadline).bold()
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
