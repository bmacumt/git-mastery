#!/usr/bin/env bash
# ============================================================
# 场景 09：Submodule 与 Subtree — 练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

SCENARIO_DIR="/tmp/git-mastery/09-submodules-subtree"
MAIN_REPO="$SCENARIO_DIR/taskflow-app"
UI_REPO="$SCENARIO_DIR/repos/taskflow-ui"
UTILS_REPO="$SCENARIO_DIR/repos/taskflow-utils"

show_title "场景 09：Submodule 与 Subtree — 练习"

# ============================================================
# 练习 1：添加 taskflow-ui 为子模块
# ============================================================
log_step "练习 1：将 taskflow-ui 添加为子模块"

log_info "进入主仓库目录"
cd "$MAIN_REPO"

log_info "添加 taskflow-ui 作为子模块"
log_cmd "git submodule add ../repos/taskflow-ui lib/taskflow-ui"
git submodule add "$UI_REPO" lib/taskflow-ui

log_info "查看自动生成的 .gitmodules 文件"
log_cmd "cat .gitmodules"
cat .gitmodules

echo ""
log_info "查看仓库状态"
log_cmd "git status"
git status --short

echo ""
log_info "提交子模块的添加"
git add .gitmodules lib/taskflow-ui
git commit -m "chore: add taskflow-ui as submodule" --quiet

log_info "查看子模块状态"
log_cmd "git submodule status"
git submodule status

echo ""
log_note "子模块添加成功！注意 .gitmodules 文件记录了子模块的路径和 URL。"
pause

# ============================================================
# 练习 2：模拟克隆含子模块的仓库
# ============================================================
log_step "练习 2：克隆包含子模块的仓库"

log_info "使用 --recursive 克隆主仓库"
CLONE_DIR="$SCENARIO_DIR/taskflow-app-clone"
if [[ -d "$CLONE_DIR" ]]; then
    rm -rf "$CLONE_DIR"
fi

log_cmd "git clone --recursive taskflow-app taskflow-app-clone"
git clone --recursive "$MAIN_REPO" "$CLONE_DIR"

cd "$CLONE_DIR"

echo ""
log_info "验证子模块内容是否存在"
log_cmd "ls lib/taskflow-ui/"
ls lib/taskflow-ui/

echo ""
log_info "查看子模块状态（前面有符号表示状态）"
log_cmd "git submodule status"
git submodule status

log_note "克隆时使用 --recursive 会自动初始化并更新所有子模块。"
log_note "如果不使用 --recursive，需要手动执行："
log_note "  git submodule init && git submodule update"
pause

# ============================================================
# 练习 3：更新子模块到更新的提交
# ============================================================
log_step "练习 3：更新子模块到更新的提交"

log_info "首先在 taskflow-ui 上游仓库创建新的提交"
cd "$UI_REPO"

cat >> css/buttons.css << 'CSS'

.btn-danger {
    background-color: #dc3545;
    color: white;
    border: none;
}

.btn-success {
    background-color: #28a745;
    color: white;
    border: none;
}
CSS

cat > components/Alert.js << 'JS'
class Alert {
    constructor(message, type = 'info') {
        this.message = message;
        this.type = type;
    }
    render() {
        return `<div class="alert alert-${this.type}">${this.message}</div>`;
    }
}
module.exports = Alert;
JS

git add .
git commit -m "feat: add danger/success buttons and alert component" --quiet

log_info "taskflow-ui 上游仓库已新增提交"
log_cmd "git log --oneline -n 3"
git log --oneline -n 3

echo ""
log_info "回到主仓库，更新子模块"
cd "$MAIN_REPO"

log_cmd "git submodule update --remote lib/taskflow-ui"
git submodule update --remote lib/taskflow-ui

echo ""
log_info "子模块已更新，查看状态"
log_cmd "git diff lib/taskflow-ui"
git diff lib/taskflow-ui

echo ""
log_info "提交子模块更新"
git add lib/taskflow-ui
git commit -m "chore: update taskflow-ui submodule (add alert component)" --quiet

log_cmd "git log --oneline -n 3"
git log --oneline -n 3

log_note "子模块更新后，主仓库记录的是子模块的新提交 SHA。"
log_note "这不是代码的差异，而是子模块指向的提交变了。"
pause

# ============================================================
# 练习 4：添加 taskflow-utils 为子树
# ============================================================
log_step "练习 4：将 taskflow-utils 添加为子树"

