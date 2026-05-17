#!/usr/bin/env bash
# ============================================================
# 场景 11：Reflog 与灾难恢复 — 清理
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

cleanup_scenario "11-reflog-recovery"
