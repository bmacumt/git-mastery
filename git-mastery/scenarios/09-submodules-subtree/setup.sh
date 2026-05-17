#!/usr/bin/env bash
# ============================================================
# 场景 09：Submodule 与 Subtree — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# --- 初始化场景 ---
init_scenario "09-submodules-subtree"

SCENARIO_DIR="/tmp/git-mastery/09-submodules-subtree"

log_step "创建子仓库: taskflow-ui（共享 UI 库）"
mkdir -p "$SCENARIO_DIR/repos"
cd "$SCENARIO_DIR/repos"

# --- 创建 taskflow-ui 子仓库 ---
git init taskflow-ui
cd taskflow-ui
git config user.name "学习者"
git config user.email "learner@git-mastery.local"

mkdir -p css components

cat > css/buttons.css << 'CSS'
/* TaskFlow UI - Button Styles */
.btn {
    padding: 8px 16px;
    border-radius: 4px;
    font-size: 14px;
    cursor: pointer;
}
.btn-primary {
    background-color: #007bff;
    color: white;
    border: none;
}
.btn-secondary {
    background-color: #6c757d;
    color: white;
    border: none;
}
CSS

cat > components/Button.js << 'JS'
class Button {
    constructor(label, type = 'primary') {
        this.label = label;
        this.type = type;
    }
    render() {
        return `<button class="btn btn-${this.type}">${this.label}</button>`;
    }
}
module.exports = Button;
JS

cat > README.md << 'MD'
# TaskFlow UI

共享 UI 组件库，提供按钮、输入框等常用组件。
MD

git add .
git commit -m "feat: initial UI library with button component" --quiet

# 添加第二个提交（后续用于更新子模块练习）
cat > css/forms.css << 'CSS'
/* TaskFlow UI - Form Styles */
.form-group {
    margin-bottom: 16px;
}
.form-label {
    display: block;
    margin-bottom: 4px;
    font-weight: 600;
}
.form-input {
    padding: 8px;
    border: 1px solid #ccc;
    border-radius: 4px;
    width: 100%;
}
CSS

cat > components/Input.js << 'JS'
class Input {
    constructor(placeholder, type = 'text') {
        this.placeholder = placeholder;
        this.type = type;
    }
    render() {
        return `<input class="form-input" type="${this.type}" placeholder="${this.placeholder}" />`;
    }
}
module.exports = Input;
JS

git add .
git commit -m "feat: add form input component" --quiet

log_info "taskflow-ui 仓库已创建（2 个提交）"

# --- 创建 taskflow-utils 子仓库 ---
log_step "创建子仓库: taskflow-utils（工具函数库）"
cd "$SCENARIO_DIR/repos"

git init taskflow-utils
cd taskflow-utils
git config user.name "学习者"
git config user.email "learner@git-mastery.local"

cat > helpers.js << 'JS'
// TaskFlow Utils - Helper Functions

function formatDate(date) {
    const d = new Date(date);
    return d.toLocaleDateString('zh-CN');
}

function generateId() {
    return Math.random().toString(36).substring(2, 9);
}

function debounce(fn, delay = 300) {
    let timer = null;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn.apply(this, args), delay);
    };
}

module.exports = { formatDate, generateId, debounce };
JS

cat > format.js << 'JS'
// TaskFlow Utils - Format Functions

function capitalize(str) {
    if (!str) return '';
    return str.charAt(0).toUpperCase() + str.slice(1);
}

function truncate(str, maxLength = 50) {
    if (str.length <= maxLength) return str;
    return str.substring(0, maxLength) + '...';
}

module.exports = { capitalize, truncate };
JS

cat > README.md << 'MD'
# TaskFlow Utils

通用工具函数库，提供日期格式化、字符串处理等常用函数。
MD

git add .
git commit -m "feat: initial utils library with helpers and format" --quiet

log_info "taskflow-utils 仓库已创建（1 个提交）"

# --- 创建主仓库 taskflow-app ---
log_step "创建主仓库: taskflow-app"
cd "$SCENARIO_DIR"

git init taskflow-app
cd taskflow-app
git config user.name "学习者"
git config user.email "learner@git-mastery.local"

cat > index.html << 'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>TaskFlow App</title>
</head>
<body>
    <div id="app">
        <h1>TaskFlow - 任务管理应用</h1>
        <div id="task-list"></div>
    </div>
    <script src="app.js"></script>
</body>
</html>
HTML

cat > app.js << 'JS'
// TaskFlow App - 主入口
const tasks = [];

function addTask(name) {
    tasks.push({ id: Date.now(), name, done: false });
    renderTasks();
}

function renderTasks() {
    const list = document.getElementById('task-list');
    list.innerHTML = tasks.map(t =>
        `<div class="task">${t.name}</div>`
    ).join('');
}

addTask('学习 Git Submodule');
addTask('学习 Git Subtree');
JS

cat > README.md << 'MD'
# TaskFlow App

任务管理应用的主仓库。
本练习将学习如何使用 Submodule 和 Subtree 管理外部依赖。
MD

git add .
git commit -m "feat: initial taskflow application" --quiet

log_info "taskflow-app 主仓库已创建（1 个提交）"

log_step "场景 09 初始化完成"
log_info "主仓库: $SCENARIO_DIR/taskflow-app"
log_info "子仓库: $SCENARIO_DIR/repos/taskflow-ui"
log_info "子仓库: $SCENARIO_DIR/repos/taskflow-utils"
log_note "请运行 exercises.sh 开始练习"
