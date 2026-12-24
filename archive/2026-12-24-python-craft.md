# 🎨 Frontend / Python Craft — Day 177 (Synthesis)
**Python 内存模型深度综合：从 GIL 到 GC 到生产优化**
*Expert synthesis across covered Python internals · ~2 min read*

---

## 场景 / Real Scenario

你在做一个高并发 Python 服务，profiler 显示内存占用持续增长，CPU 也没打满。你怀疑有内存泄漏，但不确定是 GC 问题、循环引用、还是线程问题。你怎么系统性诊断？

*Your Python service has creeping memory and CPU is idle. Memory leak? GC? Reference cycles? Thread issue? Here's the systematic diagnosis flow.*

---

## Python 内存模型全景 / Complete Memory Model

```
Python Object Lifecycle:
┌─────────────────────────────────────────────┐
│  Reference Counting (Primary GC)            │
│  ob_refcnt == 0 → immediate deallocation    │
├─────────────────────────────────────────────┤
│  Cyclic GC (Secondary — covers Day 73)      │
│  Detects & breaks reference cycles          │
│  3 generations: gen0 (new) → gen2 (old)     │
├─────────────────────────────────────────────┤
│  Memory Allocator                           │
│  Small objects (≤512B) → pymalloc arena     │
│  Large objects → malloc() directly          │
└─────────────────────────────────────────────┘
```

---

## 诊断流程 / Diagnosis Runbook

```python
import tracemalloc
import gc
import sys

# Step 1: 找出内存增长来自哪里
tracemalloc.start()
# ... run your code ...
snapshot = tracemalloc.take_snapshot()
top_stats = snapshot.statistics('lineno')
for stat in top_stats[:10]:
    print(stat)

# Step 2: 找循环引用
gc.collect()
print(f"Unreachable objects: {len(gc.garbage)}")

# Step 3: 找大对象
# 看哪些类型占了最多内存
import objgraph
objgraph.show_most_common_types(limit=10)

# Step 4: 检查引用链（谁持有这个对象？）
import weakref
refs = gc.get_referrers(suspicious_object)
```

---

## 常见内存泄漏模式 / Common Leak Patterns

**❌ Pattern 1: 全局字典无限增长**
```python
# BAD: cache grows forever
_cache = {}
def get_data(key):
    if key not in _cache:
        _cache[key] = expensive_fetch(key)
    return _cache[key]

# GOOD: use LRU cache with size limit
from functools import lru_cache
@lru_cache(maxsize=1000)
def get_data(key): ...
```

**❌ Pattern 2: 循环引用 + __del__**
```python
# BAD: Python <3.4 couldn't GC objects with __del__ in cycles
class Node:
    def __init__(self):
        self.children = []
        self.parent = None  # creates cycle
    def __del__(self):       # blocks GC in old Python!
        cleanup()

# GOOD: use weakref for back-references
import weakref
class Node:
    def __init__(self):
        self.children = []
        self._parent = None
    
    @property
    def parent(self):
        return self._parent() if self._parent else None
    
    @parent.setter
    def parent(self, node):
        self._parent = weakref.ref(node) if node else None
```

**❌ Pattern 3: 线程局部存储泄漏**
```python
# BAD: ThreadLocal with mutable objects in long-lived threads
import threading
_local = threading.local()

def process():
    if not hasattr(_local, 'conn'):
        _local.conn = create_db_connection()
    # conn never closed if thread pool reuses threads!

# GOOD: explicit cleanup via context manager
```

---

## GIL 对内存的影响 / GIL + Memory

```
线程安全 (covered Day 54):
- Reference counting is GIL-protected → no race conditions on refcnt
- Python dict/list operations are mostly atomic (but NOT guaranteed)
- GIL 释放点: I/O, numpy operations, ctypes calls

内存优化三板斧:
1. __slots__ → 消除 __dict__，每个对象省 ~200 bytes
2. array / numpy → 替代 list of floats (10x 内存节省)
3. generator → 惰性求值，处理大数据集
```

```python
# __slots__ example
class Point:
    __slots__ = ['x', 'y']  # no __dict__!
    def __init__(self, x, y):
        self.x = x
        self.y = y

# Memory: regular class ~232 bytes, __slots__ ~56 bytes per instance
```

---

## 生产优化检查清单 / Production Checklist

```
□ 使用 tracemalloc 建立内存基线
□ 长进程启用 gc.set_debug(gc.DEBUG_LEAK) 监控
□ 大型缓存用 LRU/TTL，不用裸 dict
□ 循环引用：用 weakref.ref 做 back-references
□ 线程池：确保 ThreadLocal 有 cleanup 路径
□ 定期 gc.collect() in long-running workers
```

---

## 📚 References
- https://docs.python.org/3/library/gc.html — Python GC module
- https://docs.python.org/3/library/tracemalloc.html — Memory tracing
- https://github.com/joerick/pyinstrument — Modern Python profiler

## 🧒 ELI5
Python 追踪每个对象被多少人"引用"。引用数到0，立刻删除——就像图书馆的书，没人借就放回去。但如果两本书互相"借"着对方，谁也不会放回去——这就是循环引用，需要专门的 GC 来处理。

*Python tracks how many people "hold" each object. Zero holders = delete immediately. But if two objects hold each other, neither gets deleted — that's a reference cycle, and Python's cyclic GC has to untangle it.*
