// 饮食计划页：3 个参考日轮换展示 + 打卡
import SwiftUI

struct DietView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    wakePicker
                    todayCard
                    refCards
                    tipsCard
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("饮食计划")
            .onChange(of: store.profile.wakeType) { _ in
                NotificationManager.shared.rescheduleAll(store: store)
            }
        }
    }

    private var wakePicker: some View {
        Picker("起床时间", selection: Binding(
            get: { store.profile.wakeType },
            set: { store.profile.wakeType = $0 })) {
            ForEach(WakeType.allCases) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.segmented)
        .padding(.top, 4)
    }

    private var todayCard: some View {
        let plan = store.plan()
        let slots = store.todaySlots()
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📅 今天 · \(plan.refName)").font(.headline)
                Spacer()
                Text("\(slots.filter { store.isMealChecked($0.id) }.count)/\(slots.count) 已打卡")
                    .font(.caption).foregroundColor(.secondary)
            }
            ForEach(slots) { slot in
                slotRow(slot)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func slotRow(_ slot: MealSlot) -> some View {
        let checked = store.isMealChecked(slot.id)
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(store.effectiveTime(metaId: slot.id, defaultTime: slot.defaultTime))
                        .font(.caption).bold()
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color(red: 0.72, green: 0.16, blue: 0.15).opacity(0.12))
                        .foregroundColor(Color(red: 0.72, green: 0.16, blue: 0.15))
                        .clipShape(Capsule())
                    Text(slot.title).font(.subheadline.bold())
                }
                Text(slot.items.joined(separator: "、")).font(.subheadline)
                if let note = slot.note {
                    Text(note).font(.caption).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button {
                store.toggleMeal(slot.id)
            } label: {
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(checked ? .green : .secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
    }

    private var refCards: some View {
        VStack(spacing: 12) {
            ForEach(DietPlanData.plans(for: store.profile.wakeType)) { plan in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("🔖 \(plan.refName)").font(.subheadline.bold())
                        Spacer()
                        NavigationLink {
                            DeliveryView()
                        } label: {
                            Label("点外卖", systemImage: "scooter").font(.caption)
                        }
                    }
                    ForEach(DietPlanData.slots(for: store.profile.wakeType), id: \.id) { meta in
                        if let meal = plan.meals[meta.id] {
                            HStack(alignment: .top, spacing: 8) {
                                Text(meta.title)
                                    .font(.caption)
                                    .frame(width: 96, alignment: .leading)
                                    .foregroundColor(.secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(meal.items.joined(separator: "、")).font(.caption)
                                    if let note = meal.note {
                                        Text(note).font(.caption2).foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(DietPlanData.tips, id: \.self) { tip in
                Text("· \(tip)").font(.caption).foregroundColor(.secondary)
            }
            Text("· 晚上起床的参考2/3由同类食谱菜品编排，可直接修改 DietPlanData.swift 定制。")
                .font(.caption2).foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
