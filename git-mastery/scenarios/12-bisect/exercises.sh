#!/usr/bin/env bash
# ============================================================
# 场景 12：Git Bisect — 练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

SCENARIO_DIR="/tmp/git-mastery/12-bisect"

show_title "场景 12：Git Bisect（二分查找定位 Bug）— 练习"

cd "$SCENARIO_DIR"

# 读取关键信息
FIRST_COMMIT=$(cat "$SCENARIO_DIR/.first-commit-sha")
EXPECTED_BAD=$(cat "$SCENARIO_DIR/.bug-introduced-sha")

log_info "已知信息:"
log_info "  好的提交（第一个提交）: ${FIRST_COMMIT:0:8}..."
log_info "  坏的提交（当前 HEAD）: $(git rev-parse --short HEAD)"
log_info "  Bug 描述: addTask 方法中 push(undefined) 而非 push(task)"

# ============================================================
# 练习 1：手动 Bisect
# ============================================================
log_step "练习 1：手动 Bisect 定位 Bug"

log_info "第 1 步: 启动 bisect"
log_cmd "git bisect start"
git bisect start

echo ""
log_info "第 2 步: 标记当前 HEAD 为坏提交"
log_cmd "git bisect bad"
git bisect bad

echo ""
log_info "第 3 步: 标记第一个提交为好提交"
log_cmd "git bisect good $FIRST_COMMIT"
git bisect good "$FIRST_COMMIT"

echo ""
log_info "Git 自动切换到中间提交进行测试"
log_cmd "git log --oneline -n 1"
CURRENT_COMMIT=$(git log --oneline -n 1)
echo "  $CURRENT_COMMIT"

# --- 手动模拟 bisect 步骤 ---
bisect_step=0
MAX_STEPS=10

while true; do
    bisect_step=$((bisect_step + 1))

    if [[ $bisect_step -gt $MAX_STEPS ]]; then
        log_warn "超过最大步数限制，终止 bisect"
        git bisect reset 2>/dev/null || true
        break
    fi

    echo ""
    log_info "=== Bisect 步骤 $bisect_step ==="

    # 检查当前提交
    CURRENT_SHA=$(git rev-parse --short HEAD)
    CURRENT_MSG=$(git log --oneline -n 1)

    log_info "当前提交: $CURRENT_MSG"

    # 使用测试逻辑检查
    if [[ -f "js/task.js" ]] && grep -q "this.tasks.push(undefined)" js/task.js 2>/dev/null; then
        log_info "测试结果: 发现 Bug! (this.tasks.push(undefined) 存在)"
        log_cmd "git bisect bad"
        BISECT_OUTPUT=$(git bisect bad 2>&1 || true)
    else
        log_info "测试结果: 没有 Bug (代码正常)"
        log_cmd "git bisect good"
        BISECT_OUTPUT=$(git bisect good 2>&1 || true)
    fi

    echo "  $BISECT_OUTPUT"

    # 检查是否找到了第一个坏提交
    if echo "$BISECT_OUTPUT" | grep -q "is the first bad commit"; then
        echo ""
        log_info "Bisect 完成！找到了引入 Bug 的第一个提交！"
        FOUND_BAD=$(echo "$BISECT_OUTPUT" | head -n 1 | awk '{print $1}')
        log_info "第一个坏提交: $FOUND_BAD"

        # 显示详细信息
        echo ""
        log_info "查看该提交的详细信息:"
        log_cmd "git show $FOUND_BAD --stat"
        git show "$FOUND_BAD" --stat

        echo ""
        log_info "查看 Bug 的具体改动:"
        log_cmd "git show $FOUND_BAD -- js/task.js | head -n 30"
        git show "$FOUND_BAD" -- js/task.js | head -n 30

        # 验证是否与预期一致
        FOUND_FULL=$(git rev-parse "$FOUND_BAD")
        EXPECTED_FULL=$(git rev-parse "$EXPECTED_BAD")
        if [[ "$FOUND_FULL" == "$EXPECTED_FULL" ]]; then
            echo ""
            log_info "验证成功: 找到的提交与预期一致!"
        fi

        echo ""
        log_info "总共用了 $bisect_step 步找到了 Bug"
        log_note "理论步数: ~4 步 (20 个提交，log2(20) ≈ 4.3)"
        break
    fi

    # 检查是否还有剩余步数
    if echo "$BISECT_OUTPUT" | grep -q "roughly"; then
        STEPS_LEFT=$(echo "$BISECT_OUTPUT" | grep -oP 'roughly \K\d+')
        log_info "还剩约 $STEPS_LEFT 步..."
    fi
