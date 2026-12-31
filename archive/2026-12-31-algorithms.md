# 💻 算法 / Algorithms — Day 179: #48 Rotate Image (Medium)

🧩 **数学与几何模式 (3/8)** — building on the template from Days 177-178

今天是 Math & Geometry 模式组的第 3 题。前两题：
- Day 177: #202 Happy Number — Floyd cycle detection
- Day 178: #66 Plus One — carry propagation

这道题展示数学模式的另一个核心技巧：**原地变换 (In-place transformation)**。

---

## 题目 / Problem

🔗 [LeetCode #48 — Rotate Image](https://leetcode.com/problems/rotate-image/) 🟡 Medium
📹 [NeetCode Video](https://neetcode.io/problems/rotate-matrix)

**问题**：给一个 n×n 的矩阵，将其顺时针旋转 90°，要求**原地操作** (in-place, O(1) extra space)。

```
Input:          Output:
1 2 3           7 4 1
4 5 6    →      8 5 2
7 8 9           9 6 3
```

---

## 🌍 真实类比 / Real-World Analogy

想象你在折纸——你不能复制一张新纸，只能在原纸上操作。图像处理中旋转照片，内存限制下就是这类原地变换。

---

## 💡 核心洞察 / Key Insight

顺时针 90° 旋转 = **先转置 (transpose) + 再左右翻转 (reverse each row)**

```
原矩阵:    转置后:    左右翻转后:
1 2 3      1 4 7      7 4 1
4 5 6  →   2 5 8  →   8 5 2
7 8 9      3 6 9      9 6 3
```

**数学证明**：
旋转后坐标变换: `(i, j) → (j, n-1-i)`
转置: `(i, j) → (j, i)`
左右翻转: `(i, j) → (i, n-1-j)`
组合 = `(i, j) → (j, i) → (j, n-1-i)` ✓

---

## 🐍 Python 解法 + 追踪 / Solution + Trace

```python
def rotate(matrix: list[list[int]]) -> None:
    n = len(matrix)
    
    # Step 1: Transpose (swap across main diagonal)
    for i in range(n):
        for j in range(i + 1, n):  # only upper triangle
            matrix[i][j], matrix[j][i] = matrix[j][i], matrix[i][j]
    
    # Step 2: Reverse each row (left-right flip)
    for row in matrix:
        row.reverse()

# Trace for [[1,2,3],[4,5,6],[7,8,9]]:
# After transpose:
#   [1,4,7]
#   [2,5,8]
#   [3,6,9]
# After reverse each row:
#   [7,4,1]
#   [8,5,2]
#   [9,6,3] ✓
```

**复杂度**：
- Time: O(n²) — 每个元素访问常数次
- Space: O(1) — 原地操作

---

## 🔄 Variation: 逆时针旋转 / Counter-clockwise

逆时针 90° = **先左右翻转 + 再转置**（顺序反过来）

---

## 🔗 举一反三 / Pattern Connections

| 题目 | 核心变换 | 类比 |
|------|---------|------|
| #48 Rotate Image | Transpose + Reverse | 今天 |
| #54 Spiral Matrix | 四向游走边界缩减 | 下题 |
| #73 Set Matrix Zeroes | 用首行首列做标记 | 原地标记技巧 |

**关键技巧汇总**：矩阵原地操作 → 先想有没有能复用的操作（转置/翻转）组合出目标变换。

---

## 📚 References
- [LeetCode #48](https://leetcode.com/problems/rotate-image/)
- [NeetCode Explanation](https://neetcode.io/problems/rotate-matrix)
- [Matrix Rotation Proof (Math StackExchange)](https://math.stackexchange.com/questions/1792826/rotation-of-a-matrix-by-90-degrees)

## 🧒 ELI5
把矩阵想成一块乐高，先沿对角线翻转（左上↔右下），再把每一行反过来，就等于转了 90°。两步走，不需要额外空间。
