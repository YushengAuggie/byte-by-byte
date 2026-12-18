# 🐍 Python Craft — 综合篇：Python 性能调优完整心法
Day 173 · Expert Phase · Synthesis (All 50 topics covered)

---

## 写在50个Python Craft专题之后 / After 50 Python Craft Topics

我们覆盖了：并发、设计模式、测试、协议、安全、序列化...
今天做终极综合：**一个后端服务从慢到快的完整路径**。

We covered concurrency, patterns, testing, protocols, security, serialization...
Today: **the complete path from slow to fast in a backend service**.

---

## 真实场景 / Real Scenario

```
你的 API 端点 GET /api/recommendations 平均响应时间 2.1s。
老板说：必须降到 200ms 以内。你怎么做？
```

---

## 第一步：先量再优 / Measure Before Optimizing

过早优化是万恶之源（Knuth）。先找瓶颈。

```python
import cProfile
import pstats
import io

# Profile a specific function
def profile_it(func, *args, **kwargs):
    pr = cProfile.Profile()
    pr.enable()
    result = func(*args, **kwargs)
    pr.disable()
    
    s = io.StringIO()
    ps = pstats.Stats(pr, stream=s).sort_stats('cumulative')
    ps.print_stats(20)  # top 20 slowest
    print(s.getvalue())
    return result

# Line-level profiling (pip install line_profiler)
# @profile  # decorator added at runtime by kernprof
def get_recommendations(user_id: int):
    user = db.get_user(user_id)       # line 1
    history = db.get_history(user_id)  # line 2
    scores = model.predict(history)    # line 3
    return sorted(scores, reverse=True)[:20]  # line 4
```

**常见瓶颈来源（按频率排序）：**
1. N+1 查询（最常见！）
2. 没有索引的 DB 查询
3. 同步 I/O 阻塞（应该用 async）
4. 重复计算（应该缓存）
5. 序列化/反序列化开销
6. Python GIL 限制 CPU bound 任务

---

## 修复 N+1：ORM 是隐形杀手 / Fix N+1

```python
# ❌ N+1 — 1次查user + N次查orders
users = User.objects.all()
for user in users:
    orders = user.orders.all()  # 每个user一次查询！

# ✅ 2次查询搞定
users = User.objects.prefetch_related('orders').all()
# SELECT * FROM users;
# SELECT * FROM orders WHERE user_id IN (1,2,3,...);

# ❌ 同样问题在 SQLAlchemy
users = session.query(User).all()
for u in users:
    _ = u.orders  # lazy load = N queries

# ✅ Eager load
from sqlalchemy.orm import joinedload
users = session.query(User).options(joinedload(User.orders)).all()
```

---

## 异步化：从 2.1s → 300ms / Async: 2.1s → 300ms

```python
import asyncio
import aiohttp
import aiomysql

# ❌ Sequential I/O (2.1s = 700ms + 800ms + 600ms)
def get_data_sync(user_id):
    user = db.get_user(user_id)      # 700ms
    prefs = db.get_prefs(user_id)    # 800ms
    feed = api.get_feed(user_id)     # 600ms
    return merge(user, prefs, feed)

# ✅ Concurrent I/O (max of 800ms)
async def get_data_async(user_id):
    user, prefs, feed = await asyncio.gather(
        db.async_get_user(user_id),
        db.async_get_prefs(user_id),
        api.async_get_feed(user_id),
    )
    return merge(user, prefs, feed)
```

**原则：** I/O bound → asyncio；CPU bound → multiprocessing；混合 → 两者结合。

---

## 缓存分层：从 300ms → 50ms / Cache Layers: 300ms → 50ms

```python
import functools
import redis
import pickle
from typing import Optional

redis_client = redis.Redis()

def cache(ttl: int = 300, key_prefix: str = ""):
    """Multi-layer cache decorator: local LRU → Redis → DB"""
    def decorator(func):
        # Layer 1: in-process LRU (microseconds)
        local_cache = functools.lru_cache(maxsize=1000)(func)
        
        async def wrapper(*args, **kwargs):
            cache_key = f"{key_prefix}:{func.__name__}:{args}:{kwargs}"
            
            # Layer 2: Redis (milliseconds)
            cached = redis_client.get(cache_key)
            if cached:
                return pickle.loads(cached)
            
            # Layer 3: source
            result = await func(*args, **kwargs)
            redis_client.setex(cache_key, ttl, pickle.dumps(result))
            return result
        
        return wrapper
    return decorator

@cache(ttl=60, key_prefix="recs")
async def get_recommendations(user_id: int):
    ...
```

**缓存失效三原则：**
1. TTL 到期（passive）
2. 写入时主动失效（active invalidation）
3. Cache-aside vs Write-through vs Write-behind

---

## 最终结果 / End State

```
原始：2100ms
→ 修复 N+1：800ms（-62%）
→ 异步并发：300ms（-63%）
→ Redis 缓存：50ms（-83%）
→ 本地 LRU：5ms（-90%，热路径）

总优化：2100ms → 5~50ms（99.8% faster）
```

---

## 📚 References
- https://docs.python.org/3/library/profile.html — cProfile 官方文档
- https://docs.sqlalchemy.org/en/20/orm/loading_relationships.html — SQLAlchemy eager loading
- https://realpython.com/async-io-python/ — asyncio complete guide
- https://martinfowler.com/bliki/TwoHardThings.html — 缓存失效和命名是编程最难的两件事

## 🧒 ELI5
性能优化就像减肥：先量体重（profiling），找出哪里最重（瓶颈），然后针对性处理——不是随便少吃（随机优化）。90%的慢都来自10%的代码。找到它，改掉它。

Performance tuning is like losing weight: measure first, find what's heaviest, fix that specifically. 90% of slowness comes from 10% of code. Find it. Fix it.
