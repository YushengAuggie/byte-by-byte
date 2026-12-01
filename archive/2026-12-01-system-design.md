# 🏗️ 系统设计 / System Design — Day 162 (Synthesis)

> **综合模式** — 60个精选话题已全部覆盖。今天串联分布式系统核心概念。

---

## 分布式事务设计模式深度对比 — 2PC vs Saga vs Transactional Outbox

### 场景：为什么分布式事务难？

想象你在设计一个电商平台（Day 36 曾覆盖）。用户下单，需要**原子地**完成：

1. 扣库存 → `inventory-service`
2. 扣余额 → `payment-service`
3. 创建订单 → `order-service`

三个服务，三个数据库。传统 `BEGIN/COMMIT` 不管用了。

---

### 方案一：2PC（两阶段提交）

```
Coordinator ──→ Phase 1 (Prepare): "你准备好提交了吗？"
              → 所有参与者回复 "Yes"
Coordinator ──→ Phase 2 (Commit):  "提交！"
```

**缺点（面试必答）：**
- **阻塞协议**：协调者挂了，所有参与者持锁无限等待
- 单点故障，低吞吐量
- 不跨异构系统（如 MySQL + Kafka）

---

### 方案二：Saga 模式（Day 13 消息队列的实际应用）

每一步都有对应的**补偿事务**：

```
Order Created → Reserve Inventory → Charge Payment
     ↕ 失败?          ↕ 失败?
Cancel Order  ← Release Inventory ← Refund
```

两种实现方式：

| 方式 | 机制 | 优点 | 缺点 |
|---|---|---|---|
| **Choreography**（编舞） | 事件驱动，服务自治 | 低耦合 | 难调试 |
| **Orchestration**（编排） | 中央协调器（Saga Orchestrator） | 易追踪 | 中心化风险 |

> AWS Step Functions、Temporal.io 都是编排模式的实现。

---

### 方案三：Transactional Outbox（本地消息表）

解决"本地 DB 写 + 发 MQ 消息"的原子性问题：

```sql
-- 在同一个本地事务里做两件事
BEGIN TRANSACTION;
  INSERT INTO orders (id, user_id, amount) VALUES (...);
  INSERT INTO outbox (event_type, payload) VALUES ('ORDER_CREATED', '{"id":...}');
COMMIT;

-- 独立 Relay 进程：轮询 outbox → 发 Kafka → 删除记录
```

这样即使 Kafka 暂时不可用，消息也不会丢失。

---

### 核心权衡总结

| | 2PC | Saga | Outbox |
|---|---|---|---|
| 一致性 | **强一致** | 最终一致 | 最终一致 |
| 可用性 | 低（阻塞） | **高** | **高** |
| 适用场景 | 单公司内部 DB | 微服务跨服务 | 本地 DB + MQ |
| 复杂度 | 中 | 高（需补偿逻辑） | 中 |

---

### 别踩这个坑 ⚠️

**Saga 的幂等性陷阱**：补偿事务可能执行多次（网络重试）。每个操作必须设计为幂等——用 `idempotency_key` 防止重复扣款。

---

### 📚 References
- https://microservices.io/patterns/data/saga.html
- https://microservices.io/patterns/data/transactional-outbox.html
- https://martinfowler.com/bliki/TwoPhaseCommit.html

### 🧒 ELI5
你和两个朋友分别去不同超市买火锅食材，要么全买成功，要么全退货。2PC 是你们在超市门口打电话确认后才一起刷卡——但如果协调者的手机没电，大家都在门口傻等。Saga 是每人独立买，买失败了就去退之前买的东西。Outbox 是在同一张购物清单上同时写"买菜"和"转账记录"，不会出现买了菜但没付钱的情况。
