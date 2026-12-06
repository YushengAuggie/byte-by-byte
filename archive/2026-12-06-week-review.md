📅 **Week in Review — Week 49 (10 min read)**
📊 NeetCode: 127/150 · SysDesign: 60/40 · Behavioral: 60/40 · Frontend: 37/50 · AI: 30/30
🔥 5-day streak!

---

## 🗓️ This Week's Journey / 本周回顾

| 日期 | 主题亮点 |
|------|---------|
| **周一 11/30** | CAP vs PACELC 一致性深度对比 · Jump Game II 贪心 (3/8) · Python `__slots__` 内存模型 · AI 大事件速递 |
| **周二 12/1** | 分布式事务三剑客：2PC vs Saga vs Outbox · Gas Station 贪心 (4/8) · asyncio+Semaphore+连接池组合模式 · RAG 完整生产流水线 |
| **周三 12/2** | 幂等性工程全览（4种核心模式）· Hand of Straights 贪心 (5/8) · 技术债说服框架 · React 状态管理全景 · AI 周报（Amazon Ergo / 黎曼猜想 / Grok Build）|
| **周四 12/3** | 数据存储选型终极框架（7大存储系统）· Merge Triplets 贪心 (6/8) · Staff 解锁架构死锁场景 · Python 性能调优全景 · LLM 推理优化栈 |
| **周五 12/4** | 🔄 复习日：PACELC / Gas Station / asyncio Semaphore 三连 Quiz |
| **周六 12/5** | 🔬 深度拆解：TanStack Query v5 完整指南（15 min read）|

---

## 🧠 System Design: Key Takeaways / 系统设计要点

### 1. CAP 只是开始，PACELC 才是全貌
CAP 定理描述的是**故障时**的权衡；真实系统 99.9% 的时间在正常运行，这时才是 Latency vs Consistency 的日常博弈。面试时别停在"CP 还是 AP"——说清楚正常路径下的选择（EL vs EC）才能拿高分。

CAP only describes partition behavior. PACELC captures the daily tradeoff: **E**lse, pick **L**atency or **C**onsistency. Spanner is CP-EC, DynamoDB is AP-EL — same framework, different cells.

### 2. 分布式事务：没有银弹，只有适合场景的模式
- **2PC**：强一致，但协调者挂了全员阻塞——用于单公司内部同构 DB
- **Saga**：最终一致，每步必须有补偿事务，幂等性是前提
- **Transactional Outbox**：解决"本地 DB + MQ"原子性，Relay 进程是关键

Three patterns connect: Saga compensates failures, Outbox guarantees at-least-once delivery, and **idempotency** (Day 3) ties them together — without idempotency, compensation transactions cause duplicate charges.

### 3. 存储选型：访问模式决定一切
这周的框架总结：**先问访问模式，再选存储**。Redis 不只是缓存（Sorted Set/Stream/Lock），Elasticsearch 只是派生存储（从 DB CDC 同步），大型系统必然是 Polyglot Persistence。

The unifying insight: **every storage choice is a tradeoff, not a preference**. The right answer always starts with "What is the access pattern and consistency requirement?"

---

## 💻 Algorithms: Patterns Mastered / 算法模式总结

### 🔥 贪心模式 (Greedy) — 本周完成 3/8 → 6/8，完成 75%

