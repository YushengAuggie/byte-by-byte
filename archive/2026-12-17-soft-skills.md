# 软技能 — 技术债与系统健康的战略平衡 (综合)
## Balancing Technical Debt vs. System Health — Expert Synthesis

🗣️ **软技能 / Soft Skills — Day 172 综合**

---

### 新场景 / Fresh Scenario

**题目：** 你是一个核心支付服务的 Staff Engineer。这个服务 5 年前建的，现在 QPS 从每天 10 万涨到 1000 万。架构腐朽，测试覆盖率 20%，但每季度都有新需求压来。PM 要功能，CTO 要稳定性。你怎么向上、向下两个方向讲清楚这件事？

**Scenario:** You're Staff Engineer on a core payments service. It was built 5 years ago for 100K QPS; now it handles 10M. Architecture is rotting, test coverage is 20%, but new features pour in every quarter. PM wants features, CTO wants reliability. How do you frame this upward AND downward?

---

### ❌ 弱回答 / Weak Answer

> "我跟 PM 说我们需要重构，他不听，所以我就继续堆功能了。"

问题：没有量化影响，没有方案，没有说服力。

---

### ✅ Staff 级回答框架

**Step 1 — 量化问题（翻译成业务语言）**
> "过去 90 天，我们有 4 次因技术债导致的 P0 故障，总计 11 小时下线，估算损失 $240K。每个新功能开发时间比 2 年前慢 2.5 倍。"

**Step 2 — 提供选项，不是命令**
> 给 CTO/PM 三条路：  
> A. 纯功能冲刺 → 估计 6 个月内 P0 故障频率翻倍  
> B. 纯重构季 → 一季度暂停新功能  
> C. **20/80 策略** → 20% 时间还技术债，80% 功能 ✅ 推荐

**Step 3 — 向下传达：给工程师清晰的 Why**
> "我们每个 sprint 有 2 天专门用来提升系统健康，不是可选项。这是为了我们两个月后不用整夜 on-call。"

---

### Senior vs Staff 思维对比

| 维度 | Senior | Staff |
|------|--------|-------|
| 框架 | "我们要重构" | "这是三个选项，各自的业务影响是…" |
| 度量 | 代码质量指标 | 研发速度、故障成本、工程师留存 |
| 受众 | 工程团队 | 工程 + 产品 + 高管 |
| 时间 | 短期冲刺 | 多季度健康计划 |

---

### Key Takeaways

1. **量化技术债的业务成本** — 不量化，没人听你的
2. **提选项，不要给命令** — Staff 是顾问，不是执行者
3. **20/80 是经典比例** — 持续投入 > 一次性大重构
4. **向下要给工程师 Why** — 没有 Why，工程师会抵触

---

📚 **References:**
- https://martinfowler.com/bliki/TechnicalDebt.html
- https://increment.com/planning/the-art-of-the-strategic-rewrite/
- https://staffeng.com/guides/work-on-what-matters

🧒 **ELI5:** 就像房子漏水 — 一直粉刷墙面(加功能)而不修屋顶(还技术债)，终有一天整个屋顶塌掉。好的工程师会说："我们修屋顶要花多少钱 vs 不修会淹多少东西"，然后让老板自己选。
