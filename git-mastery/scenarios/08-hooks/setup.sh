#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 08: Git Hooks — 环境初始化
# ============================================================

init_scenario "08-hooks"

# --- 复制项目模板 ---
copy_project_template

# --- 创建初始提交 ---
git add .
git commit -m "feat: 初始化项目结构" --quiet

# --- 确保钩子示例文件存在 ---
SCENARIO_DIR="/tmp/git-mastery/08-hooks"
SOURCE_HOOKS_DIR="$(dirname "${BASH_SOURCE[0]}")/hooks"
TARGET_HOOKS_DIR="$SCENARIO_DIR/hooks"

# 创建 hooks 目录（在项目根目录，非 .git/hooks）
mkdir -p "$TARGET_HOOKS_DIR"

# 复制钩子脚本到项目目录
cp "$SOURCE_HOOKS_DIR/pre-commit" "$TARGET_HOOKS_DIR/pre-commit"
cp "$SOURCE_HOOKS_DIR/commit-msg" "$TARGET_HOOKS_DIR/commit-msg"
cp "$SOURCE_HOOKS_DIR/pre-push" "$TARGET_HOOKS_DIR/pre-push"

# 添加钩子文件到仓库（用于版本管理）
cd "$SCENARIO_DIR"
git add hooks/
git commit -m "feat: 添加 Git Hooks 脚本" --quiet

log_info "场景 08 初始化完成!"
log_info "钩子文件已放置在项目目录的 hooks/ 中"
echo ""
log_info "项目结构:"
ls -la hooks/
echo ""
log_note "运行 exercises.sh 开始 Git Hooks 练习"
log_note "练习中会将钩子安装到 .git/hooks/ 目录"
