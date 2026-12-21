# 系统弹性设计全景图 / The Architecture of Resilience
> Day 174 · System Design Synthesis · 2026-12-21

---

## 🏗️ 系统设计 / System Design — 弹性架构全景 (3 min)

我们已经独立学过：电路断路器（Day 81）、限流（Day 17/67）、分布式追踪（Day 68）、监控告警（Day 42）、Feature Flags（Day 53）、重试退避（Python Craft）。今天把它们串成一张完整的**分层防御地图**。

We've covered Circuit Breakers, Rate Limiting, Distributed Tracing, Monitoring, Feature Flags, and Retry as isolated topics. Today: how they form a coherent, layered resilience architecture.

---

### 真实场景 / Real-World Scenario

**想象你在设计 Stripe 的支付 API 网关。**
每秒 100K+ 请求，下游有账务服务、风控引擎、银行接口。任何一层崩了，都可能雪崩整个系统。

You're designing the API gateway for Stripe's payment platform: 100K+ RPS, with downstream billing, fraud detection, and bank connectors. One slow service must not take down everything else.

---

### 架构图 / ASCII Architecture

```
                    ┌─────────────────────────────────────┐
Client ────────→   │  Rate Limiter (token bucket/API key) │
                    └───────────────┬─────────────────────┘
                                    │
                    ┌───────────────▼─────────────────────┐
                    │  API Gateway + Auth + TLS Termination│
                    └───────────────┬─────────────────────┘
                                    │
                    ┌───────────────▼─────────────────────┐
                    │         Load Balancer                │
                    └────┬──────────┬──────────────┬──────┘
                         │          │              │
               ┌─────────▼──┐  ┌────▼────┐  ┌────▼────────┐
               │ [CB] Payment│  │[CB]Fraud│  │[CB] Banking │
               │   Service  │  │ Engine  │  │  Connector  │
               └──────┬─────┘  └────┬────┘  └────┬────────┘
                      │             │             │
               [Retry+Jitter]  [Fallback]    [Timeout]
                      │
               ┌──────▼──────┐
               │  DB Primary │◄── Redis Cache ◄── Read Replica
               └─────────────┘
```

---

### 五层防御模式 / Five Layers of Defense

**Layer 1: Rate Limiter — 入口防御**
- 令牌桶 per API key: `burst_size=100, refill_rate=10/s`
- 返回 429，不让请求堆积到业务层
- 关键：**在最外层做**，不要让请求打穿到业务逻辑

**Layer 2: Circuit Breaker — 级联故障防御**
```
CLOSED ──(failure_rate > 50% in 10s)──→ OPEN
  ↑                                        │
  └──(probe succeeds)── HALF_OPEN ←────────┘
                            (after 30s timeout)
```
每个下游服务一个独立断路器。Open 状态时，立即返回 fallback 而不阻塞线程。

**Layer 3: Retry with Exponential Backoff + Jitter**
```python
import random, time

def retry_with_backoff(fn, max_retries=3, base_delay=0.1):
    for attempt in range(max_retries):
        try:
            return fn()
        except TransientError:
            if attempt == max_retries - 1:
                raise
            # jitter prevents thundering herd
            delay = base_delay * (2 ** attempt) + random.uniform(0, 0.1)
            time.sleep(delay)
```
⚠️ **只 retry 幂等操作**（GET、读请求）。支付类写操作：用幂等键（idempotency key）防重复，而非盲目 retry。

**Layer 4: Bulkhead — 资源隔离**
- 每个下游服务独立线程池和连接池
- 银行接口慢了，不应该占满支付服务的线程
- 类比：船舱防水隔板，一舱进水不沉船

**Layer 5: Timeout — 最被低估的模式**
```
connection_timeout:  100ms   # TCP握手超时
read_timeout:        500ms   # 等待响应超时
overall_timeout:     1000ms  # 整体请求超时（含重试）
```
⚠️ `overall_timeout` 必须 **小于** Circuit Breaker 的统计窗口，否则 CB 永远触发不了。

---

### 权衡对比 / Key Tradeoffs

| 模式 | 解决什么 | 代价 |
|------|---------|------|
| Rate Limiter | 过载/滥用 | 可能拒绝合法请求 |
| Circuit Breaker | 级联故障 | 需要可用的 Fallback |
| Retry + Jitter | 瞬时故障 | 放大下游流量 |
| Bulkhead | 资源耗尽 | 资源预留浪费 |
| Timeout | 阻塞积压 | 可能中断进行中的操作 |

---

### 别踩这个坑 / Common Mistakes

1. ❌ **Retry 非幂等操作** → 重复扣款、重复发邮件
2. ❌ **Timeout > CB 窗口** → Circuit Breaker 永远检测不到故障
3. ❌ **所有服务共享一个线程池** → 一个慢服务拖垮全部
4. ❌ **打开断路器但没有 Fallback** → 返回 500 而非降级响应
5. ❌ **Jitter 忘了加** → Thundering herd，雪崩加剧

---

### 📚 References

- https://martinfowler.com/bliki/CircuitBreaker.html
- https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/
- https://docs.microsoft.com/en-us/azure/architecture/patterns/bulkhead
- https://sre.google/sre-book/handling-overload/

---

### 🧒 ELI5

水管有五道阀门保护后面的水箱：
1. **流量阀**（限流）：每秒只放10升
2. **保险丝**（断路器）：太热了就自动断开
3. **重试开关**（重试）：失败了等一会再试，但不能一直试
4. **隔离舱**（隔离）：这根水管堵了，不影响旁边那根
5. **计时器**（超时）：等3秒没动就放弃

好的系统，五个阀门都有。
