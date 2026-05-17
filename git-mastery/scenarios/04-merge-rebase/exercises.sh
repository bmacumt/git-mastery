#!/usr/bin/env bash
# ============================================================
# 场景 04: Merge vs Rebase — 引导练习
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 04: Merge vs Rebase — 引导练习"

SCENARIO_DIR="/tmp/git-mastery/04-merge-rebase"

if [[ ! -d "$SCENARIO_DIR/.git" ]]; then
    log_error "场景未初始化，请先运行 setup.sh"
    exit 1
fi

cd "$SCENARIO_DIR"

# ============================================================
# 练习 1: Fast-forward Merge（无冲突）
# ============================================================
log_step "练习 1: Fast-forward Merge"

log_info "feature/no-conflict 分支只添加了新文件（不修改已有文件），可以快进合并。"
echo ""
log_info "当前分支状态："
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_info "确认当前在 main 分支："
git checkout main 2>/dev/null || git switch main

echo ""
log_info "执行快进合并："
log_cmd "git merge feature/no-conflict"
echo ""
git merge feature/no-conflict
echo ""

log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_note "注意：main 指针直接移动到了 feature/no-conflict 的位置"
log_note "没有创建合并提交！历史是线性的"
log_note "这就是 Fast-forward — 没有分叉时的最简单合并方式"

echo ""
log_info "删除已合并的分支："
git branch -d feature/no-conflict

pause

# ============================================================
# 练习 2: Three-way Merge with Conflicts（三方合并 + 冲突）
# ============================================================
log_step "练习 2: Three-way Merge with Conflicts"

log_info "现在尝试合并 feature/add-theme 到 main..."
log_info "两个分支都修改了 css/style.css 和 js/app.js 的相同区域"
echo ""
log_info "执行合并："
log_cmd "git merge feature/add-theme"
echo ""

# 尝试合并（预期会产生冲突）
if git merge feature/add-theme 2>&1; then
    log_info "没有冲突！直接合并成功"
else
    log_warn "冲突发生了！这是正常的。让我们解决它。"
    echo ""
    log_info "查看冲突文件："
    log_cmd "git status"
    echo ""
    git status
    echo ""

    log_info "查看 css/style.css 中的冲突标记："
    echo ""
    grep -n "<<<<<<< HEAD\|=======\|>>>>>>>" css/style.css || echo "(无冲突标记或已解决)"
    echo ""

    log_info "解决 style.css 冲突 — 合并两者的优点："
    cat > css/style.css << 'CSS_RESOLVED'
/* TaskFlow 样式表 — 响应式 + 主题 */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: #333;
    line-height: 1.6;
    min-height: 100vh;
}

