# 🐍 Python Craft — Day 171 (Synthesis)
**深入 asyncio 内部：事件循环、任务调度与取消机制**

---

## 场景 / The Scenario

你在写一个高并发的爬虫服务，同时发出100个 HTTP 请求，并希望设置超时，某个请求失败不影响其他请求，还能优雅地 shutdown。

这道题综合了我们之前学过的：`asyncio basics`、`gather/Semaphore/Queue`，今天深入一层——**理解为什么 asyncio 能这样工作**。

---

## 事件循环的本质 / What the Event Loop Really Does

```
┌─────────────────────────────────────────────────┐
│               Event Loop (单线程)                │
│                                                  │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐   │
│  │ Task 1   │    │ Task 2   │    │ Task 3   │   │
│  │ await IO │    │ await IO │    │ running  │   │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘   │
│       │               │               │          │
│  等IO完成          等IO完成        正在执行        │
│  (挂起)            (挂起)         (占用CPU)       │
│                                                  │
│  → IO完成后，回调唤醒 Task，重新进入就绪队列       │
└─────────────────────────────────────────────────┘
```

**核心洞察**：asyncio 不是并行，是**协作式多任务**。  
CPU 密集型任务会阻塞事件循环；只有 IO 等待时才能切换。

---

## 综合实战：超时 + 并发控制 + 优雅关闭

```python
import asyncio
import aiohttp
from typing import List

async def fetch_url(session: aiohttp.ClientSession, url: str, timeout: float = 5.0) -> dict:
    """Fetch a URL with timeout; returns result or error dict."""
    try:
        # asyncio.wait_for wraps any coroutine with a timeout
        async with asyncio.timeout(timeout):  # Python 3.11+
            async with session.get(url) as resp:
                return {"url": url, "status": resp.status, "ok": True}
    except asyncio.TimeoutError:
        return {"url": url, "error": "timeout", "ok": False}
    except Exception as e:
        return {"url": url, "error": str(e), "ok": False}

async def crawl(urls: List[str], concurrency: int = 10) -> List[dict]:
    """
    Crawl URLs with bounded concurrency.
    Semaphore = concurrency gate: at most `concurrency` tasks run simultaneously.
    """
    semaphore = asyncio.Semaphore(concurrency)
    
    async def bounded_fetch(session, url):
        async with semaphore:   # acquire → run → release
            return await fetch_url(session, url)
    
    async with aiohttp.ClientSession() as session:
        # asyncio.gather runs all tasks; return_exceptions=True
        # means one failure doesn't cancel others
        tasks = [bounded_fetch(session, url) for url in urls]
        results = await asyncio.gather(*tasks, return_exceptions=True)
    
    return [r for r in results if isinstance(r, dict)]

# --- Graceful Shutdown Pattern ---
async def main():
    urls = [f"https://example.com/page/{i}" for i in range(50)]
    
    # Create a task (not just a coroutine) for cancellation support
    crawl_task = asyncio.create_task(crawl(urls))
    
    try:
        results = await crawl_task
        success = sum(1 for r in results if r.get("ok"))
        print(f"Done: {success}/{len(results)} succeeded")
    except asyncio.CancelledError:
        # Happens when SIGINT/SIGTERM triggers cancellation
        print("Crawl cancelled — cleaning up...")
        raise  # re-raise so the loop knows to stop

if __name__ == "__main__":
    asyncio.run(main())
```

---

## 任务取消的正确姿势 / Task Cancellation

```python
# Wrong: just cancel without handling
task.cancel()

# Right: cancel + await + handle CancelledError
task.cancel()
try:
    await task
except asyncio.CancelledError:
    pass  # task cleaned up

# Shield a coroutine from cancellation (e.g., DB write that must complete)
result = await asyncio.shield(critical_db_write())
# If outer task is cancelled, shield keeps inner running
```

---

## 易混淆点对比 / Common Confusions

| | `asyncio.gather` | `asyncio.wait` |
|---|---|---|
| 输入 | coroutines 或 tasks | 必须是 tasks |
| 取消行为 | 一个异常可取消全部（默认） | 细粒度控制 |
| 返回 | 结果列表（顺序一致） | (done_set, pending_set) |
| 用法 | 大多数场景首选 | 需要 timeout/FIRST_COMPLETED |

```python
# wait 的典型用法：先完成的先处理
done, pending = await asyncio.wait(
    tasks, 
    timeout=10, 
    return_when=asyncio.FIRST_COMPLETED
)
```

---

## 性能陷阱 ⚠️

```python
# ❌ 在事件循环中执行 CPU 密集型操作 → 阻塞整个循环
async def bad():
    result = [x**2 for x in range(10_000_000)]  # blocks loop!

# ✅ 把 CPU 密集型任务放到线程池/进程池
import asyncio
loop = asyncio.get_event_loop()
result = await loop.run_in_executor(None, cpu_heavy_function, arg)
```

---

## 📚 深入阅读

- [asyncio 官方文档](https://docs.python.org/3/library/asyncio.html) — 权威参考
- [Inside the asyncio event loop](https://www.roguelynn.com/words/asyncio-we-did-it-wrong/) — 经典深度文章
- [aiohttp 文档](https://docs.aiohttp.org/) — 生产级异步 HTTP

## 🧒 ELI5

事件循环就像一个超级高效的收银台：只有一个收银员，但他非常聪明。当顾客（任务）需要等待（IO）时，他立刻去服务下一个顾客，等那个任务"好了"再回来处理。这样100个顾客不需要100个收银员，一个就够了。
