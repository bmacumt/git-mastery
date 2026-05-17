#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 07: Git 标签 — 练习
# ============================================================

SCENARIO_DIR="/tmp/git-mastery/07-tagging"
cd "$SCENARIO_DIR"

show_title "场景 07: Git 标签 (Tagging)"

# ============================================================
# 练习一: 创建轻量标签
# ============================================================
log_step "练习一: 创建轻量标签 v0.9.0"

log_info "轻量标签只是指向特定提交的指针，不存储额外信息"
echo ""
log_info "当前提交历史:"
git log --oneline

echo ""
log_step "创建轻量标签 v1.0.0"
log_info "$ git tag v1.0.0"
git tag v1.0.0

echo ""
log_info "查看已创建的标签:"
git tag

echo ""
log_info "标签详情:"
git show v1.0.0 --stat --oneline

echo ""
log_note "轻量标签不包含标签者信息和日期"
pause

# ============================================================
# 练习二: 创建附注标签
# ============================================================
log_step "练习二: 创建附注标签 v1.1.0"

log_info "附注标签包含完整信息: 标签者、日期、消息"

echo ""
log_info "$ git tag -a v1.1.0 -m '正式发布 v1.1.0

新功能:
- 用户认证模块（登录/登出）
- 全新 UI 设计

改进:
- 更好的样式和布局'"

git tag -a v1.1.0 -m "正式发布 v1.1.0

新功能:
- 用户认证模块（登录/登出）
- 全新 UI 设计

改进:
- 更好的样式和布局"

echo ""
log_info "查看附注标签详情:"
git show v1.1.0

echo ""
log_note "附注标签包含: 标签者 (tagger)、日期、消息"
log_note "附注标签是正式版本发布的推荐方式"
pause

# ============================================================
# 练习三: 给历史提交打标签
# ============================================================
log_step "练习三: 给历史提交打标签 v0.9.0"

log_info "我们可以给之前的提交补打标签"

echo ""
log_info "查找早期版本的提交（'添加任务模块'）:"
V090_HASH=$(git log --oneline | grep "添加任务模块" | awk '{print $1}')
log_info "找到提交: $V090_HASH"

echo ""
log_info "$ git tag -a v0.9.0 $V090_HASH -m '预发布版本 v0.9.0

基础功能:
- 应用入口和基础样式
- 主页面
- 任务管理模块'"
git tag -a v0.9.0 "$V090_HASH" -m "预发布版本 v0.9.0

基础功能:
- 应用入口和基础样式
- 主页面
- 任务管理模块"

echo ""
log_info "验证标签已创建:"
git tag -l "v0.*"

echo ""
log_info "查看标签指向的提交:"
git log --oneline --decorate | head -5

echo ""
log_note "可以给任意历史提交补打标签，不受时间限制"
pause

# ============================================================
# 练习四: 推送标签
# ============================================================
log_step "练习四: 推送标签到远程"

log_info "git push 默认不会推送标签，需要单独操作"

echo ""
log_info "模拟推送单个标签:"
log_info "$ git push origin v1.0.0"
log_note "(本场景无远程仓库，仅演示命令)"

echo ""
log_info "模拟推送所有标签:"
log_info "$ git push origin --tags"
log_note "推送所有本地标签到远程"

echo ""
log_info "模拟只推送附注标签:"
log_info "$ git push --follow-tags"
log_note "--follow-tags 只推送当前分支可达的附注标签（更安全）"

echo ""
log_info "当前所有标签:"
git tag

pause

# ============================================================
# 练习五: 删除标签
# ============================================================
log_step "练习五: 删除标签"

log_info "假设 v1.0.0 标签打错了位置，需要删除"

echo ""
log_info "$ git tag -d v1.0.0"
git tag -d v1.0.0

echo ""
log_info "剩余标签:"
git tag

echo ""
log_info "如果是远程标签，还需要:"
log_note "$ git push origin --delete v1.0.0"
log_note "$ git push origin :refs/tags/v1.0.0"

echo ""
log_info "删除后，在正确的提交上重新创建 v1.0.0:"
V100_HASH=$(git log --oneline | grep "完善应用入口" | awk '{print $1}')
git tag -a v1.0.0 "$V100_HASH" -m "正式发布 v1.0.0

功能:
- 用户管理
- 任务管理
- 后端 API"

echo ""
log_info "标签已重新创建:"
git tag

pause

# ============================================================
# 练习六: 列出和过滤标签
# ============================================================
log_step "练习六: 列出和过滤标签"

log_info "列出所有标签:"
git tag

echo ""
log_info "按模式过滤标签:"
log_info "$ git tag -l 'v0.*'"
git tag -l "v0.*"

echo ""
log_info "$ git tag -l 'v1.0*'"
git tag -l "v1.0*"

echo ""
log_info "$ git tag -l 'v1.1*'"
git tag -l "v1.1*"

echo ""
log_note "使用通配符模式过滤标签: * 匹配任意字符"

pause

# ============================================================
# 练习七: 检出标签
# ============================================================
log_step "练习七: 检出特定标签的代码"

log_info "检出标签会进入 'detached HEAD' 状态（只读）"
echo ""
log_info "$ git checkout v0.9.0"
git checkout v0.9.0 --quiet 2>/dev/null || git checkout v0.9.0

echo ""
log_info "当前 HEAD 状态:"
git log --oneline -1

echo ""
log_info "查看 v0.9.0 时代的文件（此时还没有 auth.js）:"
ls js/

echo ""
log_info "回到 main 分支:"
git checkout main --quiet 2>/dev/null || git checkout -B main --quiet

echo ""
log_info "如果想基于标签进行修改，应创建分支:"
log_info "$ git checkout -b hotfix/v1.0.0 v1.0.0"

echo ""
separator
show_title "练习完成!"

log_info "本场景学习了:"
echo "  1. 创建轻量标签 — git tag <name>"
echo "  2. 创建附注标签 — git tag -a <name> -m '消息'"
echo "  3. 给历史提交打标签 — git tag <name> <hash>"
echo "  4. 推送标签 — git push --tags / git push --follow-tags"
echo "  5. 删除标签 — git tag -d <name>"
echo "  6. 列出和过滤标签 — git tag -l <pattern>"
echo "  7. 检出标签 — git checkout <tag>"
echo ""
log_note "运行 cleanup.sh 清理本场景"
