# 💻 算法 / Algorithms — Day 166
## #763 Partition Labels (Medium) 🟡 — Greedy (7/8)

🧩 **贪心模式 (7/8)** — building on the template from Days 158-164

今天是贪心 block 的第 7 题。这道题是贪心中「区间合并」的变体，但不用排序——因为顺序就是输入字符串的顺序。

---

### 🔗 Links
- [LeetCode #763 Partition Labels](https://leetcode.com/problems/partition-labels/)
- [NeetCode Video](https://neetcode.io/problems/partition-labels)

---

### 现实类比 / Real-World Analogy

想象你在搬家装箱：每件物品只能放在一个箱子里。你的规则是：同一个字母（同一套餐具）必须在同一个箱子里。你从左往右扫描，遇到字母就更新这个字母最后出现的位置，当你扫到某个边界时，说明当前箱子可以封箱了。

You're packing boxes: items of the same type must stay together. Scan left to right, track where each type last appears, and seal a box whenever you've passed all occurrences of everything seen so far.

---

### 和模版的映射 / Mapping to Template

之前的贪心题（Jump Game II、Gas Station）都是"能不能到达"的贪心。这道题是"**区间覆盖**"的贪心：

```
# Template insight: greedily extend the current "partition" boundary
# whenever we see a character whose last occurrence is farther out

for i, ch in enumerate(s):
    end = max(end, last[ch])   # extend boundary greedily
    if i == end:               # seal partition at boundary
        result.append(size)
```

**与 Jump Game II 对比:**
- Jump Game II: 贪心选"下一步能跳最远的位置"
- Partition Labels: 贪心选"当前 partition 的最远右边界"

---

### 解法 / Solution

```python
from typing import List

def partition_labels(s: str) -> List[int]:
    # Step 1: record last occurrence of each character
    last = {ch: i for i, ch in enumerate(s)}
    
    result = []
    start = 0
    end = 0
    
    for i, ch in enumerate(s):
        end = max(end, last[ch])  # greedily extend boundary
        
        if i == end:  # reached partition boundary → seal it
            result.append(end - start + 1)
            start = i + 1  # next partition starts here
    
    return result

# Trace: s = "ababcbacadefegdehijhklij"
# last: a=8, b=5, c=7, d=14, e=15, f=11, g=13, h=19, i=22, j=23, k=20, l=21
#
# i=0, ch='a', end=max(0,8)=8
# i=1, ch='b', end=max(8,5)=8
# ...
# i=8, ch='a', end=8 → SEAL → partition size=9
# i=9, ch='d', end=14
# ...
# i=15, ch='e', end=15 → SEAL → partition size=7
# i=16..23 → SEAL → partition size=8
# Output: [9, 7, 8]
```

**复杂度 / Complexity:** Time O(n), Space O(1) (26 letters max)

---

### 举一反三 / Pattern Connections

| 题目 | 贪心策略 |
|------|---------|
| #55 Jump Game | 能否到达终点 |
| #45 Jump Game II | 最少跳数（最远覆盖） |
| #763 Partition Labels | **最少分区（最远边界）** |
| #56 Merge Intervals | 排序后合并重叠区间 |

下一题 #678 Valid Parenthesis String 是贪心 block 的最后一题，会引入「范围贪心」——同时维护 lo/hi 两个边界。

---

📚 **References:**
- [LeetCode #763](https://leetcode.com/problems/partition-labels/)
- [NeetCode Greedy Playlist](https://neetcode.io/roadmap)
- [Interval Scheduling Theory](https://en.wikipedia.org/wiki/Interval_scheduling)

🧒 **ELI5:** 你把一条绳子上的彩色珠子分段打包，同一颜色的珠子必须在同一段。你从左到右走，随时记录"这种颜色最远到哪里"，走到某个位置时，所有见过的颜色都在身后了——剪刀下去！这就是一段。
