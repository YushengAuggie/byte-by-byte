# 🗣️ 软技能 / Soft Skills — Day 176 (综合 Synthesis)

> **综合场景 / Synthesis Scenario:** 你被要求在 6 周内从零到一搭建一个新团队，同时不能影响现有项目交付。

---

## 🎯 场景设定 / The Scenario

**面试官问：** "假设你刚晋升为 Staff Engineer，CTO 告诉你：我们要在 Q1 结束前启动一个全新的平台团队（5人），你来负责。同时，你原来负责的核心系统 migration 还得按时交付。你怎么办？"

**Interviewer:** "You've just been promoted to Staff Engineer. The CTO tells you: we need to stand up a new platform team (5 people) by end of Q1, you're the lead. Your existing system migration still has to ship on time. Walk me through your approach."

---

## ⭐ STAR 拆解 / STAR Breakdown

### Situation → 两个时钟同时走
你有两个相互竞争的优先级：组建团队（战略投资）vs. 按时交付（战术义务）。高层可见度极高，任何一个失败都很明显。

### Task → 明确你的角色
Staff 级别的关键转变：**你不再是唯一的执行者，你是系统的架构师——包括人的系统。**
Your job is to design the *system* that delivers both outcomes, not to personally execute both.

### Action → 分步策略

**Week 1: 建立双轨清晰度 / Dual-Track Clarity**
```
Migration Track:         Platform Team Track:
─────────────────        ─────────────────────
- 确认当前进度           - 获批 HC（Headcount）
- 识别哪些工作可         - 写团队 Charter（1 页纸）
  以 delegate           - 识别内部转岗候选人
- 建立交付里程碑         - 确定 hiring bar
```

**Week 2-4: 并行推进**
- Migration：委托 2 名高级 IC 负责日常，你做 weekly unblock
- Platform Team：面试 + 内部调动，同时写前 3 个季度 roadmap

**Week 5-6: 交接 + 启动**
- Migration 进入收尾，做好 runbook
- Platform team 有核心成员 → 举行 Kickoff

### Result → 量化
"Migration 按时交付（0 delay），Platform team 在 Week 7 有 3 名成员到岗，Q1 结束前达到 5 人满编，并完成了第一个 MVP。"

---

## ❌ 坏答案 vs ✅ 好答案

| ❌ 常见错误 | ✅ Staff 级别回答 |
|-----------|----------------|
| "我会加班搞定两个" | "我会重新设计工作分配，让两条线都能独立推进" |
| "我先做完 migration 再管团队" | "两件事必须并行，我来做 tradeoff 决策" |
| "我会找 CTO 要更多资源" | "先用现有资源建框架，同时提出资源需求并量化影响" |
| 只谈执行细节 | 谈 **系统设计**：delegation、信息流、决策权 |

---

## 🎯 Senior/Staff 加分点 / Senior Tips

1. **主动澄清约束**："这两件事哪个优先级更高，如果真的冲突了呢？" — 展现你会向上管理
2. **用框架思考**："对我来说 Staff 的核心职责是提升组织杠杆，所以我的答案始终围绕 delegation 和 系统设计"
3. **量化 tradeoff**："如果 migration 晚 2 周但平台团队提前启动，对公司全年影响是正还是负？"

---

## 💡 核心外卖 / Key Takeaways

- Staff+ 的价值 = 在**不增加自己工作时间**的前提下，让两条线都能成功
- 组建团队 = 设计人的系统（Charter, rituals, decision rights, information flow）
- 越高级，越要展示 **系统思维** 而非 **英雄主义**

---

## 📚 References
- https://staffeng.com/guides/staff-archetypes
- https://lethain.com/how-to-do-less/
- https://www.amazon.com/Elegant-Puzzle-Systems-Engineering-Management/dp/1732265186

## 🧒 ELI5
两个老师同时布置作业：好学生不是两个都自己做，而是把其中一个分配给同学，自己负责检查和协调。Staff 工程师的价值就是这个——设计好系统，让两件事都能完成，而不是亲自把两件事都做完。
Two teachers give homework at once: a smart student doesn't do both alone — they delegate one and coordinate. That's the Staff Engineer move: design the system so both things get done, not heroically do everything yourself.
