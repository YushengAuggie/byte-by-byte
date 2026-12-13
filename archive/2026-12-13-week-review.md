📅 **Week in Review — Week 50 (10 min read)**
📊 NeetCode: 129/150 · SysDesign: 60/40 · Behavioral: 60/40 · Frontend: 37/50 · AI: 30/30
🔥 15-day streak!

---

## 🗓️ This Week's Journey / 本周回顾

| 日期 | 主题亮点 |
|------|---------|
| **周一 12/7** | 一致性模型全景图（CAP→PACELC 综合）· Partition Labels 贪心 (7/8) · Staff 元认知面试法 · Python 并发取消与超时 · LLM 推理优化全景 |
| **周二 12/8** | 韧性三剑客：Bulkhead+Circuit Breaker+Rate Limiter · Valid Parenthesis String 贪心 (8/8) ✅ · 黑天鹅技术债处理 · Python 内存模型与泄漏排查 · AI 新闻速递 |
| **周三–周五** | 🗓️ 本周精力集中在周一/二 & 周六深度拆解 |
| **周六 12/12** | 🔬 深度拆解：区间调度完全指南（6题全覆盖，从 Easy 到 Hard） |

| Date | Highlights |
|------|-----------|
| **Mon 12/7** | Consistency model panorama (CAP→PACELC synthesis) · Partition Labels greedy (7/8) · Staff metacognition behavioral · Python concurrency cancellation · LLM inference optimization synthesis |
| **Tue 12/8** | Resilience Trio: Bulkhead+Circuit Breaker+Rate Limiter · Valid Parenthesis String greedy (8/8) ✅ · Black Swan tech debt · Python memory model & leak hunting · AI news roundup |
| **Wed–Fri** | 🗓️ Focus on Mon/Tue content + Sat deep dive |
| **Sat 12/12** | 🔬 Deep Dive: Complete Interval Scheduling Guide (6 problems, Easy → Hard) |

---

## 🧠 System Design: Key Takeaways / 系统设计要点

### 1. PACELC：超越 CAP 的思维框架

CAP 定理只告诉你**分区发生时**如何权衡 Availability vs Consistency——但生产系统 99.9% 的时间没有分区！PACELC 补全了另一半：正常运行时，你选择低延迟（EL）还是强一致（EC）？

框架核心：DynamoDB = PA/EL（分区时高可用，平时低延迟）；Spanner = PC/EC（两种情况都选强一致，靠 TrueTime 硬件压缩延迟）；Cassandra 默认 PA/EL，但可配置 Quorum 调整。

**面试一致性阶梯**：线性一致性（Zookeeper/etcd）→ 顺序一致性（Cassandra QUORUM）→ 因果一致性（CRDT/MongoDB）→ 最终一致性（DynamoDB ONE）。银行转账需要线性，社交动态用最终即可。

CAP only describes partition-time tradeoffs. PACELC fills the gap: normal operation requires choosing between **L**atency and **C**onsistency. The interview upgrade: don't just say "CP or AP" — state what happens on the happy path too.

### 2. 韧性三剑客：一道防线不够

三种模式保护不同层次：
- **Rate Limiter（第一关）**：控制流量入口，防过载和 DDoS，对用户返回 429
- **Bulkhead（第二关）**：隔离不同下游的线程/连接池，慢服务不拖垮整个 Gateway
- **Circuit Breaker（第三关）**：下游已失败时快速熔断，避免级联雪崩

关键连接：Bulkhead 防的是"慢而不死"的服务——Circuit Breaker 只在失败率超阈值后开启，而 Bulkhead 在慢接口拖满连接池时就已经隔离了影响。两者互补，不可替代。

Three layers, three different threats. A key interview insight: Bulkhead and Circuit Breaker are complementary, not redundant — Bulkhead isolates *slow but alive* services before Circuit Breaker even opens. Health check endpoints must always be exempted from Rate Limiters, or Kubernetes will kill your pods.

---

## 💻 Algorithms: Patterns Mastered / 算法模式总结

### 🎉 贪心 Block 完结（8/8）！

本周完成了贪心模块最后两题，同时周六深度拆解了区间调度整块：

**#763 Partition Labels（贪心 7/8）——区间覆盖**
核心：记录每个字母最后出现的位置，从左向右扫描，遇到"当前所有字母的最远边界"时划分。与 Jump Game II 的共同思路：维护"最远可达"。时间 O(n)，空间 O(1)。

