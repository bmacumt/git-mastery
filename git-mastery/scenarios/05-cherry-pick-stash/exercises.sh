#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 05: Cherry-pick、Stash、Revert、Reset — 练习
# ============================================================

SCENARIO_DIR="/tmp/git-mastery/05-cherry-pick-stash"
cd "$SCENARIO_DIR"

show_title "场景 05: Cherry-pick、Stash、Revert 与 Reset"

# ============================================================
# 练习一: Cherry-pick — 从 develop 挑选 bug 修复提交
# ============================================================
log_step "练习一: Cherry-pick — 从 develop 分支挑选 bug 修复"

log_info "当前在 main 分支，让我们查看 develop 分支的提交"
log_info "我们需要找到 'fix: 修复初始化时未加载用户偏好的问题' 这个提交"

echo ""
log_info "查看 develop 分支的日志:"
git log develop --oneline --not main

echo ""
BUGFIX_HASH=$(git log develop --oneline --not main | grep "fix: 修复初始化" | awk '{print $1}')
log_info "找到 bug 修复提交: $BUGFIX_HASH"

echo ""
log_step "执行 cherry-pick"
log_info "$ git cherry-pick $BUGFIX_HASH"
git cherry-pick "$BUGFIX_HASH" --quiet

echo ""
log_info "Cherry-pick 成功! 查看最新提交:"
git log --oneline -3

echo ""
log_note "cherry-pick 将 develop 上的 bug 修复精确地应用到了 main 分支"
log_note "注意: cherry-pick 创建了新的提交（新的 hash），而不是移动了原提交"
pause

# ============================================================
# 练习二: Stash — 保存和恢复工作进度
# ============================================================
log_step "练习二: Stash — 保存和恢复工作进度"

log_info "假设你正在 main 分支上开发新功能，写到一半需要切到 develop 分支"

echo ""
log_step "步骤 1: 创建未完成的工作"
cat >> js/app.js << 'EOF'

// 新功能: 深色模式（未完成）
function toggleDarkMode() {
  document.body.classList.toggle('dark');
  // TODO: 保存用户偏好到 localStorage
}
EOF
log_info "已在 js/app.js 中添加了未完成的深色模式代码"

echo ""
log_step "步骤 2: 保存当前工作到 stash"
log_info "$ git stash save 'WIP: 深色模式功能'"
git stash save "WIP: 深色模式功能"

echo ""
log_info "查看 stash 列表:"
git stash list

echo ""
log_info "工作目录现在是干净的:"
git status --short

echo ""
log_step "步骤 3: 切换到 develop 分支做些事情"
git checkout develop --quiet
log_info "已在 develop 分支上"

echo ""
log_step "步骤 4: 切回 main 并恢复工作"
git checkout main --quiet
log_info "$ git stash pop"
git stash pop

echo ""
log_info "工作已恢复! 查看文件末尾:"
tail -5 js/app.js

echo ""
log_info "stash 列表现在为空:"
git stash list 2>/dev/null || log_info "(无 stash)"

echo ""
log_note "stash save: 保存当前更改到栈中"
log_note "stash list: 查看所有保存的 stash"
log_note "stash pop:  恢复并删除最新的 stash"
log_note "stash apply: 恢复但保留 stash（可在多个分支使用）"
log_note "stash drop: 删除指定的 stash"
pause

# ============================================================
# 练习三: Revert — 安全撤销已推送的提交
# ============================================================
log_step "练习三: Revert — 安全撤销包含敏感信息的提交"

log_info "假设我们发现在提交中包含了数据库连接字符串等敏感信息"
log_info "该提交已经被推送到远程仓库，不能使用 reset"

echo ""
log_info "查找包含敏感信息的提交:"
BAD_COMMIT=$(git log --oneline --all | grep "包含敏感信息" | awk '{print $1}')
log_info "找到问题提交: $BAD_COMMIT"

echo ""
log_info "当前 server.js 包含硬编码的数据库连接字符串:"
grep -n "password123" backend/server.js || true

echo ""
log_step "执行 git revert"
log_info "$ git revert $BAD_COMMIT"
git revert "$BAD_COMMIT" --no-edit --quiet

echo ""
log_info "revert 成功! 查看最新提交:"
git log --oneline -3

echo ""
log_info "检查 server.js — 敏感信息已被移除:"
cat backend/server.js

