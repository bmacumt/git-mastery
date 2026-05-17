#!/usr/bin/env bash
# ============================================================
# 场景 02: 分支管理 — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 02: 清理环境"

cleanup_scenario "02-branching"

log_info "场景 02 已清理完毕。"
