# 💻 算法 / Algorithms — Day 178
## #66 Plus One (Easy) — Math & Geometry (2/8)

🧩 **数学与几何模式 (2/8)** — building on the template from Day 177 (#202 Happy Number)

这个 block 的核心洞察：**数学题靠观察规律，先手算几个例子找 pattern**。
Happy Number 用了 Floyd 判圈；Plus One 用的是**进位传播**——同样是"观察数字变换规律"的思路。

---

🔗 [LeetCode #66](https://leetcode.com/problems/plus-one/) 🟢 Easy | 📹 [NeetCode](https://neetcode.io/problems/plus-one)

---

### 现实类比 / Real-World Analogy

想象你是一台老式加油泵的里程表：99999 + 1 = 100000。
进位从最低位一路往左冒泡，遇到非9的位就停下。
You're a odometer: carry bubbles left until it hits a non-9 digit or falls off the end.

---

### 题目理解 / Problem

给定一个数组表示的非负整数（digits[0] 是最高位），加1后返回新数组。
```
[1,2,3] → [1,2,4]
[1,2,9] → [1,3,0]
[9,9,9] → [1,0,0,0]
```

---

### 和 Happy Number 的联系 / Pattern Variation

Happy Number (#202) → 对数字反复变换，检测 cycle
Plus One (#66)      → 对数字做一次加法，处理进位传播

**同一模式，不同操作**：数学题都需要先把"变换规则"想清楚再写代码。

---

### 解法 / Solution

```python
def plusOne(digits: list[int]) -> list[int]:
    # Traverse from right to left; propagate carry
    for i in range(len(digits) - 1, -1, -1):
        if digits[i] < 9:
            digits[i] += 1
            return digits          # carry stops here
        digits[i] = 0              # digit was 9, becomes 0, carry continues
    
    # All digits were 9: [9,9,9] → [1,0,0,0]
    return [1] + digits
```

**Trace: [1, 9, 9]**
```
i=2: digits[2]=9 → set 0, carry → [1,9,0]
i=1: digits[1]=9 → set 0, carry → [1,0,0]
i=0: digits[0]=1 < 9 → +1, return → [2,0,0]
```

**Trace: [9, 9]**
```
i=1: 9→0 carry
i=0: 9→0 carry
loop ends → [1] + [0,0] = [1,0,0]
```

---

### 复杂度 / Complexity
- Time: O(n) — worst case traverse all digits
- Space: O(1) in-place, O(n) for the edge case of all 9s (new array)

---

### 举一反三 / Same Pattern Block

| # | 题目 | 核心操作 |
|---|------|---------|
| #202 | Happy Number | 数字变换 + Floyd 判圈 |
| **#66** | **Plus One** | **进位传播** |
| #48 | Rotate Image | 转置 + 翻转 |
| #54 | Spiral Matrix | 四方向循环收缩 |
| #50 | Pow(x, n) | 快速幂，分治 |

**共同点**：先手算 2-3 个例子，找出操作的"终止条件"和"边界 case"。

---

### Quiz
```json
{"question":"plusOne([9,9,9]) returns:","options":["[1,0,0,0]","[0,0,0,1]","[9,9,9,1]","[1,9,9,9]"],"correct_index":0}
```

---

### 📚 References
- https://leetcode.com/problems/plus-one/
- https://neetcode.io/problems/plus-one

### 🧒 ELI5
你有个数 [1,9,9]，往上加1：
- 个位9+1=10，写0，进1
- 十位9+1=10，写0，进1
- 百位1+1=2，停！
结果 [2,0,0]。就像你小时候学的竖式加法，从右往左进位。
