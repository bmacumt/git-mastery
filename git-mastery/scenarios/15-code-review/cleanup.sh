#!/usr/bin/env bash
# ============================================================
# 场景 15：代码审查模拟 — 清理环境
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "清理场景 15：代码审查模拟"

cleanup_scenario "15-code-review"

log_info "场景 15 已清理完毕"
