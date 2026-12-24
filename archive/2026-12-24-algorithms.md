# 💻 算法 / Algorithms — Day 177
**#202 Happy Number (Easy) — Math & Geometry**

🧩 **新模式 / New Pattern: 数学与几何模式**
📍 This block: 8 problems

**什么时候用 / When to use:** 数学规律、位运算技巧、矩阵变换、数字操作
**识别信号 / Signals:** "power of", "rotate matrix", "spiral", "happy number", "plus one", "digit manipulation"

**通用模版 / Template:**
```python
# Pattern: Detect cycle in number transformation (Floyd's or Set)
def has_cycle_set(n):
    seen = set()
    while n != 1 and n not in seen:
        seen.add(n)
        n = transform(n)
    return n == 1

# Pattern: Floyd's Cycle Detection (O(1) space)
slow = fast = n
while True:
    slow = transform(slow)
    fast = transform(transform(fast))
    if slow == fast:
        break
```

**核心洞察 / Key Insight:** 数学题靠观察规律 — 先手算几个例子找 pattern。不是死记公式，是归纳思维。

---

## 题目 / Problem

🔗 [LeetCode #202](https://leetcode.com/problems/happy-number/) 🟢 Easy
📹 [NeetCode Solution](https://www.youtube.com/watch?v=ljz85bxOYJ0)

**真实类比 / Real-World Analogy:**
想象你在追踪一个病毒传播链。每个节点感染后计算一个新节点。如果链条最终到达 "node 1"（消灭），这是 happy path。如果进入循环 —— 病毒永不消灭。检测循环，就是这道题的核心。

*Track a virus propagation chain — if it reaches node 1, it terminates. If it loops, it spreads forever. Detect the loop.*

**Happy Number 规则:**
1. 把一个数的每位数字平方后相加
2. 重复这个过程
3. 如果最终等于 1 → Happy Number ✅
4. 如果进入循环（永远到不了 1）→ Not Happy ❌

```
19 → 1²+9² = 82 → 8²+2² = 68 → 6²+8² = 100 → 1²+0²+0² = 1 ✅
4  → 4² = 16 → 1²+6² = 37 → 3²+7² = 58 → 5²+8² = 89 → ... → 4 (cycle!)
```

---

## 映射到模版 / Map to Template

**方法1: HashSet (简单直觉)**
```python
def isHappy(n: int) -> bool:
    def sum_of_squares(num: int) -> int:
        total = 0
        while num > 0:
            digit = num % 10      # extract last digit
            total += digit * digit
            num //= 10            # remove last digit
        return total
    
    seen = set()
    while n != 1:
        if n in seen:
            return False          # cycle detected!
        seen.add(n)
        n = sum_of_squares(n)
    return True

# Trace for n=19:
# seen={}, n=19 → n=82
# seen={19}, n=82 → n=68
# seen={19,82}, n=68 → n=100
# seen={19,82,68}, n=100 → n=1
# n==1 → True ✅
```

**方法2: Floyd's Cycle Detection (O(1) space — 模版直接应用)**
```python
def isHappy(n: int) -> bool:
    def sum_sq(x):
        total = 0
        while x:
            total += (x % 10) ** 2
            x //= 10
        return total
    
    slow = n
    fast = sum_sq(n)              # fast starts one step ahead
    
    while fast != 1 and slow != fast:
        slow = sum_sq(slow)       # moves 1 step
        fast = sum_sq(sum_sq(fast))  # moves 2 steps
    
    return fast == 1              # if fast==1, it's happy
```

**复杂度 / Complexity:**
- HashSet: Time O(log n), Space O(log n)
- Floyd's: Time O(log n), Space O(1)

---

## 举一反三 / Pattern Connections

这个 block 的 8 道题都是数学模式，但各自的核心技巧不同：

| 题目 | 核心技巧 |
|------|----------|
| **#202 Happy Number** ← 今天 | Floyd's cycle / HashSet |
| #66 Plus One | Carry propagation (进位) |
| #48 Rotate Image | 先转置再反转 (transpose + reverse) |
| #54 Spiral Matrix | 四方向模拟 + 边界收缩 |
| #73 Set Matrix Zeroes | 用第一行/列做标记位 |
| #50 Pow(x, n) | 快速幂 (fast exponentiation) |
| #43 Multiply Strings | 模拟竖式乘法 |
| #2013 Detect Squares | HashMap 计数 + 枚举对角 |

**关键共性:** 每道题都需要先手算几个例子，从中归纳出规律，然后编码。

---

## 📚 References
- https://leetcode.com/problems/happy-number/ — Problem statement
- https://en.wikipedia.org/wiki/Happy_number — Mathematical background
- https://cs.stackexchange.com/questions/10360/floyds-cycle-detection-algorithm — Floyd's algorithm explained

## 🧒 ELI5
想象一个数字游戏：把数字的每位平方加起来，得到新数，再重复。如果你最终走到 1，你赢了！如果你发现自己走到了以前走过的数，你就困在圈子里出不来了。Floyd 的算法就像两只乌龟在圈子上跑，一只快一只慢，快的一定会追上慢的。

*It's like a number game where you square each digit and add them up. If you reach 1, you win! Floyd's trick: run a slow and fast pointer — if there's a loop, fast will lap slow.*
