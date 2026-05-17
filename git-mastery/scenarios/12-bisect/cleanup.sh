#!/usr/bin/env bash
# ============================================================
# 场景 12：Git Bisect — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# 确保不在 bisect 状态中
if [[ -d "/tmp/git-mastery/12-bisect" ]]; then
    cd "/tmp/git-mastery/12-bisect"
    git bisect reset 2>/dev/null || true
fi

cleanup_scenario "12-bisect"
