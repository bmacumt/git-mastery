#!/usr/bin/env bash
# ============================================================
# 场景 04: Merge vs Rebase — 环境初始化
# 创建两个分支，在相同文件的相同区域有不同修改以产生冲突
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 04: Merge vs Rebase — 环境初始化"

# --- 初始化场景 ---
log_step "初始化场景"
init_scenario "04-merge-rebase"

# --- 复制项目模板 ---
log_step "复制项目模板"
copy_project_template

SCENARIO_DIR="/tmp/git-mastery/04-merge-rebase"
cd "$SCENARIO_DIR"

# --- 创建基线提交 ---
log_step "创建基线提交"

# 提交 1: 初始化项目
git add .
git commit -m "chore: 初始化项目" --quiet
log_info "提交 1: chore: 初始化项目"

# 提交 2: 设置基础样式（包含 header 样式 — 冲突区域）
cat > css/style.css << 'CSS'
/* TaskFlow 样式表 */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: #f5f5f5;
    color: #333;
    line-height: 1.6;
}

header {
    background: #2c3e50;
    color: white;
    padding: 1rem 2rem;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

header h1 {
    font-size: 1.5rem;
}

header nav a {
    color: white;
    text-decoration: none;
    margin-left: 1.5rem;
    opacity: 0.8;
}

header nav a:hover {
    opacity: 1;
}

main {
    max-width: 800px;
    margin: 2rem auto;
    padding: 0 1rem;
}

#task-form {
    background: white;
    padding: 1.5rem;
    border-radius: 8px;
    margin-bottom: 2rem;
    box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

footer {
    text-align: center;
    padding: 2rem;
    color: #999;
    font-size: 0.875rem;
}
CSS
git add css/style.css
git commit -m "feat: 添加基础样式" --quiet
log_info "提交 2: feat: 添加基础样式"

# 提交 3: 设置基础 app.js（包含初始化逻辑 — 冲突区域）
cat > js/app.js << 'APPJS'
// TaskFlow 主应用逻辑

document.addEventListener('DOMContentLoaded', () => {
    console.log('TaskFlow 应用已启动');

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
        container.innerHTML = '<p class="empty-state">暂无任务</p>';
        return;
    }

    container.innerHTML = tasks.map(task => `
        <div class="task-item" data-id="${task.id}">
            <h3>${task.title}</h3>
            <p>${task.description || ''}</p>
        </div>
    `).join('');
}
APPJS
git add js/app.js
git commit -m "feat: 添加应用主逻辑" --quiet
log_info "提交 3: feat: 添加应用主逻辑"

# --- 记录分叉点 ---
DIVERGE_COMMIT=$(git rev-parse HEAD)
log_info "分叉点: $DIVERGE_COMMIT"

# --- 创建 feature-a 分支（修改 style.css 和 app.js 的相同区域）---
log_step "创建 feature/add-theme 分支"
git checkout -b feature/add-theme 2>/dev/null || git switch -c feature/add-theme

# 修改 style.css（修改 header 部分 — 这会产生冲突）
cat > css/style.css << 'CSS_FEATURE'
/* TaskFlow 样式表 — 主题版本 */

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

/* ===== 主题 Header ===== */
header {
    background: linear-gradient(90deg, #6366f1, #8b5cf6);
    color: white;
    padding: 1.5rem 2rem;
    display: flex;
    justify-content: space-between;
    align-items: center;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

header h1 {
    font-size: 1.8rem;
    font-weight: 700;
    letter-spacing: -0.5px;
}

header nav a {
    color: white;
    text-decoration: none;
    margin-left: 1.5rem;
    opacity: 0.9;
    transition: opacity 0.2s;
}

header nav a:hover {
    opacity: 1;
    text-decoration: underline;
}

main {
    max-width: 800px;
    margin: 2rem auto;
    padding: 0 1rem;
}

#task-form {
    background: white;
    padding: 1.5rem;
    border-radius: 12px;
    margin-bottom: 2rem;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

/* 主题新增样式 */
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
    padding: 2rem;
    color: rgba(255,255,255,0.7);
    font-size: 0.875rem;
}
CSS_FEATURE
git add css/style.css
git commit -m "feat: 添加渐变主题样式" --quiet
log_info "feature/add-theme: feat: 添加渐变主题样式"

# 修改 app.js（修改 DOMContentLoaded 部分 — 这也会产生冲突）
cat > js/app.js << 'APP_FEATURE'
// TaskFlow 主应用逻辑 — 带主题切换

const ThemeManager = {
    current: 'light',
    toggle() {
        this.current = this.current === 'light' ? 'dark' : 'light';
        document.body.className = this.current;
    }
};

document.addEventListener('DOMContentLoaded', () => {
    console.log('TaskFlow 应用已启动（主题版本）');

    // 初始化主题
    const savedTheme = localStorage.getItem('taskflow-theme') || 'light';
    document.body.className = savedTheme;
    ThemeManager.current = savedTheme;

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
        container.innerHTML = '<p class="empty-state">暂无任务，开始创建吧</p>';
        return;
    }

    container.innerHTML = tasks.map(task => `
        <div class="task-item theme-card" data-id="${task.id}">
            <h3>${task.title}</h3>
            <p>${task.description || ''}</p>
            <span class="theme-priority ${task.priority}">${task.priority}</span>
        </div>
    `).join('');
}
APP_FEATURE
git add js/app.js
git commit -m "feat: 添加主题切换功能" --quiet
log_info "feature/add-theme: feat: 添加主题切换功能"

# --- 回到 main，在相同区域做不同修改 ---
log_step "在 main 上进行不同修改（制造冲突条件）"
git checkout main 2>/dev/null || git switch main

# 修改 style.css（修改 header 部分 — 与 feature 冲突）
cat > css/style.css << 'CSS_MAIN'
/* TaskFlow 样式表 — 响应式版本 */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: #f5f5f5;
    color: #333;
    line-height: 1.6;
}

/* ===== 响应式 Header ===== */
header {
    background: #1a1a2e;
    color: white;
    padding: 1rem;
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    align-items: center;
}

header h1 {
    font-size: 1.5rem;
    color: #e94560;
}

header nav {
    display: flex;
    gap: 0.5rem;
}

header nav a {
    color: #eee;
    text-decoration: none;
    padding: 0.5rem 1rem;
    border-radius: 4px;
    transition: background 0.2s;
}

header nav a:hover {
    background: rgba(255,255,255,0.1);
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
    border-radius: 8px;
    margin-bottom: 1rem;
    box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

footer {
    text-align: center;
    padding: 1rem;
    color: #999;
    font-size: 0.875rem;
}
CSS_MAIN
git add css/style.css
git commit -m "feat: 添加响应式布局" --quiet
log_info "main: feat: 添加响应式布局"

# 修改 app.js（修改初始化部分 — 与 feature 冲突）
cat > js/app.js << 'APP_MAIN'
// TaskFlow 主应用逻辑 — 响应式版本

const ResponsiveHelper = {
    isMobile() {
        return window.innerWidth <= 768;
    },
    onResize(callback) {
        window.addEventListener('resize', callback);
    }
};

document.addEventListener('DOMContentLoaded', () => {
    console.log('TaskFlow 应用已启动（响应式版本）');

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
        container.innerHTML = '<p class="empty-state">还没有任务</p>';
        return;
    }

    container.innerHTML = tasks.map(task => `
        <div class="task-item" data-id="${task.id}">
            <div class="task-content">
                <h3>${task.title}</h3>
                <p>${task.description || ''}</p>
            </div>
            <div class="task-meta">
                <span class="priority-badge ${task.priority}">${task.priority}</span>
            </div>
        </div>
    `).join('');
}
APP_MAIN
git add js/app.js
git commit -m "feat: 添加响应式适配逻辑" --quiet
log_info "main: feat: 添加响应式适配逻辑"

# --- 创建用于 fast-forward 演示的分支 ---
log_step "创建 fast-forward 演示分支"
git checkout -b feature/no-conflict 2>/dev/null || git switch -c feature/no-conflict

# 这个分支修改的是不冲突的文件
echo "// TaskFlow 工具函数
function generateId() {
    return Date.now().toString(36) + Math.random().toString(36).substr(2);
}

function formatDate(date) {
    return new Date(date).toLocaleDateString('zh-CN');
}" > js/utils.js
git add js/utils.js
git commit -m "feat: 添加工具函数" --quiet
log_info "feature/no-conflict: feat: 添加工具函数（不冲突）"

# 回到 main
git checkout main 2>/dev/null || git switch main

# --- 显示最终状态 ---
log_step "初始化完成"
echo ""
log_info "分支状态："
echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""
log_info "冲突已预设在 css/style.css 和 js/app.js 中"
log_info "两个分支修改了相同的区域，合并时将产生冲突"
echo ""
log_info "场景目录: $SCENARIO_DIR"
log_info "运行 'cd $SCENARIO_DIR' 进入项目"
log_info "运行 'bash $(dirname "${BASH_SOURCE[0]}")/exercises.sh' 开始练习"
