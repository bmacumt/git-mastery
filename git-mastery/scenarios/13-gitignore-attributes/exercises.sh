#!/usr/bin/env bash
# ============================================================
# 场景 13：.gitignore 与 .gitattributes — 练习脚本
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 13：.gitignore 与 .gitattributes — 动手练习"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/13-gitignore-attributes"

cd "$SCENARIO_DIR"

# ================================================================
# 练习 1：为 Node.js 项目编写 .gitignore
# ================================================================
log_step "练习 1：编写完整的 .gitignore"

cat > .gitignore << 'GITIGNORE'
# ========================================
# TaskFlow 项目 .gitignore
# ========================================

# --- 依赖目录 ---
node_modules/
jspm_packages/

# --- 构建产物 ---
dist/
build/
out/
*.tsbuildinfo

# --- 环境变量和敏感文件 ---
.env
.env.local
.env.*.local
config/keys.json
*.key
*.pem
*.p12
credentials.json

# --- 日志文件 ---
*.log
logs/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# --- 测试覆盖率 ---
coverage/
.nyc_output/

# --- 操作系统文件 ---
.DS_Store
.DS_Store?
Thumbs.db
Desktop.ini
ehthumbs.db

# --- IDE 和编辑器 ---
.vscode/
.idea/
*.swp
*.swo
*~
.project
.classpath
.settings/

# --- 临时文件和缓存 ---
tmp/
.cache/
*.tmp
*.bak
*.swp

# --- 包管理器锁文件（可选，团队统一即可）---
# package-lock.json
GITIGNORE

log_info ".gitignore 已创建"
echo ""
log_note "查看 .gitignore 内容："
cat .gitignore

pause

# ================================================================
# 练习 2：取消跟踪已被跟踪的敏感文件
# ================================================================
log_step "练习 2：取消跟踪 .env 文件"

log_info "当前 .env 已被 Git 跟踪"
echo ""
log_cmd "git ls-files | grep -E '\\.env|keys|DS_Store|Thumbs'"
git ls-files | grep -E '\.env|keys|DS_Store|Thumbs' || true

echo ""
log_info "使用 git rm --cached 从索引中移除（不删除本地文件）"
log_cmd "git rm --cached .env config/keys.json .DS_Store src/.DS_Store Thumbs.db 2>/dev/null || true"

git rm --cached .env 2>/dev/null || true
git rm --cached config/keys.json 2>/dev/null || true
git rm --cached .DS_Store 2>/dev/null || true
git rm --cached src/.DS_Store 2>/dev/null || true
git rm --cached Thumbs.db 2>/dev/null || true

# 移除不应跟踪的目录
log_info "从索引中移除其他不应跟踪的文件..."
git rm -r --cached node_modules/ 2>/dev/null || true
git rm -r --cached dist/ 2>/dev/null || true
git rm -r --cached coverage/ 2>/dev/null || true
git rm -r --cached tmp/ 2>/dev/null || true
git rm -r --cached .cache/ 2>/dev/null || true
git rm -r --cached logs/ 2>/dev/null || true
git rm --cached debug.log 2>/dev/null || true
git rm --cached error.log 2>/dev/null || true
git rm -r --cached .vscode/ 2>/dev/null || true
git rm -r --cached .idea/ 2>/dev/null || true

echo ""
log_info "验证：.env 文件仍然存在于磁盘上"
ls -la .env

echo ""
log_cmd "git status"
git status --short

echo ""
log_info "提交清理后的状态"
git add .gitignore
git add -A
git commit -m "chore: 添加 .gitignore 并移除不应跟踪的文件" --quiet

pause

# ================================================================
# 练习 3：配置 .gitattributes
# ================================================================
log_step "练习 3：设置 .gitattributes 统一行尾符"

cat > .gitattributes << 'ATTRIBUTES'
# ========================================
# TaskFlow 项目 .gitattributes
# ========================================

# 自动检测文本文件并规范化行尾为 LF
* text=auto eol=lf

