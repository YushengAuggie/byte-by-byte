# 🏗️ 系统设计 / System Design — Day 169 Synthesis
**高并发系统分层防御全景 — 限流、缓存、降级、熔断七道防线**
*High-Traffic System Defense in Depth — 7 Layers from Client to DB*

---

## 想象你在设计…

想象你是 Stripe 的系统架构师。某次大促，每秒 100 万笔支付请求涌入。你的系统如何在不崩溃的情况下活下来？

You're the architect at Stripe. A flash sale hits: 1M payment requests per second. How does your system survive without falling over?

答案：**不是靠某一个技术，而是靠分层防御**。

---

## ASCII 防御体系图

```
[Client Browser / Mobile App]
         |
   [CDN + Edge Cache]          ← Layer 1: 静态资源缓存，减少 Origin 流量 ~70%
         |
   [API Gateway]               ← Layer 2: 全局限流 (Token Bucket)，身份认证
         |
   [Rate Limiter Service]      ← Layer 3: 用户级 / IP级 细粒度限流 (Redis + Lua)
         |
   [Load Balancer]
    /         \
[Service A] [Service B]        ← Layer 4: 熔断器 (Circuit Breaker) — 自动隔离故障
         |
   [In-Process Cache]          ← Layer 5: L1 本地缓存 (LRU, TTL 5s)
         |
   [Distributed Cache (Redis)] ← Layer 6: L2 分布式缓存，80% 读命中率
         |
   [Database + Read Replicas]  ← Layer 7: 主写从读 + 连接池限制
```

---

## 七道防线的核心设计决策

### 防线 1: CDN 边缘缓存
- 静态资源 (JS/CSS/图片) 在 POP 节点缓存
- 动态接口用 Stale-While-Revalidate 策略
- **关键决策**：哪些内容可以边缘缓存？→ 无用户状态的响应

### 防线 2 & 3: 双层限流
- **API Gateway 层**：全局保护，简单 Token Bucket，拦截明显的流量洪峰
- **业务服务层**：用户级 Sliding Window（Redis + Lua 原子操作），区分付费/免费用户配额
- **为什么两层？** Gateway 是粗粒度，业务层是精细化策略（之前 Day 17 & 18 深入讲过）

### 防线 4: 熔断器（Circuit Breaker）
```
CLOSED → (error rate > 50%) → OPEN → (timeout 30s) → HALF-OPEN → (probe OK) → CLOSED
```
- 下游服务异常时，快速失败而非等待超时，保护调用方线程池

### 防线 5 & 6: 多级缓存
- **L1（进程内）**：HashMap/LRU，零网络开销，TTL 5秒，适合配置/热点数据
- **L2（Redis）**：分布式，读写分离，80% 读命中 → DB 只承受 20% 请求
- **Cache Aside 模式**：先读缓存，miss 则读 DB 并写回（之前 Day 6 讲过）

### 防线 7: 数据库连接保护
- **连接池上限**（如 PgBouncer max_client_conn=200）防止 DB 被压垮
- **读写分离**：读请求路由到 Read Replica
- **降级**：非核心查询可以返回 stale 数据或直接 503

---

## 为什么这样设计？关键权衡

| 层级 | 保护对象 | 代价 |
|------|----------|------|
| CDN | 源站带宽 | 缓存一致性延迟 |
| 限流 | 服务可用性 | 合法请求被拒绝 |
| 熔断 | 级联故障 | 短暂不可用 |
| 缓存 | 数据库 QPS | 数据不一致窗口 |

---

## 别踩这个坑 — 常见错误

❌ **只在一层做限流** → API Gateway 被绕过时 (直连 IP) 完全失效
❌ **缓存没有 TTL** → 数据永不更新，或 OOM
❌ **熔断阈值设得太低** → 瞬时抖动触发熔断，造成雪崩
✅ 正确做法：**防御纵深 (Defense in Depth)** — 每层独立失效，整体仍可工作

---

## 📚 References
- https://engineering.grab.com/frequency-capping
- https://netflixtechblog.com/making-the-netflix-api-more-resilient-a8ec62159c2d
- https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/

## 🧒 ELI5
就像银行保险库：大门有保安（限流），门里有摄像头（监控），开门要刷卡（认证），万一报警系统坏了还有手动锁（熔断）。每道防线独立，全挂了才真的完蛋。

It's like a bank vault: front door guard (rate limiter), camera (monitoring), key card (auth), manual lock if the alarm fails (circuit breaker). Each layer is independent — all must fail for disaster to strike.
