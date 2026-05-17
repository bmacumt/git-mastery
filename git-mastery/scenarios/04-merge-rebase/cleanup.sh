#!/usr/bin/env bash
# ============================================================
# 场景 04: Merge vs Rebase — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 04: 清理环境"

cleanup_scenario "04-merge-rebase"

log_info "场景 04 已清理完毕。"
