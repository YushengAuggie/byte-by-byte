# 算法 / Algorithms — Day 164
**#1899 Merge Triplets to Form Target Triplet (Medium) — Greedy**

---

💻 **算法 / Algorithms**

🧩 **贪心模式 (6/8)** — building on the template from Days 158-162

今天是贪心块第 6 题。前5题：Maximum Subarray → Jump Game → Jump Game II → Gas Station → Hand of Straights。贪心的核心依然是：**局部最优决策的正确性**。

---

## 题目链接 / Links

🔗 [LeetCode #1899](https://leetcode.com/problems/merge-triplets-to-form-target-triplet/) 🟡 Medium
📹 [NeetCode Solution](https://neetcode.io/problems/merge-triplets-to-form-target-triplet)

---

## 现实类比 / Real-World Analogy

想象你在选三个供应商，每个供应商提供 (质量, 速度, 价格) 三个指标。
你的目标是达到 target = (tq, ts, tp)。
你可以 **合并** 多个供应商的方案（取每项最大值），但前提是：
**合并后的任何一项不能超过 target**。
贪心策略：只选"不会超标"的供应商。

---

## 问题定义 / Problem

给定 `triplets = [[a1,b1,c1], [a2,b2,c2], ...]` 和 `target = [x,y,z]`。
**合并操作：** `result[i] = max(result[i], triplet[i])` for each dimension.
问：能否通过合并某些 triplet，使最终结果恰好等于 target？

---

## 贪心洞察 / Greedy Insight

**关键观察：**
如果某个 triplet 的任意一维 **超过** target 对应维度，它一定不能用！
（合并后会让某维超标，永远无法等于 target）

**贪心策略：**
1. 过滤掉任意维度超过 target 的 triplet
2. 对剩余 triplet 做合并（取每维最大值）
3. 检查合并结果是否 == target

**为什么贪心正确？**
- 安全的 triplet 不会让任何维度超标
- 我们要最大化每维，所以取 max 是最优的
- 因此：用所有安全 triplet → 结果最大 → 检查是否恰好等于 target

---

## Python 解法 / Solution

```python
def mergeTriplets(triplets, target):
    result = [0, 0, 0]
    
    for t in triplets:
        # Greedy filter: skip triplets that exceed target in ANY dimension
        if t[0] > target[0] or t[1] > target[1] or t[2] > target[2]:
            continue
        # Merge: take element-wise max
        for i in range(3):
            result[i] = max(result[i], t[i])
    
    return result == target
```

**执行追踪 / Trace:**
```
triplets = [[2,5,3],[2,3,4],[1,2,5],[5,2,3]], target = [5,5,5]

[2,5,3]: max(5,3)=5 ✗ skip (5 > target[1]=5? No... wait 5==5 OK)
         Actually check: 2<=5, 5<=5, 3<=5 → safe
         result = [2,5,3]

[2,3,4]: 2<=5, 3<=5, 4<=5 → safe
         result = [2,5,4]

[1,2,5]: 1<=5, 2<=5, 5<=5 → safe
         result = [2,5,5]

[5,2,3]: 5<=5, 2<=5, 3<=5 → safe
         result = [5,5,5]

result == [5,5,5] → True ✅
```

**复杂度 / Complexity:**
- Time: O(n) — single pass
- Space: O(1) — only 3-element result array

---

## 与模版的映射 / Mapping to Template

```python
# Greedy template: sort by criteria, then greedily pick
# Here: no sorting needed (order-independent)
# CAN_PICK = all dimensions ≤ target

result = [0, 0, 0]
for triplet in triplets:
    if CAN_PICK(triplet, target):  # no dimension exceeds target
        result = element_wise_max(result, triplet)
return result == target
```

---

## 举一反三 / Pattern Connections

| 题目 | 贪心策略 | 相似点 |
|------|----------|--------|
| Jump Game (Day 159) | 维护 max_reach | 局部决策不影响后续 |
| Gas Station (Day 162) | 只用 total >= 0 判断 | 过滤"无效"节点 |
| **今天: Merge Triplets** | 过滤超标 triplet | "坏"的就跳过 |
| Partition Labels (Day 165) | 维护最大右边界 | 类似 max_reach |

---

## 🧒 ELI5

你在玩乐高，有一堆乐高块，每块有 (高, 宽, 长) 三个数字。
你可以把几块叠在一起（每个维度取最大）。
目标：恰好拼出 (5, 5, 5)。
诀窍：如果某块某个数字 > 5，扔掉它，因为叠上去一定超标。

**📚 References:**
- https://leetcode.com/problems/merge-triplets-to-form-target-triplet/solutions/
- https://neetcode.io/problems/merge-triplets-to-form-target-triplet
- https://en.wikipedia.org/wiki/Greedy_algorithm

---

**Quiz (写入 /tmp/bbb-quiz-2.json):**
```json
{"question":"For mergeTriplets([[2,5,3],[7,1,1],[2,2,2]], target=[2,2,2]), which triplet is discarded?","options":["[2,5,3] because 5 > 2","[7,1,1] because 7 > 2","[2,2,2] because it equals target","Both [2,5,3] and [7,1,1]"],"correct_index":3}
```
