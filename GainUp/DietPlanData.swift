// 由 diet_data.json 自动生成 —— 必乐营养实验室定制《30天增重食谱》
// 修改食谱请编辑 diet_data.json 后重新生成，或直接改本文件

import Foundation

enum DietPlanData {

    struct SlotMeta {
        let id: String
        let title: String
        let timeText: String
        let defaultTime: String
        let isMain: Bool
    }

    struct RefDay {
        let refName: String
        let meals: [String: (items: [String], note: String?)]
    }

    static let tips: [String] = [
        "每日碳水、肉食摄入量应不低于食谱推荐量",
        "建议增重以月为周期，坚持周期越长成绩越好",
    ]

    static func slots(for wake: WakeType) -> [SlotMeta] {
        switch wake {
        case .morning:
            return [
                SlotMeta(id: "breakfast", title: "早餐", timeText: "7:00-9:00", defaultTime: "07:30", isMain: true),
                SlotMeta(id: "lunch", title: "午餐", timeText: "12:00-13:00", defaultTime: "12:15", isMain: true),
                SlotMeta(id: "snack1", title: "下午加餐", timeText: "15:00", defaultTime: "15:00", isMain: false),
                SlotMeta(id: "dinner", title: "晚餐", timeText: "18:00-19:00", defaultTime: "18:30", isMain: true),
                SlotMeta(id: "night", title: "夜宵/训练后加餐", timeText: "训练后", defaultTime: "21:30", isMain: false),
            ]
        case .noon:
            return [
                SlotMeta(id: "lunch", title: "午餐", timeText: "12:00-14:00", defaultTime: "12:30", isMain: true),
                SlotMeta(id: "snack1", title: "下午加餐", timeText: "16:00", defaultTime: "16:00", isMain: false),
                SlotMeta(id: "dinner", title: "晚餐", timeText: "18:00-20:00", defaultTime: "19:00", isMain: true),
                SlotMeta(id: "snack2", title: "晚上加餐", timeText: "22:00-23:00", defaultTime: "22:30", isMain: false),
                SlotMeta(id: "bedtime", title: "睡前夜宵", timeText: "睡前", defaultTime: "23:30", isMain: true),
            ]
        case .evening:
            return [
                SlotMeta(id: "dinner", title: "晚餐", timeText: "17:00-19:00", defaultTime: "18:00", isMain: true),
                SlotMeta(id: "snack1", title: "晚上加餐/训练后加餐", timeText: "训练后", defaultTime: "20:30", isMain: false),
                SlotMeta(id: "night", title: "夜宵", timeText: "23:00-24:00", defaultTime: "23:00", isMain: true),
                SlotMeta(id: "snack2", title: "半夜加餐", timeText: "半夜", defaultTime: "01:30", isMain: false),
                SlotMeta(id: "bedtime", title: "睡前餐", timeText: "睡前", defaultTime: "03:30", isMain: true),
            ]
        }
    }

