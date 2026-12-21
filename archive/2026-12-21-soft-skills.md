# Navigating a Reorg Mid-Project
> Day 174 · Soft Skills Synthesis · 2026-12-21

---

## 🗣️ 软技能 / Soft Skills — 组织重组中的交付领导力 (2 min)

**场景 / Scenario (新题):**

> 你正在领导一个跨团队的基础设施迁移项目（进行到一半），突然公司宣布组织重组：你的团队被拆分，部分成员调去其他组，项目的 sponsor 也换了人。你会怎么做？

> You're midway through a cross-team infrastructure migration when the company announces a reorg: your team is split up, key engineers move to other orgs, and your project sponsor changes. What do you do?

---

### 为什么这个问题重要 / Why This Matters

Reorgs test leadership more than smooth projects do. Interviewers want to see:
1. 你能不能**保住执行动力** without formal authority
2. 你能不能**快速重建信任**（new stakeholders, new peers）
3. 你是否有**系统化的交接/文档习惯**，而不是靠口口相传

---

### STAR 分解

**Situation:**
大型组织中重组是常态。迁移项目尤其脆弱——依赖许多"未文档化的上下文"，这些上下文往往住在人脑里。

**Task:**
作为 TL：同时保住项目交付 AND 重建人员/stakeholder 结构。

**Action (5步):**

1. **立刻开一次 context dump 会议**
   "在同学调走之前，我们花一小时把所有隐性知识变成文档。" 
   → 生成一份 Architecture Decision Record (ADR) + FAQ for the new team

2. **主动 1-1 新 sponsor**（不要等对方来找你）
   带着一页纸的 project brief: 现状、已完成、风险、剩余工作。
   → 新 sponsor 最怕的是"不知道自己接了什么"

3. **重新 scope 评估**
   重组 = 合理的 scope 重谈窗口。与 sponsor 对齐哪些 must-have、哪些 can-slip。

4. **建立新的 working cadence**
   新团队构成 → 重新定义 RACI matrix。别假设原来的 standup/review 节奏自动继承。

5. **给自己和团队缓冲**
   重组期间生产力下降是正常的。公开承认，给 timeline 加 10-20% buffer，而不是悄悄扛着。

**Result:**
"项目在推迟了3周后交付（原计划延误了8周），新 sponsor 在项目完成后把它作为迁移最佳实践案例在全公司分享。"

---

### ❌ Bad vs ✅ Good

| ❌ 常见错误 | ✅ 更好做法 |
|-----------|-----------|
| 等待组织稳定下来再推进 | 在混乱中主动建立秩序 |
| 假设新 sponsor 了解历史背景 | 主动 brief，1页纸讲清楚 |
| 保持原计划不变，默默赶工 | 公开重谈 scope，管理期望 |
| 把重组当借口放慢速度 | 把它当 forcing function 清理技术债 |

---

### Senior/Staff 级别加分点

- **主动建立文档文化**，而不是靠知识孤岛
- 把重组当"重新争取 executive visibility"的机会
- 能区分"值得为之战斗的 scope"和"可以优雅放弃的"
- 重组后第一周：**可见性 > 生产力**（让关键人知道你在）

---

### Key Takeaways

1. **主动出击，不要等** — 新 sponsor 也在焦虑
2. **文档是护城河** — 让隐性知识显性化
3. **Scope 是谈判桌上的筹码** — 重组 = 合理的 reset 窗口
4. **缓冲要提前要** — 事后解释永远比事前申请难

---

### 📚 References

- https://lethain.com/getting-in-the-room/
- https://staffeng.com/guides/staying-aligned-with-authority/
- https://docs.aws.amazon.com/decision-guides/latest/architectural-decision-records-on-aws/index.html

---

### 🧒 ELI5

就像你在搭积木，搭到一半，有人把你的队友换掉了，新来的人不知道你们已经搭好了什么。
你要做的：**先拍张照**（文档），**给新人讲解**（briefing），然后一起继续搭。
不要假设新人跟旧人一样了解情况，也不要因为换人就停工等待。
