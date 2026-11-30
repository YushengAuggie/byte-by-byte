# 💻 算法 / Algorithms — #45 Jump Game II (Medium) — Greedy (3/8)

> 🧩 **贪心模式 (3/8)** — 建立在 Day 158 (#55 Jump Game) 的模版基础上

---

🔗 [LeetCode #45](https://leetcode.com/problems/jump-game-ii/) 🟡 Medium | 📹 [NeetCode](https://neetcode.io/problems/jump-game-ii)

---

## 与上一题的关键区别

| | Jump Game (#55) | Jump Game II (#45) |
|--|--|--|
| 问题 | **能否**到达终点？ | **最少几跳**到达终点？ |
| 返回 | bool | int |
| 贪心策略 | 维护最远可达 | 维护当前窗口边界 |

前一题 (Day 159)：只需要维护 `max_reach`，到终点返回 True。  
这一题：需要知道"当前跳"能覆盖多远，到边界时**强制跳一次**。

---

## 🎯 贪心直觉

把每一跳看作一个"窗口"：
```
nums = [2, 3, 1, 1, 4]
         ^
索引:    0  1  2  3  4

第0跳: 站在 index 0, 可以跳到 [1..2]
       窗口 [0..2] 内最远能到: max(1+3, 2+1) = index 4 → 一跳内能到终点
第1跳: 窗口 [1..2] 变成下一跳的起点范围
       到达终点，答案 = 2
```

---

## 🐍 Python 解法（BFS 层次思维）

```python
def jump(nums: list[int]) -> int:
    jumps = 0
    cur_end = 0    # current jump's window end
    far_reach = 0  # farthest we can reach within current window

    for i in range(len(nums) - 1):  # don't need to jump from last
        far_reach = max(far_reach, i + nums[i])  # extend reach

        if i == cur_end:   # exhausted current window → must jump
            jumps += 1
            cur_end = far_reach  # next window starts

            if cur_end >= len(nums) - 1:
                break  # already reached the end

    return jumps

# Trace on [2, 3, 1, 1, 4]:
# i=0: far=max(0, 0+2)=2, i==cur_end(0) → jumps=1, cur_end=2
# i=1: far=max(2, 1+3)=4, i!=cur_end(2)
# i=2: far=max(4, 2+1)=4, i==cur_end(2) → jumps=2, cur_end=4 ≥ 4 → break
# return 2 ✅

# Trace on [2, 3, 0, 1, 4]:  (注意 nums[2]=0)
# i=0: far=max(0,0+2)=2, i==cur_end(0) → jumps=1, cur_end=2
# i=1: far=max(2,1+3)=4, i!=cur_end(2)
# i=2: far=max(4,2+0)=4, i==cur_end(2) → jumps=2, cur_end=4 ≥ 4 → break
# return 2 ✅
```

---

## 📊 复杂度
- Time: **O(n)** — 每个元素访问一次
- Space: **O(1)** — 只用三个变量

---

## 🔄 举一反三 — Greedy 块 (#3/8)

| 题 | 贪心关键 |
|---|---------|
| **#53 MaxSubarray** (1/8) | 负数前缀立刻重置 |
| **#55 Jump Game** (2/8) | 维护 max_reach，能否 ≥ n-1 |
| **#45 Jump Game II** (3/8) | 窗口到边界时强制跳，统计跳数 |
| **#134 Gas Station** (4/8, 下次) | 局部亏损可由后续补偿 |

---

## 📝 Quiz

```json
{"question":"nums=[2,3,0,1,4]，jump()应返回？","options":["1","2","3","4"],"correct_index":1}
```

> 提示：LeetCode #45 保证输入一定可到达终点。上方 trace 已逐步演示了答案。

---

📚 **References**
- [LeetCode #45 官方题解](https://leetcode.com/problems/jump-game-ii/solutions/)
- [NeetCode 视频](https://neetcode.io/problems/jump-game-ii)
- [Greedy Algorithms — CLRS Chapter 16](https://mitpress.mit.edu/books/introduction-algorithms-fourth-edition)

🧒 **ELI5**: 你在石头上跳，每块石头上写着"最多能跳几格"。你想用最少次数跳到终点。每次都在当前"这跳能到的范围"里，找到最远的落脚点，然后跳过去——就像青蛙每次都选视野最远的那块石头。
