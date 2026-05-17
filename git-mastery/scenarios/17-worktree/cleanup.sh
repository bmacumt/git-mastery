#!/usr/bin/env bash
# ============================================================
# 场景 17：Git Worktree — 清理环境
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "清理场景 17：Git Worktree"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/17-worktree"

# 清理可能残留的 worktree
if [[ -d "$SCENARIO_DIR" ]]; then
    cd "$SCENARIO_DIR"

    # 移除所有附加工作树
    log_info "检查并清理附加工作树..."
    git worktree list --porcelain | grep "^worktree " | while read -r _ wt_path; do
        if [[ "$wt_path" != "$SCENARIO_DIR" ]]; then
            log_info "  移除工作树: $wt_path"
            git worktree remove "$wt_path" --force 2>/dev/null || rm -rf "$wt_path" 2>/dev/null || true
        fi
    done

    # 清理工作树元数据
    git worktree prune 2>/dev/null || true
fi

# 清理可能残留的外部工作树目录
rm -rf "$GIT_MASTERY_TMP/17-worktree-hotfix" 2>/dev/null || true
rm -rf "$GIT_MASTERY_TMP/17-worktree-urgent" 2>/dev/null || true

# 清理主场景目录
cleanup_scenario "17-worktree"

log_info "场景 17 已清理完毕"
