# 🏗️ 系统设计 / System Design — Day 167 (Synthesis)
## 生产级韧性三剑客：Bulkhead + Circuit Breaker + Rate Limiter 协同设计

> 📊 Synthesis: 综合 Day 17-18 (Rate Limiter)、Day 42 (Monitoring)、Day 81 Python Craft (Circuit Breaker)

---

### 想象你在设计一个面向微服务的 API Gateway...

你有 10 个下游服务：支付、推荐、库存、通知… 某一天，推荐服务突然变慢了（SQL 查询没走索引），响应时间从 10ms 飙到 5000ms。结果呢？

- **没有任何保护** → 请求线程堆积 → 整个 Gateway OOM → 所有 10 个服务全部不可用 🔥
- **有韧性设计** → 推荐服务被隔离，其他 9 个服务继续正常工作 ✅

这就是为什么三大韧性模式缺一不可。

---

### ASCII 架构图：三层防护

```
Client Request
      │
      ▼
┌─────────────────────────────────────────┐
│          Rate Limiter (第一关)           │
│   "我控制流量进来的速率"                 │
│   Token Bucket / Sliding Window          │
│   → 拒绝超额流量 (429 Too Many Requests) │
└───────────────────┬─────────────────────┘
                    │ (通过的请求)
                    ▼
┌─────────────────────────────────────────┐
│          Bulkhead (第二关)              │
│   "我隔离不同资源的线程/连接池"          │
│   Service A: pool size=20               │
│   Service B: pool size=10               │
│   → Service B 满了，不影响 Service A    │
└───────────────────┬─────────────────────┘
                    │
         ┌──────────┴──────────┐
         ▼                     ▼
   Service A Pool         Service B Pool
   [■■■■■□□□□□]           [■■■■■■■■■■] ← 满了
         │                     │
         ▼                     ▼
┌─────────────┐       ┌─────────────────┐
│Circuit Break│       │Circuit Breaker  │
│  CLOSED     │       │  OPEN (第三关)  │
│"正常通过"   │       │"直接 fail fast" │
└─────────────┘       └─────────────────┘
```

---

### 三个模式的核心对比

| | Rate Limiter | Bulkhead | Circuit Breaker |
|---|---|---|---|
| **防什么** | 过载 / DDoS | 级联故障 | 雪崩传播 |
| **作用层** | 请求入口 | 资源分配 | 下游调用 |
| **触发条件** | 请求速率 | 资源耗尽 | 失败率/超时 |
| **恢复机制** | 时间窗口重置 | 请求结束释放 | Half-Open 探测 |
| **用户感知** | 429 返回快 | 排队或拒绝 | 快速降级响应 |

---

### 为什么这样设计？关键权衡

**Q: 有了 Circuit Breaker，还需要 Bulkhead 吗？**

需要。Circuit Breaker 在下游**已经失败**后才开启；Bulkhead 在**下游变慢但未失败**时就已经隔离了影响。慢接口是 Bulkhead 的主战场。

**Q: Rate Limiter 放在 Gateway 还是每个服务？**

两层都要：
- Gateway: 全局保护（防止 DDoS，按用户/API key 限流）
- 每个服务: 保护自己的数据库连接（防止上游微服务打垮自己）

**Q: Circuit Breaker 的参数怎么调？**

关键三参数（以 Hystrix/Resilience4j 为例）：
```
- failureRateThreshold: 50%（失败率超 50% 才开启）
- slowCallRateThreshold: 100ms（超过此时间算"慢调用"）
- waitDurationInOpenState: 60s（OPEN 状态多久后进 HALF-OPEN 探测）
```
太激进（阈值低）→ 频繁误开，服务"抖动"时雪上加霜
太保守（阈值高）→ 熔断太晚，级联故障已经发生

---

### 别踩这个坑 ⚠️

**坑 1: 熔断器共享状态跨实例**
如果你的服务有 10 个 Pod，Circuit Breaker 状态必须 per-instance（本地 in-memory），不能放 Redis（延迟+成本高，且违反 fail-fast 原则）。

**坑 2: 健康检查端点被 Rate Limiter 限速**
`/health` 和 `/metrics` 必须豁免 Rate Limiter！否则 Kubernetes Liveness Probe 被拒绝 → Pod 被杀死 → 大规模重启。

**坑 3: Bulkhead 池子过大**
线程池太大 → 大量并发请求打穿下游 → 失去了隔离意义。每个池子的 size 应该基于下游服务的吞吐上限计算，而非"越大越安全"。

---

### 真实案例：Netflix + Envoy

- **Netflix Hystrix** (2012): 第一个被广泛采用的 Circuit Breaker 库，所有微服务间调用都包装在 HystrixCommand 里
- **Envoy Proxy** (今天): Service Mesh 中的三合一实现，Rate Limiter + Circuit Breaker + Outlier Detection 在 sidecar 中统一实现，业务代码零侵入
- **Resilience4j** (Java): Hystrix 继任者，函数式 API，支持 Kotlin Coroutines

---

### 📚 References
- https://resilience4j.readme.io/docs/circuitbreaker
- https://martinfowler.com/bliki/CircuitBreaker.html
- https://netflixtechblog.com/making-the-netflix-api-more-resilient-a8ec62159c2d
- https://www.envoyproxy.io/docs/envoy/latest/intro/arch_overview/upstream/circuit_breaking

### 🧒 ELI5
想象你家有三道防线：
1. 门卫（Rate Limiter）：一次只让 10 个人进来，太多了就排队或拒绝
2. 分区（Bulkhead）：厨房用水和卫生间用水是独立管道，一个堵了另一个照常用
3. 断路器（Circuit Breaker）：如果某个电器一直短路，自动跳闸，不让它烧掉整个电路

三道防线加在一起，才能保证一个坏掉不影响全局！
