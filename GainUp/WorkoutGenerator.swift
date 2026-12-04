// 训练计划生成：根据身体情况（体重/经验/场地）生成一周训练
import Foundation

enum WorkoutGenerator {

    static func generate(profile: UserProfile) -> [WorkoutDay] {
        switch (profile.experience, profile.place) {
        case (.beginner, .home): return beginnerHome()
        case (.beginner, .gym): return beginnerGym()
        case (.someBase, .home): return intermediateHome()
        case (.someBase, .gym): return intermediateGym()
        case (.advanced, .home): return advancedHome()
        case (.advanced, .gym): return advancedGym()
        }
    }

    private static func rest(_ w: Int) -> WorkoutDay {
        WorkoutDay(weekday: w, title: "休息日", exercises: [])
    }

    private static func ex(_ name: String, _ sets: Int, _ reps: String, _ rest: Int = 90, note: String = "") -> WorkoutExercise {
        WorkoutExercise(name: name, sets: sets, reps: reps, restSec: rest, note: note)
    }

    // MARK: 新手 · 在家（每周3练：一三五）
    private static func beginnerHome() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "全身力量 A（下肢+推）", exercises: [
                ex("自重深蹲", 4, "15-20 次", 90, note: "膝盖与脚尖同向，蹲到大腿平行地面"),
                ex("俯卧撑（跪姿可降低难度）", 4, "8-15 次", 90, note: "身体保持一条直线"),
                ex("臀桥", 3, "20 次", 60),
                ex("平板支撑", 3, "30-45 秒", 60),
            ]),
            rest(3),
            WorkoutDay(weekday: 4, title: "全身力量 B（下肢+拉）", exercises: [
                ex("箭步蹲（左右各一次算一个）", 4, "20 次", 90, note: "重心放前脚脚跟"),
                ex("弹力带划船 / 桌下反向划船", 4, "12-15 次", 90, note: "感受背部发力"),
                ex("单腿臀桥（左右各一次）", 3, "16 次", 60),
                ex("超人式", 3, "15 次", 60, note: "俯卧抬起手脚，练下背部"),
            ]),
            rest(5),
            WorkoutDay(weekday: 6, title: "全身力量 C（全身+核心）", exercises: [
                ex("保加利亚分腿蹲（自重）", 3, "10-12 次/侧", 90),
                ex("上斜俯卧撑→标准俯卧撑", 4, "10-15 次", 90),
                ex("提踵", 4, "20 次", 45, note: "小腿顶峰停 1 秒"),
                ex("卷腹", 3, "20 次", 45),
            ]),
            rest(7),
        ]
    }

    // MARK: 新手 · 健身房（每周3练）
    private static func beginnerGym() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "全身 A（推为主）", exercises: [
                ex("杠铃深蹲", 4, "8-10 次", 120, note: "先空杆练动作模式"),
                ex("平板杠铃卧推", 4, "8-10 次", 120, note: "增重期小重量多练动作"),
                ex("坐姿肩推", 3, "10 次", 90),
                ex("绳索下压（三头）", 3, "12-15 次", 60),
            ]),
            rest(3),
            WorkoutDay(weekday: 4, title: "全身 B（拉为主）", exercises: [
                ex("罗马尼亚硬拉", 4, "8-10 次", 120, note: "腰背挺直，臀部后移"),
                ex("高位下拉", 4, "10-12 次", 90),
                ex("坐姿划船", 3, "10-12 次", 90),
                ex("杠铃弯举", 3, "12 次", 60),
            ]),
            rest(5),
            WorkoutDay(weekday: 6, title: "全身 C（复合+腿）", exercises: [
                ex("腿举", 4, "10-12 次", 120),
                ex("哑铃箭步蹲", 3, "10 次/侧", 90),
                ex("上斜哑铃卧推", 3, "10 次", 90),
                ex("面拉", 3, "15 次", 60, note: "改善体态，增重期别漏了肩后束"),
            ]),
            rest(7),
        ]
    }

    // MARK: 有基础 · 在家（每周4练：一二四五）
    private static func intermediateHome() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "上肢推 + 核心", exercises: [
                ex("俯卧撑（负重/钻石俯卧撑）", 5, "12-20 次", 90),
                ex("派克俯卧撑（肩）", 4, "10-15 次", 90),
                ex("双杠臂屈伸 / 椅子臂屈伸", 3, "10-15 次", 90),
                ex("平板支撑变式", 3, "45-60 秒", 45),
            ]),
            WorkoutDay(weekday: 3, title: "下肢 + 臀", exercises: [
                ex("深蹲跳 / 负重深蹲（背包）", 4, "15 次", 120),
                ex("保加利亚分腿蹲（背包负重）", 4, "12 次/侧", 90),
                ex("单腿硬拉（负重）", 3, "12 次/侧", 90),
                ex("提踵（单腿）", 4, "15 次/侧", 45),
            ]),
            rest(4),
            WorkoutDay(weekday: 5, title: "上肢拉 + 核心", exercises: [
                ex("引体向上 / 弹力带辅助引体", 5, "6-12 次", 120, note: "做不满用弹力带或离心慢放"),
                ex("桌下反向划船", 4, "12-15 次", 90),
                ex("弹力带面拉", 3, "15 次", 60),
                ex("悬垂举腿 / 卷腹", 3, "15 次", 45),
            ]),
            WorkoutDay(weekday: 6, title: "全身循环（增重日）", exercises: [
                ex("深蹲", 3, "20 次", 60),
                ex("俯卧撑", 3, "15 次", 60),
                ex("箭步蹲", 3, "20 次", 60),
                ex("划船", 3, "15 次", 60),
                ex("平板支撑", 3, "45 秒", 60, note: "循环 3-4 轮，结束后记得液态超肌餐"),
            ]),
            rest(7),
        ]
    }

    // MARK: 有基础 · 健身房（上下分化4练）
    private static func intermediateGym() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "上肢（推为主）", exercises: [
                ex("平板杠铃卧推", 5, "6-8 次", 120),
                ex("坐姿哑铃肩推", 4, "8-10 次", 90),
                ex("上斜哑铃卧推", 3, "10 次", 90),
                ex("绳索下压（三头）", 3, "12 次", 60),
            ]),
            WorkoutDay(weekday: 3, title: "下肢", exercises: [
                ex("杠铃深蹲", 5, "6-8 次", 150),
                ex("罗马尼亚硬拉", 4, "8-10 次", 120),
                ex("腿举", 3, "12 次", 90),
                ex("站姿提踵", 4, "15 次", 45),
            ]),
            rest(4),
            WorkoutDay(weekday: 5, title: "上肢（拉为主）", exercises: [
                ex("硬拉", 4, "5-6 次", 180, note: "重量渐进，动作优先"),
                ex("引体向上（可负重）", 4, "6-10 次", 120),
                ex("坐姿划船", 3, "10-12 次", 90),
                ex("杠铃弯举 + 面拉", 3, "12-15 次", 60),
            ]),
            WorkoutDay(weekday: 6, title: "下肢 + 弱项", exercises: [
                ex("前蹲 / 高脚杯深蹲", 4, "8-10 次", 120),
                ex("臀推", 4, "10 次", 90),
                ex("腿弯举", 3, "12 次", 60),
                ex("侧平举", 4, "15 次", 45),
            ]),
            rest(7),
        ]
    }

    // MARK: 经常健身 · 在家（5练）
    private static func advancedHome() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "推（胸肩三头）", exercises: [
                ex("负重俯卧撑", 5, "12-15 次", 90),
                ex("派克俯卧撑 / 倒立撑进阶", 4, "8-12 次", 90),
                ex("双杠臂屈伸（负重）", 4, "10 次", 90),
                ex("钻石俯卧撑", 3, "力竭", 60),
            ]),
            WorkoutDay(weekday: 3, title: "拉（背二头）", exercises: [
                ex("引体向上（负重）", 5, "8-12 次", 120),
                ex("单臂桌下划船（负重）", 4, "12 次/侧", 90),
                ex("弹力带弯举", 4, "15 次", 60),
                ex("面拉", 3, "20 次", 45),
            ]),
            WorkoutDay(weekday: 4, title: "腿（股四头为主）", exercises: [
                ex("负重深蹲（杠铃片/背包）", 5, "10-15 次", 120),
                ex("保加利亚分腿蹲（负重）", 4, "12 次/侧", 90),
                ex("深蹲跳", 3, "12 次", 90),
                ex("提踵", 4, "20 次", 45),
            ]),
            rest(5),
            WorkoutDay(weekday: 6, title: "推拉混合", exercises: [
                ex("引体向上变式（反手）", 4, "10 次", 120),
                ex("派克俯卧撑", 4, "12 次", 90),
                ex("单腿硬拉（负重）", 4, "12 次/侧", 90),
                ex("悬垂举腿", 4, "15 次", 45),
            ]),
            WorkoutDay(weekday: 7, title: "腿（后链+臀）", exercises: [
                ex("单腿臀桥", 4, "15 次/侧", 60),
                ex("罗马尼亚单腿硬拉", 4, "12 次/侧", 90),
                ex("弓步走（负重）", 3, "20 步", 90),
                ex("农夫行走", 3, "40 步", 60),
            ]),
        ]
    }

    // MARK: 经常健身 · 健身房（推拉腿5练）
    private static func advancedGym() -> [WorkoutDay] {
        [
            WorkoutDay(weekday: 2, title: "推（胸肩三头）", exercises: [
                ex("平板杠铃卧推", 5, "5-8 次", 150),
                ex("上斜哑铃卧推", 4, "8-10 次", 90),
                ex("坐姿杠铃肩推", 4, "8 次", 90),
                ex("绳索下压 + 侧平举超级组", 3, "12+15 次", 75),
            ]),
            WorkoutDay(weekday: 3, title: "拉（背二头）", exercises: [
                ex("硬拉", 4, "4-6 次", 180),
                ex("负重引体向上", 4, "8-10 次", 120),
                ex("杠铃划船", 4, "8-10 次", 90),
                ex("杠铃弯举", 3, "12 次", 60),
            ]),
            WorkoutDay(weekday: 4, title: "腿（前侧为主）", exercises: [
                ex("杠铃深蹲", 5, "5-8 次", 180),
                ex("腿举", 4, "10-12 次", 90),
                ex("腿屈伸", 3, "15 次", 60),
                ex("站姿提踵", 4, "15 次", 45),
            ]),
            rest(5),
            WorkoutDay(weekday: 6, title: "上肢（弱项强化）", exercises: [
                ex("上斜杠铃卧推", 4, "8 次", 120),
                ex("胸支撑划船", 4, "10 次", 90),
                ex("面拉", 4, "15 次", 60),
                ex("锤式弯举", 3, "12 次", 60),
            ]),
            WorkoutDay(weekday: 7, title: "腿（后链+臀）", exercises: [
                ex("罗马尼亚硬拉", 4, "8-10 次", 150),
                ex("臀推", 4, "10-12 次", 90),
                ex("腿弯举", 4, "12 次", 60),
                ex("坐姿提踵", 4, "20 次", 45),
            ]),
        ]
    }

    // MARK: 增重训练通用建议
    static func advice(profile: UserProfile) -> [String] {
        var list: [String] = []
        let bmi = {
            let h = profile.heightCm / 100
            return h > 0 ? profile.startWeightKg / (h * h) : 0
        }()
        if bmi < 18 {
            list.append("你的 BMI 偏低，前期以动作标准为主，重量循序渐进，别急着冲大重量。")
        }
        list.append("增重期训练以复合动作（深蹲、卧推、划船、硬拉）为核心，每个动作每周尝试加 1-2.5kg 或多加 1-2 次。")
        list.append("组间休息：大动作 2-3 分钟，小动作 45-90 秒。")
        list.append("训练后 30 分钟内喝液态超肌餐，配合夜宵，热量盈余才有增重空间。")
        list.append("睡眠 7-9 小时，肌肉是在休息时长的。")
        if profile.place == .home {
            list.append("在家练可背包装书/水瓶做负重，逐步增加阻力。")
        }
        return list
    }
}
