# 🎨 前端 / Frontend — Day 176 (综合 Synthesis)

> **综合主题 / Synthesis Topic:** React 状态管理全景对比 — useState vs useReducer vs Zustand vs Jotai  
> React State Management Landscape — When to Use What

---

## 🌍 真实场景 / Real Scenario

你在做一个 dashboard，需要管理：用户认证状态、多个 filter 组合、跨组件共享的购物车、以及服务端的 async 数据。用 `useState` 还是上 Redux？

You're building a dashboard managing: auth state, combined filters, cross-component cart, and async server data. `useState` or Redux?

---

## 🏗️ 状态管理决策树 / Decision Tree

```
这是哪类状态？
├── 组件本地 UI 状态（open/close, input value）
│   └── → useState ✅
├── 复杂本地状态（多字段表单、多 action）
│   └── → useReducer ✅
├── 跨组件共享（< 10 组件，简单结构）
│   └── → Context + useReducer ✅
├── 全局状态（大量组件，频繁更新）
│   └── → Zustand / Jotai ✅
└── 服务端数据（fetch, cache, invalidate）
    └── → React Query / SWR ✅
```

---

## 💻 代码对比 / Code Comparison

### useState — 简单计数器

```typescript
function Counter() {
  const [count, setCount] = useState(0);
  return <button onClick={() => setCount(c => c + 1)}>{count}</button>;
}
```

### useReducer — 购物车（多 action）

```typescript
type CartAction = 
  | { type: 'ADD'; item: CartItem }
  | { type: 'REMOVE'; id: string }
  | { type: 'CLEAR' };

function cartReducer(state: CartItem[], action: CartAction): CartItem[] {
  switch (action.type) {
    case 'ADD':    return [...state, action.item];
    case 'REMOVE': return state.filter(i => i.id !== action.id);
    case 'CLEAR':  return [];
  }
}

function Cart() {
  const [cart, dispatch] = useReducer(cartReducer, []);
  // dispatch({ type: 'ADD', item: { id: '1', name: 'Widget' } });
}
```

### Zustand — 全局状态（最少样板代码）

```typescript
import { create } from 'zustand';

interface AuthStore {
  user: User | null;
  login: (user: User) => void;
  logout: () => void;
}

const useAuthStore = create<AuthStore>((set) => ({
  user: null,
  login: (user) => set({ user }),
  logout: () => set({ user: null }),
}));

// 在任意组件使用，无需 Provider！
function Header() {
  const { user, logout } = useAuthStore();
  return user ? <button onClick={logout}>{user.name}</button> : null;
}
```

---

## 🔍 猜猜输出 / Quiz

```typescript
const useStore = create((set) => ({
  count: 0,
  inc: () => set((state) => ({ count: state.count + 1 })),
}));

// Component A calls: inc()
// Component B calls: inc()
// Component C reads: count
// What does C show?
```

**A)** 0 — 每个组件有独立 store  
**B)** 1 — 只算了一次  
**C)** 2 — 两次 inc 都更新全局 store ✅  
**D)** Error — 没有 Provider

> **答案 C。** Zustand store 是模块级单例，不需要 Provider，所有组件共享同一状态。

---

## ❌ vs ✅ 常见错误

```typescript
// ❌ 错误：用 Context 传递高频更新数据（每次更新导致所有消费者重渲）
const CartContext = createContext(cart);  // 100 次/秒更新 → 灾难

// ✅ 正确：高频全局状态用 Zustand（细粒度订阅）
const price = useCartStore(state => state.totalPrice);  // 只在 price 变化时渲染
```

---

## 📚 References
- https://react.dev/learn/managing-state
- https://zustand.docs.pmnd.rs/getting-started/introduction
- https://jotai.org/docs/introduction

## 🧒 ELI5
状态管理就像记事本：小便条（useState）放口袋够了；大项目用活页夹（useReducer）；全公司要看的用公告板（Zustand）——而且 Zustand 不需要先找人批准（no Provider）。
State management is like notepads: a sticky note (useState) works for small stuff; a binder (useReducer) for complex local state; a bulletin board (Zustand) for company-wide info — and Zustand doesn't need a gatekeeper (no Provider needed).
