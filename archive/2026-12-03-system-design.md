# 系统设计综合 / System Design Synthesis — Day 164
**主题：数据存储选型终极框架 / The Ultimate Data Store Selection Framework**

---

🏗️ **系统设计综合 / System Design Synthesis**

> 我们已经覆盖了60个系统设计主题。今天综合整理：**面对任何系统，如何选对存储层**。

---

## 场景引入 / The Core Question

想象你在设计一个新系统，CTO 问你：
"我们用 Postgres 还是 Mongo？Redis 还是 Memcached？要不要上 Elasticsearch？"

**你的回答不应该是偏好，而应该是框架。**

---

## 决策框架 / Decision Framework

```
                    你的访问模式？
                    /            \
              关系型              非关系型
            /      \           /    |    \
         OLTP     OLAP      文档   KV    图/时序
          |         |         |     |      |
       Postgres  Redshift   Mongo  Redis  Neo4j/
       MySQL     BigQuery   Dynamo Memcache InfluxDB
```

**五个核心维度：**

| 维度 | 问题 |
|------|------|
| **访问模式** | 读多写少？写多读少？随机访问？顺序扫描？ |
| **数据结构** | 关系型？文档？时序？图？宽列？ |
| **一致性需求** | 强一致 (bank)？最终一致 (social feed)？ |
| **规模** | 10GB？10TB？100TB？写入 QPS？ |
| **查询复杂度** | 点查？范围查？全文搜索？聚合分析？ |

---

## 各存储系统定位 / When to Use What

### ✅ PostgreSQL / MySQL — 关系型 OLTP
- **用当：** 事务 (ACID)、复杂 JOIN、金融/电商数据
- **别用当：** 超高写入 QPS (>100k/s)、非结构化数据、图遍历
- **我们设计过的系统：** Payment System (Stripe)、Ticket Booking (Ticketmaster)

### ✅ DynamoDB / Cassandra — NoSQL 宽列
- **用当：** 超高写入吞吐、时间序列事件、全球分布
- **核心限制：** 必须按 access pattern 设计 schema，不支持灵活查询
- **我们设计过的系统：** 推荐系统、用户行为事件流

### ✅ Redis — 内存 KV + 数据结构
- **不只是缓存！** 也是：排行榜 (Sorted Set)、消息队列 (Stream)、分布式锁、计数器
- **限制：** 内存昂贵、持久化有延迟（AOF/RDB 权衡）
- **我们设计过的系统：** Rate Limiter、URL Shortener (counter)、Leaderboard

### ✅ Elasticsearch — 倒排索引 + 全文搜索
- **用当：** 全文搜索、日志分析 (ELK Stack)、faceted search
- **别用当：** 主存储（它是派生存储，从 DB 同步）
- **我们设计过的系统：** Web Crawler/Search Engine、Logging System (ELK)

### ✅ InfluxDB / TimescaleDB — 时序数据库
- **用当：** 监控指标、IoT 传感器、金融 tick 数据
- **核心特性：** 自动过期 (retention policy)、降采样 (downsampling)
- **我们设计过的系统：** Monitoring & Alerting (Datadog clone)、Time-Series DB Design

### ✅ S3 / GCS / HDFS — 对象存储 / 分布式文件系统
- **用当：** 大文件 (图片/视频/日志归档)、批处理、ML 训练数据
- **不是数据库：** 无法做行级查询，只能按 key 读整个对象
- **我们设计过的系统：** YouTube/Netflix、Google Drive/Dropbox

### ✅ Neo4j / Amazon Neptune — 图数据库
- **用当：** 社交图、知识图谱、推荐 (协同过滤)、依赖分析
- **限制：** 不擅长高写入、不擅长非图查询
- **我们设计过的系统：** 推荐系统 (图算法部分)

---

## 多存储组合模式 / Polyglot Persistence

**真实大型系统通常同时用多个存储：**

```
Instagram 架构示意：
  User Writes → PostgreSQL (source of truth)
                    ↓ CDC (Change Data Capture)
              Elasticsearch (search)
              Redis (cache + session)
              Cassandra (activity feed)
              S3 (photos/videos)
```

**关键原则：** 主存储 (source of truth) → 派生存储 (derived/read replica)
- 写入主存储
- 通过 CDC / event stream 同步到派生存储
- 派生存储宕机可以重建

---

## 常见陷阱 / Anti-Patterns

```
❌ "我们用 MongoDB 因为它更灵活"
   → 灵活性不是选型标准，访问模式才是

❌ "Redis 只是缓存"
   → Redis 是数据结构服务器，远不止缓存

❌ "关系型 DB 不能 scale"
   → Postgres 加读副本 + 分片可以支撑亿级数据

❌ "NoSQL 更快"
   → 取决于访问模式；随机读 Redis O(1) 快，
     但 Postgres 的 B-tree 索引点查也是 O(log n)
```

---

## 面试回答模板 / Interview Answer Template

> "我会首先问几个问题：访问模式是什么？QPS 和数据量是多少？一致性要求如何？
> 基于这些，我会选择... 因为... 但需要注意的 trade-off 是..."

**📚 References:**
- https://dataintensive.net/ (Martin Kleppmann — Designing Data-Intensive Applications)
- https://www.databricks.com/blog/2021/08/02/the-data-lakehouse-pattern.html
- https://aws.amazon.com/nosql/

**🧒 ELI5:** 存储选型就像选交通工具：短途骑自行车（Redis），城市通勤坐地铁（Postgres），洲际飞行（S3+Hadoop）。没有万能工具，只有适合场景的工具。
