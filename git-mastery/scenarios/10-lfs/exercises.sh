#!/usr/bin/env bash
# ============================================================
# 场景 10：Git LFS — 练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

SCENARIO_DIR="/tmp/git-mastery/10-lfs"

show_title "场景 10：Git LFS（大文件存储）— 练习"

cd "$SCENARIO_DIR"

# ============================================================
# 练习 1：安装 Git LFS
# ============================================================
log_step "练习 1：安装 Git LFS"

log_info "检查 Git LFS 是否已安装"
log_cmd "git lfs version"
if git lfs version 2>/dev/null; then
    log_info "Git LFS 已安装"
else
    log_warn "Git LFS 未安装"
    log_note "请先安装 Git LFS："
    log_note "  Windows: 从 https://git-lfs.github.com/ 下载安装"
    log_note "  macOS:   brew install git-lfs"
    log_note "  Linux:   sudo apt-get install git-lfs"
    exit 1
fi

echo ""
log_info "在当前仓库中初始化 LFS"
log_cmd "git lfs install"
git lfs install

echo ""
log_info "验证 LFS 过滤器已配置"
log_cmd "git config --get filter.lfs.clean"
echo "  $(git config --get filter.lfs.clean)"

log_note "git lfs install 会设置 clean/smudge 过滤器和 pre-push 钩子。"
pause

# ============================================================
# 练习 2：追踪 .png, .zip, .psd 文件
# ============================================================
log_step "练习 2：配置 LFS 追踪规则"

log_info "追踪 PNG 图片文件"
log_cmd "git lfs track '*.png'"
git lfs track "*.png"

log_info "追踪 PSD 设计文件"
log_cmd "git lfs track '*.psd'"
git lfs track "*.psd"

log_info "追踪 ZIP 压缩包"
log_cmd "git lfs track '*.zip'"
git lfs track "*.zip"

echo ""
log_info "查看生成的 .gitattributes 文件"
log_cmd "cat .gitattributes"
cat .gitattributes

echo ""
log_info "查看当前 LFS 追踪列表"
log_cmd "git lfs track"
git lfs track

echo ""
log_info "提交 .gitattributes（这一步很重要！）"
git add .gitattributes
git commit -m "chore: configure LFS tracking for png, psd, zip files" --quiet

log_note ".gitattributes 必须先于大文件提交，这样后续的大文件才会走 LFS。"
pause

# ============================================================
# 练习 3：添加大文件并检查指针
# ============================================================
log_step "练习 3：添加大文件并检查 LFS 指针"

log_info "创建一个新的 PNG 文件"
printf '\x89PNG\r\n\x1a\nNew feature screenshot - dark mode dashboard view with charts' \
    > assets/images/feature-screenshot.png

log_info "添加并提交新文件"
git add assets/images/feature-screenshot.png
git commit -m "feat: add feature screenshot" --quiet

echo ""
log_info "检查 .gitattributes 内容确认追踪规则"
log_cmd "cat .gitattributes"
cat .gitattributes

echo ""
log_info "查看 LFS 文件列表"
log_cmd "git lfs ls-files"
git lfs ls-files

echo ""
log_info "检查文件是否为 LFS 指针"
log_cmd "git show HEAD:assets/images/feature-screenshot.png"
echo "--- LFS 指针内容 ---"
git show HEAD:assets/images/feature-screenshot.png
echo "--- 指针结束 ---"

echo ""
log_info "但工作目录中的文件是实际内容"
log_cmd "wc -c assets/images/feature-screenshot.png"
wc -c < assets/images/feature-screenshot.png
log_note "字节（文件实际大小）"

log_note "Git 仓库中存储的是 LFS 指针（约 130 字节），而非实际文件内容。"
log_note "LFS 服务器存储实际的二进制文件。"
pause

# ============================================================
# 练习 4：克隆并验证 LFS 文件下载
# ============================================================
log_step "练习 4：克隆仓库并验证 LFS 文件"

CLONE_DIR="$SCENARIO_DIR-lfs-clone"
if [[ -d "$CLONE_DIR" ]]; then
    rm -rf "$CLONE_DIR"
