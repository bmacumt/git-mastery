#!/usr/bin/env bash
# ============================================================
# 场景 14：别名与配置 — 练习脚本
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 14：别名与配置 — 动手练习"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/14-aliases-config"
cd "$SCENARIO_DIR"

# 保存当前配置的别名，用于清理时恢复
ALIAS_BACKUP="$GIT_MASTERY_TMP/14-aliases-config-backup-aliases.txt"
git config --local --get-regexp alias 2>/dev/null > "$ALIAS_BACKUP" || true

# ================================================================
# 练习 1：逐一设置常用别名
# ================================================================
log_step "练习 1：设置常用别名"

log_info "1. 设置 st = status -sb"
git config alias.st "status -sb"
log_cmd "git st"
git st

echo ""
log_info "2. 设置 co = checkout"
git config alias.co "checkout"

log_info "3. 设置 br = branch"
git config alias.br "branch"

log_info "4. 设置 ci = commit"
git config alias.ci "commit"

log_info "5. 设置 df = diff"
git config alias.df "diff"
log_cmd "git df"
git df

echo ""
log_info "6. 设置 ds = diff --staged（查看暂存区差异）"
git config alias.ds "diff --staged"

echo ""
log_info "7. 设置 unstage = reset HEAD --（取消暂存）"
git config alias.unstage "reset HEAD --"

echo ""
log_info "8. 设置 last = log -1 HEAD --stat"
git config alias.last "log -1 HEAD --stat"
log_cmd "git last"
git last

echo ""
log_info "9. 设置 amend = commit --amend --no-edit"
git config alias.amend "commit --amend --no-edit"

echo ""
log_info "10. 设置 lg = log --oneline --graph --all --decorate"
git config alias.lg "log --oneline --graph --all --decorate"
log_cmd "git lg"
git lg

echo ""
log_info "11. 设置 cp = cherry-pick"
git config alias.cp "cherry-pick"

log_info "12. 设置 rb = rebase"
git config alias.rb "rebase"

pause

# ================================================================
# 练习 2：创建 git lol 别名
# ================================================================
log_step "练习 2：创建 git lol（彩色日志）别名"

git config alias.lol "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit -n 20"

log_info "git lol 别名已设置"
echo ""
log_cmd "git lol"
git lol

echo ""
log_note "这个别名使用了 --pretty=format 自定义格式："
echo "  %Cred%h     — 红色的短哈希"
echo "  %C(yellow)%d — 黄色的分支/标签引用"
echo "  %s          — 提交信息"
echo "  %Cgreen(%cr) — 绿色的相对时间"
echo "  %C(bold blue)<%an> — 蓝色的作者名"

pause

# ================================================================
# 练习 3：配置 diff.algorithm
# ================================================================
log_step "练习 3：配置 diff 算法"

log_info "当前 diff 算法："
git config diff.algorithm || echo "  (默认: myers)"

echo ""
log_info "切换到 histogram 算法"
log_cmd "git config diff.algorithm histogram"
git config diff.algorithm histogram

echo ""
log_info "创建一些代码变更来对比效果"

# 重排函数顺序来展示 histogram 算法的优势
cat > utils.js << 'EOF'
function subtract(a, b) { return a - b; }
function multiply(a, b) { return a * b; }
function add(a, b) { return a + b; }
function divide(a, b) { return a / b; }
function power(a, b) { return Math.pow(a, b); }
EOF

git add utils.js

echo ""
log_info "使用 histogram 算法查看 diff："
log_cmd "git df --staged"
git df --staged

echo ""
log_note "histogram 算法在代码移动和重排时，会产生更合理的差异对比"

pause

# ================================================================
# 练习 4：设置提交模板
# ================================================================
log_step "练习 4：设置提交模板"

TEMPLATE_FILE="$SCENARIO_DIR/.git/.gitmessage"

cat > "$TEMPLATE_FILE" << 'TEMPLATE'
# <类型>: <简短描述>（不超过 50 字符）
#
# 详细描述（每行不超过 72 字符）
#
# 类型:
#   feat     新功能
#   fix      修复 bug
#   docs     文档更改
#   style    代码格式
#   refactor 重构
#   test     测试
#   chore    构建/工具
TEMPLATE

git config commit.template "$TEMPLATE_FILE"

log_info "提交模板已设置"
echo ""
log_note "模板内容："
cat "$TEMPLATE_FILE"

echo ""
log_info "其他推荐的本地配置："

git config merge.conflictstyle diff3
log_info "  merge.conflictstyle = diff3（冲突时显示三方差异）"

git config push.default current
log_info "  push.default = current（只推送当前分支）"

git config rerere.enabled true
log_info "  rerere.enabled = true（记住冲突解决方案）"

pause

# ================================================================
# 练习 5：测试所有别名
# ================================================================
log_step "练习 5：测试所有别名"

echo ""
log_info "=== git st ==="
git st

echo ""
log_info "=== git br ==="
git br

echo ""
log_info "=== git last ==="
git last

echo ""
log_info "=== git lg ==="
git lg

echo ""
log_info "=== git lol ==="
git lol

echo ""
log_info "=== git ci（测试提交）==="
echo "// test" >> app.js
git add app.js
git ci -m "test: 测试 git ci 别名" --quiet
log_info "git ci 别名工作正常"

echo ""
log_info "=== git amend（修正提交）==="
echo "// amended" >> app.js
git add app.js
git amend --quiet
log_info "git amend 别名工作正常"

echo ""
log_info "=== git unstage ==="
echo "temp file" > temp.txt
git add temp.txt
git st
echo ""
git unstage temp.txt
git st
rm -f temp.txt

echo ""
log_info "=== git ds（diff --staged）==="
echo "// staged change" >> utils.js
git add utils.js
git ds
git ci -m "test: 更多工具函数" --quiet

echo ""
log_info "查看所有已配置的别名："
echo ""
git config --get-regexp alias | sed 's/alias\./  /' | sort

echo ""
separator
log_info "所有练习完成！"
echo ""
log_note "总结："
echo "  1. 别名让常用命令更短更高效"
echo "  2. git lol 提供美观的彩色日志"
echo "  3. histogram diff 算法对代码重排更智能"
echo "  4. 提交模板帮助规范化提交信息"
echo "  5. 推荐使用 recommended-config.sh 一键配置"
echo ""
log_info "提示：运行 bash recommended-config.sh 可以一键设置 20+ 个推荐别名"
