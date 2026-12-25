# 🐍 Python Craft — Day 178 (Synthesis)
## 深入 Python 类型系统：从 typing 到 Runtime 验证的完整链路

我们覆盖了 50 个 Python Craft 主题——从 GIL 到 asyncio，从 metaclass 到 pydantic。
今天综合：**static type hints + runtime validation 是怎么协同工作的？**

---

### 问题背景 / The Problem

Python 是动态语言，类型提示在运行时默认被忽略：

```python
def add(a: int, b: int) -> int:
    return a + b

add("hello", "world")  # No error at runtime! Returns "helloworld"
```

那么 Python 类型系统到底有什么用？**三层防线**：

---

### 三层类型防线 / Three Layers

```
Layer 1: Static Analysis  →  mypy / pyright (CI)
Layer 2: Runtime Guard    →  pydantic / beartype
Layer 3: Protocol Duck    →  Structural subtyping (typing.Protocol)
```

---

### Layer 1：静态分析 / Static Analysis

```python
# mypy catches this at CI time, not runtime
from typing import overload

@overload
def process(x: int) -> str: ...
@overload  
def process(x: str) -> int: ...
def process(x):
    if isinstance(x, int):
        return str(x)
    return len(x)

result: int = process(42)  # mypy error: Expected int, got str
```

**核心工具**：
- `mypy --strict` — 严格模式，连 `Any` 都会报错
- `pyright` — Microsoft 出品，VSCode Pylance 底层，速度更快
- `ruff` — Rust 写的 linter，含类型相关规则

---

### Layer 2：运行时校验 / Runtime Validation

```python
from pydantic import BaseModel, field_validator
from typing import Annotated
from pydantic import Field

class UserInput(BaseModel):
    name: str
    age: Annotated[int, Field(ge=0, le=150)]  # validated at runtime
    email: str

    @field_validator('email')
    @classmethod
    def validate_email(cls, v: str) -> str:
        if '@' not in v:
            raise ValueError('Invalid email')
        return v.lower()

# This raises ValidationError, not just a type hint warning
try:
    user = UserInput(name="Alice", age=-5, email="notanemail")
except Exception as e:
    print(e)  # age: Input should be greater than or equal to 0
```

**beartype** 是另一个选择——用装饰器对函数参数做运行时检查：
```python
from beartype import beartype

@beartype
def greet(name: str) -> str:
    return f"Hello, {name}"

greet(42)  # BeartypeCallHintParamViolation at runtime
```

---

### Layer 3：Protocol — 结构性子类型 / Structural Subtyping

```python
from typing import Protocol, runtime_checkable

@runtime_checkable
class Drawable(Protocol):
    def draw(self) -> None: ...
    def resize(self, factor: float) -> None: ...

class Circle:
    def draw(self) -> None: print("○")
    def resize(self, factor: float) -> None: ...

class Square:
    def draw(self) -> None: print("□")
    def resize(self, factor: float) -> None: ...

def render(shape: Drawable) -> None:
    shape.draw()

# No explicit inheritance needed — structural match
render(Circle())  # Works!
render(Square())  # Works!

# Runtime check
print(isinstance(Circle(), Drawable))  # True
```

**vs ABC（抽象基类）**：Protocol 是"鸭子类型"的类型化版本——只看方法签名，不看继承。适合跨库解耦。

---

### 实战决策 / Decision Framework

| 场景 | 用什么 |
|------|--------|
| API 入参校验 | pydantic BaseModel |
| 函数签名约束 | mypy + type hints |
| 跨库接口定义 | typing.Protocol |
| 运行时函数参数检查 | beartype |
| 配置文件加载 | pydantic-settings |

---

### 别踩这个坑 / Common Mistakes

❌ 只写类型提示，以为运行时会自动校验
→ 类型提示默认是注释，Python 不检查。必须加 pydantic 或 beartype。

❌ pydantic v1 和 v2 混用
→ pydantic v2 重写了 API（`@validator` → `@field_validator`），语法不兼容。

❌ Protocol 忘加 `@runtime_checkable` 就用 `isinstance`
→ 会抛 `TypeError: Protocols with non-method members don't support issubclass()`

---

### 📚 References
- https://mypy.readthedocs.io/en/stable/
- https://docs.pydantic.dev/latest/
- https://beartype.readthedocs.io/
- https://peps.python.org/pep-0544/ — PEP 544 Protocols

### 🧒 ELI5
Python 类型提示就像你写在笔记本上的"这里放苹果"——但没人强制你真的放苹果。
mypy 是你的检查老师，考试前检查你的笔记。
pydantic 是门卫，真人进门时检查证件。
两个都要，才能保证既在写代码时发现问题，也在运行时防住坏数据。