**#678 Valid Parenthesis String（贪心 8/8）——range 思维**
最大洞察：`*` 号的不确定性让 balance 从一个点变成 **区间 [lo, hi]**。lo = 假设所有 `*` 是 `)` 的悲观计数；hi = 假设所有 `*` 是 `(` 的乐观计数。每步 clip lo 到 0（`*` 可以是空字符串），hi < 0 立即返回 false，最终 lo == 0 即合法。O(n) 时间，O(1) 空间。

**周六深度拆解：区间调度 6 题系统总结**
统一框架：**先排序，再选武器**。
- 检查/合并重叠 → 按 start 排序 + prev_end 线性扫描（#252, #56, #57）
- 最少删除 → **按 end 排序** + 保留最早结束（#435，最常见错误是按 start 排！）
- 最少资源数 → 按 start 排序 + min-heap 存 end（#253 Meeting Rooms II）
- Hard #1851 → 离线处理：queries 排序 + 双指针 + 按大小排的 min-heap，O((n+q) log n)

Three weapons unlock all interval problems: **linear scan with prev_end**, **greedy on end time**, **min-heap of end times**. The Hard problem adds offline query processing — sort queries, process in order, lazily evict expired intervals from the heap. The critical sorting mistake: #435 Non-overlapping Intervals must sort by **end**, not start.

---

## 🗣️ Soft Skills: What to Practice / 软技能练习重点

### 场景 1：Staff 元认知题

本周最难的 behavioral 是"如果只给一条建议传给未来的 Staff Engineer，是什么？"。答题核心是**元认知**：能不能从 60 题背后看到同一个张力——**短期可见 vs 长期正确**（技术债 vs 堆功能、自己做 vs 培养他人、单独推进 vs 拉齐 stakeholders）。

弱回答：给 platitude（"多沟通"）。强回答：提炼出可复用的原则 + 具体 STAR 佐证。最强的 Staff 答案让房间里的人用**数据而不是立场**争论。

### 场景 2：黑天鹅技术债

供应商下月停止安全更新 + Q1 OKR 有承诺。核心动作顺序：先 scope（审计调用链、量化合规风险）→ 再 negotiate OKR（越早谈越好）→ 分阶段迁移（先隔离 vendored fork 续命、再系统替换）→ 事后做 blameless postmortem 改制度。

Staff 视角提升：技术债不是技术问题，是优先级问题——把风险翻译成业务语言（"如果被 audit，罚款是多少？"）比讲技术细节更有说服力。

**需要练的场景**："你会怎么向 CTO 汇报一个需要暂停 Q1 OKR 的紧急技术债？" — 练习在 5 分钟内给出 scope+plan+tradeoff 的完整框架。

**Scenario to rehearse**: "Walk me through how you'd handle a critical dependency going EOL with 4 weeks notice, while your team has committed Q1 OKRs." Practice the full arc: scope first → negotiate OKRs transparently → phase the migration → postmortem the process.

---

## 🎨 Python Craft: Concepts to Lock In / Python Craft 知识巩固

### 并发取消：被忽视的关键

三种并发模型的取消/超时方式差异很大：
- **asyncio**：`task.cancel()` 注入 `CancelledError`，`asyncio.timeout()` (3.11+) 是最干净的超时写法。**黄金法则**：永远不要在库代码里静默 swallow `CancelledError`，catch 了就必须 re-raise。
- **threading**：没有强制取消——用 `threading.Event` 做**协作取消**，每次循环检查 `_stop_event.is_set()`。`thread.daemon = True` 是强杀，不会执行清理代码。
- **multiprocessing**：`process.terminate()` 发 SIGTERM，`process.kill()` 发 SIGKILL——后者是最后手段。

### Python 内存模型：排查泄漏三件套

核心认知：**Python 释放对象 ≠ 内存归还 OS**。`pymalloc` 维护自己的内存池，对象被 GC 后内存留在池内。

三大泄漏模式：
1. 全局 dict/list 无上限增长 → 用 `@lru_cache(maxsize=N)`
2. 闭包意外捕获大对象（大 DataFrame 被 lambda 持有）→ 只传最小必要数据
3. `threading.local` 在 worker 线程复用时未清理 → `finally` 块显式 `del`

排查三件套：`tracemalloc`（找分配热点）、`objgraph.show_growth()`（找增长最快的对象类型）、`gc.get_referrers()`（找谁持有泄漏对象）。

**Quick self-check**: Can you explain why `del large_df` doesn't free memory if a closure captures it? Can you identify the three most common Python memory leak patterns and their fixes?

---

