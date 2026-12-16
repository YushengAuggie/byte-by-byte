# 💻 算法 / Algorithms — Day 171
## #57 Insert Interval (Medium) — 区间合并模式 (2/6)

🧩 **区间合并模式 (2/6)** — building on the template from Day 169 (Meeting Rooms)

---

🔗 [LeetCode #57](https://leetcode.com/problems/insert-interval/) 🟡 Medium | 📹 [NeetCode](https://neetcode.io/problems/insert-new-interval)

---

## 真实场景 / Real-World Analogy

想象你是日历应用的后端工程师。用户的日历上已经有一堆**不重叠的会议**（已排序），现在他们要插入一个新会议。你的任务：合并所有冲突，返回更新后的日历。

> You're the backend for a calendar app. The user has sorted, non-overlapping meetings. They add a new one — merge all conflicts and return the clean schedule.

---

## 题目

给定一组**已排序、不重叠**的区间 `intervals` 和一个新区间 `newInterval`，插入 `newInterval` 并合并所有重叠区间。

```
Input:  intervals = [[1,3],[6,9]], newInterval = [2,5]
Output: [[1,5],[6,9]]

Input:  intervals = [[1,2],[3,5],[6,7],[8,10],[12,16]], newInterval = [4,8]
Output: [[1,2],[3,10],[12,16]]
```

---

## 🧩 对比模板：这道题的变体在哪？

**Day 169 的模板**（Merge Intervals）：先排序，再线性扫描合并。

**今天的变体**：输入**已经排好序且不重叠**，不需要排序！  
但要插入一个新区间，分三个阶段处理：

```
阶段1: 完全在 newInterval 左边的区间 → 直接加入结果
阶段2: 与 newInterval 重叠的区间 → 合并进 newInterval
阶段3: 完全在 newInterval 右边的区间 → 直接加入结果
```

---

## Python 解法

```python
from typing import List

def insert(intervals: List[List[int]], newInterval: List[int]) -> List[List[int]]:
    result = []
    i = 0
    n = len(intervals)
    
    # Phase 1: intervals that end before newInterval starts (no overlap)
    # condition: intervals[i][1] < newInterval[0]
    while i < n and intervals[i][1] < newInterval[0]:
        result.append(intervals[i])
        i += 1
    
    # Phase 2: merge all overlapping intervals into newInterval
    # condition: intervals[i][0] <= newInterval[1] (overlap exists)
    while i < n and intervals[i][0] <= newInterval[1]:
        newInterval[0] = min(newInterval[0], intervals[i][0])
        newInterval[1] = max(newInterval[1], intervals[i][1])
        i += 1
    result.append(newInterval)  # add merged interval
    
    # Phase 3: remaining intervals (all to the right, no overlap)
    while i < n:
        result.append(intervals[i])
        i += 1
    
    return result
```

## 执行追踪 / Trace

```
intervals = [[1,2],[3,5],[6,7],[8,10],[12,16]], newInterval = [4,8]

Phase 1: [1,2] ends at 2 < 4 → add [1,2]. i=1
         [3,5] ends at 5 ≥ 4 → STOP

Phase 2: [3,5] starts at 3 ≤ 8 → merge: newInterval=[3,8]. i=2
         [6,7] starts at 6 ≤ 8 → merge: newInterval=[3,8]. i=3
         [8,10] starts at 8 ≤ 8 → merge: newInterval=[3,10]. i=4
         [12,16] starts at 12 > 8 → STOP
         add [3,10]

Phase 3: add [12,16]

Result: [[1,2],[3,10],[12,16]] ✅
```

---

## 复杂度 / Complexity

- **Time**: O(n) — 每个区间最多访问一次，无需排序
- **Space**: O(n) — 结果数组

相比 Merge Intervals 的 O(n log n)，这道题因为输入已排序，快了一个数量级！

---

## 举一反三 / Pattern Connections

| 题目 | 核心操作 | 关键条件 |
|------|----------|----------|
| Meeting Rooms (Day 169) | 判断是否有重叠 | `start < prev_end` |
| **Insert Interval (今天)** | 三阶段插入合并 | 输入已排序不重叠 |
| Merge Intervals (下一道) | 排序后全量合并 | 输入未排序 |
| Non-overlapping Intervals | 最少删除使无重叠 | 贪心选择 |

**重叠判断的两种形式**：
```python
# 形式1：区间A和区间B是否重叠？
overlap = A[0] <= B[1] and B[0] <= A[1]

# 形式2（本题用法）：新区间和已有区间是否重叠？
no_overlap_left  = interval[1] < newInterval[0]   # interval 在左
no_overlap_right = interval[0] > newInterval[1]   # interval 在右
overlap = not (no_overlap_left or no_overlap_right)
```

---

## 📚 参考资料

- [LeetCode #57 官方题解](https://leetcode.com/problems/insert-interval/editorial/)
- [NeetCode 视频讲解](https://neetcode.io/problems/insert-new-interval)
- [区间问题总结 — LeetCode Discuss](https://leetcode.com/discuss/study-guide/2166045/line-sweep-problems)

## 🧒 ELI5

你有一排已经摆好的积木（不重叠），要塞进一块新积木。  
- 左边没碰到的积木 → 不动  
- 新积木碰到的 → 全部合并成一个大积木  
- 右边没碰到的 → 不动  
从左到右扫一遍就搞定！
