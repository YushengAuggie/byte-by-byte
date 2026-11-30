# 🏗️ 系统设计 / System Design — Expert Synthesis

> Day 161 | Synthesis Mode: CAP vs PACELC — 真实系统的一致性选择

---

## 一致性光谱深度对比：从 CAP 到 PACELC

**想象你是 Amazon 首席架构师。** DynamoDB 在网络分区时，到底该拒绝写入（强一致）还是继续接受写入（高可用）？这个决定影响数亿用户。

---

### 🔄 CAP 定理（Day 12）的局限

CAP 只描述**故障时**的权衡。真实系统 99.9% 的时间都在正常运行，这时 CAP 什么都没说。

```
CAP 三角:
  C (Consistency)     — 所有节点看到相同数据 (Linearizability)
  A (Availability)    — 每个请求都得到响应
  P (Partition Tol.)  — 网络分区时系统仍可运行

现实: P 是必然的 → 真正选择只有 CP vs AP
```

---

### 🎯 PACELC：完整的一致性模型

```
If   Partition → 选 Availability (AP) 或 Consistency (CP)
Else (正常运行) → 选 Latency (低延迟) 或 Consistency (强一致)
```

**真实系统对照表：**

| 系统 | 分区时 | 正常时 | 典型场景 |
|------|--------|--------|----------|
| DynamoDB | AP | EL | 购物车、会话 |
| Zookeeper / etcd | CP | EC | 分布式锁、Leader选举 |
| Cassandra | AP | EL | 时序、日志 |
| Google Spanner | CP | EC | 金融交易 |
| PostgreSQL (single) | CP | EC | 通用 CRUD |
| CockroachDB | CP | EC | 全球分布式 SQL |

---

### 🏗️ 写路径架构对比

```
强一致 (CP) 写路径:
  Client ──→ Leader
               │ Replicate Log Entry
               ├──→ Follower1 ──ACK──┐
               ├──→ Follower2 ──ACK──┤ Quorum (W > N/2)
               └──→ Follower3        │
  Client ←── ACK (only after majority confirms)

最终一致 (AP) 写路径:
  Client ──→ Any Node ──ACK──→ Client (immediately)
               │
               └──→ Background async replication
                    (eventual propagation, possible conflicts)
```

**Quorum 读写：当 W + R > N 时保证强一致**
- N=3, W=2, R=2 → 强一致 ✅
- N=3, W=1, R=1 → 高性能，最终一致 ⚡

---

### ⚠️ 高频坑（面试必避）

**坑1：混淆"一致性"含义**
- CAP 的 C = **Linearizability**（写后立刻读到）
- ACID 的 C = **约束不被破坏**（外键、唯一键）
- 完全不同！面试时务必说清楚你指的哪个

**坑2：认为 CP = 低可用**
Spanner SLA 是 99.999%。CP 只是说**分区时**拒绝请求，正常时照常服务。

**坑3：一刀切选 CP 或 AP**
同一个系统不同操作可选不同策略：
```python
# DynamoDB 示例 — 同一个表，不同一致性读
dynamodb.get_item(
    TableName='Orders',
    Key={'order_id': '123'},
    ConsistentRead=True   # CP: 强一致，慢2x，贵2x
    # ConsistentRead=False  # AP: 最终一致，默认，更快
)
```

---

### 🎓 面试答题框架

1. **明确业务容忍度** — "用户能接受读到 1 秒前的数据吗？"
2. **分析故障场景** — "发生跨 AZ 分区时，优先保证哪方？"
3. **选择实现策略** — Quorum / Leader-based / CRDTs
4. **说明监控指标** — replication lag、conflict rate、read-repair frequency

---

📚 **References**
- [PACELC — Daniel Abadi (2012)](https://www.cs.umd.edu/~abadi/papers/abadi-pacelc.pdf)
- [Consistency Models — Jepsen.io](https://jepsen.io/consistency)
- [DynamoDB Read Consistency — AWS Docs](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.ReadConsistency.html)

🧒 **ELI5**: 你和朋友各有一本同步账本。CP = "联系不上就停止记录，等恢复后再继续"；AP = "联系不上也继续记，之后合并（可能有冲突）"。银行用 CP，购物车用 AP。