echo ""
log_note "revert 创建了一个新的提交来撤销之前的更改"
log_note "原始提交仍在历史中，不会影响其他协作者"
log_note "这是撤销已推送提交的正确方式（不会改写历史）"
pause

# ============================================================
# 练习四: Reset — 三种重置模式对比
# ============================================================
log_step "练习四: Reset — 理解 --soft, --mixed, --hard 三种模式"

# 先准备一些提交用于 reset 练习
log_info "为这个练习准备一些新提交..."

create_commit "docs/README.md" "# 项目说明

这是一个任务管理应用。

## 功能
- 用户管理
- 任务管理
- 深色模式（开发中）" "docs: 添加项目说明文档"

create_commit "js/config.js" "// 应用配置
const config = {
  appName: '任务管理',
  version: '1.0.0',
  apiBase: '/api/v1'
};

module.exports = config;" "feat: 添加应用配置"

create_commit "js/api.js" "// API 模块
function fetchTasks() {
  return fetch('/api/v1/tasks');
}

function fetchUsers() {
  return fetch('/api/v1/users');
}

module.exports = { fetchTasks, fetchUsers };" "feat: 添加 API 模块"

echo ""
log_info "当前提交历史（最后5个）:"
git log --oneline -5

RESET_BASE=$(git log --oneline -4 | tail -1 | awk '{print $1}')
log_info "我们将以 $RESET_BASE 为基准进行 reset 实验"

# --- 4a: git reset --soft ---
echo ""
log_step "4a: git reset --soft HEAD~2"
log_info "重置前 HEAD 指向最新提交，暂存区和工作目录保持不变"
log_info "reset --soft 只移动 HEAD 指针"

git log --oneline -3 > /tmp/reset_before.txt
log_info "重置前最新3个提交:"
cat /tmp/reset_before.txt

echo ""
git reset --soft HEAD~2

log_info "重置后状态:"
echo "  HEAD 位置: $(git log --oneline -1)"
echo "  暂存区状态:"
git status --short

echo ""
log_note "--soft 效果: HEAD 回退了 2 个提交"
log_note "但更改仍在暂存区（绿色状态），可以立即重新提交"

# --- 4b: 重新提交以继续下一实验 ---
git commit -m "feat: 添加配置和API模块" --quiet

# --- 4c: git reset --mixed ---
echo ""
log_step "4b: git reset --mixed HEAD~1（默认模式）"
log_info "reset --mixed 移动 HEAD 并重置暂存区，但保留工作目录"

git log --oneline -3 > /tmp/reset_before2.txt
log_info "重置前最新3个提交:"
cat /tmp/reset_before2.txt

echo ""
git reset --mixed HEAD~1

log_info "重置后状态:"
echo "  HEAD 位置: $(git log --oneline -1)"
echo "  文件状态:"
git status --short

echo ""
log_note "--mixed 效果: HEAD 回退 1 个提交"
log_note "更改回到工作目录但未暂存（红色状态）"
log_note "需要 git add 后才能提交"

# --- 重新提交以继续下一实验 ---
git add js/api.js
git commit -m "feat: 添加 API 模块" --quiet

# --- 4d: git reset --hard ---
echo ""
log_step "4c: git reset --hard HEAD~1"
log_warn "⚠ --hard 会丢失所有未提交的更改!"

git log --oneline -3 > /tmp/reset_before3.txt
log_info "重置前最新3个提交:"
cat /tmp/reset_before3.txt

echo ""
git reset --hard HEAD~1

log_info "重置后状态:"
echo "  HEAD 位置: $(git log --oneline -1)"
echo "  工作目录状态:"
git status --short

echo ""
log_note "--hard 效果: HEAD 回退，暂存区和工作目录全部重置"
log_note "文件更改完全丢失（除非之前有提交，可通过 reflog 恢复）"

echo ""
separator
show_title "练习完成!"

log_info "本场景学习了:"
echo "  1. cherry-pick — 从其他分支精准挑选提交"
echo "  2. stash       — 临时保存和恢复工作进度"
echo "  3. revert      — 安全撤销已推送的提交（创建反向提交）"
echo "  4. reset       --soft/--mixed/--hard 三种重置模式"
echo ""
log_note "运行 cleanup.sh 清理本场景"
