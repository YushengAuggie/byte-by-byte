# 系统设计 — 存储选型决策框架 (综合)
## Storage Layer Selection Framework — Expert Synthesis

🏗️ **系统设计 / System Design — Day 172 综合**

---

想象你在面试中被问到："你会用什么数据库？" — 如果你的第一反应是 "MySQL" 或者 "MongoDB"，那说明你还缺一个**系统化的决策框架**。经过前 60 天的积累，今天把所有存储层串起来。

Imagine being asked in an interview: "What database would you use?" — if your first instinct is "MySQL" or "MongoDB," you're missing a **systematic decision framework**. After 60 days of system design coverage, let's synthesize all storage layers.

---

### 🌳 决策树 / Decision Tree

```
你的 access pattern 是什么？
│
├─ 结构化查询 + ACID 事务
│  └─ → PostgreSQL / MySQL
│
├─ 高吞吐 Key-Value (低延迟)
│  ├─ 需要持久化？ → DynamoDB / Redis (AOF)
│  └─ 纯缓存？    → Redis / Memcached
│
├─ 全文搜索 / 聚合分析
│  └─ → Elasticsearch / OpenSearch
│
├─ 时序数据 (IoT, 监控, metrics)
│  └─ → InfluxDB / TimescaleDB / Prometheus
│
├─ 图关系 (社交网络, 知识图谱)
│  └─ → Neo4j / Amazon Neptune
│
├─ 大规模离线分析 / OLAP
│  └─ → ClickHouse / BigQuery / Redshift
│
└─ 半结构化文档 (灵活 schema)
   └─ → MongoDB (谨慎！)
```

---

### ⚖️ 核心权衡矩阵 / Core Tradeoffs

| 类型 | 优势 | 劣势 | 典型场景 |
|------|------|------|---------|
| **PostgreSQL** | ACID, JOIN, 成熟生态 | 垂直扩展有上限 | 用户账户、订单、财务 |
| **Redis** | O(1) 读写, 丰富数据结构 | 内存贵, 持久化弱 | 会话、限流、排行榜 |
| **DynamoDB** | 无限水平扩展, SLA 保证 | 无 JOIN, 建模复杂 | IoT、游戏状态、日志 |
| **Elasticsearch** | 全文搜索、实时聚合 | 写入慢, 资源重 | 日志搜索、商品搜索 |
| **InfluxDB** | 时序压缩、TTL | 只适合时序 | 监控指标、传感器 |
| **MongoDB** | 灵活 Schema | 一致性弱, 易被滥用 | 内容 CMS (谨慎) |

---

### 🏗️ 真实架构：多存储并用是常态

```
电商平台架构 (综合使用)
┌─────────────────────────────────────┐
│  用户 / 商品 / 订单  → PostgreSQL   │  ACID, 核心业务
│  商品搜索           → Elasticsearch │  全文检索
│  购物车 / 会话      → Redis         │  低延迟 KV
│  商品图片           → S3 / CDN      │  对象存储
│  用户行为日志       → ClickHouse    │  OLAP 分析
│  推荐系统 Embedding → pgvector      │  向量搜索
└─────────────────────────────────────┘
```

**关键洞察：** 没有一个数据库能搞定所有场景。面试中展示"我知道什么时候用什么"比说"我选 X"更能体现 Staff 级思维。

---

### 🎯 面试回答四步框架

1. **明确 Access Pattern** — 读多写少？KV？范围查询？全文搜索？
2. **明确 Scale** — QPS 多少？数据量多大？读写比？
3. **明确一致性需求** — 强一致(金融)？最终一致(社交)?
4. **选型 + 说 tradeoff** — 不要只说结论，说出为什么不用另一个

---

### 别踩这个坑 / Common Mistakes

- ❌ 什么都用 MySQL → 时序场景写入性能崩溃
- ❌ 什么都用 MongoDB → 复杂关系查询变噩梦
- ❌ 忘了缓存层 → 每个高并发系统都需要 Redis
- ✅ 多存储协同是正解：Postgres + Redis + ES 是经典三件套

---

📚 **References:**
- https://www.prisma.io/dataguide/intro/comparing-database-types
- https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/best-practices.html
- https://www.elastic.co/guide/en/elasticsearch/reference/current/scalability.html

🧒 **ELI5:** 就像选交通工具：近的骑自行车(Redis)，市内打出租(SQL)，跨城坐高铁(分布式NoSQL)，搬家用货车(批量分析)。没有一种交通工具适合所有场景。