/* ===== 响应式 + 渐变主题 Header ===== */
header {
    background: linear-gradient(90deg, #6366f1, #8b5cf6);
    color: white;
    padding: 1rem;
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    align-items: center;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

header h1 {
    font-size: 1.8rem;
    font-weight: 700;
    letter-spacing: -0.5px;
    color: white;
}

header nav {
    display: flex;
    gap: 0.5rem;
}

header nav a {
    color: white;
    text-decoration: none;
    padding: 0.5rem 1rem;
    border-radius: 4px;
    transition: opacity 0.2s;
    opacity: 0.9;
}

header nav a:hover {
    opacity: 1;
    text-decoration: underline;
}

@media (max-width: 768px) {
    header {
        flex-direction: column;
        text-align: center;
    }
    header nav {
        margin-top: 0.5rem;
    }
}

main {
    max-width: 100%;
    margin: 1rem;
    padding: 0;
}

#task-form {
    background: white;
    padding: 1rem;
    border-radius: 12px;
    margin-bottom: 1rem;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

.theme-toggle {
    position: fixed;
    top: 1rem;
    right: 1rem;
    background: rgba(255,255,255,0.2);
    border: none;
    color: white;
    padding: 0.5rem 1rem;
    border-radius: 20px;
    cursor: pointer;
}

footer {
    text-align: center;
    padding: 1rem;
    color: rgba(255,255,255,0.7);
    font-size: 0.875rem;
}
CSS_RESOLVED

    log_info "解决 app.js 冲突 — 合并两者的功能："
    cat > js/app.js << 'APP_RESOLVED'
// TaskFlow 主应用逻辑 — 响应式 + 主题

const ThemeManager = {
    current: 'light',
    toggle() {
        this.current = this.current === 'light' ? 'dark' : 'light';
        document.body.className = this.current;
        localStorage.setItem('taskflow-theme', this.current);
    }
};

const ResponsiveHelper = {
    isMobile() {
        return window.innerWidth <= 768;
    },
    onResize(callback) {
        window.addEventListener('resize', callback);
    }
};

document.addEventListener('DOMContentLoaded', () => {
    console.log('TaskFlow 应用已启动');

    // 初始化主题
    const savedTheme = localStorage.getItem('taskflow-theme') || 'light';
    document.body.className = savedTheme;
    ThemeManager.current = savedTheme;

    // 响应式适配
    ResponsiveHelper.onResize(() => {
        const isMobile = ResponsiveHelper.isMobile();
        document.body.classList.toggle('mobile-view', isMobile);
    });

    const taskManager = new TaskManager();
    const form = document.getElementById('create-task-form');

    form.addEventListener('submit', (e) => {
        e.preventDefault();
        const title = document.getElementById('task-title').value.trim();
        const description = document.getElementById('task-desc').value.trim();
        const priority = document.getElementById('task-priority').value;

        if (!title) {
            alert('请输入任务标题');
            return;
        }

        taskManager.addTask({ title, description, priority });
        form.reset();
        renderTasks(taskManager);
    });

    renderTasks(taskManager);
});

function renderTasks(taskManager) {
    const container = document.getElementById('task-list');
    const tasks = taskManager.getAllTasks();

    if (tasks.length === 0) {
        container.innerHTML = '<p class="empty-state">还没有任务，开始创建吧</p>';
        return;
    }

    container.innerHTML = tasks.map(task => `
        <div class="task-item theme-card" data-id="${task.id}">
            <div class="task-content">
                <h3>${task.title}</h3>
                <p>${task.description || ''}</p>
            </div>
            <div class="task-meta">
                <span class="theme-priority ${task.priority}">${task.priority}</span>
            </div>
        </div>
    `).join('');
}
APP_RESOLVED

    log_info "标记冲突已解决："
    git add css/style.css js/app.js

    log_info "完成合并提交："
    git commit -m "merge: 合并主题功能与响应式布局（手动解决冲突）" --quiet
    log_info "冲突解决完成！"
fi

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_note "三方合并创建了一个合并提交（M），它有两个父提交"
log_note "历史中可以看到分支曾经分叉的痕迹"

pause

# ============================================================
# 练习 3: Rebase with Conflicts
# ============================================================
log_step "练习 3: Rebase with Conflicts"

log_info "为了演示 rebase，我们需要重置状态并创建新的分支..."
log_info "让我们创建一个全新的场景来练习 rebase。"

# 回到 main 并创建新分支用于 rebase 练习
git checkout main 2>/dev/null || git switch main

# 创建 feature/rebase-demo 分支
git checkout -b feature/rebase-demo 2>/dev/null || git switch -c feature/rebase-demo

# 在 feature 上做修改
echo "// 新增功能：导出任务
function exportTasks(tasks) {
    const csv = tasks.map(t => t.title + ',' + t.priority).join('\n');
    return '标题,优先级\n' + csv;
}" > js/export.js
git add js/export.js
git commit -m "feat: 添加任务导出功能" --quiet
log_info "feature/rebase-demo: feat: 添加任务导出功能"

# 同时在 main 上做其他修改（制造分叉）
git checkout main 2>/dev/null || git switch main
echo "// 新增：版本信息
const APP_VERSION = '1.1.0';
const BUILD_DATE = new Date().toISOString();" > js/version.js
git add js/version.js
git commit -m "feat: 添加版本信息" --quiet
log_info "main: feat: 添加版本信息"

echo ""
log_info "现在 feature/rebase-demo 落后于 main。"
log_info "使用 rebase 将 feature 变基到 main 的顶部："
echo ""
log_cmd "git checkout feature/rebase-demo"
git checkout feature/rebase-demo 2>/dev/null || git switch feature/rebase-demo

echo ""
log_cmd "git rebase main"
echo ""
git rebase main
echo ""

log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_info "Rebase 成功！feature 分支的提交被重新应用到了 main 的顶部"
log_note "这次没有冲突，因为修改的是不同的文件"
log_note "注意提交历史是线性的，没有分叉！"

# 现在 fast-forward 合并
log_info "现在可以快进合并 feature 到 main："
git checkout main 2>/dev/null || git switch main
git merge feature/rebase-demo
echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

log_info "完全线性的历史！这就是 rebase 的优势"

git branch -d feature/rebase-demo 2>/dev/null || true

pause

# ============================================================
# 练习 4: Abort and Retry（放弃与重试）
# ============================================================
log_step "练习 4: Abort and Retry 策略"

log_info "让我们模拟一个复杂冲突场景，练习 abort 操作..."

# 创建两个有冲突的分支
git checkout main 2>/dev/null || git switch main
git checkout -b feature/abort-demo 2>/dev/null || git switch -c feature/abort-demo

# 修改 version.js
echo "// 版本信息 - feature 分支版本
const APP_VERSION = '2.0.0-feature';
const FEATURE_NAME = 'abort-demo';" > js/version.js
git add js/version.js
git commit -m "feat: 修改版本信息（feature）" --quiet

# 在 main 上做不同修改
git checkout main 2>/dev/null || git switch main
echo "// 版本信息 - main 分支版本
const APP_VERSION = '1.2.0';
const RELEASE_NAME = 'stable';" > js/version.js
git add js/version.js
git commit -m "feat: 更新版本号（main）" --quiet

echo ""
log_info "尝试合并（预期冲突）："
git checkout feature/abort-demo 2>/dev/null || git switch feature/abort-demo
echo ""
log_cmd "git rebase main"
if git rebase main 2>&1; then
    log_info "没有冲突（意外）"
else
    echo ""
    log_warn "冲突发生！这次我们选择放弃 rebase："
    echo ""
    log_cmd "git rebase --abort"
    git rebase --abort
    log_info "Rebase 已放弃，回到了 rebase 前的状态"

    echo ""
    log_cmd "git status"
    git status
    echo ""

    log_info "放弃后重新尝试 — 这次选择合并而不是 rebase："
    log_cmd "git checkout main"
    git checkout main 2>/dev/null || git switch main

    echo ""
    log_cmd "git merge feature/abort-demo"
    if git merge feature/abort-demo 2>&1; then
        log_info "合并成功（没有冲突的话）"
    else
        log_info "解决冲突..."
        echo "// 版本信息 — 合并版本
const APP_VERSION = '2.0.0';
const FEATURE_NAME = 'abort-demo';
const RELEASE_NAME = 'stable';" > js/version.js
        git add js/version.js
        git commit -m "merge: 合并版本信息（解决冲突）" --quiet
        log_info "冲突已解决并完成合并"
    fi
fi

echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""

# 清理
git branch -d feature/abort-demo 2>/dev/null || true
git branch -D feature/abort-demo 2>/dev/null || true

pause

# ============================================================
# 练习总结
# ============================================================
log_step "练习总结"

echo ""
log_info "恭喜！你已完成所有 Merge vs Rebase 练习。你学会了："
echo ""
echo "  1. Fast-forward merge — 没有分叉时的快进合并"
echo "  2. Three-way merge — 处理分叉分支的合并"
echo "  3. 手动解决冲突 — 理解冲突标记并合并代码"
echo "  4. Rebase — 将分支变基到最新状态"
echo "  5. Abort 策略 — 使用 --abort 放弃冲突操作"
echo ""
echo "  核心要点："
echo "  - Merge 保留完整历史，Rebase 创建线性历史"
echo "  - 公共分支用 Merge，个人分支可以用 Rebase"
echo "  - 永远不要 rebase 已推送的公共分支（黄金法则）"
echo ""
log_info "下一步：尝试场景 05（Cherry-pick & Stash）来学习更多高级操作！"
