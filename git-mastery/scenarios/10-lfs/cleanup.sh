#!/usr/bin/env bash
# ============================================================
# 场景 10：Git LFS — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# 清理主场景目录
cleanup_scenario "10-lfs"

# 清理克隆目录
for dir in /tmp/git-mastery/10-lfs-lfs-clone /tmp/git-mastery/10-lfs-lfs-skip; do
    if [[ -d "$dir" ]]; then
        rm -rf "$dir"
        log_info "已清理: $dir"
    fi
done