## 🤖 AI: What Stuck / AI 知识点

### LLM 推理优化三核心（Day 166 合成，非新闻）

这周最扎实的 AI 内容：三大生产级推理优化技术的统一视角。

- **KV Cache**：Decode 阶段从 O(n²) → O(n)，缓存每层的 K/V 矩阵。代价是内存随上下文线性增长——这是长上下文的真正瓶颈。vLLM 的 PagedAttention 把 KV cache 分页管理，显存利用率从 ~40% 提升到 ~95%。
- **Speculative Decoding**：小模型草稿 k 个 token，大模型一次并行验证全部。对话场景据报道可实现 2-3x 加速，代码生成据报道 3-4x——因为验证的并行度远高于自回归生成。
- **Continuous Batching**：不等 batch 满——每生成一个 token 后就检查完成的请求，立即插入新请求。解决了静态批处理中"长请求阻塞短请求"的根本问题。

### AI 新闻速递（Day 167）

三则值得关注的信号：据报道 NSA 正在考虑限制 AI 密码学研究（据报道 AI 实验室已告知政府 AI 有能力破解现有加密算法）；Meta 据报道宣布终止与地方政府关于 AI 数据中心的 NDA，主动推动透明化；Suno 据报道将推出"人类创作"认证徽章——内容溯源（C2PA 标准）正在成为内容平台的刚需方向。

LLM inference optimization in one sentence: **KV Cache saves compute, Speculative Decoding exploits parallelism in verification, Continuous Batching kills head-of-line blocking**. All three are production defaults in vLLM and TGI today.

---

## ⚠️ What to Review / 需要复习的内容

**优先级最高 / High priority:**

1. **#678 Valid Parenthesis String 的 range 贪心**：`lo/hi` 双变量追踪是非直觉的，容易考场上"想到了但想不清楚为什么 clip lo"。再手动 trace 一遍 `"(*))"` 确认思路固化。

2. **#1851 Minimum Interval to Include Each Query**：离线处理的三步流程（排序 queries + 双指针 + 堆的懒惰删除）是本周最高密度知识点，建议从头手写一遍不看答案。

3. **韧性三剑客的参数调优**：Circuit Breaker 的三个核心参数（failureRateThreshold / slowCallRateThreshold / waitDurationInOpenState）以及"为什么不能放 Redis"的原因——面试常考。

4. **Python `CancelledError` 传播规则**：准备一道口头描述题：asyncio 库代码里 catch 了 CancelledError 但没有 re-raise，会发生什么？

**Low priority:**
- PACELC 表格中各系统的分类（Spanner/DynamoDB/Cassandra/MySQL）记忆巩固
- Python 内存三件套工具名：tracemalloc / objgraph / gc.get_referrers

---

## 🏆 Win of the Week / 本周亮点

**🎉 贪心 Block 8/8 完成！**

贪心模式从第 1 题（Maximum Subarray 的 Kadane 算法）到第 8 题（Valid Parenthesis String 的 range [lo, hi]），走完了从"局部最优"到"不确定性建模"的完整谱系。每道题都能映射回同一个贪心本质：**每步做当前最优，且不影响后续最优子结构**。

周六的区间调度 Deep Dive 是本周的"压轴"——6 道题一次性系统化，涵盖了面试最常考的三种区间武器，以及那道让很多人第一次见到就发愣的 Hard 离线处理技巧。

**The greedy block is done.** 8 problems, 8 patterns, one unifying thread: local optimality that doesn't block global optimality. And the Saturday interval deep dive was a perfect capstone — the Hard problem's offline technique is genuinely one of those "once you see it, you can't unsee it" insights.

---

## 🎯 Next Week Preview / 下周预告

**算法**：NeetCode 129/150 → 进入 1-D Dynamic Programming block（爬楼梯、House Robber、Coin Change 系列）。DP = 记忆化搜索 + 状态转移方程，是整个 150 题最高密度的模块之一。

**系统设计**：已完成 60 个主题（超过预设 40 个）。进入更多综合/深度 Synthesis 模式，聚焦跨主题连接与面试综合回答。

**Python Craft**：并发、内存、设计模式已全部覆盖——进入 Python 高级特性深度（`__slots__`、描述符、元类的实战应用综合）。

**Next week**: 1-D DP begins. The mental shift: from greedy (commit to one choice) to DP (explore all possibilities, memoize overlapping subproblems). Climbing Stairs as the "Hello World" of DP, then House Robber, Coin Change — each building toward 2-D DP and beyond.
