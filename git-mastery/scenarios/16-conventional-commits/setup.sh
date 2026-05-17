#!/usr/bin/env bash
# ============================================================
# 场景 16：规范化提交（Conventional Commits）— 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 16：规范化提交（Conventional Commits）"
log_info "初始化场景环境..."

# --- 初始化场景 ---
init_scenario "16-conventional-commits"

GIT_MASTERY_TMP="/tmp/git-mastery"
cd "$GIT_MASTERY_TMP/16-conventional-commits"

# --- 复制项目模板 ---
copy_project_template

# --- 复制 commitlint 配置文件 ---
cp "$(dirname "${BASH_SOURCE[0]}")/commitlint.config.js" .

# --- 使用规范的提交信息创建初始提交 ---
git add -A
git commit -m "chore: 初始化 TaskFlow 项目

- 添加项目基础结构
- 包含前端和后端代码
- 添加 commitlint 配置" --quiet

log_step "环境已就绪"
log_info "已创建规范化初始提交"
echo ""
show_log
echo ""
log_info "接下来请阅读 README.md，然后运行 bash exercises.sh 完成练习"