| # | 题目 | 贪心关键洞察 |
|---|------|------------|
| 3/8 | Jump Game II (#45) | 维护"当前跳窗口"，到边界时强制跳，统计跳数 |
| 4/8 | Gas Station (#134) | 累计油量为负就重置起点；total ≥ 0 则解必唯一 |
| 5/8 | Hand of Straights (#846) | Counter + sorted keys，永远从最小牌开始消费 |
| 6/8 | Merge Triplets (#1899) | 过滤超标 triplet，对剩余取 element-wise max |

**本周贪心核心模式 / The Greedy Template:**
> 局部最优决策不影响全局最优 → 维护一个"状态变量"（max_reach / tank / result），遇到"无效"就跳过或重置。

连接点：Jump Game II 的"窗口到期强制跳"与 Gas Station 的"亏空重置起点"，本质上都是**贪心消除不可能起点**的同一模式。

---

## 🗣️ Soft Skills: What to Practice / 软技能练习重点

本周覆盖了三个高难度 Staff+ 场景：

**1. 发现即将上线系统的架构缺陷**
关键框架：**带方案，不带炸弹**。准备 1-pager（问题 + 量化影响 + 3个选项），分层沟通（先 TL 后 PM），设置决策 deadline。

**2. 被要求"优化 API"——先诊断再治疗**
Staff 价值在于减少公司做错事的概率。先查 traces 找根因，定义成功指标，再分快赢/中期/长期三层动手——60% 的"慢感知"可能是前端串行请求，不需要后端改动。

**3. 两位强势 Senior 技术方向死锁**
五步解法：分开 1:1 → 文档化各自方案（RFC）→ 先建决策标准 → 限时 Spike → 明确 DRI。目标不是赢得辩论，是让决策过程公平可信。

**需要练习 / Most needs practice:** 场景2的"数据先行"——下次遇到模糊需求，默写量化框架再开口。

---

## 🎨 Frontend: Concepts to Lock In / 前端知识巩固

### React 状态管理四层决策树（综合篇）

```
Is state local to one component?    → useState / useReducer
Is it server data from an API?       → React Query / SWR
Is it low-freq global config?        → Context (theme, user)
High-freq or needs selective sub?    → Zustand / Jotai
```

**常见错误**：把 server state 放进 Zustand（失去缓存、失效、后台刷新）；把高频更新状态放进 Context（所有消费者强制重渲染）。

### TanStack Query v5 周六深度拆解

核心概念：**Stale-While-Revalidate** — 先返回缓存立即展示，同时后台 revalidate。

关键 v5 变化：`isLoading` → `isPending`（无缓存首次加载）+ `isFetching`（后台刷新）；`cacheTime` → `gcTime`；`onSuccess`/`onError` on `useQuery` 已移除。

**必须牢记的 5 大 Gotcha：**
1. Query key 必须包含所有依赖变量（userId、filters 等），否则缓存污染
2. 乐观更新里的 `cancelQueries` 是必须的——否则 in-flight refetch 会覆盖乐观状态
3. `queryFn` 里不能吞掉错误（return null）——必须 throw
4. 高频组件设置合理 `staleTime`，避免 window focus 请求爆炸
5. `onSettled`（非 `onSuccess`）里 `invalidateQueries` 保证失败也 re-sync

**自查题 / Self-check:** 能否从零默写出乐观更新的 `onMutate` → `onError` → `onSettled` 完整流程？

---

## 🤖 AI: What Stuck / AI 知识点

### 技术深度：生产级 RAG + LLM 推理优化

**RAG 升级：基础向量检索 → 生产流水线**
- 基础向量检索 Recall@5 ~65% → 加 BM25 混合 ~72% → 加 Re-ranking ~83%
- Cross-encoder（精排）vs Bi-encoder（粗排）：前者精度高但慢，后者快但精度中等
- 完整流水线：Query Rewriting → Hybrid Search → Re-ranking → Context Compression → LLM

**LLM 推理优化栈（综合篇）**
四层叠加效果：量化 2x → FlashAttention 4x → PagedAttention 7x → Continuous Batching 15x → Speculative Decoding 25-30x（相对 baseline）。核心洞察：PagedAttention（vLLM）把操作系统分页概念移植到 KV Cache，把 GPU 内存利用率从 ~40% 提升到 90%+。

### 本周 AI 新闻（据报道）
- 据报道 Amazon 发布 1.1 万亿参数开权重模型 **Ergo**，据称面向复杂编程和 Agentic 工作流
- Anthropic 研究员据报道声称证明黎曼猜想；Clay 数学研究所"还未决定"奖金归属，因规则"制定于 AI 时代之前"
- xAI 据报道将 Cursor 整合更名为 **Grok Build**，据称经 AI Agent 重写

---

## ⚠️ What to Review / 需要复习的内容

**优先级 1 — 算法**
贪心模式 7/8 和 8/8（Partition Labels、Valid Parenthesis String）是下周重点，届时回顾本周的"窗口到期"模式，会发现 Partition Labels 是 Jump Game II 的变体。

**优先级 2 — 系统设计**
Saga 补偿事务 + 幂等性是高频面试考点。建议手画一遍"下单 → 扣库存 → 扣款 → 失败回滚"的 Choreography 流程，能口述每一步的幂等键设计。

**优先级 3 — 前端**
TanStack Query 的乐观更新三步（`cancelQueries → setQueryData → 返回 snapshot`）是面试高频，确保能背出来，知道每步为什么必不可少。

**Still fuzzy / 还不太确定的点:** PACELC 中 Spanner/CockroachDB 的 CP-EC 实现细节（Truetime API）——可以看 Day 47 (Distributed Consensus) 重温 Paxos/Raft。

---

## 🏆 Win of the Week / 本周亮点

**贪心模式完成 75%（6/8）！** 从最大子数组到跳跃游戏再到加油站再到三元组合并，本周把四道看似不同的题收敛到同一个框架：**维护状态变量，遇到"无效"就跳过/重置**。这种模式识别能力是算法面试最核心的技能，比背题解有价值 10 倍。

周六的 TanStack Query v5 深度拆解是本系列最长的前端内容（15 min read）——但也是最实用的：Stale-While-Revalidate、乐观更新、cache invalidation 层级，这三个概念在前端系统设计面试里考察频率极高。

---

## 🎯 Next Week Preview / 下周预告

| 领域 | 下周主题 |
|------|---------|
| 🧩 算法 (NeetCode 127→129) | 贪心收尾：Partition Labels (#763) · Valid Parenthesis String (#678) → 进入 1D DP！ |
| 🏗️ 系统设计 (综合) | 继续 Expert Synthesis — 分布式系统高频考点复盘 |
| 🗣️ 软技能 (综合) | 继续 Staff+ 场景演练 |
| 🎨 前端 (37/50) | Zustand vs Redux Toolkit 深度对比 · Signal-based reactivity（Vue/Angular 视角） |
| 🐍 Python Craft | 继续综合模式 |
| 🤖 AI | AI 全部 30 个主题已覆盖，进入综合深化 |

**165 天了，没有停下来的理由。** 🚀
