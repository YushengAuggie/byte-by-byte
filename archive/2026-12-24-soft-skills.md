# 🗣️ 软技能 / Soft Skills — Day 177 (Synthesis)
**Staff Engineer 场景：你是否应该重写整个系统？**
*Senior/Staff-level behavioral synthesis · ~2 min read*

---

## 场景 / The Scenario

> 你接手一个五年历史的 Python monolith。代码质量差，没有测试，每次上线都是噩梦。两个工程师力主"全部重写"，产品说不能停，CEO 说明年要上市。你会怎么做？

*You inherit a 5-year-old Python monolith. No tests, bad code, every deploy is a nightmare. Two engineers want a full rewrite; product says can't stop; CEO says IPO next year. What do you do?*

---

## 为什么这个问题重要 / Why This Matters

这道题考察的不是技术决策，而是：
- **你如何在约束下做判断** (judgment under constraints)
- **你是否能平衡短期痛点与长期债务** (short-term pain vs long-term debt)
- **你是否有勇气说出不受欢迎的真相** (courage to say the uncomfortable truth)

Staff Engineer 和 Senior Engineer 最大区别：Senior 会告诉你如何重写；**Staff 会告诉你是否应该重写**。

---

## STAR 框架 / STAR Breakdown

### Situation（情境）
描述规模和紧迫性：多少行代码？多少工程师？上市时间线？每次部署有多痛？量化它。

### Task（任务）
你被期待做什么？是技术负责人？是刚加入的 Staff？身份不同，策略不同。

### Action（行动） — ⭐ 这是重点

**❌ 错误做法:**
```
"我们决定重写整个系统，使用现代化微服务架构..."
```
- 大爆炸重写的失败率极高 (Netscape、第二系统综合症)
- 在 IPO 窗口期重写 = 商业自杀

**✅ 正确框架 (Strangler Fig Pattern):**
```
1. 先止血 — 解决最痛的 2-3 个部署问题（CI/CD，测试覆盖）
2. 画边界 — 识别可以独立替换的模块（不是全部）
3. 建新路 — 新功能用新方式写，旧代码保持稳定
4. 渐进替换 — 一次替换一个模块，每次都可回滚
5. 量化进展 — MTTR, 部署频率, 测试覆盖率作为 KPIs
```

**向上沟通的关键:**
- "全部重写"是一个 2 年的赌注；"渐进现代化"是一个 6 个月见效的计划
- 给 CEO 的 frame："我们在修引擎，飞机不会停飞"

### Result（结果）
量化：部署频率从每月 → 每周，测试覆盖率从 0% → 60%，incident 减少 X%。

---

## ❌ Bad vs ✅ Good

| | Bad | Good |
|---|-----|------|
| 对全局 | "技术债太多，必须重写" | "我们需要识别哪些债务真的阻碍速度" |
| 对团队 | 允许重写争论无限进行 | 设置决策 deadline，提出具体方案 |
| 对产品 | "这是技术决策，你们不懂" | "重写意味着 6 个月没有新功能，这可接受吗？" |
| 对结果 | 凭感觉说"好多了" | 用指标证明：deploy time, MTTR, test coverage |

---

## Senior/Staff 升级技巧

**Senior 答法:** 专注在技术方案 (how to refactor)
**Staff 答法:** 把问题框架成业务决策 (should we? when? at what cost?)

在 Staff 面试里，被考察的是：
- 你有没有历史上做过大规模代码库迁移？
- 你如何 align 多个 stakeholder（产品、管理层、工程师）？
- 你如何衡量成功？

---

## Key Takeaways / 核心要点
1. **Big bang rewrites almost always fail** — 渐进式替换更可靠
2. **Frame technical decisions in business terms** — IPO 期间的风险是业务风险
3. **Measure, don't feel** — 用数据驱动决策，不用直觉
4. **Courage > consensus** — Staff 要敢说"不"，但要给出替代方案

---

## 📚 References
- https://martinfowler.com/bliki/StranglerFigApplication.html — Strangler Fig Pattern
- https://www.joelonsoftware.com/2000/04/06/things-you-should-never-do-part-i/ — Joel's "never rewrite" classic
- https://staffeng.com/guides/staff-archetypes — Staff Engineer archetypes

## 🧒 ELI5
重写整个系统就像你决定在开车去医院的路上换发动机。渐进式现代化是在路边加个备胎，然后慢慢改进——飞机飞行中修引擎，但每次只换一个零件。

*Rewriting a system is like swapping the engine while driving to the hospital. Incremental modernization is fixing one part at a time while the plane stays in the air.*
