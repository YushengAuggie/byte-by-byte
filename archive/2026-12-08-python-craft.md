# 🎨 前端 / Frontend (Python Craft Synthesis) — Day 167
## Python 内存模型深度综合：从 GC 到 WeakRef 到内存泄漏排查

> 📊 Synthesis: 综合 Day 54 (GIL Deep Dive)、Day 73 (Garbage Collection)、Day 102 (Serialization) 核心内存主题

---

### 场景：你的 Python 服务内存在 24 小时后从 200MB 涨到 2GB

这是每个后端工程师都会遇到的噩梦。你看了 metrics，确认是 Python 进程本身的内存在涨，不是 Redis/DB。如何排查？先理解 Python 内存模型。

---

### Python 内存的三层结构

```
┌─────────────────────────────────────────┐
│          Your Python Objects            │  ← 你看到的对象
│  dict, list, str, custom class...       │
├─────────────────────────────────────────┤
│      Python Memory Manager (pymalloc)   │  ← Python 管理的内存池
│  Small objects (<512B): object pool     │
│  Large objects: direct malloc           │
├─────────────────────────────────────────┤
│          OS Memory (mmap/malloc)        │  ← 操作系统分配的页
└─────────────────────────────────────────┘
```

**关键洞察：Python 释放了对象，不代表内存还给了 OS！**

Python 的 `pymalloc` 维护自己的内存池。对象被 GC 后，内存留在池子里供下次分配，不立即归还 OS。这就是为什么你看到进程内存只涨不跌。

---

### GC 机制：引用计数 + 循环引用收集

```python
import gc
import weakref

# 1. 引用计数 (refcount) — 主要机制
a = [1, 2, 3]  # refcount = 1
b = a           # refcount = 2
del a           # refcount = 1
del b           # refcount = 0 → 立即释放

# 2. 循环引用 — refcount 无法处理
class Node:
    def __init__(self):
        self.ref = None

x = Node()
y = Node()
x.ref = y  # y.refcount = 2
y.ref = x  # x.refcount = 2
del x      # x.refcount = 1 (y 还持有引用)
del y      # y.refcount = 1 (x 还持有引用)
# 两者都不会被释放！直到 gc.collect() 运行

# 解决：weakref
x = Node()
y = Node()
x.ref = weakref.ref(y)  # 弱引用不增加 refcount
y.ref = weakref.ref(x)
del x  # refcount = 0 → 立即释放 ✅
```

---

### 实战：内存泄漏排查三件套

```python
# pip install tracemalloc memory-profiler objgraph

# 1. tracemalloc — 找到分配热点（Python 3.4+，内置）
import tracemalloc

tracemalloc.start()

# ... run your code ...

snapshot = tracemalloc.take_snapshot()
top_stats = snapshot.statistics('lineno')
for stat in top_stats[:10]:
    print(stat)
# Output:
# /app/services/cache.py:42: size=1.5 MiB, count=12000, average=128 B

# 2. objgraph — 找到增长最快的对象类型
import objgraph

objgraph.show_growth(limit=10)
# list                   +1234
# dict                   +890
# CacheEntry             +567  ← 这就是问题所在

# 3. gc — 手动检查循环引用
import gc
gc.collect()  # 强制一次 full GC
print(f"Unreachable objects: {len(gc.garbage)}")

# 找到 referrers（谁在持有对象）
leaking_obj = get_suspicious_object()
referrers = gc.get_referrers(leaking_obj)
for r in referrers:
    print(type(r), id(r))
```

---

### 三大常见内存泄漏模式

**1. 全局 cache 无上限**
```python
# ❌ 经典坑：全局字典无限增长
_cache = {}
def get_data(key):
    if key not in _cache:
        _cache[key] = expensive_fetch(key)
    return _cache[key]

# ✅ 正确：用 LRU + 上限
from functools import lru_cache

@lru_cache(maxsize=1000)
def get_data(key):
    return expensive_fetch(key)
```

**2. 闭包/lambda 意外捕获大对象**
```python
# ❌ large_df (500MB DataFrame) 被 callback 闭包捕获
large_df = load_huge_dataframe()
callback = lambda: process(large_df)
register_callback(callback)
del large_df  # refcount 仍 > 0，不会释放！

# ✅ 只传递需要的数据
small_id = large_df['id'].values
callback = lambda: process_by_id(small_id)
del large_df  # 现在可以释放了
```

**3. 线程局部存储 (threading.local) 忘记清理**
```python
# ❌ 每个请求创建了 local 存储，但 worker 线程复用时没清理
import threading
_local = threading.local()

def handle_request(user_data):
    _local.cache = {}  # 每次请求覆盖
    _local.cache['user'] = user_data  # 旧 user_data 还在引用链上！

# ✅ 显式清理
def handle_request(user_data):
    _local.cache = {}
    try:
        _local.cache['user'] = user_data
        # process...
    finally:
        del _local.cache  # 请求结束后清理
```

---

### 核心洞察总结

| 现象 | 原因 | 解法 |
|------|------|------|
| 内存只涨不跌 | pymalloc 池子不归还 OS | `gc.collect()` + `ctypes.cdll.LoadLibrary("libc.so.6").malloc_trim(0)` |
| del 后内存不释放 | 循环引用 | weakref + 显式 `gc.collect()` |
| 内存缓慢增长 | 全局 cache 无上限 | LRU Cache + size limit |
| Worker 内存随请求累积 | 闭包/threading.local 未清理 | Finally 块显式清理 |

---

### 📚 References
- https://docs.python.org/3/library/tracemalloc.html
- https://mg.pov.lt/objgraph/
- https://docs.python.org/3/library/weakref.html
- https://realpython.com/python-memory-management/

### 🧒 ELI5
Python 就像一个整理桌面的人。当你丢掉一个玩具，他先把玩具放进"可以重用的箱子"而不是直接扔掉垃圾桶。偶尔，他会检查那些互相抱着不放手的玩具（循环引用），才会真正清理掉。内存泄漏就是有玩具一直没人清理，越堆越多！