    static func plans(for wake: WakeType) -> [DayPlan] {
        switch wake {
        case .morning:
            return [
                DayPlan(id: "morning-0", wakeType: .morning, refIndex: 0, refName: "参考1", meals: [
                    "breakfast": (items: ["白吐司面包片2-3片", "鸡蛋2个", "全脂牛奶1杯"], note: "餐后零食：开心果50g"),
                    "lunch": (items: ["米饭200g（约1-2碗）", "香菇鸡片", "肉丝茭白", "白灼芥兰"], note: "餐后水果：圣女果+大枣（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["面条200g/米饭200g（约1-2碗）", "牛排150g", "炒莴笋", "老鸭汤1碗"], note: nil),
                    "night": (items: ["液态超肌餐一瓶"], note: nil),
                ]),
                DayPlan(id: "morning-1", wakeType: .morning, refIndex: 1, refName: "参考2", meals: [
                    "breakfast": (items: ["香菇鸡肉饺子1份", "水煮玉米1根", "豆浆1杯"], note: "餐后零食：黑巧克力"),
                    "lunch": (items: ["米饭200g（约1-2碗）", "清蒸草鱼", "家常豆腐", "清炒蒿子秆"], note: "餐后水果：苹果+榴莲（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["面条200g/米饭200g（约1-2碗）", "凉拌胡萝卜黄瓜丝", "炒牛肉", "鸽子汤1碗"], note: nil),
                    "night": (items: ["液态超肌餐一瓶"], note: nil),
                ]),
                DayPlan(id: "morning-2", wakeType: .morning, refIndex: 2, refName: "参考3", meals: [
                    "breakfast": (items: ["包子2-3个", "小米粥/杂粮粥1碗", "鸡蛋1个"], note: "餐后零食：核桃50g"),
                    "lunch": (items: ["米饭200g/面条200g（约1-2碗）", "杂蔬丁", "炒虾仁", "香干炒肉"], note: "餐后水果：葡萄+香蕉（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["米饭200g/面条200g（约1-2碗）", "香菇炒鸡肉", "排骨汤1碗"], note: nil),
                    "night": (items: ["液态超肌餐一瓶"], note: nil),
                ]),
            ]
        case .noon:
            return [
                DayPlan(id: "noon-0", wakeType: .noon, refIndex: 0, refName: "参考1", meals: [
                    "lunch": (items: ["馒头/烧麦/花卷", "木须肉", "炒鱿鱼", "炒空心菜"], note: "餐后零食：夏威夷果50g；餐后水果：香梨+猕猴桃（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["米饭200g/面条200g（约1-2碗）", "红烧带鱼", "肉末蒸茄子", "炒西兰花", "紫菜蛋花汤1碗"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["蛋炒饭1份", "鸡腿1个", "蒜蓉豆芽菜"], note: nil),
                ]),
                DayPlan(id: "noon-1", wakeType: .noon, refIndex: 1, refName: "参考2", meals: [
                    "lunch": (items: ["米饭200g/面条200g（约1-2碗）", "芹菜炒肉", "水煮白菜", "小葱拌豆腐"], note: "餐后零食：榛子50g；餐后水果：橘子+火龙果（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["米饭200g/面条200g（约1-2碗）", "洋葱炒牛肉", "金针菇鸡丝", "猪肚汤1碗"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["汉堡1个", "菠菜花生仁"], note: nil),
                ]),
                DayPlan(id: "noon-2", wakeType: .noon, refIndex: 2, refName: "参考3", meals: [
                    "lunch": (items: ["麦片100g", "枸杞山药粥", "鸡蛋2个"], note: "餐后零食：腰果50g；餐后水果：苹果+冬枣（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "dinner": (items: ["米饭200g/面条200g（约1-2碗）", "西兰花肉片", "蒜蓉空心菜", "乌鸡汤1碗"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["披萨1份", "玉米1根"], note: nil),
                ]),
            ]
        case .evening:
            return [
                DayPlan(id: "evening-0", wakeType: .evening, refIndex: 0, refName: "参考1", meals: [
                    "dinner": (items: ["烧鸭饭/烧鸡饭1份", "蚝油双菇（口蘑、香菇）", "卤蛋1个", "猪杂汤1碗"], note: "餐后零食：杏仁50g；餐后水果：红提+李子（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "night": (items: ["炒河粉1份", "鸡腿1根", "蔬菜沙拉"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["鸡蛋瘦肉肠粉1份", "包子1个", "荷塘小炒"], note: nil),
                ]),
                DayPlan(id: "evening-1", wakeType: .evening, refIndex: 1, refName: "参考2（由同类食谱编排）", meals: [
                    "dinner": (items: ["牛肉面1大碗（面条200g+牛肉100g）", "凉拌黄瓜", "卤牛肉50g"], note: "餐后水果：香蕉+橙子（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "night": (items: ["蛋炒饭1份", "鸡腿1个", "清炒油麦菜"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["牛奶燕麦粥1碗", "水煮蛋2个", "全麦面包2片"], note: nil),
                ]),
                DayPlan(id: "evening-2", wakeType: .evening, refIndex: 2, refName: "参考3（由同类食谱编排）", meals: [
                    "dinner": (items: ["米饭200g（约1-2碗）", "红烧鸡翅", "蒜蓉西兰花", "番茄蛋汤1碗"], note: "餐后零食：核桃50g；餐后水果：苹果+葡萄（总量不低于200g）"),
                    "snack1": (items: ["液态超肌餐一瓶"], note: nil),
                    "night": (items: ["炒年糕1份", "卤蛋1个", "蔬菜沙拉"], note: nil),
                    "snack2": (items: ["液态超肌餐一瓶"], note: nil),
                    "bedtime": (items: ["小馄饨1碗", "包子1个", "凉拌豆腐"], note: nil),
                ]),
            ]
        }
    }
}
