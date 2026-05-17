#!/usr/bin/env bash
# ============================================================
# 场景 03: Git Flow 工作流 — 引导练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/simulate-team.sh"

show_title "场景 03: Git Flow 工作流 — 引导练习"

SCENARIO_DIR="/tmp/git-mastery/03-gitflow"

if [[ ! -d "$SCENARIO_DIR/.git" ]]; then
    log_error "场景未初始化，请先运行 setup.sh"
    exit 1
fi

cd "$SCENARIO_DIR"

# ============================================================
# 练习 1: 完整 Git Flow 周期 — Feature 分支
# ============================================================
log_step "练习 1: Git Flow — Feature 分支开发"

log_info "当前分支："
git branch

echo ""
log_info "切换到 develop 分支并开始新的 feature..."
git checkout develop 2>/dev/null || git switch develop

echo ""
log_info "创建 feature/search 功能分支："
git checkout -b feature/search 2>/dev/null || git switch -c feature/search

log_info "在 feature/search 上开发搜索功能..."
cat > js/search.js << 'SEARCHJS'
// TaskFlow 搜索模块

class SearchManager {
    constructor(taskManager) {
        this.taskManager = taskManager;
    }

    search(keyword) {
        if (!keyword) return [];
        const tasks = this.taskManager.getAllTasks();
        return tasks.filter(task =>
            task.title.includes(keyword) ||
            (task.description && task.description.includes(keyword))
        );
    }

    searchByPriority(priority) {
        return this.taskManager.getAllTasks().filter(t => t.priority === priority);
    }
}
SEARCHJS
git add js/search.js
git commit -m "feat: 添加搜索功能" --quiet
log_info "feature/search: feat: 添加搜索功能"

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

pause

# ============================================================
# 练习 2: Feature 合并到 develop
# ============================================================
log_step "练习 2: Git Flow — 合并 Feature 到 develop"

log_info "先合并 feature/login 到 develop..."
git checkout develop 2>/dev/null || git switch develop

echo ""
log_info "使用 --no-ff 合并（保留分支历史）："
log_cmd "git merge --no-ff feature/login -m 'merge: 合并 feature/login 到 develop'"
git merge --no-ff feature/login -m "merge: 合并 feature/login 到 develop" --quiet

log_info "再合并 feature/dashboard 到 develop..."
log_cmd "git merge --no-ff feature/dashboard -m 'merge: 合并 feature/dashboard 到 develop'"
git merge --no-ff feature/dashboard -m "merge: 合并 feature/dashboard 到 develop" --quiet

log_info "最后合并 feature/search 到 develop..."
log_cmd "git merge --no-ff feature/search -m 'merge: 合并 feature/search 到 develop'"
git merge --no-ff feature/search -m "merge: 合并 feature/search 到 develop" --quiet

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_note "注意 --no-ff 创建的合并提交，保留了每个 feature 分支的边界"
log_note "这些合并节点让你可以清楚地看到每个功能的开发轨迹"

# 清理已合并的 feature 分支
git branch -d feature/login feature/dashboard feature/search
log_info "已删除合并完成的 feature 分支"

pause

# ============================================================
# 练习 3: Release 分支 — 发布到 main
# ============================================================
log_step "练习 3: Git Flow — Release 发布流程"

log_info "当前 release/1.0.0 分支已存在，我们来完成它..."
git checkout release/1.0.0 2>/dev/null || git switch release/1.0.0

# 模拟 release 上的 bug 修复
echo "// TaskFlow 任务管理模块 - v1.0.0 修复版
// 修复了任务状态同步问题" | cat - js/task.js > /tmp/tmp_task.js && mv /tmp/tmp_task.js js/task.js
git add js/task.js
git commit -m "fix: 修复任务状态同步问题" --quiet
log_info "release/1.0.0: fix: 修复任务状态同步问题"

echo ""
log_info "将 release/1.0.0 合并到 main（正式发布）："
git checkout main 2>/dev/null || git switch main
log_cmd "git merge --no-ff release/1.0.0 -m 'release: 发布 v1.0.0'"
git merge --no-ff release/1.0.0 -m "release: 发布 v1.0.0" --quiet

log_info "打发布标签："
git tag -a v1.0.0 -m "正式发布 v1.0.0"
log_info "标签 v1.0.0 已创建"

echo ""
log_info "同时将 release 合并回 develop（保持 develop 包含修复）："
git checkout develop 2>/dev/null || git switch develop
git merge --no-ff release/1.0.0 -m "merge: 将 release/1.0.0 修复合并回 develop" --quiet

# 删除 release 分支
git branch -d release/1.0.0
log_info "已删除 release/1.0.0 分支"

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""
log_cmd "git tag"
git tag
echo ""

pause

# ============================================================
# 练习 4: Hotfix — 紧急修复
# ============================================================
log_step "练习 4: Git Flow — Hotfix 紧急修复"

log_info "模拟紧急情况：生产环境发现安全漏洞！"
echo ""
log_info "从 main 创建 hotfix 分支："
git checkout main 2>/dev/null || git switch main
git checkout -b hotfix/security-patch 2>/dev/null || git switch -c hotfix/security-patch

