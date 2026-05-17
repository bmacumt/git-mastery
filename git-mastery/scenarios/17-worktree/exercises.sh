#!/usr/bin/env bash
# ============================================================
# 场景 17：Git Worktree — 练习脚本
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 17：Git Worktree — 动手练习"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/17-worktree"
cd "$SCENARIO_DIR"

# 确保在 main 分支上
git checkout main --quiet 2>/dev/null || true

# ================================================================
# 练习 1：创建 hotfix 工作树
# ================================================================
log_step "练习 1：创建 hotfix 工作树（同时保持 feature 工作不中断）"

log_info "当前状态：你正在 feature/dashboard 分支开发仪表盘功能..."
log_info "突然收到通知：生产环境出现紧急 Bug！"
echo ""
log_info "你不需要 stash 或停止当前工作，直接创建 worktree："
echo ""

HOTFIX_DIR="$GIT_MASTERY_TMP/17-worktree-hotfix"

log_cmd "git worktree add $HOTFIX_DIR -b hotfix/urgent-login-fix main"
git worktree add "$HOTFIX_DIR" -b hotfix/urgent-login-fix main --quiet

echo ""
log_info "工作树创建成功！"
log_info "  主工作树:  $SCENARIO_DIR (main 分支)"
log_info "  hotfix 树: $HOTFIX_DIR (hotfix/urgent-login-fix 分支)"

echo ""
log_info "验证主工作树仍然完好："
echo "  当前分支: $(git branch --show-current)"
echo "  文件状态:"
git status --short

pause

# ================================================================
# 练习 2：列出所有工作树
# ================================================================
log_step "练习 2：列出所有工作树"

log_cmd "git worktree list"
git worktree list

echo ""
log_info "输出格式说明："
echo "  第一列 — 工作树目录路径"
echo "  第二列 — HEAD 提交的短哈希"
echo "  第三列 — 当前检出的分支名（括号内）"
echo ""

# 也可以在 hotfix 工作树中查看
log_info "在 hotfix 工作树中也可以看到相同的工作树列表："
cd "$HOTFIX_DIR"
echo "  当前目录: $(pwd)"
echo "  当前分支: $(git branch --show-current)"
git worktree list
cd "$SCENARIO_DIR"

pause

# ================================================================
# 练习 3：在两个工作树中独立工作
# ================================================================
log_step "练习 3：在两个工作树中独立修改代码"

# --- 在 hotfix 工作树中修复 bug ---
log_info "在 hotfix 工作树中修复生产 Bug..."
cd "$HOTFIX_DIR"

cat > js/router.js << 'ROUTER_FIX'
// router.js - Route Configuration (Fixed)
const routes = {
  '/': 'home',
  '/tasks': 'tasks',
  '/users': 'users',
  '/login': 'auth/login'
};

// 修复：路由匹配时对 null/undefined 的安全检查
function matchRoute(path) {
  if (!path || typeof path !== 'string') {
    return routes['/'];
  }
  return routes[path] || routes['/'];
}

module.exports = { routes, matchRoute };
ROUTER_FIX

git add js/router.js
git commit -m "fix(router): 修复路由空指针异常

- 添加路由匹配的空值检查
- 新增 matchRoute 函数处理无效路径
- 添加 /login 路由" --quiet

log_info "hotfix 工作树中的提交："
git log --oneline -n 3

# --- 同时在主工作树中继续开发 ---
echo ""
log_info "同时在主工作树中继续开发功能..."
cd "$SCENARIO_DIR"
git checkout feature/dashboard --quiet

cat >> js/dashboard.js << 'DASHBOARD_DEV'

// 统计面板组件（新增）
class StatsPanel {
  constructor() {
    this.metrics = {};
  }
  track(name, value) {
    this.metrics[name] = value;
  }
  getStats() {
    return { ...this.metrics };
  }
}
DASHBOARD_DEV

git add js/dashboard.js
git commit -m "feat(dashboard): 添加统计面板组件" --quiet

log_info "主工作树（feature/dashboard）中的提交："
git log --oneline -n 3

echo ""
log_info "验证两个工作树的独立性："
echo ""
echo "=== hotfix 工作树（hotfix/urgent-login-fix）==="
cd "$HOTFIX_DIR" && git log --oneline -n 3
echo ""
echo "=== 主工作树（feature/dashboard）==="
cd "$SCENARIO_DIR" && git log --oneline -n 3

echo ""
log_note "两个工作树完全独立，互不影响！"

pause

# ================================================================
# 练习 4：合并 hotfix 到 main
# ================================================================
log_step "练习 4：合并 hotfix 到 main 并推送"

cd "$SCENARIO_DIR"
git checkout main --quiet

log_info "将 hotfix 合并到 main..."
log_cmd "git merge hotfix/urgent-login-fix"
git merge hotfix/urgent-login-fix --no-ff -m "Merge hotfix/urgent-login-fix — 修复生产环境路由空指针异常" --quiet

echo ""
log_info "合并后的 main 分支："
git log --oneline --graph -n 6

echo ""
log_info "验证：修复已包含在 main 中"
git log --oneline --grep="fix(router)" -n 1

