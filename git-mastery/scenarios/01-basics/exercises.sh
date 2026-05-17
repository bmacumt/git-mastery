#!/usr/bin/env bash
# ============================================================
# 场景 01: Git 基础 — 引导练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 01: Git 基础 — 引导练习"

SCENARIO_DIR="/tmp/git-mastery/01-basics"

if [[ ! -d "$SCENARIO_DIR/.git" ]]; then
    log_error "场景未初始化，请先运行 setup.sh"
    exit 1
fi

cd "$SCENARIO_DIR"

# ============================================================
# 练习 1: 修改文件并查看状态
# ============================================================
log_step "练习 1: 修改文件并查看状态"

log_info "让我们修改 css/style.css 文件，添加新的样式..."
echo "
/* 新增：统计面板样式 */
#stats {
    margin-top: 2rem;
    padding: 1rem;
    background: white;
    border-radius: 8px;
    box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

.stat-item {
    display: inline-block;
    width: 120px;
    text-align: center;
    padding: 0.5rem;
}

.stat-number {
    font-size: 2rem;
    font-weight: bold;
    color: #3498db;
}" >> css/style.css

log_info "现在运行 git status 查看状态："
echo ""
log_cmd "git status"
echo ""
git status
echo ""

pause

log_info "使用 -s 标志查看简洁输出："
echo ""
log_cmd "git status -s"
echo ""
git status -s
echo ""

log_note "M 标记表示文件已修改但未暂存（Modified）"
pause

# ============================================================
# 练习 2: 暂存部分修改
# ============================================================
log_step "练习 2: 暂存部分修改"

log_info "让我们再创建一个新文件并修改另一个文件..."

# 创建新文件
echo "// TaskFlow 统计模块
class StatsManager {
    constructor(taskManager) {
        this.taskManager = taskManager;
    }

    renderStats() {
        const stats = this.taskManager.getStats();
        return stats;
    }
}" > js/stats.js

# 修改 app.js
echo "
// 新增：统计面板渲染
function renderStats(taskManager) {
    const stats = taskManager.getStats();
    console.log('统计信息:', stats);
}" >> js/app.js

echo ""
log_cmd "git status -s"
echo ""
git status -s
echo ""

log_info "暂存 style.css 和 stats.js（不暂存 app.js）..."
git add css/style.css js/stats.js

echo ""
log_cmd "git status -s"
echo ""
git status -s
echo ""

log_note "注意：css/style.css 和 js/stats.js 在左侧（暂存区）显示为已修改"
log_note "而 js/app.js 在右侧（工作区）显示为已修改但未暂存"
pause

# ============================================================
# 练习 3: 查看差异（diff）
# ============================================================
log_step "练习 3: 查看差异"

log_info "查看已暂存但未提交的修改（暂存区 vs 仓库）："
echo ""
log_cmd "git diff --staged"
echo ""
git diff --staged css/style.js 2>/dev/null || git diff --staged
echo ""

pause

log_info "查看未暂存的修改（工作区 vs 暂存区）："
echo ""
log_cmd "git diff"
echo ""
git diff
echo ""

log_note "git diff --staged 显示即将被提交的内容"
log_note "git diff 显示尚未暂存的修改"
pause

# ============================================================
# 练习 4: 撤销暂存
# ============================================================
log_step "练习 4: 撤销暂存"

log_info "假设你发现 css/style.css 的修改还不完善，想要撤销暂存..."
echo ""
log_cmd "git restore --staged css/style.css"
git restore --staged css/style.css

echo ""
log_cmd "git status -s"
echo ""
git status -s
echo ""

log_note "文件回到了 '未暂存' 状态，但你的修改内容并没有丢失！"
pause

# ============================================================
# 练习 5: 重新暂存并提交
# ============================================================
log_step "练习 5: 重新暂存并提交"

log_info "重新暂存所有修改并创建提交..."
git add .

echo ""
log_cmd "git status -s"
echo ""
git status -s
echo ""

log_info "创建提交..."
git commit -m "feat: 添加统计面板功能" --quiet

echo ""
log_cmd "git log --oneline"
echo ""
git log --oneline
echo ""

log_note "新的提交已成功创建！"
pause

# ============================================================
# 练习 6: 修改上一次提交（amend）
# ============================================================
log_step "练习 6: 修改上一次提交"

log_info "假设你发现忘记在提交中包含一个重要修改..."
echo "// TaskFlow 统计工具函数
function formatStatNumber(num) {
    return num >= 1000 ? (num / 1000).toFixed(1) + 'k' : num.toString();
}" > js/stats-utils.js

git add js/stats-utils.js

log_info "使用 --amend 将这个文件补充到上一次提交中..."
echo ""
log_cmd "git commit --amend --no-edit"
git commit --amend --no-edit --quiet

echo ""
log_cmd "git log --oneline -3"
echo ""
git log --oneline -3
echo ""

log_info "查看完整的变更内容："
echo ""
log_cmd "git show --stat HEAD"
echo ""
git show --stat HEAD
echo ""

log_note "注意：amend 修改了提交的哈希值！这是一个全新的提交。"
log_note "只对尚未推送的提交使用 amend，否则会困扰其他协作者。"
pause

# ============================================================
# 练习 7: 查看日志的不同格式
# ============================================================
log_step "练习 7: 查看日志的不同格式"

log_info "完整格式："
echo ""
log_cmd "git log"
echo ""
git log --no-pager
echo ""

pause

log_info "简洁单行格式："
echo ""
log_cmd "git log --oneline"
echo ""
git log --oneline
echo ""

log_info "图形化格式（显示分支拓扑）："
echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_info "带文件变更统计："
echo ""
log_cmd "git log --oneline --stat"
echo ""
git log --oneline --stat
echo ""

pause

# ============================================================
# 练习总结
# ============================================================
log_step "练习总结"

echo ""
log_info "恭喜！你已完成所有基础练习。你学会了："
echo ""
echo "  1. 修改文件后使用 git status 查看状态"
echo "  2. 使用 git add 选择性暂存修改"
echo "  3. 使用 git diff --staged 和 git diff 查看差异"
echo "  4. 使用 git restore --staged 撤销暂存"
echo "  5. 使用 git commit --amend 修改上一次提交"
echo "  6. 使用 git log 的多种格式查看历史"
echo ""
log_info "下一步：尝试场景 02（分支管理）来学习分支操作！"
