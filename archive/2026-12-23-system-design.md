# 🏗️ 系统设计 / System Design — Day 176 (综合 Synthesis)

> **综合主题 / Synthesis Topic:** 零停机部署全解析 — Blue-Green、Canary 与 Feature Flags 的权衡  
> Zero-Downtime Deployments — Blue-Green, Canary & Feature Flags at Scale

---

## 🎯 为什么这很重要 / Why This Matters

想象你是 Stripe 的工程师，周五下午需要发布一个支付逻辑变更。你有数百万用户、严格的 SLA、以及一个不能回滚数据库 schema 的约束。你选哪种部署策略？

Imagine you're a Stripe engineer deploying a payment logic change on Friday afternoon. Millions of users, strict SLA, and a DB schema you can't easily roll back. Which deployment strategy do you choose?

---

## 🏗️ 三种策略全景 / Three Strategies

```
策略对比 / Strategy Comparison
─────────────────────────────────────────────────────────
              Blue-Green   Canary      Feature Flags
              蓝绿部署      金丝雀发布   特性开关
─────────────────────────────────────────────────────────
切换速度       瞬间          渐进         实时
Rollback      瞬间切回      降流量       关闭 flag
成本          2× 资源       少量额外     几乎无
数据库迁移    ⚠️ 复杂        ✅ 分阶段    ✅ 分阶段
观测窗口      无            有           有
─────────────────────────────────────────────────────────

Blue-Green Architecture:
┌──────────────┐     ┌─────────────────┐
│  Load Balancer│────▶│  Blue (v1) LIVE │
└──────────────┘     └─────────────────┘
        │            ┌─────────────────┐
        └────────────│  Green (v2) IDLE│
                     └─────────────────┘
  切换时：LB 瞬间指向 Green，Blue 保留 15min 备用

Canary Architecture:
┌──────────────┐  95% ┌─────────────────┐
│  Load Balancer│────▶│  Stable (v1)    │
└──────────────┘  5%  └─────────────────┘
        │             ┌─────────────────┐
        └────────────▶│  Canary (v2)    │
                      └─────────────────┘
  监控指标达标 → 逐步扩大 → 100%

Feature Flag Architecture:
┌──────────┐    ┌────────────────┐    ┌──────────┐
│  Request  │───▶│ Flag Service   │───▶│ Feature  │
│           │    │ (LaunchDarkly) │    │ Handler  │
└──────────┘    └────────────────┘    └──────────┘
  同一代码库，运行时决策，无需重新部署
```

---

## ⚖️ 关键权衡 / Key Tradeoffs

### Blue-Green 蓝绿部署

**适用场景 / Use When:**
- 需要瞬间切换（高并发事务系统）
- 有完整的预生产环境
- 数据库 schema 已前向兼容

**陷阱 / Pitfall:**
```
❌ 问题：Blue 和 Green 共用同一个数据库时
   Blue 写入 column_v1，Green 读 column_v2 → 不兼容！

✅ 解法：Expand-Contract Migration（扩张-收缩迁移）
   Phase 1: Add new_column, keep old_column (Blue 写旧，Green 写两个)
   Phase 2: 切换完成后 Drop old_column
```

### Canary 金丝雀发布

**适用场景 / Use When:**
- 需要真实流量验证（性能、错误率）
- 用户分段测试（先内部员工 → 1% → 10% → 100%）

**关键指标 / Key Metrics to Gate:**
```
自动晋级条件：
- P99 latency 增加 < 10%
- Error rate < 0.1%
- Business metric (conversion) 无显著下降
连续 30min 达标 → 自动扩大流量
```

### Feature Flags 特性开关

**适用场景 / Use When:**
- Trunk-based development（主干开发）
- 需要对特定用户/账户开关功能
- Kill switch（生产紧急关闭）

**代码示例：**
```python
# Flag evaluation at request time (not deploy time)
def process_payment(user_id: str, amount: float):
    if flags.is_enabled("new_payment_processor", context={"user_id": user_id}):
        return new_processor.charge(amount)
    else:
        return legacy_processor.charge(amount)
```

---

## 🔗 与已学系统的联系 / Connections to Previous Topics

| 今日主题 | 联系 | 之前学过 |
|---------|------|---------|
| Feature Flags | 实现细节 | Day 53: LaunchDarkly |
| Canary metrics | 监控基础 | Day 42: Datadog |
| DB migrations | 零停机迁移 | Day 103: Alembic |
| Multi-region | 跨区域部署 | Day 54: Active-Active |

---

## 🚨 别踩这个坑 / Common Mistakes

1. **Blue-Green + 有状态服务**：用户 session 存在 Blue 上，切到 Green 后 session 失效 → 用集中式 session store (Redis)
2. **Canary 百分比基于请求而非用户**：同一用户时而看新版时而看旧版 → 用 user_id 一致性哈希路由
3. **Feature flag 技术债**：flag 永远不清理，代码变成 if/else 迷宫 → 每个 flag 有 TTL 和 owner

---

## 📚 References
- https://martinfowler.com/bliki/BlueGreenDeployment.html
- https://martinfowler.com/bliki/CanaryRelease.html
- https://martinfowler.com/articles/feature-toggles.html

## 🧒 ELI5
换灯泡不关灯：蓝绿部署像备好新灯泡再瞬间换上；金丝雀像先把新灯泡装在角落试试亮不亮；Feature Flag 像装了个调光开关，随时可以调暗。
Changing a lightbulb without turning off the lights: Blue-Green is swapping instantly with a pre-prepared bulb; Canary is testing the new bulb in a corner first; Feature Flags is a dimmer switch you can adjust anytime.
