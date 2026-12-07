# 🏗️ 系统设计 / System Design — Day 166 (Expert Synthesis)
## 一致性模型全景图：从 CAP 到现代分布式系统

> **综合回顾 / Expert Synthesis** — connecting Day 12 (CAP), Day 11 (Consistent Hashing), Day 47 (Raft/Paxos), Day 54 (Multi-Region), Day 63 (Distributed Lock)

---

想象你在设计一个全球支付系统。用户在上海转账，确认在纽约生效。你必须选择：要么绝对正确（强一致），要么绝对可用（高可用）。这个选择的本质，就是一致性模型。

Imagine you're building a global payment system. A transfer happens in Shanghai, confirmation lands in New York. You must choose: absolute correctness (strong consistency) or absolute availability. This choice is the essence of consistency models.

---

### 一致性阶梯 / The Consistency Ladder

```
强 / Strong ◄─────────────────────────────────► 弱 / Weak

Linearizable → Sequential → Causal → Read-Your-Writes → Eventual

[Zookeeper]   [Cassandra   [Git/CRDT]  [Session      [DynamoDB
[etcd/Raft]    QUORUM]                  Tokens]        default]
[Spanner*]
```

**关键区别 / Key distinctions:**

| 模型 | 保证 | 现实系统 |
|------|------|----------|
| **线性一致性** | 读到最新写，全局单一顺序 | etcd, Spanner, ZooKeeper |
| **顺序一致性** | 所有节点同一顺序，但可能有延迟 | Cassandra (QUORUM) |
| **因果一致性** | 有因果关系的操作保序 | CRDT, MongoDB causal sessions |
| **最终一致性** | 无冲突时最终收敛 | DynamoDB, Cassandra (ONE) |

---

### PACELC：CAP 的升级版

CAP 只考虑**分区时**的 A vs C 权衡。但生产中 99.9% 的时间没有分区——此时延迟才是真正的瓶颈。

**PACELC:** If **P**artition → choose **A** or **C**; **E**lse → choose **L**atency or **C**onsistency

```
                 Partition?
                   ↙     ↘
            Yes(P)       No(E)
           A vs C       L vs C
           
DynamoDB = PA/EL  → 分区时选可用，平时选低延迟
Spanner  = PC/EC  → 分区时选一致，平时也选一致（靠硬件保证低延迟）
MySQL    = PC/EC  → 强一致，但有延迟
Cassandra= PA/EL (by default), configurable
```

---

### 跨话题连接 / Cross-Topic Synthesis

**Consistent Hashing (Day 11) → 分区策略影响一致性实现**
- 节点如何分片决定了复制副本的位置，直接影响读写一致性代价

**Raft/Paxos (Day 47) → 如何实现线性一致性**
- Raft 的 Leader 写 + Quorum 确认是实现线性一致性的标准方案
- Leader 选举期间系统不可用 → 这是 CP 系统的代价

**Multi-Region Active-Active (Day 54) → 一致性的地理极限**
- 光速延迟（上海↔纽约 ≈ 130ms RTT）决定了全球线性一致性的理论下限
- Spanner 用 TrueTime (GPS + 原子钟) 把不确定性压缩到 ≤7ms

**Distributed Lock (Day 63) → 为什么锁必须线性一致性**
- 任何基于最终一致性存储的"锁"都是伪锁 — RedLock 争议的核心

---

### 实战选择框架 / When to Choose What

| 场景 | 一致性要求 | 推荐方案 |
|------|-----------|---------|
| 银行转账、库存扣减 | 线性一致性 | Spanner, etcd + saga |
| 分布式锁、Leader选举 | 线性一致性 | ZooKeeper, etcd |
| 购物车、Session | 因果/会话一致性 | DynamoDB + session token |
| 社交动态、计数器 | 最终一致性 | Cassandra, Redis |
| 跨区域配置同步 | 顺序一致性 | Consul, CockroachDB |

---

### 别踩这个坑 / Common Mistakes

1. **"最终一致"不代表"可以不管"** — 没有定义收敛时间窗口，SLA 无法保证
2. **Quorum 不等于强一致性** — W+R>N 只保证读到最新写，不保证单调读
3. **把 Spanner 当模板** — TrueTime 依赖 Google 专有硬件，自建系统无法复制

---

📚 **References:**
- [Jepsen Consistency Models (Kyle Kingsbury)](https://jepsen.io/consistency)
- [PACELC — Daniel Abadi (2012)](https://cs-www.cs.yale.edu/homes/dna/papers/abadi-pacelc.pdf)
- [Google Spanner TrueTime (OSDI 2012)](https://research.google/pubs/pub39966/)

🧒 **ELI5:** 强一致性 = 全班同学同时看到同一块黑板，改一个字大家立刻都看到；最终一致性 = 每人手上有一份讲义，老师改了再发，你会短暂看到旧版本但最终统一。银行用黑板，抖音用讲义。
