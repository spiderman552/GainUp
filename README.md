# 增重打卡 GainUp

为你量身定制的 iOS 增重打卡 App（SwiftUI 原生开发，iOS 16+）。

## 功能一览

| 模块 | 说明 |
|---|---|
| ⚖️ 体重统计 | 每日称重打卡、趋势曲线（Swift Charts）、BMI、增重进度、连续打卡天数 |
| 🍚 饮食计划 | 内置《必乐 30 天增重食谱》全部内容，按「早上/中午/晚上起床」三套作息 × 3 个参考日自动轮换 |
| 🏋️ 训练计划 | 根据你的身高体重、运动基础（新手/有基础/经常健身）、场地（在家/健身房）生成一周训练，含动作组数次数与要点 |
| 🛵 外卖点单 | 根据当天食谱自动生成搜索关键词，一键拉起美团外卖 / 饿了么 / 淘宝 / 京东搜索页，确认后下单 |
| ⏰ 提醒 | 到点推送：每餐（按星期播报当天具体菜品）、喝水（次数和目标可调）、称重、训练 |
| 💬 微信强提醒 | 一键把当天食谱推送到微信（pushplus），仓库自带 GitHub Actions 定时推送 |

> 外卖平台不向个人开发者开放自动下单接口，本 App 采用「自动匹配菜品 → 深度链接直达搜索页 → 你点一下确认」的方式，实际体验约 3 秒完成一餐的点单。

## 目录结构

```
GainUp/
├── GainUp.xcodeproj/          # Xcode 工程
├── GainUp/                    # 源码
│   ├── GainUpApp.swift        # 入口
│   ├── Models.swift           # 数据模型
│   ├── Store.swift            # 全局状态与本地持久化
│   ├── DietPlanData.swift     # 饮食食谱数据（由 scripts/diet_data.json 生成）
│   ├── WorkoutGenerator.swift # 训练计划生成
│   ├── NotificationManager.swift # 本地推送
│   ├── DeliveryService.swift  # 外卖深度链接
│   ├── PushPlusService.swift  # 微信推送
│   ├── Info.plist             # 含外卖 App 的 scheme 白名单
│   └── Views/                 # 9 个界面
├── scripts/
│   ├── diet_data.json         # 食谱单一数据源（改食谱改这里最方便）
│   └── pushplus_notify.py     # 微信定时推送脚本
└── .github/workflows/
    ├── build.yml              # 云端自动打包出未签名 ipa
    └── wechat-notify.yml      # 每天 5 个时间点微信推送
```

## 怎么装到手机上（全能签方案）

你已选择**全能签**签名安装，推荐路线：

1. **云端打包出 ipa**
   - 把本项目上传到一个 GitHub 仓库（main 分支）
   - 打开仓库 → Actions → `Build IPA` → Run workflow
   - 跑完后在该次运行页下载 `GainUp-unsigned-ipa`（未签名 ipa）

2. **全能签签名安装**
   - 在 iPhone 上安装全能签（通过其官网/TestFlight 渠道）
   - 导入 `GainUp-unsigned.ipa`，用你的 Apple ID 证书自签（全能签支持自签）
   - 签完安装。免费 Apple ID 签名 7 天有效期，到期重新签一次即可

3. **首次打开**
   - 允许通知权限 → 完成引导页（身高体重目标、起床类型、运动基础、场地）
   - 到「我的」页检查各项设置，配置微信推送 token（可选）

> 有 Mac 的话也可以直接用 Xcode 打开 `GainUp.xcodeproj`，连上手机 Cmd+R 即装，无需签名工具。

## 微信推送配置

1. 微信关注公众号 **pushplus 推送加**，打开 pushplus.plus 用微信登录，复制你的 token
2. App「我的 → 微信推送」粘贴 token，点「发送今日食谱测试」，微信会收到当天完整食谱
3. （可选）每天定时自动推送：在 GitHub 仓库 Settings → Secrets 添加 `PUSHPLUS_TOKEN`，`wechat-notify.yml` 会在北京时间 8:00 / 12:00 / 15:00 / 18:30 / 21:30 自动推送。若你选的是中午/晚上起床，把 yml 里 `WAKE_TYPE` 改为 `noon` 或 `evening`

## 想改食谱？

编辑 `scripts/diet_data.json`（三餐内容、时间、备注都在里面），再重新生成 `DietPlanData.swift` 即可；App 内「饮食」页展示的内容会随之更新。

## 已知说明 / 限制

- 「晚上起床」食谱只有参考1有原始照片，参考2/3 是用同类菜品编排的占位方案，拿到完整册子后可替换
- 免费签名 7 天过期需重签；iOS 单 App 待推送通知上限 64 条，本方案约 35 条以内
- 外卖为跳转确认式，不是全自动下单（平台不开放）
- 图标 AppIcon 为占位，可在 Assets.xcassets 中放入 1024×1024 图标