done

echo ""
log_info "第 4 步: 重置 bisect（重要！）"
log_cmd "git bisect reset"
git bisect reset 2>/dev/null || true

log_info "已回到原始分支"
log_cmd "git log --oneline -n 1"
git log --oneline -n 1

pause

# ============================================================
# 练习 2：自动 Bisect（使用测试脚本）
# ============================================================
log_step "练习 2：使用 git bisect run 自动定位 Bug"

log_info "已准备好的测试脚本 test.sh:"
log_cmd "cat test.sh"
cat test.sh

echo ""
log_info "第 1 步: 启动 bisect 并标记好/坏提交"
log_cmd "git bisect start"
git bisect start

log_cmd "git bisect bad HEAD"
git bisect bad HEAD

log_cmd "git bisect good $FIRST_COMMIT"
git bisect good "$FIRST_COMMIT"

echo ""
log_info "第 2 步: 运行自动 bisect"
log_cmd "git bisect run ./test.sh"
BISECT_RUN_OUTPUT=$(git bisect run ./test.sh 2>&1 || true)
echo "$BISECT_RUN_OUTPUT"

echo ""
# 解析结果
FOUND_AUTO=$(echo "$BISECT_RUN_OUTPUT" | grep "is the first bad commit" | head -n 1 | awk '{print $1}' || true)
if [[ -n "$FOUND_AUTO" ]]; then
    log_info "自动 bisect 找到了第一个坏提交: $FOUND_AUTO"

    # 验证
    FOUND_FULL=$(git rev-parse "$FOUND_AUTO" 2>/dev/null || echo "")
    EXPECTED_FULL=$(git rev-parse "$EXPECTED_BAD" 2>/dev/null || echo "")
    if [[ "$FOUND_FULL" == "$EXPECTED_FULL" ]]; then
        log_info "验证成功: 自动 bisect 的结果与手动 bisect 一致!"
    fi

    echo ""
    log_info "查看 Bug 提交的改动:"
    log_cmd "git diff $FOUND_AUTO^..$FOUND_AUTO -- js/task.js"
    git diff "${FOUND_AUTO}^..${FOUND_AUTO}" -- js/task.js
else
    log_warn "自动 bisect 可能没有完成，查看上方输出"
fi

pause

# ============================================================
# 练习 3：重置 Bisect 状态
# ============================================================
log_step "练习 3：重置 Bisect 状态"

log_info "确保 bisect 已完全重置"
log_cmd "git bisect reset 2>/dev/null || echo 'bisect not active'"
git bisect reset 2>/dev/null || echo "bisect 未在运行"

echo ""
log_info "验证回到正常状态"
log_cmd "git status"
git status --short

echo ""
log_cmd "git log --oneline -n 5"
git log --oneline -n 5

log_note "bisect reset 后，HEAD 回到了 bisect 开始前的位置。"
log_note "如果忘记 reset，仓库会停留在 detached HEAD 状态。"

# --- 总结 ---
log_step "场景 12 所有练习完成！"
log_info "你已学会："
log_info "  1. 手动 bisect：git bisect start/bad/good"
log_info "  2. 自动 bisect：git bisect run ./test.sh"
log_info "  3. 重置 bisect：git bisect reset"
echo ""
log_info "关键要点:"
log_info "  - Bisect 使用二分查找，效率极高 (log2(N) 步)"
log_info "  - 好的测试脚本让 bisect 完全自动化"
log_info "  - 完成后务必执行 git bisect reset"
log_info "  - 可以使用 git bisect log 查看当前状态"
log_info "  - 可以使用 git bisect skip 跳过无法测试的提交"
