# 🏗️ 系统设计 / System Design — Day 171 (Synthesis)
**一致性模型全景 / Consistency Models: The Complete Map**

---

## 想象你在设计一个全球分布式银行系统...

用户在纽约存钱，他在东京的手机应该立刻看到余额更新吗？如果不是立刻，延迟多久可以接受？

这个问题没有唯一答案——不同的业务场景需要不同的**一致性模型（Consistency Model）**。

经过60个系统设计专题，我们接触了CAP定理、数据库复制、Raft共识、分布式缓存……今天来做一次**大综合**：一致性模型全景图。

---

## 五大一致性模型对比

```
强度  模型                 代表系统           适用场景
 ↑   Linearizability      Spanner, etcd      分布式锁、单主DB
 |   Sequential           ZooKeeper          协调服务、Leader选举
 |   Causal               DynamoDB (option)  评论回复顺序、因果相关操作
 |   Read-Your-Writes     Cassandra (tuned)  个人资料更新后立刻读
 ↓   Eventual             DNS, S3            点赞数、浏览量、CDN内容
```

### 1. 线性一致性 Linearizability（最强）

> 所有操作看起来都在某个瞬间原子地完成，且按实际时间顺序排列。

```
Client A: write(x=1) ----完成---→
Client B:                    read(x) → 必须返回 1
```

**代价**：需要全局协调（Paxos/Raft），高延迟，低可用性。
**用在**：银行转账、分布式锁（etcd/Zookeeper）、主节点选举。

### 2. 因果一致性 Causal Consistency

> 有因果关系的操作按顺序可见；无关操作可以乱序。

```
Alice: post("下雨了") → reply("带伞！")
Bob: 必须先看到 post 才能看到 reply
Carol: 可以先看到任意一个（无因果关系）
```

**代价**：需要追踪依赖向量时钟，实现复杂。
**用在**：社交网络评论、协作文档（Google Docs内部）。

### 3. Read-Your-Writes（会话一致性）

> 一个用户永远能读到自己刚写的数据。

**实现技巧**：
```
# 写入后，把 write timestamp 存在 session token 里
# 读请求带上 token，路由到能满足该 timestamp 的副本

write → primary → timestamp = T
read with T → secondary (wait until replication_lag < T - now)
```

**用在**：用户资料更新、密码修改后立刻登录。

### 4. 最终一致性 Eventual Consistency（最弱）

> 只要停止写入，所有副本最终会收敛到相同状态。没有时间保证。

**用在**：DNS传播（TTL内可能不一致）、S3对象存储、点赞数。

---

## ASCII 架构：一致性 vs 可用性权衡

```
              ← 一致性强 ───────────────── 可用性高 →

  Spanner      ZooKeeper     DynamoDB      Cassandra     DNS
  (Paxos/      (ZAB          (Eventual     (Tunable      (Eventual
  TrueTime)    consensus)    default)      consistency)  TTL-based)

  银行转账      Leader选举    购物车          社交帖子        CDN缓存
  金融结算      配置中心      用户偏好         评论点赞         域名解析
```

---

## 为什么这样设计？关键权衡

| 场景 | 选择 | 原因 |
|------|------|------|
| 扣款/转账 | Linearizable | 双花问题代价太高 |
| 购物车 | Eventual | 丢失一两个临时添加可以接受 |
| 评论排序 | Causal | 保证逻辑顺序，不需要全局顺序 |
| 个人主页更新 | Read-Your-Writes | 用户期望立刻看到自己的改动 |
| 点赞数 | Eventual | 显示998还是1001不影响体验 |

---

## 别踩这个坑 ⚠️

**坑1：用 Eventual Consistency 存钱包余额**
用户快速双击"付款"，两个请求同时读到旧余额，各自扣款——余额变负数。
→ 解法：乐观锁（CAS：Compare-And-Swap）或数据库悲观锁。

**坑2：在分布式缓存中假设 Read-Your-Writes**
用户改头像 → 写进 DB → 读缓存 → 仍然是旧头像。
→ 解法：写后主动失效缓存，或读时带版本号。

**坑3：混淆"最终一致"和"不一致"**
Eventual ≠ 随时乱套，它保证收敛，只是不保证时间。

---

## 📚 深入阅读

- [Jepsen: Consistency Models](https://jepsen.io/consistency) — 权威可视化
- [Google Spanner TrueTime](https://research.google/pubs/spanner-googles-globally-distributed-database/) — 用原子钟实现外部一致性
- [Dynamo Paper](https://www.allthingsdistributed.com/files/amazon-dynamo-sosp2007.pdf) — Eventual Consistency 的鼻祖论文
- [Martin Kleppmann — Designing Data-Intensive Applications, Ch.9](https://dataintensive.net/) — 最佳教材

## 🧒 ELI5

想象一个家庭共享购物清单：
- **线性一致性** = 每次修改都要全家人点确认才能保存（准确但慢）
- **最终一致性** = 各自记在手机备忘录，回家后同步（快但暂时可能不一致）
- **Read-Your-Writes** = 你自己刚加进去的东西，你立刻能看到（不管其他人）
