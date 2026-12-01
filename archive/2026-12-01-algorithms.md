# 💻 算法 / Algorithms — Day 162

🧩 **贪心模式 Greedy (4/8)** — building on the template from Day 159 (Jump Game II)

**今日题目：** #134 Gas Station 🟡 Medium

🔗 https://leetcode.com/problems/gas-station/
📹 https://neetcode.io/problems/gas-station

---

## 与模版的关联

贪心模版核心：**局部最优 → 全局最优**。

Gas Station 的贪心洞察：
- 如果从第 `i` 站出发，走到某一站 `j` 时油箱为负 → `i` 到 `j` 之间任何起点都不行
- 因此直接把起点跳到 `j+1`

这是对 Jump Game (Day 159) 的**变体**：不是问"能不能到达终点"，而是"从哪里出发才能绕一圈"。

---

## 真实类比

想象你开车环游中国，只有 N 个加油站。每站可以加 `gas[i]` 升油，从该站到下一站消耗 `cost[i]` 升油。从哪个城市出发才能跑完全程？

---

## 问题分析

```
gas  = [1, 2, 3, 4, 5]
cost = [3, 4, 5, 1, 2]
```

**关键观察：**
1. 如果 `sum(gas) < sum(cost)`，无解
2. 如果有解，解必定唯一
3. 从 i 开始累计 `tank`，一旦 `tank < 0`，重置起点为 `i+1`

---

## Python 解法（贪心，O(n)）

```python
def canCompleteCircuit(gas: list[int], cost: list[int]) -> int:
    # Global check: total gas must be >= total cost
    if sum(gas) < sum(cost):
        return -1
    
    start = 0
    tank = 0
    
    for i in range(len(gas)):
        tank += gas[i] - cost[i]
        
        # Can't reach i+1 from current start → reset
        if tank < 0:
            start = i + 1
            tank = 0
    
    return start
```

**执行追踪：**
```
i=0: tank=1-3=-2 → start=1, tank=0
i=1: tank=2-4=-2 → start=2, tank=0
i=2: tank=3-5=-2 → start=3, tank=0
i=3: tank=4-1=+3 → tank=3
i=4: tank=3+5-2=6 → tank=6
→ return 3 ✅
```

**复杂度：**
- Time: O(n)
- Space: O(1)

---

## 举一反三：同一模式的其他题

| 题目 | 贪心思路 |
|---|---|
| #53 Maximum Subarray (Day 158) | 累计和为负就重置，记录最大值 |
| #55 Jump Game (Day 159) | 维护 maxReach，贪心更新 |
| #45 Jump Game II (Day 161) | 维护当前层 end，贪心跳到最远 |
| **#134 Gas Station (今天)** | 累计油量为负就重置起点 |

> 核心模式：**维护一个"窗口状态"，一旦状态"无效"就贪心重置**

---

## 📝 Quiz

```json
{"question":"gas=[5,1,2,3,4], cost=[4,4,1,5,1]. canCompleteCircuit 返回什么？","options":["0","4","2","无解(-1)"],"correct_index":1}
```

<details><summary>解析</summary>
sum(gas)=15, sum(cost)=15 有解。从 i=0: tank=1; i=1: tank=-2 → start=2; i=2: tank=1; i=3: tank=-1 → start=4; i=4: tank=3。return 4。
</details>

---

### 📚 References
- https://leetcode.com/problems/gas-station/editorial/
- https://neetcode.io/problems/gas-station

### 🧒 ELI5
你骑自行车环形跑道，有些站加油有些站耗油。如果你从某个起点出发，骑到某站时没油了，说明从这个起点出发到那个站之间的任何起点都不行——直接从下一站重新试。最终找到一个起点，能撑过所有站，它就是答案。
