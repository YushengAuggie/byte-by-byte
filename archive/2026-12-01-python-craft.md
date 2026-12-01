# 🐍 Python Craft — Day 162 (Synthesis)

> **综合模式** — 50个精选 Python 话题已全部覆盖。今天深入：**asyncio + 信号量 + 连接池的完整组合模式**

---

## 场景：高并发爬虫 — 把学过的全部串起来

你需要并发抓取 10,000 个 URL，同时：
- 限制并发数（Semaphore，Day 48）
- 复用 HTTP 连接（Connection Pooling，Day 78）
- 失败重试（Retry with Backoff，Day 79）
- 结构化日志（structlog，Day 87）

这是一个把 **5+ 个 Python Craft 话题**融合的真实场景。

---

## 完整实现

```python
import asyncio
import aiohttp
import structlog
from tenacity import retry, stop_after_attempt, wait_exponential

log = structlog.get_logger()

# Semaphore: max 50 concurrent requests (Day 48 asyncio patterns)
SEM = asyncio.Semaphore(50)

# Shared session = connection pooling (Day 78)
# aiohttp.TCPConnector reuses TCP connections
connector = aiohttp.TCPConnector(limit=100)

@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential(multiplier=1, min=1, max=10),
)
async def fetch_one(session: aiohttp.ClientSession, url: str) -> dict:
    async with SEM:  # Limit concurrency
        async with session.get(url, timeout=aiohttp.ClientTimeout(total=10)) as resp:
            resp.raise_for_status()
            text = await resp.text()
            log.info("fetched", url=url, status=resp.status, length=len(text))
            return {"url": url, "status": resp.status, "length": len(text)}

async def crawl(urls: list[str]) -> list[dict]:
    async with aiohttp.ClientSession(connector=connector) as session:
        tasks = [fetch_one(session, url) for url in urls]
        # gather with return_exceptions=True: failures don't cancel others
        results = await asyncio.gather(*tasks, return_exceptions=True)
    
    successes = [r for r in results if isinstance(r, dict)]
    failures  = [r for r in results if isinstance(r, Exception)]
    log.info("crawl_done", total=len(urls), ok=len(successes), failed=len(failures))
    return successes

if __name__ == "__main__":
    import structlog
    structlog.configure(processors=[structlog.dev.ConsoleRenderer()])
    
    urls = [f"https://httpbin.org/get?n={i}" for i in range(10)]
    results = asyncio.run(crawl(urls))
    print(f"Got {len(results)} results")
```

```
# pip install aiohttp tenacity structlog
```

---

## 各层职责回顾

| 组件 | 话题 | 作用 |
|---|---|---|
| `asyncio.Semaphore` | Day 48 | 控制并发上限，防止 OOM |
| `TCPConnector(limit=100)` | Day 78 | 复用 TCP 连接，减少握手开销 |
| `@retry(...)` | Day 79 | 自动退避重试，处理瞬时故障 |
| `structlog` | Day 87 | 结构化日志，便于 Datadog/ELK 聚合 |
| `gather(return_exceptions=True)` | Day 48 | 部分失败不影响其他任务 |

---

## 关键决策点

**为什么 Semaphore 而不是直接设 `TCPConnector.limit`？**
- `limit` 控制连接池大小（物理资源）
- `Semaphore` 控制同时处于"等待响应"状态的协程数（逻辑并发）
- 两者配合：连接够用，不会因等待响应而积压

---

### 📚 References
- https://docs.aiohttp.org/en/stable/client_advanced.html#connectors
- https://tenacity.readthedocs.io/en/latest/
- https://www.structlog.org/en/stable/

### 🧒 ELI5
餐厅厨房（连接池）有 100 个炉子，但同时只允许 50 个厨师进厨房（信号量）。进去了但菜炒失败了，就等一会儿再试（重试）。每道菜的情况都记在日志本上（结构化日志）。
