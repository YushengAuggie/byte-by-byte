# 💻 算法 / Algorithms — Day 169
**#252 Meeting Rooms (Easy) — 🧩 新模式：区间调度 Intervals**

---

🧩 **新模式 / New Pattern: 区间合并模式 (Interval Scheduling)**
📍 This block: 6 problems — #252, #57, #56, #435, #253, #1851

**什么时候用 / When to use:**
合并重叠区间、插入区间、会议室调度、区间冲突检测

**识别信号 / Signals:**
`merge intervals`, `overlapping`, `meeting rooms`, `insert interval`, `non-overlapping`

**通用模版 / Template:**
```python
intervals.sort(key=lambda x: x[0])  # sort by start
merged = [intervals[0]]
for start, end in intervals[1:]:
    if start <= merged[-1][1]:       # overlap condition
        merged[-1][1] = max(merged[-1][1], end)
    else:
        merged.append([start, end])
```

**核心洞察 / Key Insight:**
排序后线性扫描 — **重叠判断：当前起点 ≤ 上一个终点**
Time O(n log n), Space O(n)

---

## 🔗 LeetCode 链接

- 🟢 **Easy** | [LeetCode #252 - Meeting Rooms](https://leetcode.com/problems/meeting-rooms/)
- 📹 [NeetCode Video](https://neetcode.io/problems/meeting-schedule)

---

## 现实类比

想象你有一堆会议室预约记录，你只需要判断：**同一个人能不能参加所有会议？**（时间有没有重叠）

Imagine you have a list of meeting bookings. You just need to check: **can one person attend all meetings?** (Are any two meetings overlapping?)

---

## 问题定义

给定一个区间数组 `intervals`（每个元素 `[start, end]` 代表会议时间），**判断一个人是否能参加所有会议**（即任意两个区间不重叠）。

```
Input:  [[0,30],[5,10],[15,20]]
Output: False  ← [0,30] 与 [5,10] 重叠

Input:  [[7,10],[2,4]]
Output: True   ← 排序后 [2,4], [7,10] 不重叠
```

---

## 映射到模板 / Map to Pattern Template

这道题是区间模板的**入门版** — 不需要合并，只需要检测是否有重叠：

```python
def canAttendMeetings(intervals: list[list[int]]) -> bool:
    # Step 1: sort by start time (same as template)
    intervals.sort(key=lambda x: x[0])
    
    # Step 2: check consecutive pairs for overlap
    for i in range(1, len(intervals)):
        # Overlap condition: current start < previous end
        if intervals[i][0] < intervals[i-1][1]:
            return False
    return True
```

**执行追踪 / Trace:**
```
Input: [[0,30],[5,10],[15,20]]
After sort: [[0,30],[5,10],[15,20]]  ← 已按 start 排序

i=1: intervals[1][0]=5 < intervals[0][1]=30 → 重叠! return False ✅
```

**复杂度 / Complexity:**
- Time: O(n log n) — 排序
- Space: O(1) — 原地排序（不算排序的 O(log n) 栈空间）

---

## 🔑 为什么排序后只需检查相邻元素？

**证明**：如果区间 A 和区间 C 重叠（A.end > C.start），且 B 在 A 和 C 之间（按 start 排序），那么 A 或 B 和 C 一定重叠。

换句话说：**只要排序了，重叠只会发生在相邻区间之间**。

---

## 举一反三 / Pattern Block Preview

这个排序+扫描的思路会贯穿整个 Intervals 块：

| 题目 | 核心变化 |
|------|---------|
| #252 Meeting Rooms (今天) | 检测重叠 |
| #56 Merge Intervals | 合并重叠 → 用完整模板 |
| #57 Insert Interval | 插入新区间 → 合并变种 |
| #435 Non-overlapping | 最少删除几个？→ 贪心 |
| #253 Meeting Rooms II | 需要几个会议室？→ 堆 |
| #1851 Min Interval (Hard) | 查询 + 优先队列 |

---

## 📚 References
- https://leetcode.com/problems/meeting-rooms/
- https://neetcode.io/problems/meeting-schedule
- https://en.wikipedia.org/wiki/Interval_scheduling

## 🧒 ELI5
你有一堆约会日程，把它们按开始时间排好，然后挨个看：下一个约会开始前，上一个结束了吗？有一个没结束就说明冲突了。

Sort your appointments by start time, then check each one: did the previous appointment end before this one starts? If not — conflict!

---

## 📝 Quiz
**Q: 给定 [[1,5],[4,8],[9,12]]，canAttendMeetings 返回什么？**
A) True  B) False  C) [1,8],[9,12]  D) 2
