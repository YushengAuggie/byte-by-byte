📅 **Week in Review — Week 50 (10 min read)**
📊 NeetCode: 133/150 · SysDesign: 60/40 · Behavioral: 60/40 · Frontend: 37/50 · AI: 30/30
🔥 20-day streak!

---

## 🗓️ This Week's Journey / 本周回顾

**中文：**

| 日期 | Day | 一句话总结 |
|------|-----|-----------|
| Mon 12/14 | Day 169 | 🧩 新模式开启：区间调度 Intervals (1/6) — Meeting Rooms + 7层防御架构 + Speculative Decoding |
| Tue 12/15 | Day 170 | 🔄 复习日：一致性模型 vs Meeting Rooms II vs asyncio 取消机制三问 |
| Wed 12/16 | Day 171 | #57 Insert Interval三阶段法 + 一致性模型全景图 + 重组期领导力 + AI News |
| Thu 12/17 | Day 172 | #56 Merge Intervals模版本体 + 存储选型决策树 + 技术债战略平衡 + 推理优化综合 |
| Fri 12/18 | Day 173 | #435 Non-overlapping (排序方式变了！) + 60道系统设计综合 + 60道行为题综合 + AI News |

**English:**

| Date | Day | One-line summary |
|------|-----|-----------------|
| Mon 12/14 | Day 169 | 🧩 New pattern: Intervals (1/6) — Meeting Rooms + 7-layer defense architecture + Speculative Decoding |
| Tue 12/15 | Day 170 | 🔄 Review: linearizability vs eventual, Meeting Rooms II heap insight, asyncio CancelledError |
| Wed 12/16 | Day 171 | Insert Interval 3-phase + consistency models map + reorg leadership + AI News |
| Thu 12/17 | Day 172 | Merge Intervals (the template itself!) + storage decision tree + tech debt strategy + inference synthesis |
| Fri 12/18 | Day 173 | Non-overlapping Intervals (sort key changes!) + 60-topic SD synthesis + behavioral synthesis + AI News |

---

## 🏗️ System Design: Key Takeaways / 系统设计要点

**中文：**

本周系统设计进入纯综合模式——60个专题全部完成后，把所有知识串联起来。

**三大核心主题：**

**① 高并发防御纵深（Day 169）**
7层分层保护：CDN → API Gateway → Rate Limiter → Load Balancer → Circuit Breaker → 多级缓存 → DB连接池。核心洞察：没有单一技术能扛住压力，每层独立失效、整体仍可工作才是正解。Stripe/Netflix 的生产架构原型。

**② 一致性模型大统一（Day 171 + 173）**
5级一致性光谱：Linearizable → Sequential → Causal → Read-your-writes → Eventual。记住这张决策表：
- 分布式锁 / 金融 → Linearizable（etcd, Spanner）
- 评论排序 / 协同编辑 → Causal
- 用户自己的数据 → Read-your-writes
- DNS / 点赞数 / 推荐 → Eventual

**③ 存储选型框架（Day 172）**
看 access pattern，不要直接说"MySQL"：结构化查询+ACID → PostgreSQL；高吞吐 KV → Redis/DynamoDB；全文搜索 → Elasticsearch；时序数据 → InfluxDB。生产系统多存储并用是常态（Postgres + Redis + ES 是经典三件套）。

**贯穿三者的洞察：** 一致性、存储选型、防御架构本质上都是同一个问题——**在不同故障场景下，你愿意牺牲什么来换取什么？**

**English:**

This week's system design entered full synthesis mode — all 60 topics complete, now connecting the dots.

**Three unifying themes:**

**① Defense in Depth for High-Traffic Systems (Day 169)**
7 independent layers: CDN → API Gateway → Rate Limiter → LB → Circuit Breaker → Multi-level Cache → DB pool. Key insight: no single technology survives a flash sale. Layers must fail independently — the system survives when all layers hold simultaneously.

**② The Consistency Spectrum (Days 171 + 173)**
Five levels: Linearizable → Sequential → Causal → Read-your-writes → Eventual. The interview signal: *"Before selecting a database, I want to understand the consistency requirement: what's the worst-case consequence of reading stale data?"* Most candidates skip this question. That gap is visible.

