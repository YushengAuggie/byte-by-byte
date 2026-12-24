# 🏗️ 系统设计 / System Design — Day 177 (Synthesis)
**架构演进决策框架：你真的需要微服务吗？**
*Synthesis across 60 covered topics · ~3 min read*

---

## 想象你在设计...

你是一家初创公司新上任的 Staff Engineer。上一个架构是两年前的 Django monolith，现在每天 100 万请求，数据库 p99 飙到 2 秒，团队扩展到 15 人。CEO 说要"拆微服务"——你该怎么办？

*You're the first Staff Engineer at a fast-growing startup. The monolith is creaking, the CEO says "do microservices." What do you actually do?*

---

## 核心决策框架 / Decision Framework

经过60个系统设计主题，所有架构决策本质上围绕三个维度：

### 维度 1：流量 (Traffic)
*(覆盖主题: Load Balancing, Caching, CDN, Rate Limiting)*

```
< 10K RPS    → 单机 + 读写分离 (Replication)
10K-100K RPS → Horizontal scale + Cache layer (Redis)
> 100K RPS   → Sharding + CDN + Edge caching
```

**关键洞察:** 大多数公司永远到不了需要 sharding 的规模。过早优化的代价 = 复杂度税。

### 维度 2：数据 (Data)
*(覆盖主题: SQL vs NoSQL, CAP Theorem, Consistency, Distributed Cache)*

```
需要 ACID 事务           → PostgreSQL / MySQL
需要高写吞吐 + 最终一致性  → Cassandra / DynamoDB
需要文档/灵活 schema      → MongoDB
需要低延迟 + 简单 KV      → Redis / DynamoDB
时序数据 + 聚合查询        → InfluxDB / TimescaleDB
```

**CAP 三角的实践法则:**
- 金融/支付系统 → 选 CP (宁可不可用，不能不一致)
- 社交/推荐系统 → 选 AP (短暂不一致没关系)
- 配置/协调系统 → 选 CP (etcd, Zookeeper)

### 维度 3：团队 (Team)
*(覆盖主题: Microservices vs Monolith, API Gateway, Service Mesh)*

```
< 20 人  → Monolith (加 Caching + Read Replicas 足够了)
20-50 人 → Modular Monolith 或 2-3 核心服务
50+ 人   → Microservices (用 Strangler Fig Pattern 迁移)
```

---

## ASCII 决策树 / Architecture Decision Tree

```
                    你是否有 50+ 工程师？
                    /                  \
                 NO                    YES
                 |                      |
        流量 > 1M DAU?           独立部署需求明确？
          /       \                /          \
        NO        YES            NO           YES
        |          |             |             |
   Monolith    Modular      先建边界        Microservices
   + Cache    Monolith      再拆分          + Service Mesh
              + DB分离                      + API Gateway
```

---

## 为什么这样设计 / Key Tradeoffs

| 架构 | 优势 | 劣势 | 适用场景 |
|------|------|------|----------|
| Monolith | 简单、事务容易、调试方便 | 扩展受限、部署耦合 | < 20 人，早期阶段 |
| Modular Monolith | 保持简单 + 清晰边界 | 仍然单点部署 | 20-50 人 |
| Microservices | 独立扩展、独立部署 | 分布式复杂度、运维成本高 | 50+ 人，明确边界 |

---

## 别踩这个坑 / Common Mistakes

**❌ 分布式单体 (Distributed Monolith)** — 最坏的两个世界：
- 拆了微服务，但服务之间强耦合、同步调用链太长
- 有了分布式系统的复杂度，却没有独立部署的好处
- 征兆：修一个功能需要同时部署 5 个服务

**❌ 忽视运维基础设施** — 微服务需要配套：
- 分布式追踪 (Jaeger/Zipkin — Day 68)
- 集中式日志 (ELK — Day 43)
- 健康检查 + 熔断器 (Circuit Breaker)
- 服务发现 (Consul/etcd)

**❌ 没有定义服务边界就拆分** — 边界应该按业务能力划分，而不是按技术层划分

---

## 综合结论 / The Synthesis

60 个系统设计主题背后的统一原则：

> **架构是权衡的艺术，不是技术的堆砌。**
> *Architecture is the art of tradeoffs, not the accumulation of technologies.*

**Netflix/Uber/Airbnb 的共同路径:**
```
Monolith → 增加 Cache → 增加 Read Replicas → 垂直拆分 → 水平扩展
```
没有一家公司从零开始就是微服务。演化，不是革命。

**面试黄金法则:**
1. 先估算规模 (back-of-envelope)
2. 从简单开始，逐步演进
3. 解释每一个权衡的理由
4. 说出你会监控什么指标

---

## 📚 References
- https://martinfowler.com/articles/microservices.html — Martin Fowler's original microservices article
- https://www.infoq.com/articles/monolith-defense/ — In defense of the monolith
- https://sre.google/sre-book/table-of-contents/ — Google SRE Book (operational best practices)

## 🧒 ELI5
想象你开了一家餐厅。最开始你一个人又做菜又收钱又端盘子（monolith）。生意好了，你雇了专门的收银员（拆了付款服务）。再后来每个部门有自己的经理（微服务）。但如果餐厅只有你和两个朋友，三个经理只会让大家在开会上浪费时间。

*Think of it like a restaurant: one cook does everything when you're small. As you grow, you hire specialists. But if it's just you and two friends, three managers just means too many meetings.*
