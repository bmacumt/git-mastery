#!/usr/bin/env bash
# ============================================================
# 场景 02: 分支管理 — 引导练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 02: 分支管理 — 引导练习"

SCENARIO_DIR="/tmp/git-mastery/02-branching"

if [[ ! -d "$SCENARIO_DIR/.git" ]]; then
    log_error "场景未初始化，请先运行 setup.sh"
    exit 1
fi

cd "$SCENARIO_DIR"

# ============================================================
# 练习 1: 创建和列出分支
# ============================================================
log_step "练习 1: 创建和列出分支"

log_info "查看当前分支："
echo ""
log_cmd "git branch"
echo ""
git branch
echo ""

log_info "创建 feature/login 分支："
echo ""
log_cmd "git branch feature/login"
git branch feature/login

log_info "创建 feature/dashboard 分支："
echo ""
log_cmd "git branch feature/dashboard"
git branch feature/dashboard

log_info "再次查看所有分支："
echo ""
log_cmd "git branch"
echo ""
git branch
echo ""

log_note "* 号表示当前所在的分支（HEAD 指向的分支）"
pause

# ============================================================
# 练习 2: 切换分支并进行提交
# ============================================================
log_step "练习 2: 切换分支并进行提交"

log_info "切换到 feature/login 分支："
echo ""
log_cmd "git switch feature/login"
git switch feature/login
echo ""

log_info "确认当前分支："
echo ""
log_cmd "git branch"
echo ""
git branch
echo ""

log_info "在 feature/login 分支上添加登录功能..."
cat > js/login.js << 'LOGINJS'
// TaskFlow 登录模块

class LoginManager {
    constructor() {
        this.storageKey = 'taskflow-session';
    }

    login({ email, password }) {
        // 模拟登录逻辑
        if (email && password) {
            const session = {
                user: email,
                token: 'mock-token-' + Date.now(),
                loginAt: new Date().toISOString()
            };
            localStorage.setItem(this.storageKey, JSON.stringify(session));
            return { success: true, session };
        }
        return { success: false, error: '邮箱和密码不能为空' };
    }

    logout() {
        localStorage.removeItem(this.storageKey);
    }

    isLoggedIn() {
        return !!localStorage.getItem(this.storageKey);
    }

    getCurrentSession() {
        const data = localStorage.getItem(this.storageKey);
        return data ? JSON.parse(data) : null;
    }
}
LOGINJS
git add js/login.js
git commit -m "feat: 添加登录管理模块" --quiet
log_info "提交了登录功能"

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_note "注意：feature/login 分支比 main 多了一个提交！"
pause

# ============================================================
# 练习 3: 切换到另一个分支并行开发
# ============================================================
log_step "练习 3: 并行分支开发"

log_info "切换到 feature/dashboard 分支："
echo ""
log_cmd "git switch feature/dashboard"
git switch feature/dashboard
echo ""

log_info "在 feature/dashboard 上开发仪表盘功能..."
cat > js/dashboard.js << 'DASHBOARDJS'
// TaskFlow 仪表盘模块

class DashboardManager {
    constructor(taskManager) {
        this.taskManager = taskManager;
    }

    renderOverview() {
        const stats = this.taskManager.getStats ? this.taskManager.getStats() : { total: 0 };
        return {
            totalTasks: stats.total || 0,
            message: '仪表盘加载完成'
        };
    }

    renderRecentActivity() {
        return [];
    }

    renderCharts() {
        return { type: 'placeholder', message: '图表功能开发中' };
    }
}
DASHBOARDJS
git add js/dashboard.js
git commit -m "feat: 添加仪表盘模块" --quiet
log_info "提交了仪表盘功能"

echo ""
log_info "现在在 feature/dashboard 上再添加一个提交..."
echo "
// 仪表盘工具函数
function formatDashboardDate(date) {
    return new Date(date).toLocaleDateString('zh-CN');
}" >> js/dashboard.js
git add js/dashboard.js
git commit -m "feat: 添加仪表盘工具函数" --quiet

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_note "现在有两条分支从同一个点分叉！"
log_note "feature/login 有 1 个新提交，feature/dashboard 有 2 个新提交"
pause

# ============================================================
# 练习 4: 分支命名规范练习
# ============================================================
log_step "练习 4: 分支命名规范"

log_info "创建符合命名规范的分支..."

# 创建 bugfix 分支
git switch main 2>/dev/null || true
git switch -c bugfix/fix-task-deletion
log_info "创建了 bugfix/fix-task-deletion"

# 创建 hotfix 分支
git switch main 2>/dev/null || true
git switch -c hotfix/critical-security-patch
log_info "创建了 hotfix/critical-security-patch"

# 创建 release 分支
git switch main 2>/dev/null || true
git switch -c release/1.0.0
log_info "创建了 release/1.0.0"

echo ""
log_info "所有分支："
echo ""
log_cmd "git branch"
echo ""
git branch
echo ""

log_info "分支命名回顾："
echo "  feature/*    — 新功能开发"
echo "  bugfix/*     — Bug 修复"
echo "  hotfix/*     — 紧急线上修复"
echo "  release/*    — 发布准备"
pause

# ============================================================
# 练习 5: 删除分支
# ============================================================
log_step "练习 5: 删除分支"

log_info "先切回 main 分支（不能删除当前所在分支）..."
git switch main

echo ""
log_info "尝试用 -d 删除已合并的分支 release/1.0.0..."
log_cmd "git branch -d release/1.0.0"
git branch -d release/1.0.0
log_info "成功删除！（因为 release/1.0.0 没有新提交，已与 main 合并）"

echo ""
log_info "尝试用 -d 删除未合并的分支 feature/login..."
log_cmd "git branch -d feature/login"
if git branch -d feature/login 2>/dev/null; then
    log_info "已删除"
else
    log_warn "Git 拒绝删除！因为 feature/login 有未合并的提交"
    log_info "如果确定要删除，使用 -D（大写）强制删除："
    echo ""
    log_cmd "git branch -D feature/login"
    git branch -D feature/login
    log_info "强制删除成功！但丢失了 feature/login 的提交"
fi

echo ""
log_info "剩余分支："
echo ""
git branch
echo ""

log_note "-d (小写): 安全删除，只删除已合并的分支"
log_note "-D (大写): 强制删除，会丢失未合并的修改"
pause

# ============================================================
# 练习 6: 观察分支关系
# ============================================================
log_step "练习 6: 观察完整的分支拓扑"

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_info "使用 -v 查看分支及其最后一次提交："
echo ""
log_cmd "git branch -v"
echo ""
git branch -v
echo ""

log_info "使用 -vv 查看详细的跟踪关系："
echo ""
log_cmd "git branch -vv"
echo ""
git branch -vv
echo ""

# ============================================================
# 练习总结
# ============================================================
log_step "练习总结"

echo ""
log_info "恭喜！你已完成所有分支管理练习。你学会了："
echo ""
echo "  1. 使用 git branch 列出和创建分支"
echo "  2. 使用 git switch 切换分支"
echo "  3. 在多个分支上进行并行开发"
echo "  4. 使用规范的分支命名"
echo "  5. 安全删除分支（-d）和强制删除（-D）"
echo "  6. 使用 git log --graph 查看分支拓扑"
echo ""
log_info "下一步：尝试场景 03（Git Flow 工作流）来学习团队协作流程！"
