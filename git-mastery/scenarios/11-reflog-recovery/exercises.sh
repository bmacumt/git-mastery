#!/usr/bin/env bash
# ============================================================
# 场景 11：Reflog 与灾难恢复 — 练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

SCENARIO_DIR="/tmp/git-mastery/11-reflog-recovery"
DISASTER_SCRIPT="$SCENARIO_DIR/simulate-disaster.sh"

show_title "场景 11：Reflog 与灾难恢复 — 练习"

cd "$SCENARIO_DIR"

# 确保在 main 分支
git checkout main 2>/dev/null || true

# ============================================================
# 练习 1：恢复 git reset --hard 丢失的提交
# ============================================================
log_step "练习 1：恢复 git reset --hard 丢失的 5 个提交"

log_info "首先模拟灾难 1..."
bash "$DISASTER_SCRIPT" 1

echo ""
log_step "开始恢复..."

log_info "第 1 步: 查看 reflog，找到 reset 之前的 HEAD"
log_cmd "git reflog -n 15"
git reflog -n 15

echo ""
log_info "第 2 步: 找到 reset 之前的条目"
log_note "寻找类似 'HEAD@{N}: HEAD~5: updating HEAD' 的条目"
log_note "reset 之前的那个条目就是我们需要的"

# 读取保存的原始 HEAD
if [[ -f "$SCENARIO_DIR/.disaster1-head-before" ]]; then
    ORIGINAL_HEAD=$(cat "$SCENARIO_DIR/.disaster1-head-before")
    log_info "原始 HEAD: $ORIGINAL_HEAD"

    # 尝试在 reflog 中找到它
    RECOVERY_REF="HEAD@{5}"
    # 动态查找正确的 reflog 条目
    for i in $(seq 0 20); do
        ref_sha=$(git rev-parse "HEAD@{$i}" 2>/dev/null || echo "")
        if [[ "$ref_sha" == "$ORIGINAL_HEAD" ]]; then
            RECOVERY_REF="HEAD@{$i}"
            break
        fi
    done

    log_info "第 3 步: 使用 reflog 恢复"
    log_cmd "git reset --hard $RECOVERY_REF"
    git reset --hard "$RECOVERY_REF"

    echo ""
    log_info "第 4 步: 验证恢复结果"
    log_cmd "git log --oneline -n 10"
    git log --oneline -n 10

    # 验证是否恢复到了正确的位置
    CURRENT_HEAD=$(git rev-parse HEAD)
    if [[ "$CURRENT_HEAD" == "$ORIGINAL_HEAD" ]]; then
        log_info "恢复成功! 当前 HEAD 与灾难前的 HEAD 一致"
    else
        log_warn "HEAD 不完全匹配，但数据应该已恢复"
        log_cmd "git log --oneline -n 10"
    fi
else
    log_warn "未找到灾难 1 的记录，跳过自动恢复"
    log_note "手动恢复步骤:"
    log_note "  1. git reflog"
    log_note "  2. 找到 reset 前的 HEAD@{N}"
    log_note "  3. git reset --hard HEAD@{N}"
fi

pause

# ============================================================
# 练习 2：恢复被删除的分支
# ============================================================
log_step "练习 2：恢复被删除的 feature/api 分支"

log_info "首先模拟灾难 2..."
bash "$DISASTER_SCRIPT" 2

echo ""
log_step "开始恢复..."

log_info "第 1 步: 查看 reflog，找到 feature/api 分支最后的提交"
log_cmd "git reflog -n 20"
git reflog -n 20

echo ""
log_info "第 2 步: 寻找从 feature/api 切换出去的记录"
log_note "寻找类似 'checkout: moving from feature/api to main' 的条目"

if [[ -f "$SCENARIO_DIR/.disaster2-api-head" ]]; then
    API_HEAD=$(cat "$SCENARIO_DIR/.disaster2-api-head")

    log_info "第 3 步: 使用找到的 SHA 重新创建分支"
    log_cmd "git branch feature/api $API_HEAD"
    git branch feature/api "$API_HEAD"

    echo ""
    log_info "第 4 步: 验证分支已恢复"
    log_cmd "git branch"
    git branch

    echo ""
    log_info "第 5 步: 验证分支内容"
    log_cmd "git log --oneline feature/api"
    git log --oneline feature/api

    # 验证文件是否存在
    git checkout feature/api
    if [[ -f "backend/routes.js" ]]; then
        log_info "验证成功: backend/routes.js 存在"
    fi
    if [[ -f "backend/server.js" ]]; then
        log_info "验证成功: backend/server.js 存在"
    fi
    if [[ -f "backend/db.js" ]]; then
        log_info "验证成功: backend/db.js 存在"
    fi
    git checkout main
else
    log_warn "未找到灾难 2 的记录，跳过自动恢复"
    log_note "手动恢复步骤:"
    log_note "  1. git reflog | grep 'feature/api'"
    log_note "  2. 找到该分支最后的提交 SHA"
    log_note "  3. git branch feature/api <SHA>"
fi

pause

# ============================================================
# 练习 3：恢复 rebase 丢弃的提交
# ============================================================
log_step "练习 3：恢复 rebase 中丢失的提交"

log_info "首先模拟灾难 3..."
bash "$DISASTER_SCRIPT" 3

echo ""
log_step "开始恢复..."

log_info "第 1 步: 查看 reflog 找到丢失的提交"
log_cmd "git reflog -n 20"
git reflog -n 20

