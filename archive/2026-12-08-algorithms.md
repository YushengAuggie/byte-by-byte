# 💻 算法 / Algorithms — Day 167
## #678 Valid Parenthesis String [Medium] 🟡
### 🧩 贪心模式 (8/8) — 本 Block 收官之作！

---

🧩 **Greedy (8/8)** — building on the template from Days 159-166

这是贪心 Block 的最后一题。前 7 题我们用贪心处理了：
- 子数组最大和 → 局部最优决策
- 跳跃游戏系列 → 维护最远可达
- 加油站 → 全局 total 和局部 min
- 手牌/三元组/分区 → 排序+贪心选择

今天的 `*` 号让贪心产生了**不确定性**，需要用 **range 思维**代替 point 思维 🎯

---

### 📌 题目

🔗 [LeetCode #678](https://leetcode.com/problems/valid-parenthesis-string/) | 🟡 Medium  
📹 [NeetCode 讲解](https://www.youtube.com/watch?v=QhPdNS143Qg)

给定字符串 `s` 只包含 `(`, `)`, `*`。
`*` 可以是 `(` 或 `)` 或空字符串。
判断字符串是否合法。

```
Input: s = "(*)"
Output: true   # * 变成 ) 或空，都合法

Input: s = "(*))"
Output: true   # * 变成 (，整体合法

Input: s = "(**"
Output: true   # * 变成 ) + 空 → ()，合法
```

---

### 🔗 类比模版：point → range

**普通括号问题（无 `*`）：** 维护单个计数器 `balance`

```python
balance = 0
for c in s:
    balance += 1 if c == '(' else -1
    if balance < 0: return False
return balance == 0
```

**有 `*` 号时：** `*` 的不确定性让 `balance` 变成一个**区间 [lo, hi]**

- `lo` = 假设所有 `*` 都是 `)` → 最小可能的 open count
- `hi` = 假设所有 `*` 都是 `(` → 最大可能的 open count

贪心策略：
- `lo < 0` 时 clip 到 0（不能有负 open，实际上 `*` 变空就行了）
- `hi < 0` 时直接 false（即使所有 `*` 都是 `(`，`)`  还是太多）
- 结尾 `lo == 0` 即合法（lo 是悲观估计，能归零说明存在合法方案）

---

### 🐍 Python 解法（含 trace）

```python
def checkValidString(s: str) -> bool:
    lo, hi = 0, 0  # range of possible open-paren count
    
    for c in s:
        if c == '(':
            lo += 1   # definitely +1 open
            hi += 1
        elif c == ')':
            lo -= 1   # definitely -1 open
            hi -= 1
        else:  # '*'
            lo -= 1   # worst case: * is ')'
            hi += 1   # best case:  * is '('
        
        # clip lo: if even worst case is negative, treat as 0
        # (because '*' can be empty string)
        lo = max(lo, 0)
        
        # if even best case can't cover the ')' we've seen → invalid
        if hi < 0:
            return False
    
    return lo == 0  # pessimistic count can reach 0
```

**Trace: `s = "(*)"`**

| 字符 | lo (before clip) | hi | lo (after clip) |
|------|------------------|----|-----------------|
| `(`  | 1                | 1  | 1               |
| `*`  | 0                | 2  | 0               |
| `)`  | -1               | 1  | 0 ← clip        |

结尾 `lo == 0` ✅

**Trace: `s = "(**"`**

| 字符 | lo (before clip) | hi | lo (after clip) |
|------|------------------|----|-----------------|
| `(`  | 1                | 1  | 1               |
| `*`  | 0                | 2  | 0               |
| `*`  | -1               | 3  | 0 ← clip        |

结尾 `lo == 0`... 等等，答案应该是 false？

再仔细看：`s = "(**"` 是合法的！因为 `*` 变 `)` 和空，得到 `()` 或 `(*)`，都合法。这题 `"(**"` 其实是 **true**。

让我重新验证 `"(**"` → `(` + `*→)` + `*→空` = `()` ✅ 对！

**真正的 false 例子：`s = ")"`**

| 字符 | lo (before clip) | hi | lo (after clip) |
|------|------------------|----|-----------------|
| `)`  | -1               | -1 | 0 (但 hi=-1 → return False) |

`hi < 0` → 直接 false ✅

---

### ⏱️ 复杂度

- 时间 O(n) — 一次遍历
- 空间 O(1) — 只有 lo, hi 两个变量

---

### 举一反三：贪心 Block 总结

| 题目 | 贪心核心思路 |
|------|------------|
| #53 Maximum Subarray | Kadane: 局部负数直接丢弃 |
| #55/45 Jump Game I/II | 维护最远可达边界 |
| #134 Gas Station | 总油量 ≥ 0 则有解，从亏损点后重新开始 |
| #846 Hand of Straights | 总是从最小牌开始组牌 |
| #763 Partition Labels | 每个字母最后出现位置决定分区右边界 |
| **#678 Valid Parenthesis String** | **range [lo, hi] 代替 point，悲观/乐观双追踪** |

**贪心的本质：** 每一步做出当前看起来最优的选择，且该选择不会影响后续最优子结构。证明贪心正确性往往比写代码难——用 exchange argument（调换任意两个选择，不会让结果更好）。

---

### 📚 References
- https://leetcode.com/problems/valid-parenthesis-string/
- https://www.youtube.com/watch?v=QhPdNS143Qg
- https://cs.stackexchange.com/questions/59964/how-to-prove-greedy-algorithms

### 🧒 ELI5
想象你在数括号，但有些括号是变形金刚，可以是左括号、右括号或者消失。
与其猜变形金刚变成什么，你同时追踪"如果它们都变坏（右括号）"和"如果都变好（左括号）"两种情况。
最后，只要"最坏情况"能归零，就说明存在一种合法的变法！
