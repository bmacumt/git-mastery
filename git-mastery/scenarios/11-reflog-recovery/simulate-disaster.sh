#!/usr/bin/env bash
# ============================================================
# 场景 11：Reflog 与灾难恢复 — 模拟灾难
# 此脚本模拟 4 种常见的 Git 灾难
# 使用方法: ./simulate-disaster.sh [1|2|3|4|all]
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

SCENARIO_DIR="/tmp/git-mastery/11-reflog-recovery"
cd "$SCENARIO_DIR"

DISASTER="${1:-all}"

show_title "模拟 Git 灾难"

# ============================================================
# 灾难 1: Hard Reset 丢失 5 个提交
# ============================================================
run_disaster_1() {
    log_step "灾难 1：git reset --hard 丢失 5 个提交"

    git checkout main 2>/dev/null || true

    # 保存当前 HEAD 供验证
    local head_before
    head_before=$(git rev-parse HEAD)
    echo "$head_before" > "$SCENARIO_DIR/.disaster1-head-before"

    log_info "当前 main 分支的提交历史:"
    git log --oneline -n 10

    echo ""
    log_warn "模拟执行: git reset --hard HEAD~5"
    git reset --hard HEAD~5

    echo ""
    log_error "灾难发生了！5 个提交已丢失！"
    log_info "当前的提交历史:"
    git log --oneline -n 10

    echo ""
    log_note "丢失的提交包含: task manager 增强、测试、package.json 和合并提交"
    log_note "原始 HEAD: $head_before"
    log_note "请使用 reflog 恢复这些提交！"
}

# ============================================================
# 灾难 2: 删除包含独特提交的分支
# ============================================================
run_disaster_2() {
    log_step "灾难 2：删除 feature/api 分支（含独特提交）"

    git checkout main 2>/dev/null || true

    log_info "当前 feature/api 分支的内容:"
    git log --oneline feature/api 2>/dev/null || echo "(分支已不存在)"

    # 保存分支的 HEAD 供验证
    local api_head
    api_head=$(git rev-parse feature/api 2>/dev/null || echo "unknown")
    echo "$api_head" > "$SCENARIO_DIR/.disaster2-api-head"

    echo ""
    log_warn "模拟执行: git branch -D feature/api"
    git branch -D feature/api 2>/dev/null || true

    echo ""
    log_error "灾难发生了！feature/api 分支已被删除！"
    log_info "尝试查看该分支:"
    git branch -a | grep api || echo "  (api 分支已不存在)"

    echo ""
    log_note "该分支包含 3 个独特的提交: API 路由、服务器配置、数据库模型"
    log_note "原始分支 HEAD: $api_head"
    log_note "请使用 reflog 找回并恢复该分支！"
}

# ============================================================
# 灾难 3: Rebase 丢弃一个提交
# ============================================================
run_disaster_3() {
    log_step "灾难 3：Rebase 过程中意外丢弃提交"

    git checkout main 2>/dev/null || true

    # 先确保 main 有足够的提交来操作
    # 创建一个临时分支来做 rebase 灾难
    git checkout -b temp-rebase-branch 2>/dev/null || git checkout temp-rebase-branch

    # 在临时分支上添加一个"珍贵"的提交
    local precious_sha
    create_commit "js/precious-feature.js" \
"// Precious Feature - DO NOT LOSE!
class PreciousFeature {
    constructor() {
        this.data = [];
    }

    process(input) {
        // Critical algorithm that must not be lost
        return input.map(item => ({
            ...item,
            processed: true,
            timestamp: Date.now()
        }));
    }

    getData() {
        return this.data;
    }
}

module.exports = PreciousFeature;
" \
"feat: add precious feature module"

    precious_sha=$(git rev-parse HEAD)
    echo "$precious_sha" > "$SCENARIO_DIR/.disaster3-precious-sha"

    log_info "添加了一个珍贵提交: $precious_sha"
    log_cmd "git log --oneline -n 3"
    git log --oneline -n 3

    echo ""
    log_warn "模拟错误 rebase: 使用 rebase 丢弃最新提交"

    # 使用 rebase --onto 来"跳过"最新提交
    # 获取倒数第二个提交
    local parent_sha
    parent_sha=$(git rev-parse HEAD~1)

    # 执行 rebase，实际上丢弃了珍贵的提交
    GIT_SEQUENCE_EDITOR="sed -i '1d'" git rebase -i "$parent_sha" 2>/dev/null || true

    echo ""
    log_error "灾难发生了！rebase 过程中珍贵的提交被丢弃！"
    log_cmd "git log --oneline -n 5"
    git log --oneline -n 5

    echo ""
    log_note "丢失的提交包含 js/precious-feature.js 文件"
    log_note "原始提交 SHA: $precious_sha"
    log_note "请使用 reflog 找回这个提交！"

    # 回到 main
    git checkout main 2>/dev/null || true
    git branch -D temp-rebase-branch 2>/dev/null || true
}

