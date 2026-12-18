# 🏗️ 系统设计 / System Design — 综合篇：一致性决策框架大统一
Day 173 · Expert Phase · Synthesis (All 60 topics covered)

---

## 写在60个系统设计专题之后 / After 60 System Design Topics

六十天，六十个系统。今天做一件最有价值的事：**跨系统综合**。

Sixty days, sixty systems. Today we do the most valuable thing: **cross-system synthesis**.

无论 URL Shortener、Payment System、还是 Distributed Lock——每道题背后都有同一个核心决策：**我需要多强的一致性？** 今天建立一个统一的决策框架。

Whether URL Shortener, Payment System, or Distributed Lock — behind every design is one core decision: **how strong does my consistency need to be?**

---

## 一致性光谱 / The Consistency Spectrum

```
强 ←————————————————————————————————————→ 弱

Linearizable → Sequential → Causal → Read-your-writes → Eventual
     |               |           |            |               |
   etcd           Raft log    Cassandra   Session DB      DNS/CDN
   Zookeeper       ZAB        (w/ opts)    Redis           Cache
  Spanner                    CockroachDB
```

**关键：这不是好坏，是场景选择。**
Key: This isn't good vs. bad — it's a scene selection.

---

## 你曾经见过的系统，重新归类 / Your 60 Systems, Re-Classified

| 一致性级别 | 系统案例 | 核心原因 |
|-----------|---------|---------|
| **Linearizable** | 分布式锁(etcd), Zookeeper, 支付系统 | 不能有两个leader、不能双扣款 |
| **Sequential** | 聊天系统消息顺序, Raft log | 同一用户的消息序需要保证 |
| **Causal** | 社交feed, 协同编辑(CRDT) | "你看到了A之后才看到B" |
| **Read-your-writes** | 用户配置, 个人主页 | 自己刚改的设置不能读不到 |
| **Eventual** | URL Shortener, 通知系统, CDN, DNS, 推荐系统 | 偶尔读旧数据无业务影响 |

---

## 决策树 / Decision Framework

面试时，接到题目先问这三个问题：

```
问题1: 写入数据"丢失"可接受吗？
  NO → 同步复制 (Raft/Paxos/Spanner)
  YES → 异步复制

问题2: 读到"旧数据"有多严重？
  灾难级 (双花/超卖/数据损坏) → Linearizable
  有影响但可接受  → Read-your-writes / Causal
  无所谓 (缓存/推荐/通知) → Eventual

问题3: 分区发生时你选什么？(CAP)
  CP: 拒绝请求 > 返回错误数据 (银行/锁)
  AP: 降级返回旧数据 > 拒绝 (Netflix/Amazon)
```

---

## 三种被忽视的高阶模式 / 3 Advanced Patterns Often Missed

### 1. CRDT — 两全其美
Conflict-Free Replicated Data Type：在最终一致下自动合并冲突。

```python
# CRDT Counter example (G-Counter)
# Each node tracks its own increments
state = {"node1": 5, "node2": 3, "node3": 7}
value = sum(state.values())  # = 15, always converging

# Merge: take max per node
def merge(a, b):
    return {k: max(a.get(k,0), b.get(k,0)) for k in set(a)|set(b)}
```

用在哪：Figma多人协作、Redis cluster计数器、在线文档。

### 2. 读写分离 → CQRS → Event Sourcing：三级进化

```
读写分离:     一个DB，主写从读（大多数系统够用）
     ↓
CQRS:         写模型 ≠ 读模型（写→events，读→projections）
     ↓
Event Sourcing: 状态 = 所有事件的 replay（Kafka as the source of truth）
```

**Event Sourcing 的隐藏代价：** replay 很慢 → 需要 snapshot + compaction。

### 3. 2PC vs Saga：分布式事务两种流派

```
2PC (Two-Phase Commit):
  Phase1: Coordinator → "你准备好了吗？" → 所有节点 YES
  Phase2: Coordinator → "提交！"
  问题: Coordinator 挂了 → 所有节点死锁等待

Saga (Choreography):
  每个服务执行本地事务 + 发布事件
  失败时执行补偿事务 (compensating transaction)
  
Stripe/Airbnb 用 Saga；老系统常见 2PC。
```

---

## 面试信号 / Interview Signal

说这句话，立刻展示 Staff 级别：

> "在确定技术选型之前，我想先理解 consistency requirement：这个场景下，读到旧数据的最坏后果是什么？基于这个回答，我才能在 Eventual vs Strong consistency 之间做合理选择。"

大多数候选人会直接说"我用 Kafka + Redis"。你在问为什么。这就是差距。

---

## 📚 References
- https://jepsen.io/consistency — Consistency models visual taxonomy (Kyle Kingsbury)
- https://martin.kleppmann.com/2015/05/11/please-stop-calling-databases-cp-or-ap.html — Why CP/AP is oversimplified
- https://www.allthingsdistributed.com/2008/12/eventually_consistent.html — Werner Vogels 原著
- https://microservices.io/patterns/data/saga.html — Saga pattern canonical reference

## 🧒 ELI5
一致性就像家庭决策：强一致 = 所有人开会确认再执行；最终一致 = 大家各自行动，聊天群同步，最终对齐。哪个好？看事情有多重要——换灯泡不用开家庭会议，但买房要全家讨论。银行转账 = 买房；看视频推荐 = 换灯泡。

Consistency is like family decisions: strong = everyone agrees before acting; eventual = act independently, sync later. Which is better? Depends on stakes. Bank transfers = buying a house. Video recommendations = changing a lightbulb.
