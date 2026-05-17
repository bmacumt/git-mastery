#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 06: 交互式变基 — 练习
# ============================================================

SCENARIO_DIR="/tmp/git-mastery/06-interactive-rebase"
cd "$SCENARIO_DIR"

show_title "场景 06: 交互式变基 (Interactive Rebase)"

# 记录初始状态
INITIAL_COMMIT=$(git rev-list --max-parents=0 HEAD)
INITIAL_COUNT=$(git rev-list --count HEAD)

# ============================================================
# 练习一: Squash — 合并 3 个 WIP 提交
# ============================================================
log_step "练习一: Squash — 合并 WIP 提交"

log_info "当前提交历史:"
git log --oneline

echo ""
log_info "我们将把以下 WIP 提问合并:"
echo "  - wip: 开始工作"
echo "  - wip: 继续工作"
echo "  - wip: 中间状态"
echo ""
log_note "使用 GIT_SEQUENCE_EDITOR 自动化操作"

log_info "执行: 将前两个 wip 提交 squash 到第一个 wip 提交中"
echo ""

# 使用 GIT_SEQUENCE_EDITOR 将第 2、4 行的 pick 改为 squash
# 提交顺序（从旧到新）:
# 1: wip: 开始工作         -> pick (保持)
# 2: wip: 继续工作         -> squash (合并到 1)
# 3: fix: 修复样式问题     -> pick (保持)
# 4: wip: 中间状态         -> squash (需要先重新排序再 squash)

# 简化方案: 只合并连续的 wip 提交 (1 和 2)
# 使用 sed 将第 2 行 pick 改为 fixup
GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/fixup/'" git rebase -i HEAD~8

echo ""
log_info "Squash 后的提交历史:"
git log --oneline

echo ""
log_note "第 1 和第 2 个 WIP 提交已合并为一个"
log_note "fixup 模式直接丢弃了被合并提交的信息"
pause

# ============================================================
# 练习二: Reword — 修改提交信息
# ============================================================
log_step "练习二: Reword — 修改提交信息"

log_info "当前提交历史:"
git log --oneline

echo ""
log_info "我们将修改 'wip: 开始工作' 为更有意义的提交信息"
log_info "使用 GIT_SEQUENCE_EDITOR + git commit --amend 自动化"

# 找到 "wip: 开始工作" 的行号
REWORD_LINE=$(git log --oneline --reverse | head -7 | grep -n "wip: 开始" | head -1 | cut -d: -f1)
# 在 rebase todo 中，从旧到新排列，我们需要找到对应的行
TOTAL_COMMITS=$(git rev-list --count HEAD)

# 使用 sed 将第 1 行的 pick 改为 reword
GIT_SEQUENCE_EDITOR="sed -i '1s/^pick/reword/'" \
  GIT_EDITOR="sed -i '1s/.*/feat: 初始化项目样式和布局/'" \
  git rebase -i HEAD~$((TOTAL_COMMITS - 1))

echo ""
log_info "Reword 后的提交历史:"
git log --oneline

echo ""
log_note "第一个提交的信息已从 'wip: 开始工作' 改为 'feat: 初始化项目样式和布局'"
log_note "提交内容不变，只有提交信息改变了"
pause

# ============================================================
# 练习三: Reorder — 重新排列提交顺序
# ============================================================
log_step "练习三: Reorder — 将相关提交分组"

log_info "当前提交历史:"
git log --oneline

echo ""
log_info "我们将重新排列提交，把用户相关的提交放在一起"
log_info "把认证模块的提交移到用户模块之后"

# 重新排列顺序
# 使用 sed 脚本重新排列行
# 当前顺序 (从旧到新):
# 1: feat: 初始化项目样式和布局
# 2: fix: 修复样式问题
# 3: wip: 中间状态
# 4: feat: 添加用户功能
# 5: typo: 修正拼写
# 6: wip: 调试中
# 7: feat: 完成登录功能

# 目标: 把 "feat: 完成登录功能" 移到 "typo: 修正拼写" 之后
# 即: 将第 7 行移到第 5 行之后（第 6 行之前）

TOTAL_COMMITS=$(git rev-list --count HEAD)

# 创建一个 sed 脚本来重新排序
# 将第 6 行(wip:调试中)和第 7 行(feat:完成登录功能)交换
REORDER_SCRIPT='sed -i -e '"'"'6{h;d}'"'"' -e '"'"'7{G}'"'"''
GIT_SEQUENCE_EDITOR="$REORDER_SCRIPT" git rebase -i HEAD~$((TOTAL_COMMITS - 1))

echo ""
log_info "Reorder 后的提交历史:"
git log --oneline

echo ""
log_note "提交已重新排列，相关功能的提交现在分组在一起"
log_note "在交互式变基中，只需在编辑器中拖动行即可改变顺序"
pause

# ============================================================
# 练习四: Drop — 删除无用提交
# ============================================================
log_step "练习四: Drop — 删除调试提交"

log_info "当前提交历史:"
git log --oneline

echo ""
log_info "我们将删除 'wip: 调试中' 这个无用提交"

# 找到包含 "调试" 的提交并删除
TOTAL_COMMITS=$(git rev-list --count HEAD)

# 使用 sed 删除包含 "调试" 的行
GIT_SEQUENCE_EDITOR="sed -i '/调试/d'" git rebase -i HEAD~$((TOTAL_COMMITS - 1))

echo ""
log_info "Drop 后的提交历史:"
git log --oneline

echo ""
log_note "'wip: 调试中' 提交已被删除"
log_note "drop 操作会完全移除该提交的更改"
log_note "在编辑器中删除对应行也能达到同样效果"

echo ""
separator
show_title "练习完成!"

log_info "本场景学习了交互式变基的六种操作:"
echo "  1. pick   — 保持提交不变"
echo "  2. squash — 合并提交并编辑合并信息"
echo "  3. fixup  — 合并提交并丢弃信息"
echo "  4. reword — 修改提交信息"
echo "  5. reorder — 调整提交顺序"
echo "  6. drop   — 删除提交"
echo ""
log_warn "重要提醒: 永远不要对已推送到远程的提交执行交互式变基!"
echo ""
log_note "运行 cleanup.sh 清理本场景"
