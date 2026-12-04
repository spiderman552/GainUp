// 外卖点单页：按今天食谱一键跳转美团/饿了么/淘宝/京东
import SwiftUI

struct DeliveryView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                infoCard
                ForEach(store.todaySlots()) { slot in
                    slotCard(slot)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("按食谱点外卖")
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("🛵 根据今天的食谱自动生成点单关键词，点击平台按钮会拉起对应的 App（未安装则打开网页版）。确认后下单，3 秒完成。")
                .font(.caption).foregroundColor(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func slotCard(_ slot: MealSlot) -> some View {
        let keyword = DeliveryService.keyword(for: slot.items)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("🍽 \(slot.title)").font(.subheadline.bold())
                Spacer()
                Text(store.effectiveTime(metaId: slot.id, defaultTime: slot.defaultTime))
                    .font(.caption).foregroundColor(.secondary)
            }
            Text(slot.items.joined(separator: "、")).font(.subheadline)
            if let note = slot.note {
                Text(note).font(.caption).foregroundColor(.secondary)
            }
            if !keyword.isEmpty {
                Text("搜索关键词：\(keyword)")
                    .font(.caption).foregroundColor(.secondary)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    ForEach(DeliveryPlatform.all) { platform in
                        Button {
                            DeliveryService.open(platform: platform, keyword: keyword)
                        } label: {
                            VStack(spacing: 4) {
                                Text(platform.emoji).font(.title3)
                                Text(platform.name).font(.caption2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
