#!/usr/bin/env bash
# ============================================================
# 场景 13：.gitignore 与 .gitattributes — 清理环境
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "清理场景 13：.gitignore 与 .gitattributes"

cleanup_scenario "13-gitignore-attributes"

log_info "场景 13 已清理完毕"
