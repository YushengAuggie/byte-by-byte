# 💻 算法 / Algorithms — Day 176

## #1851 Minimum Interval to Include Each Query 🔴 Hard

🔗 [LeetCode](https://leetcode.com/problems/minimum-interval-to-include-each-query/) | 📹 [NeetCode](https://neetcode.io/problems/minimum-interval-including-query)

---

🧩 **区间合并模式 (6/6)** — 本模式最后一题，从 Day 169 (Meeting Rooms) 出发

这是区间模式的 **Boss 关**：它把排序 + 堆结合，解决"每个查询点命中的最小区间"问题。

---

## 🌍 真实场景 / Real-World Analogy

想象你是 CDN 调度系统。有若干缓存窗口 `[start, end]`，每个查询问"哪个缓存窗口覆盖了时间点 q，且窗口最小？"

Imagine you're a CDN scheduler. You have cache windows `[start, end]`. For each query time `q`, find the smallest window that covers `q`.

---

## 📐 题目

```
intervals = [[1,4],[2,4],[3,6],[4,4]]
queries   = [2, 3, 4, 5]
Output:    [3, 3, 1, 4]

- query=2: intervals [1,4](size=4), [2,4](size=3) → min size = 3
- query=4: only [4,4](size=1) covers exactly → 1
- query=5: only [3,6](size=4) → 4
```

---

## 🗺️ 映射到模式 / Map to Template

经典区间模板（排序 + 合并）**不够**，因为查询是任意点，不是合并问题。

**升级策略：排序 + 最小堆（Min-Heap）**

```
关键洞察：
1. 对区间按起点排序
2. 对查询排序（但记录原始索引！）
3. 扫描查询时，把所有起点 ≤ query 的区间加入 min-heap（按区间大小）
4. 弹出所有终点 < query 的区间（已过期）
5. 堆顶就是覆盖当前 query 的最小区间

这是区间模板的"扫描线"变体 — 时间轴从左到右，动态维护"活跃集合"
```

---

## 🐍 Python 解法 / Solution

```python
import heapq
from typing import List

def minInterval(intervals: List[List[int]], queries: List[int]) -> List[int]:
    # Sort intervals by start
    intervals.sort()
    
    # Sort queries but remember original indices
    sorted_queries = sorted(enumerate(queries), key=lambda x: x[1])
    
    result = [-1] * len(queries)
    heap = []  # (size, end) — min-heap by size
    i = 0  # pointer into intervals
    
    for orig_idx, q in sorted_queries:
        # Push all intervals whose start <= q
        while i < len(intervals) and intervals[i][0] <= q:
            start, end = intervals[i]
            size = end - start + 1
            heapq.heappush(heap, (size, end))
            i += 1
        
        # Pop expired intervals (end < q)
        while heap and heap[0][1] < q:
            heapq.heappop(heap)
        
        # Heap top is the smallest valid interval
        if heap:
            result[orig_idx] = heap[0][0]
    
    return result

# Trace for queries=[2,3,4,5]:
# q=2: push [1,4](4), [2,4](3) → heap=[(3,4),(4,4)] → result=3
# q=3: push [3,6](4) → heap=[(3,4),(3,4),(4,6)] → result=3
# q=4: push [4,4](1) → heap=[(1,4),...] → result=1
# q=5: pop (1,4),(3,4),(4,4) expired → heap=[(4,6)] → result=4
```

**复杂度 / Complexity:**
- Time: O((n + q) log n) — 每个区间入堆出堆各一次
- Space: O(n + q)

---

## 🔄 本模式回顾 / Pattern Block Review (6/6)

| 题 | 核心技巧 | 复杂度 |
|----|---------|-------|
| #252 Meeting Rooms | 排序+遍历 | O(n log n) |
| #57 Insert Interval | 三段合并 | O(n) |
| #56 Merge Intervals | 排序+合并 | O(n log n) |
| #435 Non-overlapping | 贪心+排序终点 | O(n log n) |
| #253 Meeting Rooms II | 堆追踪结束时间 | O(n log n) |
| **#1851 Min Interval** | **排序+扫描线+堆** | **O((n+q) log n)** |

**模式演进路径：** 简单遍历 → 贪心 → 堆 → 扫描线+堆

---

## 📚 References
- https://leetcode.com/problems/minimum-interval-to-include-each-query/
- https://neetcode.io/problems/minimum-interval-including-query
- https://cp-algorithms.com/geometry/intersecting_segments.html

## 🧒 ELI5
你有很多不同长度的绳子，每根绳子标着它的起止时间。有人问你：在某个时间点，哪根覆盖了它的绳子最短？把绳子按起点排好队，用一个"最短优先"的袋子（堆）装上能覆盖当前时间的绳子，过期的扔掉，袋顶就是答案。
You have ropes of different lengths labeled with start/end times. For each query time, find the shortest rope that covers it. Sort ropes by start, use a min-bag (heap) of active ropes, discard expired ones — the top is your answer.
