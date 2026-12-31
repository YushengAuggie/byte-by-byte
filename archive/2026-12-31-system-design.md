# 🏗️ 系统设计 / System Design — Day 179 (Expert Synthesis)

> 📊 NeetCode: 137/150 · SysDesign: 60/60 · Behavioral: 60/60 · Frontend: 37/50 · AI: 30/30
> 🔥 106-day streak!

## 系统设计选型决策树 — 从 10 个核心问题出发
## System Design Decision Framework — 10 Core Questions

> **Expert Synthesis**: 60 curated topics done. Today: extracting the meta-framework hidden inside every system we've designed.

---

### 为什么需要决策框架？/ Why a Decision Framework?

前 60 天覆盖了 40+ 真实系统——URL Shortener、YouTube、Uber、Google Docs、Stock Exchange……每次面试，你不可能背完所有系统。**你需要的是推导能力，不是记忆能力。**

After 60 days covering 40+ real systems, no one can memorize them all. What you need is the ability to **derive good architecture from first principles**.

---

### 🌳 10 个核心决策问题 / 10 Core Questions

**Q1: 读写比例？(Read/Write ratio?)**
- 读多写少 → 缓存层 + 读副本 (Caching, Day 6)
- 写多读少 → 分片 + WAL + append-only log (Sharding, Day 9)
- 均衡 → 主从复制 + 读写分离

**Q2: 一致性 vs 可用性？(Consistency vs Availability?)**
- 金融/支付 → CP，强一致 (Payment, Day 38)
- 社交/内容 → AP，最终一致 (CAP Theorem, Day 12)
- 分布式锁/配置 → CP，etcd/ZooKeeper (Dist. Lock, Day 63)

**Q3: 数据访问模式？(Access pattern?)**
- 点查 → Redis / DynamoDB (Key-Value, Day 21)
- 范围查 → B+树 MySQL / PostgreSQL (DB Types, Day 7)
- 时序聚合 → InfluxDB / TimescaleDB (Time-Series, Day 52)
- 全文检索 → Elasticsearch (Search, Day 29)

**Q4: 数据规模？(Data volume?)**
- < 1 TB → 单机 + 备份
- 1 TB–100 TB → 分片 / 分区
- > 100 TB → 分布式文件系统 HDFS/GFS (Day 51)

**Q5: 延迟要求？(Latency target?)**
- < 10 ms → 内存缓存 + CDN Edge (CDN, Day 64)
- < 100 ms → 读副本 + 索引优化
- < 1 s → 异步处理 + 结果轮询 (MQ, Day 13)

**Q6: 实时 vs 批处理？(Real-time vs Batch?)**
- 实时流 → Kafka + stream processor (Event-Driven, Day 13)
- 批处理 → Spark / Hadoop
- 混合 → Lambda 架构（实时层 + 批处理层）

**Q7: 是否需要全局分布？(Global distribution?)**
- 单区域 → 主从复制够了
- 多区域读 → CDN + 读副本
- 多区域写 → 冲突解决：CRDT / Last-Write-Wins (Multi-Region, Day 54)

**Q8: 计算密集 vs IO 密集？(Compute vs IO bound?)**
- IO 密集 → async + 连接池 + 缓存
- 计算密集 → 水平扩展 + 任务队列 (Task Queue, Day 41)

**Q9: 突发流量？(Traffic spikes?)**
- 有突发 → 限流 + 降级 + 消息队列缓冲 (Rate Limiting, Day 17)
- 无突发 → 按平均负载设计 + 30% 余量

**Q10: 安全/合规？(Security/Compliance?)**
- 支付/医疗 → 加密存储 + 审计日志 + RBAC
- 普通场景 → TLS + JWT 即可

---

### 🔁 跨系统共性模式 / Cross-System Patterns

```
模式 / Pattern         出现的系统              核心组件
─────────────────────────────────────────────────────
写扩散 Fanout          Twitter, YouTube        MQ + 预计算
一致性哈希              Key-Value, URL          Hash Ring
Leader 选举             Dist. Lock, Raft        etcd / ZooKeeper
双写问题 Cache+DB       几乎所有系统             先写DB再删缓存
幂等性 Idempotency      Payment, 通知           请求ID去重表
```

---

### 🏛️ 面试框架：RESHADED

| 字母 | 含义 | 时间分配 |
|------|------|---------|
| **R** | Requirements — 功能 + 非功能需求 | 2 min |
| **E** | Estimation — QPS, 存储量 | 2 min |
| **S** | Storage — 数据模型选型 | 3 min |
| **H** | High-level design — 画框图 | 5 min |
| **A** | API design — 核心接口 | 3 min |
| **D** | Data model — schema | 3 min |
| **E** | Expand bottlenecks — 深挖热点 | 5 min |
| **D** | Discuss trade-offs — 权衡取舍 | 2 min |

用这 8 步，每个系统都不会漏掉关键环节。

---

### 📚 References
- [System Design Interview Vol.1 — Alex Xu](https://www.amazon.com/System-Design-Interview-insiders-Second/dp/B08CMF2CQF)
- [Designing Data-Intensive Applications — Kleppmann](https://dataintensive.net/)
- [ByteByteGo Blog](https://blog.bytebytego.com/)

### 🧒 ELI5
设计系统就像装修房子——先问"住几个人、要几间卧室、预算多少"，再决定买什么家具。这 10 个问题就是你的装修清单，每次都能用。
