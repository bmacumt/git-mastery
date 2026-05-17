#!/usr/bin/env bash
# ============================================================
# 场景 14：别名与配置 — 清理环境
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "清理场景 14：别名与配置"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/14-aliases-config"

# 移除练习中创建的本地别名和配置
if [[ -d "$SCENARIO_DIR" ]]; then
    cd "$SCENARIO_DIR"

    # 移除所有本地别名
    log_info "移除本地别名配置..."
    git config --local --get-regexp alias 2>/dev/null | while read -r key _; do
        git config --local --unset "$key" 2>/dev/null || true
    done

    # 移除本地配置
    log_info "移除本地配置..."
    git config --local --unset diff.algorithm 2>/dev/null || true
    git config --local --unset commit.template 2>/dev/null || true
    git config --local --unset merge.conflictstyle 2>/dev/null || true
    git config --local --unset push.default 2>/dev/null || true
    git config --local --unset rerere.enabled 2>/dev/null || true

    # 清理备份文件
    rm -f "$GIT_MASTERY_TMP/14-aliases-config-backup-aliases.txt"
fi

cleanup_scenario "14-aliases-config"

log_info "场景 14 已清理完毕"
log_note "注意：全局配置（--global）未被修改。如需移除全局别名，请手动运行："
echo "  git config --global --remove-section alias  # 移除所有全局别名"
