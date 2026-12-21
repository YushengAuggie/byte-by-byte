# Python 内存模型深度解析 — 对象、引用、GC 全景
> Day 174 · Python Craft Synthesis · 2026-12-21

---

## 🐍 Python Craft — 内存模型全景：对象生命周期的完整故事 (2 min)

我们已经独立学过：引用计数（Day 54）、GIL（Day 54）、生成器（Day 98）、描述符（Day 68）、metaclass（Day 69）、weakref。今天把它们拼成一张完整的**对象生命周期地图**。

We've covered reference counting, GIL, generators, descriptors, metaclasses separately. Today: the complete picture of how a Python object is born, lives, and dies.

---

### Python 对象的一生 / Object Lifecycle

```
创建 → 引用计数 → 循环检测 → 析构 → 内存释放

Birth:  x = MyClass()   → ob_refcnt = 1
Ref up: y = x           → ob_refcnt = 2
Ref up: fn(x)           → ob_refcnt = 3 (during call)
Ref dn: fn returns      → ob_refcnt = 2
Ref dn: del y           → ob_refcnt = 1
Ref dn: del x           → ob_refcnt = 0 → __del__ → tp_dealloc
```

---

### 三层内存管理 / Three-Layer Memory Management

```python
import sys, ctypes

class Demo:
    def __del__(self):
        print("I'm dying")

a = Demo()
b = a
c = a

print(sys.getrefcount(a))  # 4 (a, b, c, + getrefcount arg)

del b
print(sys.getrefcount(a))  # 3

del c
print(sys.getrefcount(a))  # 2

del a   # refcount → 0 → "I'm dying" (immediate!)
```

**Layer 1: 引用计数 (CPython)**
- 最快路径：refcount → 0 立即释放
- 缺陷：循环引用永远不会归零

```python
# 循环引用 — 引用计数的死角
a = {}
b = {}
a['b'] = b   # a→b
b['a'] = a   # b→a — cycle!
del a, b  # refcount still 1 each — leaked without GC!
```

**Layer 2: 分代垃圾回收**
```python
import gc

# 3 generations: gen0 (new), gen1, gen2 (old)
print(gc.get_threshold())   # (700, 10, 10)
# gen0 collected every 700 allocations
# gen1 collected every 10 gen0 collections
# gen2 collected every 10 gen1 collections

# Find cycles manually:
a = []
a.append(a)   # self-referential!
del a
print(gc.collect())  # forces collection, returns freed objects count
```

**Layer 3: 内存池 (pymalloc)**
- CPython 对 ≤512 bytes 的对象用内存池，避免 malloc/free 频繁系统调用
- Arena (256KB) → Pool (4KB) → Block (8-512 bytes)

---

### 高级模式：weakref + __slots__ + 对象池

```python
import weakref

# weakref: 引用但不增加 refcount
class Cache:
    def __init__(self):
        self._store = {}  # strong refs — objects never freed!
    
class BetterCache:
    def __init__(self):
        self._store = weakref.WeakValueDictionary()  # auto-cleanup!

# __slots__: 跳过 __dict__，省内存
class Point:
    __slots__ = ('x', 'y')  # no __dict__ → 40% less memory per instance
    def __init__(self, x, y):
        self.x, self.y = x, y

import sys
class PointDict:
    def __init__(self, x, y): self.x, self.y = x, y

p1 = Point(1, 2)
p2 = PointDict(1, 2)
print(sys.getsizeof(p1))  # ~56 bytes
print(sys.getsizeof(p2))  # ~48 + dict overhead (~232 bytes total)
```

---

### 内存泄漏排查工具链

```python
# 1. tracemalloc — 找哪里分配了最多内存
import tracemalloc
tracemalloc.start()
# ... your code ...
snapshot = tracemalloc.take_snapshot()
top_stats = snapshot.statistics('lineno')
for stat in top_stats[:3]:
    print(stat)

# 2. objgraph — 找循环引用
# pip install objgraph
import objgraph
objgraph.show_most_common_types(limit=10)
objgraph.show_backrefs(some_obj, max_depth=3)

# 3. gc.get_referrers — 谁在引用这个对象？
import gc
x = [1, 2, 3]
referrers = gc.get_referrers(x)
```

---

### 关键数字 / Key Numbers

| 操作 | 成本 |
|------|------|
| 引用计数 +/- | ~10 ns |
| GC gen0 collection | ~1 ms (700 objects) |
| GC gen2 collection (full) | ~10-100 ms |
| weakref lookup | ~50 ns |
| `__slots__` vs `__dict__` | 40-60% less memory |

---

### 📚 References

- https://devguide.python.org/internals/garbage-collector/
- https://docs.python.org/3/library/gc.html
- https://docs.python.org/3/library/tracemalloc.html
- https://rushter.com/blog/python-memory-managment/

---

### 🧒 ELI5

Python 对象就像图书馆的书。
- **引用计数** = 多少人在借这本书。没人借了，立刻归还书架。
- **循环引用** = A借了B，B借了A，互相都说"你先还"，永远归不了。
- **垃圾回收** = 图书馆每隔一段时间检查：有没有书被"循环锁住"了？有的话强制收回来。
- **weakref** = "我想知道这本书在哪里，但不算借阅次数"。
