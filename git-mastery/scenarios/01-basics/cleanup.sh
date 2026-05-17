#!/usr/bin/env bash
# ============================================================
# 场景 01: Git 基础 — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 01: 清理环境"

cleanup_scenario "01-basics"

log_info "场景 01 已清理完毕。"
