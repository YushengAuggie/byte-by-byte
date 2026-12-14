# 🐍 Python Craft — Day 169 Synthesis
**深入 Python 类型系统 — Protocol, TypeVar, ParamSpec 实战**
*Beyond Basic Typing: Structural Subtyping & Generic Constraints*

---

## 场景 / Scenario

你在写一个支持多种存储后端（Redis、DynamoDB、内存）的缓存库。你想让接口既灵活（任意后端）又类型安全（mypy 能检查出错误）。

You're writing a cache library supporting multiple backends (Redis, DynamoDB, in-memory). You want it flexible *and* type-safe.

---

## 三种武器 / Three Weapons

### 1. Protocol — 鸭子类型 + 类型安全

```python
from typing import Protocol, runtime_checkable

@runtime_checkable
class CacheBackend(Protocol):
    """任何实现这两个方法的对象都是 CacheBackend"""
    def get(self, key: str) -> str | None: ...
    def set(self, key: str, value: str, ttl: int = 0) -> None: ...

# ✅ 不需要继承！结构匹配即可
class RedisBackend:
    def get(self, key: str) -> str | None:
        return redis_client.get(key)
    
    def set(self, key: str, value: str, ttl: int = 0) -> None:
        redis_client.setex(key, ttl, value) if ttl else redis_client.set(key, value)

class MemoryBackend:
    _store: dict[str, str] = {}
    
    def get(self, key: str) -> str | None:
        return self._store.get(key)
    
    def set(self, key: str, value: str, ttl: int = 0) -> None:
        self._store[key] = value  # ignore TTL for simplicity

# mypy 会检查 RedisBackend 是否真的满足 CacheBackend
def make_cache(backend: CacheBackend) -> None:
    backend.set("hello", "world")

make_cache(RedisBackend())   # ✅ OK
make_cache(MemoryBackend())  # ✅ OK
make_cache("not a cache")   # ❌ mypy error!
```

**关键区别**：Protocol 是**结构化子类型 (Structural Subtyping)**，不需要显式继承 — 像 Go 的 interface。

---

### 2. TypeVar + Generic — 保持类型流动

```python
from typing import TypeVar, Generic

T = TypeVar('T')  # 任意类型
K = TypeVar('K', str, int)  # 限定为 str 或 int

class TypedCache(Generic[T]):
    """类型化缓存 — 值类型由调用者决定"""
    
    def __init__(self, backend: CacheBackend) -> None:
        self._backend = backend
    
    def get(self, key: str) -> T | None:
        raw = self._backend.get(key)
        # real impl would deserialize
        return raw  # type: ignore
    
    def set(self, key: str, value: T) -> None:
        self._backend.set(key, str(value))

# 使用
user_cache: TypedCache[dict] = TypedCache(MemoryBackend())
# mypy 知道 user_cache.get() 返回 dict | None
```

---

### 3. ParamSpec — 装饰器不丢类型信息

```python
from typing import ParamSpec, Callable, TypeVar

P = ParamSpec('P')
R = TypeVar('R')

def with_cache(func: Callable[P, R]) -> Callable[P, R]:
    """缓存装饰器 — 保留原函数签名"""
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        # cache key from args
        return func(*args, **kwargs)
    return wrapper

@with_cache
def get_user(user_id: int, include_deleted: bool = False) -> dict:
    return {"id": user_id}

# ✅ mypy 知道 get_user(user_id=1) 返回 dict
# ❌ get_user("wrong_type") → mypy error
```

**ParamSpec 解决了什么？** 老写法用 `*args, **kwargs: Any` 会丢失参数类型，ParamSpec 完整保留签名。

---

## 实战决策树 / When to Use What

```
需要类型约束？
├─ 多个不相关的类要满足同一接口？ → Protocol
├─ 返回类型跟输入类型相同/相关？ → TypeVar + Generic  
└─ 写装饰器/高阶函数？ → ParamSpec (Python 3.10+)
```

---

## 常见陷阱

❌ `TypeVar` 用 `bound` 时混淆：`T = TypeVar('T', bound=int)` 表示 T 是 int 的子类，不是 T 只能是 int
✅ 区分：`TypeVar('T', int, str)` = 只能是 int 或 str；`TypeVar('T', bound=int)` = int 或其子类

---

## 📚 References
- https://peps.python.org/pep-0544/ (Protocol)
- https://peps.python.org/pep-0612/ (ParamSpec)
- https://mypy.readthedocs.io/en/stable/protocols.html

## 🧒 ELI5
TypeVar 像是变量但用于类型："这个函数接受某种类型，返回同种类型"。Protocol 像合同："只要你有这些方法就行，不管你是谁"。ParamSpec 是复印机："把这个函数的参数类型原封不动复制过来"。

TypeVar is a variable for types. Protocol is a contract: "if you have these methods, you qualify." ParamSpec is a photocopier for function signatures.