# ============================================================
# 灾难 4: 坏的合并需要撤销
# ============================================================
run_disaster_4() {
    log_step "灾难 4：错误的合并需要撤销"

    git checkout main 2>/dev/null || true

    # 创建一个"有问题的"分支并合并到 main
    git checkout -b feature/buggy-merge 2>/dev/null || git checkout feature/buggy-merge

    create_commit "js/buggy-code.js" \
"// This code is BUGGY and should not be in main!
function buggySort(arr) {
    // BUG: this always returns empty array
    return [];
}

function buggyFilter(items, condition) {
    // BUG: this negates the condition
    return items.filter(item => !condition(item));
}
" \
"feat: add sorting and filtering (contains bugs)"

    log_info "在 buggy 分支添加了含有 bug 的代码"

    # 再添加一个提交
    create_commit "js/more-bugs.js" \
"// More problematic code
function calculateTotal(prices) {
    // BUG: off by one error
    let sum = 1;
    prices.forEach(p => sum += p);
    return sum;
}
" \
"feat: add total calculation (also buggy)"

    echo ""
    log_warn "模拟执行: 将 buggy 分支合并到 main"
    git checkout main 2>/dev/null || true

    local head_before_merge
    head_before_merge=$(git rev-parse HEAD)
    echo "$head_before_merge" > "$SCENARIO_DIR/.disaster4-head-before-merge"

    git merge feature/buggy-merge -m "merge: integrate buggy features (BAD MERGE)" --quiet 2>/dev/null || {
        # 如果有冲突，自动解决
        git add -A
        git commit -m "merge: integrate buggy features (BAD MERGE)" --quiet --no-edit 2>/dev/null || true
    }

    echo ""
    log_error "灾难发生了！一个包含 bug 的合并被引入了 main！"
    log_cmd "git log --oneline --graph -n 8"
    git log --oneline --graph -n 8

    echo ""
    log_info "合并引入的错误文件:"
    ls js/buggy-code.js 2>/dev/null && echo "  js/buggy-code.js (存在!)" || true
    ls js/more-bugs.js 2>/dev/null && echo "  js/more-bugs.js (存在!)" || true

    echo ""
    log_note "合并前的 main HEAD: $head_before_merge"
    log_note "请使用 reflog 撤销这个错误的合并！"

    # 清理 buggy 分支
    git branch -D feature/buggy-merge 2>/dev/null || true
}

# ============================================================
# 主流程
# ============================================================
case "$DISASTER" in
    1)
        run_disaster_1
        ;;
    2)
        run_disaster_2
        ;;
    3)
        run_disaster_3
        ;;
    4)
        run_disaster_4
        ;;
    all)
        run_disaster_1
        echo ""
        run_disaster_2
        echo ""
        run_disaster_3
        echo ""
        run_disaster_4
        ;;
    *)
        log_error "未知灾难编号: $DISASTER"
        log_note "用法: $0 [1|2|3|4|all]"
        exit 1
        ;;
esac

log_step "灾难模拟完成"
log_warn "现在请运行 exercises.sh 练习恢复操作！"
