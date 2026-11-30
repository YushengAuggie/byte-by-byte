# 🐍 Python Craft — Expert Synthesis

> Day 161 | Synthesis: Python 内存模型深度 — 对象、引用与 `__slots__`

---

## 你以为你懂 Python 对象，但你真的懂吗？

```python
import sys

x = 42
y = 42
print(x is y)      # True — why?

a = 1000
b = 1000
print(a is b)      # False — why?!

# CPython intern small integers [-5, 256]
# 42 is cached → same object
# 1000 is NOT cached → different objects every time
print(sys.getrefcount(x))  # count + 1 (for the getrefcount arg itself)
```

---

## Python 对象的内存布局

每个 Python 对象在内存中都有一个 `PyObject` 头：

```
PyObject (基础对象):
  ┌─────────────────┐
  │ ob_refcnt (8B)  │  — 引用计数
  │ ob_type   (8B)  │  — 指向 type 对象的指针
  └─────────────────┘
  ... 实际数据 ...

一个空 dict:   240 bytes
一个空 list:   56 bytes
一个 int(0):   28 bytes
一个 str("a"): 50 bytes
```

---

## `__slots__` — 生产级内存优化

```python
import sys
from dataclasses import dataclass

# Without __slots__ — each instance has a __dict__
class PointDict:
    def __init__(self, x, y):
        self.x = x
        self.y = y

# With __slots__ — no __dict__, fixed attribute layout
class PointSlots:
    __slots__ = ('x', 'y')

    def __init__(self, x, y):
        self.x = x
        self.y = y

p1 = PointDict(1.0, 2.0)
p2 = PointSlots(1.0, 2.0)

print(sys.getsizeof(p1))           # ~48 bytes (+ __dict__ ~232 bytes)
print(sys.getsizeof(p2))           # ~56 bytes total — no __dict__

# 百万实例场景:
# PointDict:  ~280MB
# PointSlots: ~56MB  — 5x memory reduction

# Real benchmark:
import tracemalloc
tracemalloc.start()
items = [PointSlots(i, i) for i in range(1_000_000)]
_, peak = tracemalloc.get_traced_memory()
print(f"Peak: {peak / 1024 / 1024:.1f} MB")  # ~56 MB
tracemalloc.stop()
```

---

## 循环引用与垃圾回收

```python
import gc

class Node:
    def __init__(self, val):
        self.val = val
        self.next = None

# 循环引用 — refcount 永不归 0
a = Node(1)
b = Node(2)
a.next = b
b.next = a   # cycle!

del a, b     # refcount drops to 1 (not 0) — NOT freed by refcounting
gc.collect() # generational GC detects and collects the cycle

# 生产建议: 用 weakref 打破循环
import weakref

class Node:
    __slots__ = ('val', 'next')
    def __init__(self, val):
        self.val = val
        self.next = None   # use weakref.ref() for back-pointers
```

---

## 🧠 高频面试场景

**Q: 为什么 `[] == []` 是 True，但 `[] is []` 是 False？**
- `==` 调用 `__eq__`，比较内容（结构相等）
- `is` 比较对象 id（内存地址），两个空列表是不同对象

**Q: `copy.copy` vs `copy.deepcopy` 的区别？**
```python
import copy
a = [[1, 2], [3, 4]]
b = copy.copy(a)      # shallow: b[0] is a[0] → True
c = copy.deepcopy(a)  # deep:    c[0] is a[0] → False
```

**Q: 什么时候用 `__slots__`？**
- 大量实例（>10万）的数据容器
- 实时系统需要低 GC 压力
- **不适用**：需要动态添加属性、需要 `__dict__` 的 mixin 场景

---

📚 **References**
- [Python Memory Management — Real Python](https://realpython.com/python-memory-management/)
- [CPython Source: Objects/object.c](https://github.com/python/cpython/blob/main/Objects/object.c)
- [Python `__slots__` — Python Docs](https://docs.python.org/3/reference/datamodel.html#slots)

🧒 **ELI5**: Python 里每个变量都是贴着名字标签的盒子。`__slots__` 就像预定了固定格子的抽屉，省空间；普通对象则是随时可以加格子的百宝箱，灵活但费空间。