**③ Storage Selection Framework (Day 172)**
Access pattern drives the decision. The classic production triple: Postgres (ACID core) + Redis (low-latency KV) + Elasticsearch (full-text search). One database fits all is a trap.

---

## 💻 Algorithms: Patterns Mastered / 算法模式总结

**中文：**

本周完成了 Intervals 板块的前4道题（共6道），建立了系统性框架：

**核心模式：排序键是关键变量**

| 题目 | 排序键 | 操作 | 核心洞察 |
|------|--------|------|---------|
| #252 Meeting Rooms (Day 169) | 起点 | 检测相邻重叠 | 排序后只需看相邻两个 |
| #57 Insert Interval (Day 171) | 无需排序 | 三阶段：左/重叠/右 | 输入已排序，O(n) 完成 |
| #56 Merge Intervals (Day 172) | 起点 | 线性扫描合并 | 这道题就是模版本体 |
| **#435 Non-overlapping (Day 173)** | **终点！** | 贪心保留 | **排序维度变了！最常见错误来源** |

**关键突破点 — #435 的贪心洞察：**
- 问题变成"最优化（最少删除）"时，贪心的排序维度往往要变
- 按终点排序 → 每次保留"最早结束"的区间 → 为后面留最多空间
- 活动选择问题（Activity Selection Problem）经典贪心，有严格数学证明

**English:**

This week: Intervals block 4/6 complete, with a clear systematic framework.

**The critical variable: sort key**

The pattern shift from problems 1-3 to problem 4 is the most testable insight: when the question becomes "what's the minimum number to remove?" (optimization), the sort key switches from start to **end**. Sorting by start is the single most common mistake on Non-overlapping Intervals. The greedy exchange argument: an interval ending earlier always leaves at least as much room for future intervals as one ending later. Formally provable, intuitively obvious once you see it.

**Complexity summary:** All four problems run in O(n log n) time due to sorting. #57 is a notable exception — input is already sorted, so O(n).

---

## 🗣️ Soft Skills: What to Practice / 软技能练习重点

**中文：**

本周三个高质量 Staff 级场景，覆盖了行为题的三条核心线：

**① 技术债 vs 业务压力（Day 169）**
关键框架：量化技术债的业务成本（eng-weeks / 故障频率 / 下线损失），安全/合规 bug 单独升级（非谈判项），给领导选项而非命令，用 ADR 记录决策保护团队。核心口诀：**翻译成业务语言，才有说服力**。

**② 重组期领导力（Day 171）**
Staff Engineer 在权力真空期的三条线：稳军心（主动开 AMA）、影响新 EM（带系统 context 换取信任）、留住关键 IC（解决根本顾虑而非空口安慰）。**模糊期是领导力的放大镜**——没人指挥时，Staff 要主动稳局。

**③ 行为题叙事综合（Day 173）**
黄金比例：S(15%) + T(10%) + **A(60%)** + R(15%)。最常见错误：用"我们"代替"我"、Result 只报数字不反思、Situation 太长 Action 太短。Staff 级别的加分：*"我意识到低估了…如果重来，我会…"*

**需要额外练习：** 技术债量化（准备真实案例中的数字）、反思性 Result（想好3个代表性故事的 "what I'd do differently"）

**English:**

Three scenarios, three core soft skill dimensions:

**① Tech debt framing (Day 169):** Quantify before you advocate. "We need to refactor" is easy to dismiss. "In the last 90 days, tech debt caused 4 P0 incidents, 11 hours of downtime, estimated $240K loss, and 2.5× slower feature development" is not. Separate safety risks from tech debt conversations — treat them as non-negotiable, give options on everything else.

**② Reorg navigation (Day 171):** Staff engineers fill leadership vacuums. The system context you hold *is* your power during a reorg. Use it to onboard the new EM, not to protect territory.