fi

log_info "克隆仓库（LFS 文件会自动下载）"
log_cmd "git clone $SCENARIO_DIR $CLONE_DIR"
git clone "$SCENARIO_DIR" "$CLONE_DIR"

cd "$CLONE_DIR"

echo ""
log_info "验证 LFS 文件已正确下载"
log_cmd "git lfs ls-files"
git lfs ls-files

echo ""
log_info "检查文件内容（应该是实际二进制内容，而不是指针）"
log_cmd "head -c 20 assets/images/feature-screenshot.png | xxd | head -n 2"
head -c 20 assets/images/feature-screenshot.png | xxd | head -n 2

echo ""
log_info "验证 PNG 文件头（89 50 4E 47）"
log_cmd "xxd assets/images/logo.png | head -n 1"
xxd assets/images/logo.png | head -n 1

log_note "如果看到 89 50 4E 47 (PNG 文件头)，说明实际文件已下载。"
log_note "如果看到 'version https://git-lfs'，说明只下载了指针文件。"

echo ""
log_info "模拟跳过 LFS 下载的克隆方式"
CLONE_DIR_SKIP="$SCENARIO_DIR-lfs-skip"
if [[ -d "$CLONE_DIR_SKIP" ]]; then
    rm -rf "$CLONE_DIR_SKIP"
fi
log_cmd "GIT_LFS_SKIP_SMUDGE=1 git clone $SCENARIO_DIR $CLONE_DIR_SKIP"
GIT_LFS_SKIP_SMUDGE=1 git clone "$SCENARIO_DIR" "$CLONE_DIR_SKIP"

cd "$CLONE_DIR_SKIP"
echo ""
log_info "跳过 LFS 下载后，文件是纯指针"
log_cmd "cat assets/images/feature-screenshot.png"
cat assets/images/feature-screenshot.png

echo ""
log_info "之后可以按需下载 LFS 文件"
log_cmd "git lfs pull"
git lfs pull

log_note "GIT_LFS_SKIP_SMUDGE=1 适用于只需要代码、不需要大文件的场景。"
pause

# ============================================================
# 练习 5：迁移已有文件到 LFS
# ============================================================
log_step "练习 5：迁移已有文件到 LFS"

cd "$SCENARIO_DIR"

log_info "查看当前 LFS 管理的文件"
log_cmd "git lfs ls-files --all"
git lfs ls-files --all

echo ""
log_info "在配置 LFS 追踪之前提交的文件不在 LFS 中。"
log_info "使用 git lfs migrate import 迁移历史中的文件。"
echo ""

log_info "查看迁移信息（哪些文件可以被迁移）"
log_cmd "git lfs migrate info --include='*.png,*.psd,*.zip'"
git lfs migrate info --include="*.png,*.psd,*.zip" 2>&1 || true

echo ""
log_info "执行迁移（将所有 .png、.psd、.zip 文件迁移到 LFS）"
log_note "注意：这会重写提交历史！"
log_cmd "git lfs migrate import --include='*.png,*.psd,*.zip'"

git lfs migrate import --include="*.png,*.psd,*.zip" 2>&1 || {
    log_warn "迁移可能需要较长时间，或本地环境有限制"
    log_note "如果迁移失败，不影响理解 LFS 的核心概念"
}

echo ""
log_info "迁移后验证所有文件都在 LFS 中"
log_cmd "git lfs ls-files --all"
git lfs ls-files --all 2>&1 || true

echo ""
log_cmd "git log --oneline -n 10"
git log --oneline -n 10

log_note "迁移后提交的 SHA 会变化（因为历史被重写了）。"
log_note "如果已推送到远程，需要使用 git push --force。"

log_step "场景 10 所有练习完成！"
log_info "你已学会："
log_info "  1. 安装和初始化 Git LFS（git lfs install）"
log_info "  2. 配置追踪规则（git lfs track + .gitattributes）"
log_info "  3. 添加大文件并查看 LFS 指针"
log_info "  4. 克隆仓库并验证 LFS 文件下载"
log_info "  5. 迁移已有文件到 LFS（git lfs migrate import）"
