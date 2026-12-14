# 🗣️ 软技能 / Soft Skills — Day 169 Synthesis
**Staff-Level Scenario: 技术债与业务压力的双向博弈**
*When the CFO wants features and the CTO wants refactors — navigate it.*

---

## 场景 / Scenario

你是一家 Series B 创业公司的 Staff Engineer。CEO 要求下季度上线 3 个新功能以支持新一轮融资演示。但你知道核心支付模块的技术债已经让每个新功能的开发时间翻了三倍，而且有一个潜在的数据一致性 bug 可能在高并发下导致双重扣款。

你怎么处理？

You're a Staff Engineer at a Series B startup. The CEO wants 3 new features next quarter for the fundraise demo. But you know the payment module's tech debt is tripling dev time — and there's a potential double-charge bug under high concurrency.

How do you handle it?

---

## STAR 分解 / STAR Breakdown

**Situation（情境）：**
技术债与业务 deadline 直接冲突，且有安全风险（财务 bug）。这不是"优化 vs 功能"的普通权衡，而是存在**潜在合规/法律风险**的决策。

**Task（任务）：**
作为 Staff Engineer，你的职责不仅是写代码，更是**让正确的信息到达正确的人**，推动正确的决策。

**Action（行动）：**

1. **量化技术债的成本，而不是抱怨它**
   - "我们上季度的 3 个功能平均花了 6 周而非 2 周，原因是支付模块缺乏隔离"
   - 换算成 eng-weeks：技术债让我们每季度损失约 8 eng-weeks

2. **把 bug 风险单独提出来，升级给工程/法务负责人**
   - 数据一致性 bug ≠ 普通技术债 — 它是**业务风险**
   - 私下先告知 CTO/VP Eng："我发现了一个可能导致双重扣款的问题，需要在 demo 前修复"

3. **提出选项，而非要求（给领导决策空间）**
   - Option A: 先花 3 周修 bug + 最高优先级债务，再开发功能（延迟 3 周）
   - Option B: 新功能绕开支付模块，限制 demo 场景（技术上可行吗？）
   - Option C: 修 bug（非谈判项）+ 功能开发并行 + 明确接受风险的记录 (ADR)

4. **记录决策**
   - 无论选哪个 option，写一份 Architecture Decision Record (ADR) 记录风险和决策理由
   - "我们知道 X 存在，选择 Y，因为 Z。如果发生 Q，我们会 P"

**Result（结果）：**
- Bug 在 demo 前修复（非谈判项）
- 技术债量化后让 CEO 看到了真实成本 → 下季度排了 20% 的"engineering tax" sprint
- ADR 保护了团队：没有人在出问题时被追责

---

## ❌ Bad vs ✅ Good

❌ **Bad:** "我们必须先还技术债再做功能，这是正确的工程实践。"
→ 没有量化、没有选项、没有考虑业务压力，会被忽视

❌ **Bad:** 埋头做功能，心里抱怨但不说
→ Bug 爆发时你是责任人，且问题没有被记录

✅ **Good:** "我发现了一个高风险 bug，这是非谈判项。对于技术债，这里有 3 个 option，各有不同的时间和风险 tradeoff，你们来决定优先级。"

---

## Senior/Staff Tips

- **Staff Engineer 的核心价值**：让工程风险对业务可见，而不是藏在技术圈内部
- **"非谈判项" 的力量**：分清什么是真正的风险 vs 什么是你的偏好 — 前者据理力争，后者给出建议
- **ADR (Architecture Decision Record)**：每次重要决策都要记录，保护自己也保护团队

---

## Key Takeaways
1. 把技术债翻译成业务语言（eng-weeks / delay / risk）
2. 安全/合规 bug 单独升级，不要混在"技术债"讨论里
3. 给选项，不要下命令 — 让决策者决策
4. 记录决策和风险 — ADR 是你的铠甲

---

## 📚 References
- https://martinfowler.com/bliki/TechnicalDebt.html
- https://adr.github.io/ (Architecture Decision Records)
- https://www.StaffEng.com/guides/staff-archetypes

## 🧒 ELI5
如果你发现楼梯有个松动的台阶，你不能只是心里知道然后绕着走。你要告诉大人："这个台阶危险，我们有3个办法修，你来选。"

If you find a loose step on the stairs, you can't just quietly avoid it. Tell the adults: "This step is dangerous. Here are 3 ways to fix it — you choose."
