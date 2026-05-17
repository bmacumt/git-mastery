#!/usr/bin/env bash
# ============================================================
# 场景 03: Git Flow 工作流 — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 03: 清理环境"

cleanup_scenario "03-gitflow"
cleanup_scenario "03-gitflow-team"

log_info "场景 03 已清理完毕。"
