# 🏗️ 系统设计综合 / System Design Synthesis — Day 178
## 一致性模型决策框架：Strong, Causal, Eventual Consistency 实战选择

我们覆盖了 60 个系统设计主题。今天把分布式系统最核心的权衡——**一致性 vs 可用性**——整合成一个可用于面试的决策框架。

We've covered CAP Theorem (Day 12), Replication (Day 9), Distributed Consensus (Day 47), Multi-Region Active-Active (Day 54). Today: unified decision framework.

---

### 一致性谱图 / Consistency Spectrum

```
强 ◄──────────────────────────────────────► 弱
Linearizability → Sequential → Causal → Eventual
       │                           │          │
  "单副本幻觉"                  因果顺序      最终收敛
  Raft / Paxos               Vector Clock  Gossip
  银行余额 / 选举              评论回复     点赞 / CDN
```

---

### 三个核心模型 / Three Core Models

**① 线性一致性 (Linearizability)**
每次操作看起来像在某一瞬间原子性发生。
- 实现：Raft / Paxos，单 Leader 写
- 代价：高延迟（需 quorum 确认），分区期间不可用
- **用在哪**：金融扣款、机票锁座、分布式锁

**② 因果一致性 (Causal Consistency)**
有因果关系的操作顺序保证；无关操作可乱序。
- 实现：Vector Clocks，CRDTs
- **用在哪**：评论系统（回复必须在原评论之后出现）、协作编辑

**③ 最终一致性 (Eventual Consistency)**
最终所有副本收敛，但读可能看到旧值。
- 实现：Gossip protocol，DynamoDB，DNS
- **用在哪**：社交点赞、CDN 缓存、购物车

---

### 决策树 / Decision Tree

```
用户操作涉及金钱 / 库存 / 锁？
├── 是 → Strong Consistency (Raft)
│        代价：+10-50ms 延迟，分区时降可用
└── 否
    操作有因果关系需保证？
    ├── 是 → Causal Consistency (Vector Clock / CRDT)
    └── 否 → Eventual Consistency
              必须定义冲突解决策略：LWW 或 CRDT
```

---

### 真实系统选型 / Real-World Examples

| 系统 | 一致性级别 | 原因 |
|------|-----------|------|
| Google Spanner | Linearizable | TrueTime API，全球金融级 |
| DynamoDB | Eventual (default) / Strong (optional) | 按操作选择 |
| Cassandra | Tunable (ONE / QUORUM / ALL) | 运维配置 |
| Redis Cluster | Eventual（异步复制） | 速度优先 |
| Kafka | Per-partition sequential | 日志顺序，非跨分区 |

---

### 别踩这个坑 / Common Mistakes

❌ **用 Strong Consistency 做 Multi-Region Active-Active**
→ 跨大陆 RTT 200ms，2PC 把 P99 打穿。要么接受高延迟，要么降一致性级别。

❌ **Eventual Consistency 没有冲突解决策略**
→ Last-Write-Wins 在并发写入时会静默丢数据。必须明确：LWW / CRDT / 应用层合并。

❌ **把 Read-your-writes 当 Linearizability**
→ 大多数场景只需要 session consistency（读自己写的），不需要全局线性，代价差一个数量级。

---

### 📚 References
- https://jepsen.io/consistency — Kyle Kingsbury 的一致性模型完整图谱
- https://martin.kleppmann.com/2015/05/11/please-stop-calling-databases-cp-or-ap.html
- https://www.allthingsdistributed.com/2008/12/eventually_consistent.html

### 🧒 ELI5
Strong = 只有一个人可以同时写，大家排队 → 慢但永远准确。
Causal = 你回复他的消息，他一定先看到原消息 → 合理但不完美。
Eventual = 大家随便写，系统之后帮你慢慢同步合并 → 快，但短暂可能不一致。
选哪个取决于"用户能接受读到旧数据吗？"这一个问题。
