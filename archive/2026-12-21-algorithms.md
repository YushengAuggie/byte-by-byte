# Meeting Rooms II — #253 Medium
> Day 174 · Algorithms · 2026-12-21

---

## 💻 算法 / Algorithms — #253 Meeting Rooms II (Medium)

🧩 **区间合并模式 (5/6)** — building on the template from Day 169

今天是区间模式第5题，也是整个模式块里**最经典的调度问题**。
与前几题（合并/插入/删除区间）不同，今天不是合并，而是问：**同时最多有几个区间重叠？**

This is block problem 5/6. Unlike previous interval problems (merge/insert/remove), today asks: **what's the maximum number of overlapping intervals at any point in time?**

---

### 🔗 Links

- 🔗 [LeetCode #253 — Meeting Rooms II](https://leetcode.com/problems/meeting-rooms-ii/) 🟡 Medium
- 📹 [NeetCode Solution](https://www.youtube.com/watch?v=FdzJmTx9vyI)

---

### 真实场景 / Real-World Analogy

**你是会议室预订系统的工程师。**
给定所有会议的 `[start, end]` 时间，问：公司**最少需要多少间会议室**？

You're building Calendly's room-booking backend. Given all meetings `[start, end]`, what's the minimum number of rooms needed so no two meetings conflict?

---

### 模式变体对比 / How This Differs From the Template

| 题目 | 核心动作 | 关键数据结构 |
|------|---------|-------------|
| Merge Intervals | 合并重叠区间 | 排序 + 线性扫描 |
| Non-overlapping Intervals | 移除最少区间 | 贪心 + 排序 |
| **Meeting Rooms II** | **计算最大重叠数** | **排序 + 最小堆** |

模版的"排序后线性扫描"不够用了——我们需要知道**哪些会议仍在进行中**。答案：用最小堆追踪结束时间。

The base template (sort + linear scan) isn't enough here. We need to track **which meetings are still ongoing**. Solution: min-heap of end times.

---

### 解法 / Python Solution

```python
import heapq
from typing import List

def minMeetingRooms(intervals: List[List[int]]) -> int:
    if not intervals:
        return 0
    
    # Sort by start time — same as interval template
    intervals.sort(key=lambda x: x[0])
    
    # Min-heap: tracks end times of active meetings
    # heap[0] = earliest-ending active meeting
    heap = []
    
    for start, end in intervals:
        # If the earliest-ending meeting is done before this one starts,
        # we can reuse that room (recycle it)
        if heap and heap[0] <= start:
            heapq.heapreplace(heap, end)  # pop min, push end (O(log n))
        else:
            heapq.heappush(heap, end)     # need a NEW room
    
    # Number of rooms = size of heap
    return len(heap)

# Trace through [[0,30],[5,10],[15,20]]:
# sort: [[0,30],[5,10],[15,20]]
# [0,30]: heap empty → push 30         heap=[30]  rooms=1
# [5,10]: 30 > 5 (overlap) → push 10   heap=[10,30] rooms=2
# [15,20]: 10 <= 15 → replace 10→20    heap=[20,30] rooms=2
# Answer: 2 ✓
```

**复杂度 / Complexity:**
- Time: O(n log n) — sort + heap ops
- Space: O(n) — heap stores up to n end times

---

### 举一反三 / Pattern Connections

**同一个模式块的题：**

| # | 题目 | 对比 |
|---|------|------|
| 252 | Meeting Rooms I | 有没有冲突？→ 排序，相邻比较 |
| 56 | Merge Intervals | 合并所有重叠 → 排序+扫描 |
| 57 | Insert Interval | 插入一个区间 → 二分+扫描 |
| 435 | Non-overlapping | 删最少使无重叠 → 贪心 |
| **253** | **Meeting Rooms II** | **最多同时多少重叠 → 堆** |
| 1851 | Min Interval Query | 每个查询最小区间 → 堆+排序 |

**规律：** 当你需要知道"某时刻有多少个区间活跃"→ 把 end time 放进最小堆。

**Pattern rule:** When you need "how many intervals are active at peak" → min-heap of end times.

---

### 双指针替代方案 / Two-Pointer Alternative

```python
def minMeetingRooms_twopointers(intervals):
    starts = sorted(x[0] for x in intervals)
    ends   = sorted(x[1] for x in intervals)
    
    rooms, end_ptr = 0, 0
    for start in starts:
        if start < ends[end_ptr]:
            rooms += 1   # overlap — need new room
        else:
            end_ptr += 1 # one room freed up
    return rooms

# Cleaner code, same O(n log n) time
# Key insight: separate sorting of starts vs ends
```

---

### 📚 References

- https://leetcode.com/problems/meeting-rooms-ii/
- https://neetcode.io/problems/meeting-schedule-ii
- https://www.geeksforgeeks.org/find-minimum-platforms-required-at-a-railway-station/

---

### 🧒 ELI5

想象火车站月台调度：每趟列车有到站和离站时间。
- 一辆火车进站时，如果**另一辆还没走**，就需要一个新月台
- 如果**有月台已经空了**，就用那个月台
- 最小堆就像一块显示板，显示哪个月台**最快会空出来**

---

### 📝 Quiz

```json
{"question":"Meeting Rooms II — 为什么用最小堆而不是最大堆？","options":["最小堆让我们找最早结束的会议，判断能否复用会议室","最大堆找最晚结束的，判断有没有冲突","最小堆的push/pop更快","最大堆不支持区间操作"],"correct_index":0}
```