log_info "在 hotfix 分支上修复漏洞..."
cat > backend/security.js << 'SECJS'
// TaskFlow 安全模块 - 紧急修复

class SecurityManager {
    static sanitizeInput(input) {
        if (typeof input !== 'string') return input;
        return input
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#x27;');
    }

    static validateToken(token) {
        return token && token.startsWith('mock-token-');
    }
}
SECJS
git add backend/security.js
git commit -m "hotfix: 修复 XSS 安全漏洞" --quiet
log_info "hotfix/security-patch: hotfix: 修复 XSS 安全漏洞"

echo ""
log_info "将 hotfix 合并到 main："
git checkout main 2>/dev/null || git switch main
git merge --no-ff hotfix/security-patch -m "hotfix: 合并安全补丁到 main" --quiet
git tag -a v1.0.1 -m "紧急修复 v1.0.1"
log_info "标签 v1.0.1 已创建"

echo ""
log_info "同时合并到 develop："
git checkout develop 2>/dev/null || git switch develop
git merge --no-ff hotfix/security-patch -m "hotfix: 合并安全补丁到 develop" --quiet

# 删除 hotfix 分支
git branch -d hotfix/security-patch

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""
log_cmd "git tag"
git tag
echo ""

log_info "Git Flow 完整周期已完成！"
log_note "feature → develop → release → main → hotfix → main + develop"
pause

# ============================================================
# 练习 5: GitHub Flow 体验
# ============================================================
log_step "练习 5: GitHub Flow — 简洁工作流"

log_info "让我们体验更简单的 GitHub Flow..."
log_info "使用模拟团队环境来演示 Pull Request 流程。"

# 设置团队环境（使用独立的子目录名避免冲突）
log_step "设置团队环境"
setup_team "03-gitflow-team"

TEAM_DIR="/tmp/git-mastery/03-gitflow-team"

log_info "Alice 创建功能分支并开发..."
cd "$TEAM_DIR/alice"
git checkout -b feature/notification 2>/dev/null || git switch -c feature/notification

cat > notification.js << 'NOTIFJS'
// TaskFlow 通知模块

class NotificationManager {
    constructor() {
        this.notifications = [];
    }

    add(message, type) {
        this.notifications.push({
            id: Date.now(),
            message,
            type: type || 'info',
            read: false,
            createdAt: new Date().toISOString()
        });
    }

    getUnread() {
        return this.notifications.filter(n => !n.read);
    }

    markAllRead() {
        this.notifications.forEach(n => n.read = true);
    }
}
NOTIFJS
git add notification.js
git commit -m "feat: 添加通知管理模块" --quiet
git push -u origin feature/notification --quiet 2>/dev/null
log_info "Alice 推送了 feature/notification 分支"

echo ""
log_info "Bob 拉取并审查 Alice 的代码..."
cd "$TEAM_DIR/bob"
git fetch origin --quiet 2>/dev/null
git checkout feature/notification 2>/dev/null || git switch feature/notification

log_info "Bob 查看提交日志："
git log --oneline feature/notification --not main

log_info "Bob 审查代码变更："
git diff main...feature/notification --stat

echo ""
log_info "Bob 认为代码质量很好，建议合并！"

log_info "Carol（维护者）合并 PR..."
cd "$TEAM_DIR/carol"
git fetch origin --quiet 2>/dev/null
git checkout main 2>/dev/null || git switch main
git merge --no-ff origin/feature/notification -m "merge: 合并通知功能 (PR #1)" --quiet
git push origin main --quiet 2>/dev/null
log_info "Carol 合并了 PR 并推送到 main"

echo ""
log_info "Alice 和 Bob 同步最新代码..."
cd "$TEAM_DIR/alice"
git checkout main 2>/dev/null || git switch main
git pull origin main --quiet 2>/dev/null
log_info "Alice 已同步"

cd "$TEAM_DIR/bob"
git checkout main 2>/dev/null || git switch main
git pull origin main --quiet 2>/dev/null
log_info "Bob 已同步"

echo ""
log_info "GitHub Flow 流程完成！"
log_note "main → feature 分支 → PR → 审查 → 合并到 main"
log_note "比 Git Flow 简单得多，适合持续部署的项目"

pause

# ============================================================
# 练习总结
# ============================================================
log_step "练习总结"

echo ""
log_info "恭喜！你已完成所有 Git Flow 练习。你学会了："
echo ""
echo "  1. Git Flow 完整周期: feature → develop → release → main"
echo "  2. 使用 --no-ff 保留分支合并历史"
echo "  3. Hotfix 紧急修复: 从 main 创建，合并到 main + develop"
echo "  4. 使用标签标记发布版本"
echo "  5. GitHub Flow 简洁模型: main → feature → PR → merge"
echo "  6. 多人协作的 Pull Request 流程"
echo ""
log_info "下一步：尝试场景 04（Merge vs Rebase）来深入理解合并策略！"
