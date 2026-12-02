🗣️ **软技能 / Soft Skills — Day 163 (综合篇)**

## 场景题：你发现技术债严重影响业务，但没人愿意停下来修
## Scenario: You Discover Tech Debt Severely Impacting Business, But No One Wants to Stop and Fix It

> **综合主题 / Synthesis:** 技术债 · 优先级 · 影响力 · 向上管理

---

### 🎯 场景设定 / The Scenario

你加入一个新团队3个月。系统每隔2周就有一次小故障，每次修3小时。
代码库有10年历史，测试覆盖率 20%，大量硬编码配置。
PM 说"我们没时间做重构，Q4 功能排满了"。
Engineering Manager 说"我支持你，但要你自己说服 PM"。

You joined a team 3 months ago. The system has minor outages every 2 weeks, each taking 3 hours to fix.
Codebase is 10 years old, 20% test coverage, hardcoded configs everywhere.
PM says "We have no time for refactoring, Q4 features are packed."
Your EM says "I support you, but you need to convince the PM yourself."

**问题：你会怎么做？/ Question: What would you do?**

---

### ⭐ STAR 框架分解 / STAR Breakdown

**Situation（情境）：**
技术债不是抽象概念——用数据说话。
"过去3个月，每2周1次故障 × 3小时 × 工程师 × 机会成本 = X 天/季度损失"

**Task（任务）：**
不是"说服 PM 做重构"，而是"让技术投入变成 PM 也能接受的业务语言"。

**Action（行动）：**
1. **量化成本** — 把故障时间换算成工程师天数和功能延误
2. **不请求大块时间** — 提议"每个 Sprint 保留 20% buffer for reliability work"
3. **捆绑发布** — 重构与新功能一起完成（"我们在做新支付流程时顺带清理这块"）
4. **建立健康指标仪表盘** — MTTR、部署频率、测试覆盖率可视化，让问题"看得见"
5. **找盟友** — QA、SRE、甚至客服（他们天天被故障折磨）联合发声

**Result（结果）：**
目标不是"赢得辩论"，是"找到 PM 也认可的共同语言"。
理想结局：约定每 Sprint 15-20% 的 reliability budget，持续改进而非大爆炸重构。

---

### ❌ 避坑 vs ✅ 最佳实践

| ❌ 避免 | ✅ 推荐 |
|--------|--------|
| "我们需要两个 Sprint 专门重构" | "每个 Sprint 预留 15% reliability 时间" |
| "技术债会拖慢我们" (没数据) | "上季度故障造成 X 天工程师时间损失" |
| 单独找 PM 说 | 拉上 EM、SRE、QA 一起，形成合力 |
| 把重构和功能对立 | 把可靠性投入框架为"让 Q4 功能按时交付的基础" |

---

### 🏆 Senior/Staff 进阶视角 / Senior+ Lens

Staff 工程师不会说"我们有技术债"，而是说：
**"我们的系统 DORA 指标落后行业 P50，这是 Q4 OKR 的风险。这是我的修复计划和预期 ROI。"**

真正的影响力 = 技术问题 → 业务框架 → 可行方案 → 量化收益。

---

### 💡 Key Takeaways
1. **数据 > 感受** — 技术债必须翻译成业务语言（时间、钱、风险）
2. **渐进 > 大爆炸** — 持续 15% 比一次性 2 Sprint 更容易获批
3. **联盟 > 单打** — 找其他被技术债影响的角色联合发声
4. **捆绑 > 单独** — 把改进藏进功能开发，减少"停下来修"的感知成本

---

### 📚 References
- https://martinfowler.com/bliki/TechnicalDebt.html — Martin Fowler on Tech Debt
- https://queue.acm.org/detail.cfm?id=3380777 — ACM Queue: The Technical Debt Trap
- https://dora.dev/research/ — DORA State of DevOps Report

### 🧒 ELI5
你家厨房越来越乱，做饭越来越慢。你可以每次做饭顺便整理5分钟，比等到乱到不能用再大扫除要聪明得多。
Your kitchen gets messier and cooking gets slower. Spending 5 minutes tidying after each meal beats waiting until it's chaos.
