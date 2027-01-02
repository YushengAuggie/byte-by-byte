# 🎨 Python Craft / Frontend — Day 179 (Expert Synthesis)

## Python 性能调优全景图 — Expert 阶段最终综合
## Python Performance Tuning Panorama — Expert Phase Final Synthesis

> **Expert Synthesis**: 50 curated Python Craft topics done. Today: a battle-tested mental model for diagnosing and fixing Python performance issues end-to-end.

---

## 🔍 场景 / Scenario

你接到一张 ticket：**"用户反馈 API 响应时间 p95 超过 3 秒，请排查。"**
你会怎么做？

You get a ticket: **"Users report p95 API response time exceeds 3 seconds. Investigate."**
Where do you start?

---

## 🌳 诊断决策树 / Diagnostic Decision Tree

```
p95 > 3s
 ├─ CPU 100%?
 │   ├─ 是 → cProfile / py-spy → 找热点函数
 │   └─ 否 → 大概率 IO bound
 │
 ├─ 大量 DB 查询?
 │   ├─ 是 → EXPLAIN ANALYZE → N+1? 缺索引?
 │   └─ 否 → 看外部 API 调用
 │
 ├─ 内存爆了?
 │   ├─ 是 → memory_profiler → 大对象? 循环引用?
 │   └─ 否 → 看 GC pause (gc.set_debug)
 │
 └─ 一切正常但就是慢?
     └─ 看 Python GIL → 换 asyncio / ProcessPool
```

---

## 🛠️ 工具箱 / Toolkit

### 1. CPU 热点 — cProfile + snakeviz

```python
import cProfile
import pstats

with cProfile.Profile() as pr:
    your_slow_function()

stats = pstats.Stats(pr)
stats.sort_stats('cumulative').print_stats(20)
# Install: pip install snakeviz
# Then: snakeviz output.prof  (opens browser flamegraph)
```

### 2. 生产采样 — py-spy (zero-overhead)

```bash
# No code change needed — attach to running process
pip install py-spy
py-spy top --pid <PID>
py-spy record -o profile.svg --pid <PID>
```

### 3. 内存泄漏 — tracemalloc

```python
import tracemalloc

tracemalloc.start()
# ... run your code ...
snapshot = tracemalloc.take_snapshot()
top_stats = snapshot.statistics('lineno')
for stat in top_stats[:5]:
    print(stat)
```

### 4. 异步 IO 瓶颈 — asyncio debug mode

```python
import asyncio
import logging

logging.basicConfig(level=logging.DEBUG)
asyncio.get_event_loop().set_debug(True)
# Logs any coroutine that takes > 100ms
```

---

## 📊 常见瓶颈 & 修复 / Common Bottlenecks & Fixes

| 症状 | 根因 | 修复方案 |
|------|------|---------|
| 每个请求 N 次 DB 查 | N+1 ORM | `select_related` / 批量 `IN` 查询 |
| 大列表频繁 `in` 操作 | O(n) 查找 | 换 `set` → O(1) |
| 重复计算同一结果 | 无缓存 | `@lru_cache` / Redis |
| 大文件一次性读入 | 内存爆 | generator + `yield` |
| 多线程但不快 | GIL | CPU密集→ProcessPool, IO密集→asyncio |
| 启动慢 | 顶层 import 副作用 | lazy import / 推迟初始化 |

---

## ⚡ 一行优化技巧 / One-liner Optimizations

```python
# ❌ Slow: string concatenation in loop
result = ""
for s in items:
    result += s  # O(n²) total

# ✅ Fast: join
result = "".join(items)  # O(n)

# ❌ Eager: list comprehension evaluates every check before any()
exists = any([check(x) for x in items])

# ✅ Lazy: any() stops at the first truthy result
# Equivalent truth value if check() has no relevant side effects or later errors.
exists = any(check(x) for x in items)

# ❌ Slow: dict lookup in hot loop
for x in million_items:
    if x in some_dict:  # dict is recreated? No, but function call overhead matters

# ✅ Fast: cache method lookup
get = some_dict.get  # bind once
for x in million_items:
    val = get(x)
```

---

## 🔄 过去 50 天的知识图谱 / The Knowledge Map

```
并发模型          设计模式          工程实践
─────────         ─────────         ─────────
threading         Strategy          cProfile / py-spy
multiprocessing   Observer          structlog
asyncio           Factory           pydantic-settings
concurrent.futures Builder           Feature flags
GIL deep dive     Repository        Retry with backoff
                  State Machine     Circuit breaker
                                    DB migrations
```

---

## 📚 References
- [Python Performance Tips — Real Python](https://realpython.com/python-performance-tips/)
- [High Performance Python — Micha Gorelick](https://www.oreilly.com/library/view/high-performance-python/9781492055013/)
- [py-spy GitHub](https://github.com/benfred/py-spy)

## 🧒 ELI5
Python 慢了，就像房间乱了——先看是哪里乱（CPU？内存？IO？），再针对性清理。别凭感觉优化，先量化，再下手。