echo ""
log_info "第 2 步: 寻找被丢弃的提交"

if [[ -f "$SCENARIO_DIR/.disaster3-precious-sha" ]]; then
    PRECIOUS_SHA=$(cat "$SCENARIO_DIR/.disaster3-precious-sha")
    log_info "丢失的珍贵提交 SHA: $PRECIOUS_SHA"

    log_info "第 3 步: 查看丢失的提交内容"
    log_cmd "git show $PRECIOUS_SHA --stat"
    git show "$PRECIOUS_SHA" --stat 2>/dev/null || echo "(提交对象可能已不存在或已被引用)"

    echo ""
    log_info "第 4 步: 使用 cherry-pick 恢复该提交"
    # 先确保在 main 上
    git checkout main 2>/dev/null || true
    log_cmd "git cherry-pick $PRECIOUS_SHA"
    git cherry-pick "$PRECIOUS_SHA" 2>/dev/null || {
        log_warn "cherry-pick 有冲突，尝试解决..."
        git add -A 2>/dev/null || true
        git commit --no-edit --quiet 2>/dev/null || true
    }

    echo ""
    log_info "第 5 步: 验证文件已恢复"
    if [[ -f "js/precious-feature.js" ]]; then
        log_info "验证成功: js/precious-feature.js 已恢复"
        log_cmd "cat js/precious-feature.js"
        cat js/precious-feature.js
    else
        log_warn "文件未恢复，可能需要手动查找"
    fi
else
    log_warn "未找到灾难 3 的记录，跳过自动恢复"
    log_note "手动恢复步骤:"
    log_note "  1. git reflog | grep 'precious'"
    log_note "  2. 找到被丢弃提交的 SHA"
    log_note "  3. git cherry-pick <SHA>"
fi

pause

# ============================================================
# 练习 4：撤销错误的合并
# ============================================================
log_step "练习 4：撤销错误的合并"

log_info "首先模拟灾难 4..."
bash "$DISASTER_SCRIPT" 4

echo ""
log_step "开始恢复..."

log_info "第 1 步: 查看 reflog 找到合并前的 HEAD"
log_cmd "git reflog -n 20"
git reflog -n 20

echo ""
log_info "第 2 步: 寻找合并前的位置"

if [[ -f "$SCENARIO_DIR/.disaster4-head-before-merge" ]]; then
    HEAD_BEFORE_MERGE=$(cat "$SCENARIO_DIR/.disaster4-head-before-merge")
    log_info "合并前的 HEAD: $HEAD_BEFORE_MERGE"

    log_info "第 3 步: 使用 reflog 撤销合并"
    log_cmd "git reset --hard $HEAD_BEFORE_MERGE"
    git reset --hard "$HEAD_BEFORE_MERGE"

    echo ""
    log_info "第 4 步: 验证合并已被撤销"
    log_cmd "git log --oneline --graph -n 10"
    git log --oneline --graph -n 10

    echo ""
    log_info "第 5 步: 确认错误文件已消失"
    if [[ -f "js/buggy-code.js" ]]; then
        log_error "js/buggy-code.js 仍然存在！恢复可能未成功"
    else
        log_info "验证成功: js/buggy-code.js 已不存在"
    fi

    if [[ -f "js/more-bugs.js" ]]; then
        log_error "js/more-bugs.js 仍然存在！恢复可能未成功"
    else
        log_info "验证成功: js/more-bugs.js 已不存在"
    fi

    echo ""
    log_note "也可以使用 ORIG_HEAD 来撤销最近的合并/重置:"
    log_note "  git reset --hard ORIG_HEAD"
else
    log_warn "未找到灾难 4 的记录，跳过自动恢复"
    log_note "手动恢复步骤:"
    log_note "  1. git reflog"
    log_note "  2. 找到合并前的 HEAD@{N}"
    log_note "  3. git reset --hard HEAD@{N}"
    log_note "  或: git reset --hard ORIG_HEAD"
fi

pause

# ============================================================
# 额外：使用 git fsck 查找悬空对象
# ============================================================
log_step "额外技能：使用 git fsck --lost-found"

log_info "当 reflog 不足以恢复时，git fsck 可以找到悬空对象"
log_cmd "git fsck --lost-found 2>&1 | head -n 20"
git fsck --lost-found 2>&1 | head -n 20

echo ""
log_info "悬空提交（dangling commit）是被任何分支和 reflog 都不可达的提交"
log_info "可以通过 git show <SHA> 查看其内容"
log_info "然后使用 git branch <name> <SHA> 恢复"

echo ""
log_note "重要提醒:"
log_note "  1. 在恢复之前绝对不要运行 git gc 或 git prune"
log_note "  2. reflog 默认 90 天过期，过期后只能靠 fsck"
log_note "  3. git gc 会清理悬空对象，一旦清理就无法恢复"
log_note "  4. reflog 是本地唯一的，不会被 push 到远程"

log_step "场景 11 所有练习完成！"
log_info "你已学会："
log_info "  1. 使用 git reflog 查看 HEAD 移动历史"
log_info "  2. 恢复 git reset --hard 丢失的提交"
log_info "  3. 恢复被删除的分支"
log_info "  4. 使用 cherry-pick 恢复 rebase 丢弃的提交"
log_info "  5. 使用 reflog 撤销错误的合并"
log_info "  6. 使用 git fsck --lost-found 作为最后手段"
