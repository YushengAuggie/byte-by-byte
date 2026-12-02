🏗️ **系统设计 / System Design — Day 163 (综合篇)**

## 幂等性工程：世界级系统如何处理重复请求
## Idempotency Engineering: How World-Class Systems Handle Duplicate Requests

> **综合领域 / Synthesis:** 支付系统 · 消息队列 · 分布式缓存 · URL短链 · 分布式锁

---

### 🎯 核心问题 / The Core Problem

想象你在设计 Stripe 支付接口。用户点击"支付"，网络超时——他们又点了一次。
你收到了两次请求：是扣一次还是扣两次？

Imagine you're designing Stripe's payment API. User clicks "Pay", network times out — they click again.
You receive two requests: charge once or twice?

**幂等性定义：** `f(f(x)) = f(x)` — 重复执行相同操作，结果与执行一次相同。

---

### 🏛️ 四种核心模式 / Four Core Patterns

#### 1. 幂等键 / Idempotency Keys (Stripe-style)

```
Client                    Server
  |                          |
  |-- POST /charge           |
  |   Idempotency-Key: uuid1 |
  |                          |-- Check Redis: uuid1?
  |                          |   No → Process → Store result
  |<-- 200 {"id": "ch_123"}  |
  |                          |
  |-- POST /charge (retry)   |
  |   Idempotency-Key: uuid1 |
  |                          |-- Check Redis: uuid1?
  |                          |   Yes → Return cached result
  |<-- 200 {"id": "ch_123"}  |  (no second charge)
```

**关键设计 / Key Design:**
- 客户端生成 UUID → 服务端用 Redis SETNX 实现原子检查
- TTL = 24小时（Stripe 的策略）
- 存储：`key → {status, response_body}`

#### 2. 数据库唯一约束 / DB Unique Constraints

```sql
-- Add unique constraint to orders table
CREATE TABLE orders (
    id UUID PRIMARY KEY,
    external_ref VARCHAR(64) UNIQUE,  -- client-supplied key
    amount DECIMAL,
    status VARCHAR(20)
);
-- Duplicate INSERT → violates UNIQUE → catch exception → return original result
```

**适用：** 创建类操作（订单、用户注册）
**不适用：** 更新类操作（状态变更）

#### 3. 条件更新 / Conditional Updates (CAS)

```sql
-- Optimistic lock — only update when precondition is met
UPDATE payments
SET status = 'completed', version = version + 1
WHERE id = :id
  AND status = 'pending'           -- precondition
  AND version = :expected_version; -- version check
-- 0 rows affected → already processed, return current state
```

#### 4. 事件去重 / Event Deduplication (Kafka/SQS)

```
Message ID: msg-abc123
Consumer processes → marks msg-abc123 as "seen" in Redis
If msg-abc123 arrives again → skip (already processed)
TTL = max expected redelivery window (e.g., 7 days)
```

---

### ⚖️ 关键权衡 / Key Tradeoffs

| 场景 | 推荐方案 | 原因 |
|------|----------|------|
| Payment API | Idempotency Key + Redis | 客户端控制，快速查找 |
| Order creation | DB UNIQUE constraint | 数据库保证，零额外代码 |
| State machine transitions | Conditional UPDATE | 状态已定义，自带幂等语义 |
| Event processing | Message ID dedup | 解耦消费者逻辑 |

---

### 🚫 常见陷阱 / Common Mistakes

1. **仅在应用层去重** — 两个实例同时收到请求，都通过了检查。**必须用原子操作**（Redis SETNX、DB UNIQUE、CAS）。

2. **幂等键 TTL 太短** — 重试窗口比 TTL 长，第二次请求被当作新请求处理。

3. **忘记幂等性边界** — 幂等键只保证"同一个操作"，真正的两笔不同支付不应被合并。

4. **下游不幂等** — 你的服务幂等了，但你调用的第三方 API 不幂等（如短信服务）。需在调用前也做去重。

---

### 📚 References
- https://stripe.com/docs/api/idempotent_requests — Stripe Idempotency Keys
- https://aws.amazon.com/builders-library/making-retries-safe-with-idempotent-APIs/ — AWS Builder's Library
- https://brandur.org/idempotency-keys — Deep dive on idempotency keys

### 🧒 ELI5
如果你按了两次电梯按钮，电梯只来一次——这就是幂等性。
If you press the elevator button twice, the elevator still comes only once — that's idempotency.
