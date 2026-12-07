# 🐍 Python Craft — Day 166 (Expert Synthesis)
## 并发模型大综合：threading → multiprocessing → asyncio → 下一步

> **综合回顾 / Expert Synthesis** — connecting Days 46-49 (threading/multiprocessing/asyncio) with production patterns

---

你已经学完了 Python 的三大并发模型。今天我们把它们放在一起看，然后深入一个在实际系统中经常被忽略的问题：**取消与超时**。

You've covered all three Python concurrency models. Today we synthesize them, then go deep on a production-critical topic: **cancellation and timeout handling**.

---

### 选择框架 / When to Use What (Revisited)

```
任务类型?
├── CPU 密集 (数学计算、图像处理)
│   └── → multiprocessing (绕过 GIL)
├── IO 密集 + 大量连接 (HTTP, DB, WebSocket)
│   └── → asyncio (协程，单线程高并发)
└── IO 密集 + 少量连接 / 阻塞库调用
    └── → threading (简单，适合阻塞式 SDK)
```

---

### 深入：取消与超时 / Cancellation & Timeout Patterns

这是三大模型都没有完美解决的问题。

#### asyncio — 最优雅

```python
import asyncio

async def fetch_data(url: str) -> dict:
    async with aiohttp.ClientSession() as session:
        async with session.get(url) as resp:
            return await resp.json()

async def main():
    try:
        # asyncio.timeout is Python 3.11+ — cleaner than wait_for
        async with asyncio.timeout(5.0):
            result = await fetch_data("https://api.example.com/data")
    except TimeoutError:
        print("Request timed out — handle gracefully")
    
    # Cancel a specific task
    task = asyncio.create_task(fetch_data("https://slow.example.com"))
    await asyncio.sleep(2)
    task.cancel()  # sends CancelledError into the coroutine
    
    try:
        await task
    except asyncio.CancelledError:
        print("Task cancelled cleanly")
        # Always re-raise in library code, catch only in app code
```

#### threading — 需要协作取消 / Requires Cooperative Cancellation

```python
import threading
import time

class CancellableWorker:
    def __init__(self):
        self._stop_event = threading.Event()
    
    def run(self, work_items):
        for item in work_items:
            if self._stop_event.is_set():
                print("Worker cancelled — stopping cleanly")
                return
            self._do_work(item)
    
    def cancel(self):
        self._stop_event.set()  # signal, not force-kill
    
    def _do_work(self, item):
        time.sleep(0.1)  # simulate work
        print(f"Processed: {item}")

# Usage
worker = CancellableWorker()
thread = threading.Thread(target=worker.run, args=(range(100),))
thread.start()
time.sleep(0.5)
worker.cancel()
thread.join()
```

**关键坑 / Key trap:** `thread.daemon = True` 会在主进程退出时强杀线程，不会执行清理代码。生产中用 `_stop_event` 协作退出。

#### multiprocessing — 可以 terminate() 但要小心

```python
from multiprocessing import Process
import time

def cpu_work():
    while True:  # infinite CPU work
        sum(range(10**7))

p = Process(target=cpu_work)
p.start()
time.sleep(2)

# Hard kill — no cleanup, may corrupt shared state
p.terminate()  # sends SIGTERM
p.join(timeout=1)

if p.is_alive():
    p.kill()  # sends SIGKILL — last resort
```

---

### 生产模式：超时 + 重试 + 取消的组合 / Production Pattern

```python
import asyncio
from typing import TypeVar, Callable, Awaitable

T = TypeVar("T")

async def with_timeout_retry(
    coro_factory: Callable[[], Awaitable[T]],
    timeout: float,
    max_retries: int = 3,
    backoff_base: float = 1.5,
) -> T:
    """
    Retry an async operation with timeout and exponential backoff.
    Cancellation-safe: propagates CancelledError correctly.
    """
    last_exc = None
    for attempt in range(max_retries):
        try:
            async with asyncio.timeout(timeout):
                return await coro_factory()
        except TimeoutError as e:
            last_exc = e
            wait = backoff_base ** attempt
            print(f"Attempt {attempt+1} timed out, retrying in {wait:.1f}s")
            await asyncio.sleep(wait)
        except asyncio.CancelledError:
            raise  # never swallow CancelledError
    raise last_exc
```

---

### 核心洞察 / Key Insight

| 问题 | asyncio | threading | multiprocessing |
|------|---------|-----------|-----------------|
| 取消 | `task.cancel()` → CancelledError | 协作 event | `terminate()` / `kill()` |
| 超时 | `asyncio.timeout()` | `thread.join(timeout)` | `process.join(timeout)` |
| 清理 | `try/finally` in coroutine | `_stop_event` check | `atexit` / signal handler |

**最重要的规则:** 永远不要在库代码中静默吞掉 `CancelledError`。如果你 catch 了它，必须重新 `raise`。

---

📚 **References:**
- [Python asyncio — cancellation docs](https://docs.python.org/3/library/asyncio-task.html#task-cancellation)
- [threading.Event docs](https://docs.python.org/3/library/threading.html#event-objects)
- [Python 3.11 asyncio.timeout](https://docs.python.org/3/library/asyncio-timeouts.html)

🧒 **ELI5:** 三种并发模型就像三种员工：asyncio 是一个超高效的员工同时处理1000个任务（但只有一双手）；threading 是10个员工但共用一台打字机（GIL）；multiprocessing 是10个独立办公室，不共用任何东西，沟通靠快递。
