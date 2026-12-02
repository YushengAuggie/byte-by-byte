💻 **算法 / Algorithms — Day 163**
🧩 **贪心模式 (5/8)** — building on the template from earlier in this block

## #846 Hand of Straights — 🟡 Medium
🔗 https://leetcode.com/problems/hand-of-straights/
📹 https://neetcode.io/problems/hand-of-straights

---

### 🧩 Pattern Reminder (5/8 — Greedy)

这是贪心模式第5题（共8题）。前4题的脉络：
- **#53 Maximum Subarray** → 局部最优：要么接受负数子数组，要么重新开始
- **#55/#45 Jump Game I/II** → 局部最优：每步尽量跳最远
- **#134 Gas Station** → 局部最优：从剩余油量最多的站出发

**今天的变化 / Today's twist:**
这道题的贪心策略是：**永远从最小的未使用牌开始组连续序列**。

---

### 🌍 现实类比 / Real-World Analogy

你是一家牌局庄家，要把手牌分成若干组，每组 `groupSize` 张连续的牌（如 1,2,3 或 5,6,7）。
能整除分完吗？

You're a card dealer splitting hands into groups of `groupSize` consecutive cards.
Can you split the hand perfectly?

---

### 📋 问题 / Problem

```
Input:  hand = [1,2,3,6,2,3,4,7,8], groupSize = 3
Output: True
Explanation: [1,2,3], [2,3,4], [6,7,8]

Input:  hand = [1,2,3,4,5], groupSize = 4
Output: False
```

---

### 🗺️ 映射到贪心模板 / Map to Template

```python
# Greedy insight: always start the NEXT group from the smallest remaining card
# If we can't form a group starting from the minimum, it's impossible

from collections import Counter

def isNStraightHand(hand: list[int], groupSize: int) -> bool:
    if len(hand) % groupSize != 0:   # early exit: total must be divisible
        return False

    count = Counter(hand)
    # Sort unique keys — this ensures we always process minimum first
    # Key insight: sorted order = greedy order
    keys = sorted(count)

    for card in keys:
        if count[card] == 0:         # already used up
            continue
        # Need to form count[card] groups starting from this card
        times = count[card]
        for i in range(groupSize):   # fill card, card+1, ..., card+groupSize-1
            if count[card + i] < times:
                return False         # can't form enough groups
            count[card + i] -= times

    return True
```

**执行追踪 / Trace** `hand = [1,2,3,6,2,3,4,7,8], groupSize = 3`:
```
count = {1:1, 2:2, 3:2, 4:1, 6:1, 7:1, 8:1}
card=1: times=1 → remove 1×(1,2,3) → {1:0, 2:1, 3:1, 4:1, 6:1, 7:1, 8:1}
card=2: times=1 → remove 1×(2,3,4) → {2:0, 3:0, 4:0, 6:1, 7:1, 8:1}
card=6: times=1 → remove 1×(6,7,8) → all zeros → True ✅
```

**复杂度 / Complexity:**
- Time: O(n log n) — sorting dominates
- Space: O(n) — counter

---

### 🔄 与模板的联系 / Connection to Template

```python
# Generic greedy template from pattern intro:
items.sort(key=lambda x: x.end)
for item in items:
    if CAN_PICK(item): result += item.value

# Hand of Straights maps to:
keys = sorted(count)              # sort by card value (greedy order)
for card in keys:                 # iterate in greedy order
    if count[card] == 0: continue # CAN_PICK check
    # greedily consume count[card] groups
```

**与同模式其他题的区别 / Difference from block peers:**
- Jump Game: 从左到右扫，每步贪心取最优
- Gas Station: 找起点，累计检验
- **Hand of Straights: 用 Counter + sorted keys，贪心从最小牌消费**

---

### 举一反三 / Pattern Connections

- **#1296 Divide Array in Sets of K Consecutive Numbers** — 完全相同的问题，不同名字
- **模式第6题 Merge Triplets** — 同样的"永远处理最受限的元素"贪心思路
- 若 `groupSize = 2`，这道题等价于"能否两两配对成连续对"

---

### 📚 References
- https://leetcode.com/problems/hand-of-straights/editorial/ — Official editorial
- https://neetcode.io/problems/hand-of-straights — NeetCode video
- https://cp-algorithms.com/greedy/ — Greedy algorithms fundamentals

### 🧒 ELI5
你有一堆数字牌，要把它们分成几手，每手都得是连续数字。每次从最小的牌开始组一手，这样最省力——这就是贪心。
You have numbered cards, need to split into groups of consecutive numbers. Always start from the smallest card — that's greedy.
