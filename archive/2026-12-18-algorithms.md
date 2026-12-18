# 💻 算法 / Algorithms — #435 Non-overlapping Intervals (Medium)
Day 173 · NeetCode #133 · Pattern: 区间合并模式 (4/6)

---

🧩 **区间合并模式 (4/6)** — 在第169天模版的基础上变形

前三题回顾：
- Day 169: #252 Meeting Rooms — 判断有无重叠
- Day 171: #57 Insert Interval — 插入并合并
- Day 172: #56 Merge Intervals — 合并所有重叠

今天的变化：**不是合并，是贪心删除最少区间**。模版要改了！

---

## 题目 / Problem

🔗 https://leetcode.com/problems/non-overlapping-intervals/ 🟡 Medium
📹 https://neetcode.io/problems/non-overlapping-intervals

**给定一组区间，删除最少数量的区间，使剩余区间互不重叠。返回需要删除的数量。**

Given an array of intervals, return the minimum number of intervals you need to remove to make the rest non-overlapping.

```
Input:  [[1,2],[2,3],[3,4],[1,3]]
Output: 1  # remove [1,3], leaves [1,2],[2,3],[3,4]

Input:  [[1,2],[1,2],[1,2]]
Output: 2  # keep one [1,2]
```

---

## 真实类比 / Real-World Analogy

想象你是会议室管理员，日历上有一堆会议申请，你要取消最少的会议，让剩下的会议不冲突。

**贪心直觉：** 优先保留**结束最早**的会议——它"释放"会议室最快，给后面的会议留最多空间。

You're a room scheduler. Cancel as few meetings as possible. The greedy insight: **always keep the meeting that ends earliest** — it frees the room fastest.

---

## ⚠️ 关键变形：排序方式变了！

**合并区间**（前几题）：按**起点**排序。
**非重叠区间**（本题）：按**终点**排序！

这是经典贪心活动选择问题 (Activity Selection Problem)。

```python
from typing import List

def eraseOverlapIntervals(intervals: List[List[int]]) -> int:
    # Sort by END time (not start!) — greedy activity selection
    intervals.sort(key=lambda x: x[1])
    
    removed = 0
    prev_end = intervals[0][1]  # track the end of last kept interval
    
    for i in range(1, len(intervals)):
        start, end = intervals[i]
        
        if start < prev_end:
            # Overlap! Remove the interval with the later end
            # (which is the current one, since we sorted by end)
            removed += 1
            # prev_end stays the same (we keep the one with earlier end)
        else:
            # No overlap — keep this interval, update prev_end
            prev_end = end
    
    return removed
```

**执行追踪 / Trace:**
```
# Python stable sort by end: [[1,2],[2,3],[1,3],[3,4]]
# (原始中 [2,3] 在 [1,3] 前，同end值保持原始相对顺序)

prev_end = 2  (intervals[0] = [1,2])

i=1: [2,3], start=2 >= prev_end=2 → keep, prev_end=3
i=2: [1,3], start=1 < prev_end=3  → OVERLAP, remove, removed=1, prev_end stays 3
i=3: [3,4], start=3 >= prev_end=3  → keep, prev_end=4

Answer: 1 ✅
```

**复杂度 / Complexity:**
- Time: O(n log n) — sorting dominates
- Space: O(1) — only prev_end tracker

---

## 与前几题的对比 / Pattern Comparison

| 题目 | 排序方式 | 操作 | 目标 |
|------|---------|------|------|
| #252 Meeting Rooms | 起点 | 检查相邻重叠 | 判断是否可行 |
| #57 Insert Interval | 已排序 | 合并插入点 | 维护合并结果 |
| #56 Merge Intervals | **起点** | 合并重叠 | 输出合并后 |
| **#435 Non-overlapping** | **终点** | 贪心删除 | 最少删除数 |

**核心洞察：** 当问题变成"最优化（最多/最少）"而非"全量处理"时，贪心的排序维度往往要变化。

---

## 举一反三 / Pattern Extensions

下两题预告（同一 block）：
- **#253 Meeting Rooms II**：需要多少个会议室？→ 用 min-heap 追踪结束时间
- **#1851 Minimum Interval to Include Each Query**：Hard，对每个 query 找最小覆盖区间 → 离线处理 + heap

**同类贪心思路的题：**
- #452 Minimum Number of Arrows to Burst Balloons（几乎一模一样！按 end 排序）
- #646 Maximum Length of Pair Chain

---

## 📚 References
- https://leetcode.com/problems/non-overlapping-intervals/editorial/ — LeetCode editorial
- https://en.wikipedia.org/wiki/Activity_selection_problem — 活动选择问题数学证明
- https://neetcode.io/problems/non-overlapping-intervals — NeetCode video solution

## 🧒 ELI5
你有一堆朋友约你，时间有重叠，你最多能参加几个？答案：总是先接受**最早结束**的约会，这样你有最多时间接受下一个。这就是贪心：每次做当下"最不贪"的选择。

You have overlapping plans. Accept the ones finishing earliest first — that leaves the most time for future plans. That's the greedy trick: locally optimal choices lead to globally optimal results.
