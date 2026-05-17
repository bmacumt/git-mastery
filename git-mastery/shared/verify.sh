#!/usr/bin/env bash
# ============================================================
# shared/verify.sh — 验证场景结果
# ============================================================

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# 验证场景 01: 基础操作
verify_01() {
    local dir="$GIT_MASTERY_TMP/01-basics"
    cd "$dir" || { log_error "场景目录不存在"; return 1; }

    log_step "验证场景 01: 基础操作"

    # 检查是否有足够的提交
    local commits
    commits=$(git rev-list --count HEAD)
    if [[ "$commits" -ge 3 ]]; then
        log_info "提交数量: $commits (≥ 3) ✓"
    else
        log_error "提交数量不足: $commits (< 3) ✗"
        return 1
    fi

    # 检查文件是否存在
    [[ -f "index.html" ]] && log_info "index.html 存在 ✓" || log_error "index.html 缺失 ✗"

    log_info "场景 01 验证通过"
}

# 验证场景 02: 分支操作
verify_02() {
    local dir="$GIT_MASTERY_TMP/02-branching"
    cd "$dir" || { log_error "场景目录不存在"; return 1; }

    log_step "验证场景 02: 分支操作"

    local branches
    branches=$(git branch -a | wc -l)
    if [[ "$branches" -ge 3 ]]; then
        log_info "分支数量: $branches (≥ 3) ✓"
    else
        log_error "分支数量不足: $branches (< 3) ✗"
        return 1
    fi

    log_info "场景 02 验证通过"
}

# 通用验证入口
# 用法: verify_scenario "场景编号"
verify_scenario() {
    local num="$1"
    case "$num" in
        01) verify_01 ;;
        02) verify_02 ;;
        *)  log_warn "场景 $num 暂无自动验证";;
    esac
}
