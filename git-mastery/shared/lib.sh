#!/usr/bin/env bash
# ============================================================
# shared/lib.sh — Git Mastery 共享工具库
# 所有场景脚本通过 source 引入此文件
# ============================================================

set -euo pipefail

# --- 颜色定义 ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- 基础路径 ---
GIT_MASTERY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GIT_MASTERY_TMP="/tmp/git-mastery"

# --- 日志函数 ---
log_info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*"; }
log_step()    { echo -e "\n${BOLD}${BLUE}==>${NC} ${BOLD}$*${NC}"; }
log_cmd()     { echo -e "${CYAN}\\$ $*${NC}"; }
log_note()    { echo -e "${BLUE}   提示: $*${NC}"; }

# --- 暂停等待用户 ---
pause() {
    echo ""
    read -n 1 -s -r -p "按任意键继续..."
    echo ""
}

# --- 场景初始化 ---
# 用法: init_scenario "场景名"
# 在 /tmp/git-mastery/场景名/ 创建干净的 git 仓库
init_scenario() {
    local name="$1"
    local scenario_dir="$GIT_MASTERY_TMP/$name"

    # 清理旧数据
    if [[ -d "$scenario_dir" ]]; then
        rm -rf "$scenario_dir"
    fi
    mkdir -p "$scenario_dir"

    # 创建并初始化仓库
    cd "$scenario_dir"
    git init
    git config user.name "学习者"
    git config user.email "learner@git-mastery.local"

    log_info "场景 '$name' 已初始化于: $scenario_dir"
}

# --- 场景清理 ---
# 用法: cleanup_scenario "场景名"
cleanup_scenario() {
    local name="$1"
    local scenario_dir="$GIT_MASTERY_TMP/$name"

    if [[ -d "$scenario_dir" ]]; then
        rm -rf "$scenario_dir"
        log_info "场景 '$name' 已清理"
    else
        log_warn "场景 '$name' 的目录不存在"
    fi
}

# --- 创建提交 ---
# 用法: create_commit "文件名" "内容" "提交信息"
create_commit() {
    local file="$1"
    local content="$2"
    local message="$3"

    echo "$content" > "$file"
    git add "$file"
    git commit -m "$message" --quiet
}

# --- 追加提交 ---
# 用法: append_commit "文件名" "追加内容" "提交信息"
append_commit() {
    local file="$1"
    local content="$2"
    local message="$3"

    echo "$content" >> "$file"
    git add "$file"
    git commit -m "$message" --quiet
}

# --- 断言当前分支 ---
# 用法: assert_branch "main"
assert_branch() {
    local expected="$1"
    local current
    current=$(git branch --show-current)
    if [[ "$current" != "$expected" ]]; then
        log_error "断言失败: 期望分支 '$expected', 实际在 '$current'"
        return 1
    fi
    log_info "断言通过: 当前分支 '$expected'"
}

# --- 断言提交数量 ---
# 用法: assert_commit_count 5
assert_commit_count() {
    local expected="$1"
    local actual
    actual=$(git rev-list --count HEAD)
    if [[ "$actual" -ne "$expected" ]]; then
        log_error "断言失败: 期望 $expected 个提交, 实际有 $actual 个"
        return 1
    fi
    log_info "断言通过: 共 $expected 个提交"
}

# --- 断言文件存在 ---
# 用法: assert_file_exists "index.html"
assert_file_exists() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        log_error "断言失败: 文件 '$file' 不存在"
        return 1
    fi
    log_info "断言通过: 文件 '$file' 存在"
}

# --- 断言文件包含内容 ---
# 用法: assert_file_contains "app.js" "console.log"
assert_file_contains() {
    local file="$1"
    local pattern="$2"
    if ! grep -q "$pattern" "$file" 2>/dev/null; then
        log_error "断言失败: 文件 '$file' 不包含 '$pattern'"
        return 1
    fi
    log_info "断言通过: 文件 '$file' 包含 '$pattern'"
}

# --- 显示分隔线 ---
separator() {
    echo -e "\n${BOLD}============================================================${NC}\n"
}

# --- 显示场景标题 ---
show_title() {
    local title="$1"
    echo -e "\n${BOLD}${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${BLUE}║${NC}  ${BOLD}$title${NC}"
    echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════════════╝${NC}\n"
}

# --- 显示命令提示 ---
show_command() {
    local cmd="$1"
    local desc="$2"
    echo -e "  ${CYAN}$cmd${NC}"
    echo -e "  $desc\n"
}

# --- 复制项目模板到当前目录 ---
# 用法: copy_project_template
copy_project_template() {
    local template_dir="$GIT_MASTERY_ROOT/project"
    if [[ ! -d "$template_dir" ]]; then
        log_error "项目模板目录不存在: $template_dir"
        return 1
    fi
    cp -r "$template_dir"/* .
    log_info "项目模板已复制到当前目录"
}

# --- 显示 Git 日志（美观格式）---
# 用法: show_log [数量]
show_log() {
    local count="${1:-10}"
    git log --oneline --graph --all --decorate -n "$count"
}

# --- 获取当前场景名 ---
current_scenario() {
    basename "$(pwd)"
}
