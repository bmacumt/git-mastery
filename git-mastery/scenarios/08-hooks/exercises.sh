#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 08: Git Hooks — 练习
# ============================================================

SCENARIO_DIR="/tmp/git-mastery/08-hooks"
cd "$SCENARIO_DIR"

show_title "场景 08: Git Hooks"

# ============================================================
# 练习一: 安装并测试 pre-commit 钩子
# ============================================================
log_step "练习一: 安装 pre-commit 钩子，检测 console.log"

log_info "查看 pre-commit 钩子内容:"
echo "--- hooks/pre-commit ---"
cat hooks/pre-commit
echo "---"

echo ""
log_step "安装钩子到 .git/hooks/"
cp hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
log_info "钩子已安装到 .git/hooks/pre-commit"

echo ""
log_step "测试: 尝试提交包含 console.log 的文件"

# 创建一个包含 console.log 的文件
cat > js/debug.js << 'EOF'
// 调试模块
function debugHelper() {
  console.log('调试信息');  // 这行应该被钩子检测到
  console.log('更多调试');  // 这行也应该被检测
  return true;
}
EOF

git add js/debug.js

echo ""
log_info "尝试提交包含 console.log 的文件:"
log_info "$ git commit -m 'feat: 添加调试模块'"
if git commit -m "feat: 添加调试模块" 2>&1; then
    log_warn "提交成功 — 钩子可能没有正确工作"
else
    log_info "提交被拒绝! (预期行为)"
fi

echo ""
log_step "修复: 移除 console.log 后再次提交"
cat > js/debug.js << 'EOF'
// 调试模块
function debugHelper() {
  // 已移除调试输出
  return true;
}

module.exports = { debugHelper };
EOF

git add js/debug.js
git commit -m "feat: 添加调试工具模块" --quiet
log_info "提交成功! 没有 console.log，钩子通过了"

pause

# ============================================================
# 练习二: 安装并测试 commit-msg 钩子
# ============================================================
log_step "练习二: 安装 commit-msg 钩子，验证提交信息格式"

log_info "查看 commit-msg 钩子内容:"
echo "--- hooks/commit-msg ---"
cat hooks/commit-msg
echo "---"

echo ""
log_step "安装钩子到 .git/hooks/"
cp hooks/commit-msg .git/hooks/commit-msg
chmod +x .git/hooks/commit-msg
log_info "钩子已安装到 .git/hooks/commit-msg"

echo ""
log_step "测试 1: 尝试使用不符合规范的提交信息"

echo "// test file" > js/test.js
git add js/test.js

echo ""
log_info "尝试提交: '添加了一个新功能'（不符合 Conventional Commits）"
if git commit -m "添加了一个新功能" 2>&1; then
    log_warn "提交成功 — 钩子可能没有正确工作"
else
    log_info "提交被拒绝! (预期行为 — 格式不正确)"
fi

echo ""
log_step "测试 2: 使用正确的格式"
log_info "尝试提交: 'feat(test): 添加测试文件'"
git commit -m "feat(test): 添加测试文件" --quiet
log_info "提交成功! 格式正确，钩子通过了"

echo ""
log_note "Conventional Commits 格式: type(scope): description"
log_note "type: feat, fix, docs, style, refactor, test, chore"
log_note "scope: 可选的作用域（模块名等）"
pause

# ============================================================
# 练习三: 编写自定义 post-commit 钩子
# ============================================================
log_step "练习三: 编写自定义 post-commit 钩子"

log_info "post-commit 钩子在每次提交完成后自动执行"
log_info "常用于: 通知、日志、自动文档生成等"

echo ""
log_step "创建一个 post-commit 钩子: 显示提交统计"

cat > .git/hooks/post-commit << 'HOOK'
#!/usr/bin/env bash
# post-commit: 显示提交统计信息
COMMIT_HASH=$(git rev-parse --short HEAD)
COMMIT_MSG=$(git log -1 --pretty=%B | head -1)
FILE_COUNT=$(git diff-tree --no-commit-id --name-only -r HEAD | wc -l)

echo ""
echo "=========================================="
echo "  提交完成!"
echo "  Hash: $COMMIT_HASH"
echo "  消息: $COMMIT_MSG"
echo "  修改文件数: $FILE_COUNT"
echo "  总提交数: $(git rev-list --count HEAD)"
echo "=========================================="
echo ""
HOOK

chmod +x .git/hooks/post-commit
log_info "post-commit 钩子已创建"

echo ""
log_step "测试: 创建一个新的提交，观察 post-commit 输出"

create_commit "js/stats.js" "// 统计模块
function getStats() {
  return {
    users: 100,
    tasks: 500,
    completed: 350
  };
}" "feat(stats): 添加统计模块"

echo ""
log_note "post-commit 钩子在上面的提交完成后自动执行了"
log_note "显示了提交 hash、消息、文件数等信息"
pause

# ============================================================
# 练习四: 使用 --no-verify 绕过钩子
# ============================================================
log_step "练习四: 使用 --no-verify 绕过钩子"

log_info "有时需要临时绕过钩子（如紧急修复）"

echo ""
log_step "创建一个会被钩子拒绝的提交"

# 添加 console.log
cat > js/emergency.js << 'EOF'
// 紧急修复
function emergencyFix() {
  console.log('紧急修复被触发');  // 会被 pre-commit 拦截
  return true;
}
EOF

git add js/emergency.js

echo ""
log_info "普通提交会被 pre-commit 拦截:"
if git commit -m "fix: 紧急修复" 2>&1; then
    log_warn "提交成功（意外）"
else
    log_info "提交被拦截 (预期行为 — 包含 console.log)"
fi

echo ""
log_step "使用 --no-verify 绕过钩子"
log_info "$ git commit --no-verify -m 'fix: 紧急修复'"
git reset HEAD -- js/emergency.js >/dev/null 2>&1 || true
git add js/emergency.js
git commit --no-verify -m "fix: 紧急修复" --quiet
log_info "提交成功! --no-verify 跳过了所有钩子"

echo ""
log_info "当前钩子状态:"
ls .git/hooks/ | grep -v "\.sample$" || true

echo ""
log_warn "--no-verify 使用警告:"
echo "  - 仅在紧急情况下使用"
echo "  - 绕过了代码质量检查"
echo "  - 应该在后续提交中修复被跳过的检查"
echo "  - 团队规范中应明确何时可以使用 --no-verify"

echo ""
separator
show_title "练习完成!"

log_info "本场景学习了:"
echo "  1. pre-commit  — 提交前检查代码质量"
echo "  2. commit-msg  — 验证提交信息格式"
echo "  3. post-commit — 提交后执行自定义操作"
echo "  4. --no-verify — 紧急情况下绕过钩子"
echo ""
log_note "重要提醒: 钩子不会被 Git 传输（clone/push 不会包含钩子）"
log_note "推荐将钩子放在项目目录中管理，或使用 Husky 等工具"
echo ""
log_note "运行 cleanup.sh 清理本场景"