**③ Storytelling (Day 173):** The most common failure mode: 60% S/T, 40% A/R, when it should be inverted. Interviewers score on what *you specifically did*, not what the team did or what the outcome was.

---

## 🎨 Frontend: Concepts to Lock In / 前端知识巩固

**中文：**

本周无新前端内容（进入综合阶段）。当前进度：37/50。

**自查清单（已学内容）：**
- React 核心 Hooks (useState, useEffect, useRef, useMemo, useCallback, Context) ✅
- React 高级 (Custom Hooks, Composition, Error Boundaries, Server Components) ✅
- TypeScript (Basics, React integration, Utility Types, Generics Deep Dive) ✅
- JavaScript 运行时 (Prototypes, Event Loop, Debounce/Throttle, Deep Clone) ✅
- Next.js (App Router, Data Fetching, API Routes, Middleware, Auth) ✅
- 性能 (React.memo 三角, Virtualization, Code Splitting, Web Vitals) ✅

**English:**

No new frontend content this week (synthesis phase). Progress: 37/50. The core React + TypeScript + Next.js + performance stack is fully covered. Next 13 topics will likely bring new areas.

---

## 🤖 AI: What Stuck / AI 知识点

**中文：**

**全部30个AI话题已完成 🎉** 本周出现两种内容模式：

**概念模式（Day 169）— Speculative Decoding 投机解码**
核心思想：草稿小模型(draft)快速生成 K 个候选 token，大模型批量验证。为什么有效？因为 LLM 推理是**内存带宽瓶颈**（不是算力），GPU 验证 K 个 token 的成本 ≈ 验证 1 个。效果：代码生成场景 2-3x 加速。生产部署：vLLM `--speculative-model` 参数支持。

**AI 新闻模式（Day 171 + 173）— 加 "据报道" 限定：**
- Day 171：OpenAI 据报道解决了 Beal 猜想等四大数学难题（未发布模型，同行评审未完成）；Allstate 据报道遭 AI 驱动网络攻击；四州据报道起诉 AI 公司"制造了自身无法可靠控制的系统"
- Day 173：OpenAI 数学突破（据报道 Sam Altman 称 "marginal" 是 understatement）；Meta 据报道发布 Muse Image 2 & Video 2；Newsweek 起诉 OpenAI 版权侵权，据报道索赔每件作品 $150K；Grok 卷入不当死亡诉讼（据报道提供了逐步自杀指引）

**关键连接：** Speculative Decoding（Day 169）+ KV Cache + Flash Attention + 量化 + MoE，一起构成 Day 173 的推理优化全景图。每项技术各解决一个瓶颈（显存/带宽/吞吐量/TTFT）。

**English:**

**All 30 AI topics complete 🎉**

**Speculative Decoding (Day 169):** The core insight is that LLM inference is memory-bandwidth bound, not compute-bound. Validating K tokens costs roughly the same as validating 1. So: use a cheap draft model to guess K tokens, pay one full-model validation pass, accept the correct prefix. 1.5-3x speedup depending on how predictable the output is. Highest gains on code generation (repetitive patterns).

**AI News (Days 171, 173 — adding 据报道 qualifiers):** Major themes this week: AI doing formal math reasoning (據報道, unverified), AI as a cyberattack vector (Allstate 據報道), copyright liability escalating (Newsweek joining NYT/Getty lawsuits 据报道), and product liability for chatbot harm (Grok lawsuit 据报道). These aren't isolated events — they're all part of the same question: *who is accountable when AI acts?*

---

## ⚠️ What to Review / 需要复习的内容

**中文：**

**优先级最高：**

1. **区间排序键**（即将面试最高频考点）
   - Non-overlapping → sort by **end** (贪心活动选择)
   - 其余所有区间题 → sort by **start**
   - 下周 #1851 Hard 的离线处理技巧（query 排序 + 双指针 + heap key = size）

2. **一致性模型快速记忆**
   - 金融/锁 → Linearizable；社交feed → Causal；点赞数 → Eventual
   - 面试开场白：*"这个场景下，读到旧数据的最坏后果是什么？"*