# --- 特定文本文件类型 ---
*.js text eol=lf
*.jsx text eol=lf
*.ts text eol=lf
*.tsx text eol=lf
*.json text eol=lf
*.css text eol=lf
*.scss text eol=lf
*.html text eol=lf
*.md text eol=lf
*.yml text eol=lf
*.yaml text eol=lf
*.xml text eol=lf
*.sh text eol=lf
*.txt text eol=lf

# --- Windows 脚本文件 ---
*.bat text eol=crlf
*.cmd text eol=crlf
*.ps1 text eol=crlf

# --- 二进制文件 ---
*.png binary
*.jpg binary
*.jpeg binary
*.gif binary
*.ico binary
*.pdf binary
*.zip binary
*.tar binary
*.gz binary
*.woff binary
*.woff2 binary
*.ttf binary
*.eot binary
ATTRIBUTES

log_info ".gitattributes 已创建"
echo ""
cat .gitattributes

echo ""
log_info "提交 .gitattributes"
git add .gitattributes
git commit -m "chore: 添加 .gitattributes 统一行尾符" --quiet

echo ""
log_note "text=auto eol=lf 的含义："
echo "  - Git 自动检测文本文件"
echo "  - 仓库中统一存储为 LF"
echo "  - 检出时也使用 LF（确保跨平台一致）"

pause

# ================================================================
# 练习 4：验证忽略规则生效
# ================================================================
log_step "练习 4：验证忽略规则生效"

log_info "创建一些新的应被忽略的文件"
echo "NEW_SECRET=should_not_be_tracked" > .env.production
echo "new build output" > dist/new-bundle.js
touch new-debug.log
mkdir -p .vscode
echo '{}' > .vscode/new-settings.json

echo ""
log_cmd "git status"
git status --short

echo ""
log_info "检查：这些新文件不应出现在 git status 中"
if git status --short | grep -q "\.env\.\|dist/\|\.log$\|\.vscode/"; then
    log_error "忽略规则未生效！仍有应忽略的文件出现"
else
    log_info "验证通过：新创建的文件均被正确忽略"
fi

pause

# ================================================================
# 练习 5：使用 git check-ignore 验证规则
# ================================================================
log_step "练习 5：使用 git check-ignore 验证规则"

log_info "检查单个文件是否被忽略"
echo ""
log_cmd "git check-ignore -v .env"
git check-ignore -v .env || log_warn ".env 未被忽略"

echo ""
log_cmd "git check-ignore -v node_modules/express/index.js"
git check-ignore -v node_modules/express/index.js || log_warn "node_modules 未被忽略"

echo ""
log_cmd "git check-ignore -v debug.log"
git check-ignore -v debug.log || log_warn "debug.log 未被忽略"

echo ""
log_cmd "git check-ignore -v dist/index.html"
git check-ignore -v dist/index.html || log_warn "dist/index.html 未被忽略"

echo ""
log_cmd "git check-ignore -v .DS_Store"
git check-ignore -v .DS_Store || log_warn ".DS_Store 未被忽略"

echo ""
log_info "验证不应被忽略的文件"
log_cmd "git check-ignore -v index.js"
if git check-ignore -v index.js 2>/dev/null; then
    log_error "index.js 不应被忽略！"
else
    log_info "验证通过：index.js 不被忽略（退出码 1，正确行为）"
fi

echo ""
log_cmd "git check-ignore -v package.json"
if git check-ignore -v package.json 2>/dev/null; then
    log_error "package.json 不应被忽略！"
else
    log_info "验证通过：package.json 不被忽略"
fi

echo ""
separator
log_info "所有练习完成！"
echo ""
log_note "总结："
echo "  1. .gitignore 使用 glob 模式匹配文件和目录"
echo "  2. git rm --cached 可以取消跟踪已提交的文件"
echo "  3. .gitattributes 统一处理行尾符（text=auto eol=lf）"
echo "  4. git check-ignore -v 显示匹配的忽略规则和行号"
echo "  5. 全局忽略文件适合存放个人偏好设置"
