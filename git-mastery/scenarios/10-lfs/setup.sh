#!/usr/bin/env bash
# ============================================================
# 场景 10：Git LFS — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# --- 初始化场景 ---
init_scenario "10-lfs"

SCENARIO_DIR="/tmp/git-mastery/10-lfs"
cd "$SCENARIO_DIR"

log_step "创建带有模拟大文件的仓库"

# --- 创建项目结构 ---
mkdir -p assets/images assets/designs assets/archives

# 创建 index.html
cat > index.html << 'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>TaskFlow Design Assets</title>
</head>
<body>
    <h1>TaskFlow 设计资源</h1>
    <img src="assets/images/logo.png" alt="Logo" />
    <img src="assets/images/hero-banner.png" alt="Hero Banner" />
</body>
</html>
HTML

# 创建模拟的 PNG 文件（小的占位内容，实际场景中是大的二进制文件）
# 使用简单的二进制头部来模拟 PNG
printf '\x89PNG\r\n\x1a\nLogo placeholder data for TaskFlow application' \
    > assets/images/logo.png

printf '\x89PNG\r\n\x1a\nHero banner placeholder image with gradient background' \
    > assets/images/hero-banner.png

# 创建模拟的 PSD 文件（Photoshop 文件格式）
printf '8BPS\x00\x01TaskFlow design mockup - homepage layout with layers' \
    > assets/designs/homepage.psd

printf '8BPS\x00\x01TaskFlow design mockup - dashboard layout with components' \
    > assets/designs/dashboard.psd

# 创建模拟的 ZIP 文件（简单的占位内容）
printf 'PK\x03\x04TaskFlow release package v1.0 - bundled assets' \
    > assets/archives/release-v1.0.zip

# 创建 README
cat > README.md << 'MD'
# TaskFlow Design Assets

本仓库包含 TaskFlow 应用的设计资源和打包文件。
MD

# 创建 .gitignore
cat > .gitignore << 'GITIGNORE'
node_modules/
.DS_Store
*.tmp
GITIGNORE

# --- 提交初始版本 ---
git add .
git commit -m "feat: initial project with design assets" --quiet

log_info "初始提交完成（所有文件使用普通 Git 存储）"

# --- 添加更多"大文件"提交 ---
printf '\x89PNG\r\n\x1a\nIcon set placeholder - 48x48 icons for UI components' \
    > assets/images/icons.png
git add assets/images/icons.png
git commit -m "feat: add icon set image" --quiet

printf '8BPS\x00\x01TaskFlow design mockup - mobile responsive layout' \
    > assets/designs/mobile-layout.psd
git add assets/designs/mobile-layout.psd
git commit -m "feat: add mobile layout design" --quiet

printf 'PK\x03\x04TaskFlow release package v2.0 - updated bundled assets' \
    > assets/archives/release-v2.0.zip
git add assets/archives/release-v2.0.zip
git commit -m "feat: add v2.0 release package" --quiet

log_step "场景 10 初始化完成"
log_info "仓库位置: $SCENARIO_DIR"
log_info "已创建的文件:"
log_info "  assets/images/logo.png"
log_info "  assets/images/hero-banner.png"
log_info "  assets/images/icons.png"
log_info "  assets/designs/homepage.psd"
log_info "  assets/designs/dashboard.psd"
log_info "  assets/designs/mobile-layout.psd"
log_info "  assets/archives/release-v1.0.zip"
log_info "  assets/archives/release-v2.0.zip"
log_note "这些文件当前使用普通 Git 存储，练习中将它们迁移到 LFS。"
log_note "请运行 exercises.sh 开始练习"
