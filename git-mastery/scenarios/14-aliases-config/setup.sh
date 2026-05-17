#!/usr/bin/env bash
# ============================================================
# 场景 14：别名与配置 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 14：别名与配置"
log_info "初始化场景环境..."

# --- 初始化场景 ---
init_scenario "14-aliases-config"

GIT_MASTERY_TMP="/tmp/git-mastery"
cd "$GIT_MASTERY_TMP/14-aliases-config"

# --- 创建简单的项目用于演示 ---
create_commit "app.js" "console.log('TaskFlow v1.0');" "feat: 初始化应用"
create_commit "utils.js" "function add(a, b) { return a + b; }" "feat: 添加工具函数"
append_commit "app.js" "console.log('Ready!');" "feat: 添加就绪提示"

log_step "环境已就绪"
log_info "已创建包含 3 个提交的演示仓库"
echo ""
log_info "接下来请阅读 README.md，然后运行 bash exercises.sh 完成练习"
show_log
