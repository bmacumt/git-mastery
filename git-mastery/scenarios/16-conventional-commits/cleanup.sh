#!/usr/bin/env bash
# ============================================================
# 场景 16：规范化提交（Conventional Commits）— 清理环境
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "清理场景 16：规范化提交"

cleanup_scenario "16-conventional-commits"

log_info "场景 16 已清理完毕"