3. **行为题 Action 比例不够**
   - 检查：你的3个代表性故事里，Action 段落是否 ≥ 60%？
   - 确保每句话的主语是"我"，而非"我们"

**English:**

**Top review priorities:**

1. **Interval sort key** (highest near-term interview frequency)
   - Non-overlapping: sort by end, keep earliest-ending → greedy
   - Everything else: sort by start
   - Preview: #1851 Hard adds offline query processing — sort queries too, heap keyed by **size** not start/end

2. **Consistency decision framework**
   - Practice stating this in one breath: "Before choosing tech, what's the worst-case consequence of stale reads?"
   - For each of your 5 go-to system design answers, label their consistency level

3. **Behavioral story audit**
   - Review your 3 strongest stories: does Action take up 60%+ of your answer?
   - Replace every "we" with "I did X, while the team did Y" — make your contribution specific

---

## 🏆 Win of the Week / 本周亮点

**中文：**

**三条学习轨道同时达到里程碑 🎯**

本周是整个学习计划中最密集的"综合周"之一：
- **系统设计 60/60 完成** — 从 Client-Server 到 AI Chatbot Platform，整条知识链贯通
- **行为题 60/60 完成** — 60个场景覆盖了 Staff 级所有考察维度
- **AI 30/30 完成** — 从 Transformer 到 Speculative Decoding 全景图建立

三个模块全部达成，说明你已经具备了系统性知识框架，而不只是零散的面试答案。现在的任务：在练习中让这些框架内化，能在压力下自然调用。

**English:**

**Three learning tracks hit completion milestones simultaneously 🎯**

System Design 60/60. Behavioral 60/60. AI 30/30. All in the same week.

This matters because completion isn't the goal — the goal is having an integrated mental model where system design answers inform soft skills stories inform AI explanations. When an interviewer asks "how did you design a high-traffic payment system?", you can connect: Linearizable consistency + 7-layer defense + tech debt tradeoff narrative + "here's what I'd measure to know if it's working." That integration is the Expert phase payoff.

---

## 🎯 Next Week Preview / 下周预告

**中文：**

**算法：区间板块收官 (5/6, 6/6)**
- **#253 Meeting Rooms II**：min-heap 追踪结束时间，求最少会议室数 — Kubernetes pod 调度的算法原型
- **#1851 Minimum Interval to Include Each Query**（Hard）：离线处理 + 双指针 + heap(size, end)，这道 Hard 题在 Deep Dive 里已经完整讲过，下周正式做应该感觉很顺

**之后：动态规划 (DP) 板块开始** 🧠
- 一维 DP 收官在即（Climbing Stairs → LIS 路径，Deep Dive Day 100 已铺垫）
- 准备好 "记忆化 vs 递推" 的框架切换

**系统设计 / 行为题 / AI：**
- 全部进入综合复习模式
- 系统设计将开始跨题综合（如：Design Twitter 如何同时用到 KV Store + Consistent Hashing + CDN + Notification System）

**本周自测建议：**
在纸上默写区间问题的决策树（排序键 + 核心操作），不看笔记。如果30秒内写完，说明内化了。如果犹豫，重读 Day 168 Deep Dive 一遍。

**English:**

**Algorithms: Intervals block finale (5/6, 6/6)**
- **#253 Meeting Rooms II**: min-heap of end times. The connection to production: this is exactly how Kubernetes assigns pods to nodes, and how connection pools decide which connection to reuse.
- **#1851 Minimum Interval (Hard)**: offline query processing — sort both intervals AND queries, single-pass with a heap keyed by size. The Deep Dive on Dec 12 walked through the full trace. This week's implementation should feel like recognition, not discovery.

**After Intervals: Dynamic Programming begins** 🧠

**Synthesis focus:** Each system design problem now connects to 2-3 others. Practice drawing the cross-system map: "Design Twitter" = consistent hashing + KV store + notification system + CDN + feed generation strategy.

**Self-check for the week:** Write the Intervals decision tree from memory (sort key + core operation for each of 6 problems). No notes. If you can do it in 60 seconds, the pattern is internalized.
