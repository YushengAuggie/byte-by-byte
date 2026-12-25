# 🗣️ 软技能 / Soft Skills — Day 178
## Senior/Staff 场景综合：在资源受限时推动平台级基础设施投资

经过 60 个行为面试题，今天综合最难的场景——没有直接权威时，推动需要多团队协作的基础设施升级。

---

### 场景 / Scenario

> "你发现公司各团队的服务都在用五花八门的方式做认证鉴权（JWT 自己实现、session cookie 各写各的）。你想推动统一的 Auth Platform，但这不在你的 OKR 里，也没有专门的 headcount。你会怎么做？"

---

### 为什么这题难 / Why It's Hard

这是 Staff/Principal 工程师最典型的处境：
- 技术上你是对的，但没有人给你授权
- 受益方是所有团队，但没有单一 owner
- 短期看是"别人的问题"，长期是安全风险

---

### STAR Framework

**Situation**: 发现 5 个团队各自实现 auth，存在 token expiry bug、refresh token 竞争条件等不一致问题。审计一次要跨 5 个 codebase。

**Task**: 没有直接权限，只能用影响力推动统一。

**Action**:
1. **先量化痛点**：收集数据。过去 6 个月，auth 相关 bug 多少，oncall 时间多少，各团队重复实现的 LOC 是多少。
2. **写 1-pager RFC**：描述现状、风险、提案（shared auth service + SDK）、migration plan、ROI 估算（人天节省）。
3. **找 anchor team**：找最痛的那个团队做第一个采用者。有了案例，其他团队更容易跟进。
4. **分摊 cost**：提议每团队贡献 0.5 个工程师做 migration，而不是让一个团队承担全部。
5. **让 EM/Director 看到 risk**：把安全风险翻译成合规风险（SOC 2），让非技术决策者也有动力。

**Result**: 两个季度内 3/5 团队完成迁移，auth 相关 oncall 减少 70%，新团队接入 auth 从 2 周降到 1 天。

---

### ❌ Bad vs ✅ Good

❌ "我写了个提案，发出去没人理，就算了。"
→ 没有量化影响，没有找盟友，太早放弃。

✅ "我先找到最痛的团队做 PoC，用真实数据说话，然后扩大到其他团队。"
→ 用证据建立信任，从局部胜利到全局推广。

---

### Senior/Staff Tips

- **平台工作需要销售思维**：你的"用户"是其他工程团队，你要降低他们的 migration cost，不是强迫他们用。
- **把技术风险翻译成业务风险**：安全漏洞 → 数据泄露 → 合规问题 → 罚款。这才是让 VP 点头的语言。
- **先 pull 再 push**：找主动愿意试的团队，而不是从阻力最大的团队开始。

---

### Key Takeaways
1. 量化现状 → RFC 建立共识 → 找 anchor → 扩展
2. 影响力来自数据和案例，不来自职级
3. 把技术问题翻译成不同受众的语言

---

### 📚 References
- https://staffeng.com/guides/being-glue — Tanya Reilly "Being Glue"
- https://lethain.com/how-to-write-rfcs/ — Will Larson on RFCs
- https://www.pragmaticengineer.com/blog/making-the-case-for-technical-projects

### 🧒 ELI5
想象学校五个班级都自己发明不同的点名系统，全乱。你想推一个统一的系统但你不是校长。怎么办？
先找最头痛的班级试用你的系统，证明好用，然后其他班级自然跟着来。别一开始就去找最不情愿的班。
