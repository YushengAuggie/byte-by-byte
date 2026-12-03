# 软技能 / Soft Skills — Day 164
**综合场景：当两个强势 Staff Engineer 在技术方向上死锁**

---

🗣️ **软技能 / Soft Skills — Senior/Staff Synthesis**

---

## 场景 / Scenario

> 你是 Staff Engineer。你的团队里有两位 Senior Engineer，他们在一个关键架构决策上意见完全相反，争论已持续两周，项目开始 delay。你的 EM 希望你出面解决。

这是一个 **综合场景**，考察你在以下已学主题上的综合能力：
- **决策制定**（Day 1）
- **不同意管理者**（Day 3）
- **推动跨团队对齐**（Day 39）
- **管理技术债 trade-off**（Day 16）
- **影响力而非权威**（Day 2）

---

## STAR 拆解 / STAR Framework

### Situation
两位工程师 A 和 B 分别支持微服务 vs 单体重构方案。双方都有充分的技术依据，讨论在无结论中消耗时间。

### Task
作为 Staff Engineer，你需要**催化决策**而不是**替他们决策**。核心职责：让团队从"争谁对"转向"选什么更好"。

### Action — 五步框架

```
1. 分开 1:1 而非联合开会
   → 在联合会议里，人们捍卫立场而非探索事实
   → 分开谈，了解各自"真实顾虑"（通常不是技术问题）

2. 把争论从"人"转到"文档"
   → 要求双方各写一页 RFC：方案、前提假设、风险
   → 文档化后，争的是方案而非自尊

3. 建立决策标准 BEFORE 评估方案
   → "我们最重要的3个约束是什么？"
   → 例：部署独立性 > 开发速度 > 操作复杂度
   → 有了标准，评估才客观

4. 进行一个限时 spike
   → "我们花3天 spike 两个方案最不确定的部分"
   → 数据 > 意见

5. 明确谁是决策者 (DRI)
   → "我们讨论的目的是给 DRI 提供信息，不是达成共识"
   → 共识不是目标，对齐才是
```

### Result
- 两周死锁 → 一周内决策
- 双方都感到被尊重（their concerns were heard）
- 建立了可复用的决策流程

---

## ❌ 常见错误 vs ✅ 正确做法

```
❌ "我来拍板，用方案 A"
   → 你有权力但没有买入，执行会出问题

❌ "大家投票吧"
   → 民主决策适合意见，不适合技术架构

❌ "继续讨论，你们自己解决"
   → 失职，这正是 Staff 被需要的场景

✅ 建立框架，推动流程，而非替代思考
✅ 让双方都觉得决策过程公平
✅ 分离"意见收集"和"决策"两个阶段
```

---

## Senior vs Staff 视角 / Level Difference

| Senior | Staff |
|--------|-------|
| 解决技术问题 | 解决 **人 + 技术** 的复合问题 |
| 自己做决策 | 推动团队做出更好的决策 |
| 关注方案对错 | 关注决策流程健康度 |
| 影响本 team | 影响跨 team |

---

## Key Takeaways

1. **分歧 ≠ 坏事** — 健康的技术争论说明团队有思考深度
2. **DRI 明确** — 谁负责决策必须在争论前说清楚
3. **把"谁对"变成"什么更优"** — 语言框架的改变能改变氛围
4. **文档化是强迫症** — 写下来才能被检验，口头争论永远没有终点

**📚 References:**
- https://staffeng.com/guides/being-the-staff-in-staff-meeting
- https://www.amazon.com/Accelerate-Software-Performing-Technology-Organizations/dp/1942788339 (DORA metrics for tech decisions)
- https://www.rfc-editor.org/rfc/rfc2119 (RFC culture in tech)

**🧒 ELI5:** 两个小朋友争玩什么游戏。聪明的老师不直接说玩什么，而是先问"你们最想要什么感觉？" ——然后找一个满足大家需求的游戏。规则比裁判更重要。
