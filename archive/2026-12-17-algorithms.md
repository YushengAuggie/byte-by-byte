# 算法 — #56 Merge Intervals [Medium]
## Day 132 — Intervals Pattern (3/6)

💻 **算法 / Algorithms — Day 132**

🧩 **区间合并模式 (3/6)** — building on the template from Meeting Rooms & Insert Interval

---

### 题目 / Problem

🔗 [LeetCode #56 Merge Intervals](https://leetcode.com/problems/merge-intervals/) 🟡 Medium
📹 [NeetCode Solution](https://neetcode.io/problems/merge-intervals)

---

### 现实类比 / Real-world Analogy

想象你是日历系统工程师。用户的日历上有很多会议，有些会议时间重叠了，你需要把重叠的合并成一个大会议块，最终返回没有重叠的日历列表。

Imagine you're building a calendar app. Users have overlapping meetings — your job is to merge them into clean, non-overlapping blocks.

---

### 映射到模版 / Map to Pattern Template

**区间合并模式核心模版：**
```python
intervals.sort(key=lambda x: x[0])   # Step 1: Sort by start
merged = [intervals[0]]                # Step 2: Seed with first
for start, end in intervals[1:]:       # Step 3: Linear scan
    if start <= merged[-1][1]:         # Overlap check
        merged[-1][1] = max(merged[-1][1], end)  # Extend
    else:
        merged.append([start, end])    # No overlap: append
```

**今天的问题直接就是模版本身！** #57 Insert Interval 是"插入再合并"，今天 #56 是"纯合并" — 最干净的模版实现。

---

### 完整解法 / Full Solution with Trace

```python
from typing import List

def merge(intervals: List[List[int]]) -> List[List[int]]:
    # Sort by start time
    intervals.sort(key=lambda x: x[0])
    merged = [intervals[0]]

    for start, end in intervals[1:]:
        last_end = merged[-1][1]
        if start <= last_end:
            # Overlap: extend the last interval's end
            merged[-1][1] = max(last_end, end)
        else:
            # No overlap: start a new interval
            merged.append([start, end])

    return merged

# Trace:
# Input:  [[1,3],[2,6],[8,10],[15,18]]
# After sort: same (already sorted)
# merged = [[1,3]]
# [2,6]: 2 <= 3 → merge → [[1,6]]
# [8,10]: 8 > 6 → append → [[1,6],[8,10]]
# [15,18]: 15 > 10 → append → [[1,6],[8,10],[15,18]]
# Output: [[1,6],[8,10],[15,18]] ✅

# Edge case: [[1,4],[4,5]]
# 4 <= 4 → merge → [[1,5]] ✅ (touching intervals merge)
```

**时间复杂度:** O(n log n) — sorting dominates  
**空间复杂度:** O(n) — output array

---

### 举一反三 / Pattern Connections

| 题目 | 变化点 | 技巧 |
|------|--------|------|
| #252 Meeting Rooms | 判断有无重叠 | 只需检测是否存在重叠 |
| #57 Insert Interval | 先插入再合并 | 找插入位置，二分或线性 |
| **#56 Merge Intervals** | **纯合并** | **模版原型** |
| #435 Non-overlapping | 移除最少区间 | 贪心：保留 earliest end |
| #253 Meeting Rooms II | 最多同时几个会议 | 最小堆追踪结束时间 |
| #1851 Min Interval | 最小覆盖区间 | 排序 + 堆 |

---

📚 **References:**
- https://leetcode.com/problems/merge-intervals/editorial/
- https://neetcode.io/problems/merge-intervals
- https://en.wikipedia.org/wiki/Interval_scheduling

🧒 **ELI5:** 把很多彩色积木排成一排，把紧挨着或重叠的同色积木拼成一块大积木，最后得到间隔清楚的积木列。
