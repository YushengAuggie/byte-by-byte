🎨 **前端 / Frontend — Day 163 (综合篇)**

## React 状态管理全景：从 useState 到 Zustand，何时用什么？
## React State Management Panorama: From useState to Zustand, When to Use What?

> **综合领域 / Synthesis:** useState · useReducer · Context · Zustand · Server State

---

### 🎯 现实场景 / Real Scenario

你在做一个 SaaS dashboard，有以下状态需要管理：
- 当前登录用户信息（全局）
- 侧边栏展开/收起（本地 UI）
- 服务器数据（API 返回的项目列表）
- 表单临时状态（新建项目弹窗）

用同一个方案管理所有这些 → 过度工程。

---

### 🗺️ 状态分类框架 / State Classification Framework

```
              LOCAL ◄──────────────────────► GLOBAL
                │                               │
                │   UI state (open/close)       │   User session
                │   Form input temp state       │   Auth token
                │   Hover / focus state         │   Theme
                │                               │
              EPHEMERAL ◄────────────────── PERSISTENT
                │                               │
                │                               │
              CLIENT ◄──────────────────── SERVER
                        Server State lives here:
                        - API responses
                        - Pagination, loading, errors
```

---

### 🛠️ 四层工具选择 / Four-Layer Tool Selection

#### Layer 1: 组件本地状态 → `useState` / `useReducer`

```tsx
// useState — simple, one value
const [isOpen, setIsOpen] = useState(false);

// useReducer — multiple related fields, complex transitions
type State = { count: number; status: 'idle' | 'loading' | 'error' };
type Action = { type: 'increment' } | { type: 'setLoading' };

const reducer = (state: State, action: Action): State => {
  switch (action.type) {
    case 'increment': return { ...state, count: state.count + 1 };
    case 'setLoading': return { ...state, status: 'loading' };
    default: return state;
  }
};
```

**用 useReducer 当 / Use useReducer when:**
- 状态有 3+ 相关字段
- 状态转换有明确的业务含义
- 下一状态依赖当前状态

#### Layer 2: 跨层级传递 → `Context`

```tsx
// ✅ Good: infrequently-changing global data (theme, user, locale)
const ThemeContext = createContext<'light' | 'dark'>('light');

// ❌ Bad: high-frequency updates (every keystroke, mouse move)
// Context re-renders ALL consumers on every change
```

#### Layer 3: 客户端全局状态 → `Zustand`

```tsx
import { create } from 'zustand';

interface SidebarStore {
  isExpanded: boolean;
  toggle: () => void;
}

const useSidebarStore = create<SidebarStore>((set) => ({
  isExpanded: true,
  toggle: () => set((state) => ({ isExpanded: !state.isExpanded })),
}));

// Usage: only re-renders if isExpanded changes
const { isExpanded, toggle } = useSidebarStore();
```

**Zustand vs Context:**
- Context: 适合低频更新的"配置"类数据
- Zustand: 适合需要细粒度订阅、高频更新的交互状态

#### Layer 4: 服务器状态 → `React Query / SWR`

```tsx
// Server state has unique challenges: caching, invalidation, background refresh
import { useQuery, useMutation } from '@tanstack/react-query';

const { data: projects, isLoading } = useQuery({
  queryKey: ['projects'],
  queryFn: fetchProjects,
  staleTime: 5 * 60 * 1000, // 5 min
});

// Automatically handles: loading, error, caching, refetch on focus
```

---

### 🧭 决策树 / Decision Tree

```
Is the state only used in this component?
  YES → useState / useReducer
  NO ↓
Is it server data (from API)?
  YES → React Query / SWR
  NO ↓
Is it low-frequency global config (theme, user)?
  YES → Context
  NO ↓
Is it high-frequency or needs selective subscription?
  YES → Zustand / Jotai
```

---

### ❌ vs ✅ 常见错误

```tsx
// ❌ Bad: putting everything in one global store
const useAppStore = create(() => ({
  user: null,
  projects: [],        // server state in Zustand = no caching
  sidebarOpen: true,
  theme: 'light',
  formDraft: {},       // ephemeral UI state in global store = overkill
}));

// ✅ Good: right tool for right state
// useState → formDraft
// Context → theme, user
// Zustand → sidebarOpen
// React Query → projects
```

---

### 📚 References
- https://react.dev/learn/managing-state — React official state guide
- https://tkdodo.eu/blog/practical-react-query — Practical React Query (TkDodo)
- https://zustand-demo.pmnd.rs/ — Zustand docs

### 🧒 ELI5
你家有不同的"记忆"：便利贴（本地），冰箱白板（全局配置），购物清单APP（服务器数据）。用同一个地方记所有东西反而更乱。
Your home has different "memories": sticky notes (local), whiteboard (global config), shopping app (server data). Using one place for everything makes it worse.
