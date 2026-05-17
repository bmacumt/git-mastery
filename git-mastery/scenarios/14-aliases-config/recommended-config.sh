#!/usr/bin/env bash
# ============================================================
# recommended-config.sh — Git 推荐配置和别名
# 运行此脚本即可一键配置 20+ 个实用别名和推荐设置
# ============================================================
set -euo pipefail

echo "============================================"
echo "  Git 推荐配置 — 一键安装"
echo "============================================"
echo ""

# --- 基础别名 ---
echo "[1/6] 设置基础别名..."

git config --global alias.st "status -sb"
git config --global alias.co "checkout"
git config --global alias.br "branch"
git config --global alias.ci "commit"
git config --global alias.df "diff"
git config --global alias.ds "diff --staged"
git config --global alias.unstage "reset HEAD --"
git config --global alias.last "log -1 HEAD --stat"
git config --global alias.amend "commit --amend --no-edit"
git config --global alias.cp "cherry-pick"
git config --global alias.rb "rebase"

echo "  st, co, br, ci, df, ds, unstage, last, amend, cp, rb"

# --- 日志别名 ---
echo "[2/6] 设置日志别名..."

git config --global alias.lg "log --oneline --graph --all --decorate"
git config --global alias.ll "log --pretty=format:'%C(yellow)%h%C(reset) %s %C(cyan)(%cr)%C(reset)' -n 20"
git config --global alias.lol "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit -n 20"
git config --global alias.lp "log --oneline --graph --decorate --all --date-order"

echo "  lg, ll, lol, lp"

# --- 高级别名 ---
echo "[3/6] 设置高级别名..."

git config --global alias.aliases "!git config --get-regexp alias | sed 's/alias\./  /' | sort"
git config --global alias.contributors "shortlog --summary --numbered"
git config --global alias.wtf "!git log --oneline --graph --all --decorate -n 15"
git config --global alias.standup "!git log --since='1 day ago' --oneline --author='$(git config user.name)'"
git config --global alias.nb "!f() { git checkout -b \"$1\"; }; f"
git config --global alias.find "!f() { git log -S \"$1\" --source --all; }; f"
git config --global alias.recent "branch --sort=-committerdate"
git config --global alias.cleanup "branch --merged | grep -v '\\*\\|main\\|master\\|develop' | xargs -n 1 git branch -d"

echo "  aliases, contributors, wtf, standup, nb, find, recent, cleanup"

# --- 推荐配置 ---
echo "[4/6] 设置推荐配置..."

# 行尾处理
git config --global core.autocrlf input

# 默认分支名
git config --global init.defaultBranch main

# Diff 算法
git config --global diff.algorithm histogram

# 冲突显示样式（显示三方差异）
git config --global merge.conflictstyle diff3

# 推送策略
git config --global push.default current
git config --global push.autoSetupRemote true

# 拉取策略（rebase 而非 merge）
git config --global pull.rebase true

# 记住冲突解决方案
git config --global rerere.enabled true

# 更好的状态显示
git config --global status.short true
git config --global status.branch true

echo "  core.autocrlf=input, diff.algorithm=histogram, merge.conflictstyle=diff3"
echo "  push.default=current, pull.rebase=true, rerere.enabled=true"

# --- 提交模板 ---
echo "[5/6] 创建提交模板..."

TEMPLATE_FILE="$HOME/.gitmessage"
cat > "$TEMPLATE_FILE" << 'TEMPLATE'
# <类型>: <简短描述>（不超过 50 字符）
#
# 详细描述（每行不超过 72 字符）
#
# 类型:
#   feat     新功能
#   fix      修复 bug
#   docs     文档更改
#   style    代码格式（不影响功能）
#   refactor 重构（不是新功能也不是修复）
#   test     添加或修改测试
#   chore    构建过程或辅助工具变更
#
# Breaking Change: 在 footer 中注明 BREAKING CHANGE:
TEMPLATE

git config --global commit.template "$TEMPLATE_FILE"

echo "  提交模板已保存到 $TEMPLATE_FILE"

# --- 凭证助手 ---
echo "[6/6] 配置凭证助手..."

# 检测操作系统
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    git config --global credential.helper manager 2>/dev/null || true
    echo "  Windows 凭证管理器已配置"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    git config --global credential.helper osxkeychain 2>/dev/null || true
    echo "  macOS Keychain 已配置"
else
    git config --global credential.helper 'cache --timeout=28800' 2>/dev/null || true
    echo "  凭证缓存（8 小时）已配置"
fi

echo ""
echo "============================================"
echo "  配置完成！"
echo "============================================"
echo ""
echo "查看所有别名："
echo "  git aliases"
echo ""
echo "查看完整配置："
echo "  git config --list --show-origin | grep alias"
echo ""
echo "测试别名："
echo "  git st          # 简洁状态"
echo "  git lg          # 美观日志"
echo "  git lol         # 彩色日志（含作者）"
echo "  git recent      # 最近使用的分支"
echo ""
