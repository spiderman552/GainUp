// 训练页：一周计划 + 打卡 + 建议
import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var store: AppStore

    private var days: [WorkoutDay] {
        WorkoutGenerator.generate(profile: store.profile)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    summaryCard
                    ForEach(days) { day in
                        dayCard(day)
                    }
                    adviceCard
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
        }
        .navigationTitle("训练计划")
        .onAppear {
            NotificationManager.shared.rescheduleAll(store: store)
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("根据你的情况定制：\(store.profile.experience.rawValue) · \(store.profile.place.rawValue)")
                .font(.subheadline)
            Text("每周 \(days.filter { !$0.isRest }.count) 练，训练日 19:00 提醒。修改身体情况请到「我的」页。")
                .font(.caption).foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func dayCard(_ day: WorkoutDay) -> some View {
        let done = store.workoutChecks[AppStore.dateKey()]?.contains("\(day.weekday)") == true
        let isToday = Calendar.current.component(.weekday, from: Date()) == day.weekday
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(day.weekdayName) · \(day.title)")
                    .font(.subheadline.bold())
                    .foregroundColor(isToday ? Color(red: 0.72, green: 0.16, blue: 0.15) : .primary)
                if isToday {
                    Text("今天").font(.caption2).padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color(red: 0.72, green: 0.16, blue: 0.15))
                        .foregroundColor(.white).clipShape(Capsule())
                }
                Spacer()
                if !day.isRest {
                    Button {
                        store.toggleWorkout(day.weekday)
                    } label: {
                        Image(systemName: done ? "checkmark.circle.fill" : "circle")
                            .font(.title3).foregroundColor(done ? .green : .secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            if day.isRest {
                Text("休息日：好好吃饭，肌肉在休息时生长 🛌")
                    .font(.caption).foregroundColor(.secondary)
            } else {
                ForEach(day.exercises) { ex in
                    HStack(alignment: .top) {
                        Text(ex.name).font(.subheadline)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(ex.sets) 组 × \(ex.reps)").font(.caption).bold()
                            Text("休息 \(ex.restSec)s").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                    if !ex.note.isEmpty {
                        Text("· \(ex.note)").font(.caption2).foregroundColor(.secondary)
                            .padding(.leading, 8)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var adviceCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("💡 增重训练建议").font(.subheadline.bold())
            ForEach(WorkoutGenerator.advice(profile: store.profile), id: \.self) {
                Text("· \($0)").font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