cd "$MAIN_REPO"

log_info "先添加远程仓库"
log_cmd "git remote add taskflow-utils ../repos/taskflow-utils"
git remote add taskflow-utils "$UTILS_REPO"

echo ""
log_info "使用 subtree 添加工具库"
log_cmd "git subtree add --prefix=utils taskflow-utils main --squash"
git subtree add --prefix=utils taskflow-utils main --squash

echo ""
log_info "查看 utils 目录（实际代码已存在于此）"
log_cmd "ls utils/"
ls utils/

echo ""
log_info "查看提交历史（包含 subtree 合并提交）"
log_cmd "git log --oneline -n 5"
git log --oneline -n 5

log_note "Subtree 将实际代码复制到 utils/ 目录中，而不是像 Submodule 那样只存指针。"
log_note "--squash 将子仓库的所有历史压缩为一个提交，保持主仓库历史简洁。"
pause

# ============================================================
# 练习 5：使用 git subtree pull 拉取上游更新
# ============================================================
log_step "练习 5：使用 git subtree pull 拉取上游更新"

log_info "先在 taskflow-utils 上游仓库创建新的提交"
cd "$UTILS_REPO"

cat > validators.js << 'JS'
// TaskFlow Utils - Validation Functions

function isEmail(str) {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(str);
}

function isNotEmpty(str) {
    return str !== null && str !== undefined && str.trim() !== '';
}

function minLength(str, min = 3) {
    return str && str.length >= min;
}

module.exports = { isEmail, isNotEmpty, minLength };
JS

git add .
git commit -m "feat: add validation utility functions" --quiet

log_info "taskflow-utils 上游已新增验证工具函数"
log_cmd "git log --oneline -n 3"
git log --oneline -n 3

echo ""
log_info "回到主仓库，使用 subtree pull 拉取更新"
cd "$MAIN_REPO"

log_cmd "git subtree pull --prefix=utils taskflow-utils main --squash"
git subtree pull --prefix=utils taskflow-utils main --squash

echo ""
log_info "验证新文件已拉取"
log_cmd "ls utils/"
ls utils/

echo ""
log_cmd "cat utils/validators.js"
cat utils/validators.js

echo ""
log_cmd "git log --oneline -n 5"
git log --oneline -n 5

log_note "subtree pull 会将上游的更新合并到 utils/ 目录中。"
pause

# ============================================================
# 练习 6：删除子模块
# ============================================================
log_step "练习 6：删除子模块"

cd "$MAIN_REPO"

log_info "当前子模块状态"
log_cmd "git submodule status"
git submodule status

echo ""
log_info "步骤 1: 反初始化子模块"
log_cmd "git submodule deinit -f lib/taskflow-ui"
git submodule deinit -f lib/taskflow-ui

log_info "步骤 2: 删除 .git/modules 中的子模块数据"
log_cmd "rm -rf .git/modules/lib/taskflow-ui"
rm -rf .git/modules/lib/taskflow-ui

log_info "步骤 3: 从索引和工作目录中删除"
log_cmd "git rm -f lib/taskflow-ui"
git rm -f lib/taskflow-ui

echo ""
log_info "步骤 4: 提交删除"
git commit -m "chore: remove taskflow-ui submodule" --quiet

echo ""
log_info "验证子模块已删除"
log_cmd "git submodule status 2>&1 || echo '没有子模块'"
git submodule status 2>&1 || echo "没有子模块"

log_cmd "cat .gitmodules 2>&1 || echo '.gitmodules 已删除'"
cat .gitmodules 2>&1 || echo ".gitmodules 已不存在或为空"

echo ""
log_cmd "git log --oneline -n 8"
git log --oneline -n 8

log_note "子模块已成功删除！"
log_note "注意：utils/ 子树仍然存在，因为子树是直接存储在仓库中的代码。"

log_step "场景 09 所有练习完成！"
log_info "你已学会："
log_info "  1. 添加子模块（git submodule add）"
log_info "  2. 递归克隆含子模块的仓库（git clone --recursive）"
log_info "  3. 更新子模块到新的提交（git submodule update --remote）"
log_info "  4. 添加子树（git subtree add）"
log_info "  5. 拉取子树的上游更新（git subtree pull）"
log_info "  6. 删除子模块（deinit + rm + git rm）"
