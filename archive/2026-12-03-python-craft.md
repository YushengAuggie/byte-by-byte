# Python Craft 综合 / Python Craft Synthesis — Day 164
**主题：Python 性能调优全景 — 从 GIL 到 C 扩展**

---

🐍 **Python Craft 综合 / Expert Synthesis**

> 我们已经覆盖了50个 Python Craft 主题。今天综合整理：**写出高性能 Python 的完整工具链**。

---

## 场景 / Scenario

你的 Python 服务在压测时 P99 延迟飙升。你需要系统地找到瓶颈并解决，而不是靠猜测。

---

## 性能问题定位金字塔 / Profiling Pyramid

```
           ┌────────────────┐
           │  Application   │  ← 算法复杂度、N+1 查询
           ├────────────────┤
           │  Python Level  │  ← GIL、对象创建、内存
           ├────────────────┤
           │  I/O Bound     │  ← 网络、磁盘、DB 查询
           └────────────────┘
  先确认瓶颈在哪一层，再选工具！
```

---

## 工具链全景 / The Full Toolkit

### 1. 找热点函数 — cProfile + snakeviz
```python
# 我们在 Day 97 覆盖过
import cProfile
cProfile.run('your_function()', '/tmp/profile.prof')
# snakeviz /tmp/profile.prof  # visual flame graph
```

### 2. 找内存泄漏 — tracemalloc
```python
import tracemalloc

tracemalloc.start()
# ... run your code ...
snapshot = tracemalloc.take_snapshot()
top_stats = snapshot.statistics('lineno')
for stat in top_stats[:5]:
    print(stat)
# Output: mymodule.py:42: 1.5 MiB (10 objects)
```

### 3. GIL 瓶颈 — 我们在 Day 54 深入过
```python
# CPU-bound: GIL 是瓶颈 → multiprocessing
# I/O-bound: GIL 自动释放 → asyncio or threading

import asyncio
# asyncio (Day 48-49): I/O 并发的黄金标准
# 我们学过 gather, Semaphore, Queue

from concurrent.futures import ProcessPoolExecutor  # Day 52
# CPU-bound 任务专用
```

### 4. 对象创建优化 — slots + dataclasses

```python
# ❌ 普通 class: 每个实例有 __dict__，大量内存
class Point:
    def __init__(self, x, y):
        self.x, self.y = x, y

# ✅ __slots__: 固定属性，节省 ~40% 内存
class Point:
    __slots__ = ('x', 'y')
    def __init__(self, x, y):
        self.x, self.y = x, y

# ✅ dataclass + slots (Python 3.10+)
from dataclasses import dataclass

@dataclass(slots=True)
class Point:
    x: float
    y: float

# 百万对象时差距显著：
# 普通: ~56 bytes/obj → slots: ~32 bytes/obj
```

### 5. 生成器 vs 列表 — 我们在 Day 98 覆盖过

```python
# ❌ 一次性加载全部到内存
def process_large_file(path):
    return [line.strip() for line in open(path)]  # 全部进内存

# ✅ 生成器：流式处理
def process_large_file(path):
    for line in open(path):  # 每次只读一行
        yield line.strip()

# itertools 组合器：Day 98
import itertools
# chain, islice, groupby, takewhile — 零内存开销
```

### 6. NumPy / 向量化 — C 速度的 Python

```python
import numpy as np

# ❌ Python loop: O(n) Python ops
result = [x**2 for x in range(1_000_000)]  # ~200ms

# ✅ NumPy vectorization: C underneath
arr = np.arange(1_000_000)
result = arr ** 2  # ~1ms — 200x faster!

# 关键规则：能向量化的绝不用 for loop
```

### 7. 缓存策略综合 — 我们在 Day 101 覆盖过

```python
from functools import lru_cache

# lru_cache: 进程内缓存，重启消失
@lru_cache(maxsize=1000)
def expensive_computation(n):
    ...

# Redis (Day 101): 跨进程、跨机器、可设 TTL
# 缓存失效三大策略:
# - TTL (time-based): 简单，可能短暂不一致
# - Write-through: 写 DB 同时写缓存
# - Cache-aside: 读时 miss 才写缓存 (最常用)
```

---

## 综合决策树 / Decision Tree

```
性能问题？
  │
  ├─ 算法层：复杂度是否最优？
  │          → 先优化算法，再优化常数
  │
  ├─ I/O 层：是否 I/O-bound？
  │          → asyncio + connection pooling (Day 78)
  │
  ├─ CPU 层：是否 CPU-bound？
  │          → multiprocessing or NumPy vectorize
  │          → 极端情况：Cython/ctypes
  │
  └─ 内存层：是否内存过高？
             → generators + __slots__ + tracemalloc
```

---

## 一条核心原则 / The One Rule

> **"先 measure，后 optimize。"**
> 过早优化是万恶之源 (Knuth)。
> Python 的慢通常在你意想不到的地方。

**📚 References:**
- https://docs.python.org/3/library/tracemalloc.html
- https://numpy.org/doc/stable/user/whatisnumpy.html
- https://wiki.python.org/moin/PythonSpeed/PerformanceTips

**🧒 ELI5:** 厨房很乱，不知从哪下手。聪明的做法：先看哪个环节最慢（量化），再专门改进那一步。不要因为觉得某处"可能慢"就盲目重写。
