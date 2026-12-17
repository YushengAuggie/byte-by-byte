# Python Craft — 异步 IO 与线程的深度对比 (综合)
## Async IO vs Threading — Deep Internals Synthesis

🐍 **Python Craft — Day 172 综合**

---

前 50 个 Python Craft 话题覆盖了从 GIL、asyncio 到设计模式、测试的方方面面。今天做一个高频面试话题的**终极综合**：asyncio vs threading vs multiprocessing — 什么时候用什么，为什么？

We've covered 50 Python Craft topics from GIL to asyncio to design patterns. Today: the ultimate synthesis of Python concurrency — when to use what, and why.

---

### 核心模型回顾 / Core Models

```
Python 并发三剑客
│
├─ threading        — OS 线程 (受 GIL 限制)
│  适合: I/O 密集 (数据库, 文件)
│  不适合: CPU 密集计算
│
├─ multiprocessing  — 独立进程 (绕过 GIL)
│  适合: CPU 密集 (图像处理, 数值计算)
│  不适合: 大量数据共享 (序列化成本高)
│
└─ asyncio          — 协程 (单线程事件循环)
   适合: 高并发 I/O (10K+ 连接, HTTP, DB)
   不适合: CPU 密集, 阻塞调用
```

---

### 🧪 可运行对比代码 / Runnable Comparison

```python
import asyncio
import threading
import time
import httpx  # pip install httpx

URLS = ["https://httpbin.org/delay/1"] * 5

# ── Option 1: Sequential (baseline) ──────────────────
def fetch_sequential():
    start = time.time()
    for url in URLS:
        # simulate blocking I/O
        time.sleep(1)
    print(f"Sequential: {time.time()-start:.1f}s")  # ~5s

# ── Option 2: Threading ───────────────────────────────
def fetch_threaded():
    start = time.time()
    threads = [threading.Thread(target=lambda: time.sleep(1))
               for _ in URLS]
    for t in threads: t.start()
    for t in threads: t.join()
    print(f"Threading: {time.time()-start:.1f}s")  # ~1s

# ── Option 3: Asyncio ─────────────────────────────────
async def fetch_async():
    start = time.time()
    async def task(): await asyncio.sleep(1)
    await asyncio.gather(*[task() for _ in URLS])
    print(f"Asyncio: {time.time()-start:.1f}s")  # ~1s

if __name__ == "__main__":
    fetch_sequential()
    fetch_threaded()
    asyncio.run(fetch_async())
```

**运行结果对比：**
- Sequential: ~5.0s
- Threading: ~1.0s ✅
- Asyncio: ~1.0s ✅ (但 asyncio 可以处理 10K+ 并发，threading 通常上限几百)

---

### 🔑 核心洞察：为什么 asyncio 能处理更多并发？

```
Threading (1000 connections):
  → 1000 个 OS 线程
  → 每个线程 ~8MB 栈内存 = 8GB 内存 💀
  → OS context switch 开销巨大

Asyncio (1000 connections):
  → 1 个 OS 线程
  → 1000 个协程，每个几 KB
  → 在等待 I/O 时切换，无 OS context switch
  → 总内存 < 100MB ✅
```

---

### 决策指南 / Decision Guide

| 场景 | 推荐 | 原因 |
|------|------|------|
| Web 爬虫 / HTTP 请求 | `asyncio + httpx` | I/O 密集, 高并发 |
| 数据库查询 | `asyncio + asyncpg` | 等待 DB, 单线程足够 |
| CPU 密集计算 | `multiprocessing` | 绕过 GIL |
| 遗留同步代码集成 | `threading` | 兼容性最佳 |
| FastAPI / 现代 Web | `asyncio` | 生态原生支持 |

---

📚 **References:**
- https://docs.python.org/3/library/asyncio.html
- https://realpython.com/python-concurrency/
- https://www.python.org/dev/peps/pep-3156/

🧒 **ELI5:** threading 像雇了多个服务员，asyncio 像一个超级有效率的服务员——当一桌客人在等厨房时，立刻去服务另一桌，永不闲着。multiprocessing 像开了多家餐厅的连锁店。
