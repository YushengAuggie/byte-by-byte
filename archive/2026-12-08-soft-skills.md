# 🗣️ 软技能 / Soft Skills — Day 167 (Synthesis)
## Senior+ 场景题：你的团队刚遭遇了"黑天鹅"级别的技术债

---

### 场景设定 / Scenario

> 你是一个团队的 Staff Engineer。某周五下午，CTO 找到你说：
> "我们的核心支付服务用的还是 Python 2.7 + 一个 2015 年的第三方库，
> 供应商下个月停止安全更新。法务说如果出了安全漏洞，公司可能面临合规风险。
> 我知道你有 Q1 的 OKR，但这件事可能比什么都重要。
> 你来 lead 这个迁移，大概需要 3 个月，你怎么做？"

这道题考察的不是技术能力，而是**优先级判断 + 风险沟通 + 执行路径设计**。

---

### STAR 框架拆解

**Situation（真正的"情境"是什么？）**
不只是"技术债"，而是有**时间死线 + 合规风险 + 现有承诺冲突**的三角困境。面试官想看你是否能快速识别约束。

**Task（你的角色是什么？）**
CTO 给你 Staff-level 授权去 lead，而不是让你"参与"。这意味着你需要：
1. 给出迁移方案和 timeline
2. 协调其他有 Q1 OKR 的团队
3. 向上汇报风险和进展

**Action（你会怎么做？）**

*Week 1 — Scope & Risk*
```
- 审计：哪些服务用了这个库？调用链在哪里？
- 量化风险：这个库的 CVE 记录？攻击面有多大？
- 和法务 + Security 对齐：合规底线是什么？能不能用 vendored fork 临时续命？
```

*Week 2 — Plan & Negotiate*
```
- 制作迁移方案 v1：分阶段（先隔离，再替换，再清理）
- 和 PM/其他 EM 谈 Q1 OKR 的调整：哪些可以推迟？哪些可以并行？
- 识别"不可推迟"的 OKR 承诺（客户 SLA、合同里的功能）
```

*Week 3-12 — Execute*
```
- 每周 risk review：在 Slack 频道同步 blockers，不要等周会
- 给团队设"安全网"：先写集成测试 → 再迁移 → 再跑测试
- 对 CTO 的沟通节奏：每两周书面 status，遇到意外立即上报
```

**Result（衡量成功的标准）**
- 合规截止日期前完成关键路径迁移
- Q1 OKR 调整透明，没有 PM 或业务方"被惊到"
- 迁移后 0 P0 incident

---

### ❌ 差答案 vs ✅ 好答案

**❌ Junior 思维：**
> "我会先把所有服务都迁移完，然后再做 OKR 的事情。"

缺失：没有权衡，没有沟通，假设可以无限加班。

**✅ Senior 思维：**
> "我会先做两周的 scoping，把风险量化清楚。如果法务说可以用 vendored fork 临时打补丁，我就争取 2 周缓冲期把完整方案做好。同时我会和 PM 一起过 Q1 的 backlog，找到可以 slip 的部分。这个对话越早越好，越晚越难看。"

**✅ Staff 思维（再进一步）：**
> "我还会在事后写一份 blameless postmortem：为什么这个技术债在之前的 planning 里没有被捕捉到？是我们的 dependency tracking 不够，还是 vendor 评估流程缺失？把它变成制度改善，而不只是救火。"

---

### Senior/Staff 核心洞察

1. **技术债不是技术问题，是优先级问题** — Staff 要能把技术风险翻译成业务语言（"下个月如果被 audit 我们 fine 是多少？"）

2. **先对齐再行动** — 在开始写一行代码之前，确保所有 stakeholder 对 scope 和 trade-off 有共识

3. **边界清晰** — 你可以 lead，但不意味着你要独自完成。清楚地 delegate 和 escalate

4. **文化遗产** — 每次大型迁移结束后，留下文档和流程，让下一个 Staff 不需要重新发明轮子

---

### Key Takeaways
- 🔑 量化风险 → 合规风险 > 技术风险（法务语言比技术语言更有说服力）
- 🔑 先 scope，再 commit — 不要在没做 audit 之前给 timeline
- 🔑 OKR 冲突要主动管，不要被动被发现
- 🔑 Staff = 技术决策 + 组织对齐 + 事后改善流程

---

### 📚 References
- https://staffeng.com/guides/work-on-what-matters
- https://lethain.com/migrations/
- https://www.amazon.com/Accelerate-Software-Performing-Technology-Organizations/dp/1942788339

### 🧒 ELI5
就像你正在搭积木，突然发现地基有一块快坏掉的砖。你不能立刻拆掉整个地基（会倒），也不能忽视（会出事）。
聪明的做法是：先撑住它，然后慢慢、安全地换掉，同时告诉所有和你一起搭积木的人发生了什么！
