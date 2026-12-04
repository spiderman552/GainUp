#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
定时推送今日食谱到微信（经 pushplus）。
需要环境变量：PUSHPLUS_TOKEN；可选：WAKE_TYPE（morning/noon/evening，默认 morning）。
配套的 GitHub Actions 定时任务见 .github/workflows/wechat-notify.yml
"""
import json
import os
import sys
import datetime
import zoneinfo
import urllib.request

BJ = zoneinfo.ZoneInfo("Asia/Shanghai")
BASE_DATE = datetime.date(2001, 1, 1)  # 与 App 内食谱轮换基准一致


def rotation_index() -> int:
    today = datetime.datetime.now(BJ).date()
    return ((today - BASE_DATE).days % 3 + 3) % 3


def slot_minutes(t: str) -> int:
    try:
        h, m = t.split(":")
        return int(h) * 60 + int(m)
    except Exception:
        return 0


def build_message(data, wake_type: str, now):
    wt = data["wakeTypes"][wake_type]
    idx = rotation_index()
    ref = wt["refs"][idx]
    ref_name = ref.get("refName", f"参考{idx + 1}")
    template = wt["template"]

    full_plan = (now.hour, now.minute) <= (8, 30)
    if full_plan:
        lines = [f"📅 今日增重食谱（{wt['label']} · {ref_name}）", ""]
        for meta in template:
            meal = ref.get(meta["id"], data["defaultSnack"])
            t = meta["time"]
            lines.append(f"🍽 {meta['title']}（{t}）")
            lines.append("　" + "、".join(meal["items"]))
            note = meal.get("note")
            if note:
                lines.append(f"　{note}")
            lines.append("")
        lines.append("每日碳水、肉食摄入量应不低于食谱推荐量。")
        title = "今日增重食谱"
        return title, "\n".join(lines)

    # 否则推送最近的一个餐次
    now_mins = now.hour * 60 + now.minute
    best, best_diff = None, 10 ** 9
    for meta in template:
        diff = abs(slot_minutes(meta["time"]) - now_mins)
        if diff < best_diff:
            best, best_diff = meta, diff
    if best is None or best_diff > 90:
        return None, None
    meal = ref.get(best["id"], data["defaultSnack"])
    title = f"⏰ 到点啦：{best['title']}"
    content = f"该{best['title']}了（{best['time']}）：\n" + "、".join(meal["items"])
    note = meal.get("note")
    if note:
        content += f"\n{note}"
    return title, content


def water_tip(now) -> str:
    """根据当前时段生成喝水提醒（默认目标 2000ml / 6 杯）"""
    hour = now.hour + now.minute / 60.0
    slots = [8.5, 10.5, 12.5, 15.0, 18.5, 21.5]
    idx = 0
    for t in slots:
        if hour >= t:
            idx += 1
    idx = max(1, min(idx, 6))
    tips = [
        "起床一杯温水（约 300ml），唤醒肠胃",
        "上午补水 300ml，营养更好吸收",
        "午饭配水 300ml，别用饮料代替",
        "下午加餐时补 300ml，防止脱水",
        "晚餐配水 300ml，全天已约 1500ml",
        "睡前小口温水（约 200ml），别喝太多影响睡眠",
    ]
    return f"💧 喝水第 {idx}/6 杯：{tips[idx - 1]}（目标 2000ml）"


def main():
    token = os.environ.get("PUSHPLUS_TOKEN", "").strip()
    if not token:
        print("缺少 PUSHPLUS_TOKEN，跳过发送")
        sys.exit(0)
    wake_type = os.environ.get("WAKE_TYPE", "morning").strip().lower()
    script_dir = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(script_dir, "diet_data.json"), encoding="utf-8") as f:
        data = json.load(f)
    now = datetime.datetime.now(BJ)
    title, content = build_message(data, wake_type, now)
    if not title:
        print("当前时间没有匹配的餐次，跳过")
        sys.exit(0)
    content = content + "\n\n" + water_tip(now)
    payload = json.dumps({
        "token": token,
        "title": title,
        "content": content,
        "template": "txt",
    }).encode("utf-8")
    req = urllib.request.Request(
        "https://www.pushplus.plus/send",
        data=payload,
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=15) as resp:
        body = resp.read().decode("utf-8")
        print("pushplus 响应：", body)


if __name__ == "__main__":
    main()