pause

# ================================================================
# 练习 5：删除 hotfix 工作树
# ================================================================
log_step "练习 5：删除 hotfix 工作树"

log_info "hotfix 已经合并，不再需要工作树了"
echo ""

log_cmd "git worktree list"
git worktree list

echo ""
log_cmd "git worktree remove $HOTFIX_DIR"
git worktree remove "$HOTFIX_DIR" --quiet 2>/dev/null || {
    cd "$SCENARIO_DIR"
    git worktree remove "$HOTFIX_DIR" --quiet
}

echo ""
log_cmd "git worktree list"
git worktree list

echo ""
log_info "删除已合并的特性分支..."
git branch -d hotfix/urgent-login-fix --quiet 2>/dev/null || true

log_info "工作树已删除，分支已清理"

pause

# ================================================================
# 练习 6：完整模拟 — 紧急生产 Bug 修复
# ================================================================
log_step "练习 6：完整模拟 — 紧急生产 Bug 修复流程"

echo ""
log_info "=== 场景背景 ==="
echo "你正在 feature/dashboard 分支开发仪表盘功能（已进行到一半）。"
echo "突然接到紧急通知：生产环境的存储模块有数据丢失 Bug！"
echo ""

# 当前在 feature/dashboard
git checkout feature/dashboard --quiet
log_info "1. 当前在 feature/dashboard 分支，工作目录中有未提交的更改..."

# 模拟未完成的工作
cat >> js/dashboard.js << 'WIP_CODE'

// 拖拽功能（进行中...）
class DragManager {
  constructor() {
    this.isDragging = false;
    // TODO: 还没实现完...
  }
}
WIP_CODE

echo "  dashboard.js 中有未完成的拖拽功能代码"
git diff --stat

echo ""
log_info "2. 收到紧急 Bug 通知！创建 worktree 而不停下当前工作..."

URGENT_DIR="$GIT_MASTERY_TMP/17-worktree-urgent"
git worktree add "$URGENT_DIR" -b hotfix/data-loss main --quiet
log_info "   工作树创建完成: $URGENT_DIR"

echo ""
log_info "3. 在 hotfix 工作树中修复数据丢失 Bug..."
cd "$URGENT_DIR"

cat > js/store.js << 'STORE_FIX'
// store.js - Data Store (Fixed)
class Store {
  constructor() {
    this.data = {};
    this.listeners = [];
  }

  set(key, value) {
    // 修复：深拷贝防止引用被外部修改导致数据丢失
    this.data[key] = JSON.parse(JSON.stringify(value));
    this.notify(key);
  }

  get(key) {
    // 修复：返回副本防止外部直接修改
    const value = this.data[key];
    return value !== undefined ? JSON.parse(JSON.stringify(value)) : undefined;
  }

  // 新增：批量操作（原子性）
  batchSet(entries) {
    const backup = JSON.parse(JSON.stringify(this.data));
    try {
      entries.forEach(([key, value]) => {
        this.data[key] = JSON.parse(JSON.stringify(value));
      });
      Object.keys(this.data).forEach(key => this.notify(key));
    } catch (e) {
      this.data = backup;
      throw new Error('Batch operation failed, data rolled back');
    }
  }

  notify(key) {
    this.listeners.forEach(fn => fn(key, this.data[key]));
  }

  onChange(fn) {
    this.listeners.push(fn);
  }
}
module.exports = Store;
STORE_FIX

git add js/store.js
git commit -m "fix(store): 修复数据丢失问题

- 使用深拷贝防止引用被外部修改
- get 方法返回副本防止直接篡改
- 新增 batchSet 批量操作（带回滚）
- 添加变更通知机制" --quiet

echo ""
log_info "4. 验证修复..."

cd "$SCENARIO_DIR"
git checkout main --quiet

git merge hotfix/data-loss --no-ff -m "Merge hotfix/data-loss — 修复生产环境数据丢失 Bug" --quiet

echo "  修复已合并到 main"

echo ""
log_info "5. 回到 feature/dashboard 继续开发..."
git checkout feature/dashboard --quiet
echo "  dashboard.js 中的拖拽功能代码仍然完好！"
git diff --stat || echo "  (没有未暂存的更改)"

echo ""
log_info "6. 清理 hotfix 工作树..."
cd "$SCENARIO_DIR"
git worktree remove "$URGENT_DIR" --quiet 2>/dev/null || true
git branch -d hotfix/data-loss --quiet 2>/dev/null || true
log_info "   hotfix 工作树和分支已清理"

echo ""
log_info "最终工作树列表："
git worktree list

echo ""
separator
log_info "所有练习完成！"
echo ""
log_note "总结："
echo "  1. git worktree add 创建新的工作树，不需要 stash 或 clone"
echo "  2. git worktree list 查看所有工作树"
echo "  3. 每个工作树有独立的工作目录和索引，互不影响"
echo "  4. 不能在两个工作树中检出同一个分支"
echo "  5. git worktree remove 清理不再需要的工作树"
echo "  6. Worktree 是处理紧急修复的最佳方案 — 不中断当前工作"
