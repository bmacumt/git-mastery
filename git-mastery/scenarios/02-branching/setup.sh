#!/usr/bin/env bash
# ============================================================
# 场景 02: 分支管理 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 02: 分支管理 — 环境初始化"

# --- 初始化场景 ---
log_step "初始化场景"
init_scenario "02-branching"

# --- 复制项目模板 ---
log_step "复制项目模板"
copy_project_template

SCENARIO_DIR="/tmp/git-mastery/02-branching"
cd "$SCENARIO_DIR"

# --- 创建基线提交（5 个提交）---
log_step "创建基线提交历史"

# 提交 1: 初始化项目
git add .
git commit -m "chore: 初始化项目" --quiet
log_info "提交 1: chore: 初始化项目"

# 提交 2: 添加基础样式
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

main {
    max-width: 800px;
    margin: 2rem auto;
    padding: 0 1rem;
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

# 提交 3: 添加用户模块
cat > js/user.js << 'JS'
// TaskFlow 用户管理模块

class UserManager {
    constructor() {
        this.storageKey = 'taskflow-users';
        this.users = this.loadUsers();
    }

    loadUsers() {
        const data = localStorage.getItem(this.storageKey);
        return data ? JSON.parse(data) : [];
    }

    saveUsers() {
        localStorage.setItem(this.storageKey, JSON.stringify(this.users));
    }

    addUser({ name, email, role }) {
        const user = {
            id: Date.now(),
            name,
            email,
            role: role || 'member',
            createdAt: new Date().toISOString()
        };
        this.users.push(user);
        this.saveUsers();
        return user;
    }

    getUserById(id) {
        return this.users.find(u => u.id === id) || null;
    }
}
JS
git add js/user.js
git commit -m "feat: 添加用户管理模块" --quiet
log_info "提交 3: feat: 添加用户管理模块"

# 提交 4: 添加任务模块
cat > js/task.js << 'JS'
// TaskFlow 任务管理模块

class TaskManager {
    constructor() {
        this.storageKey = 'taskflow-tasks';
        this.tasks = this.loadTasks();
    }

    loadTasks() {
        const data = localStorage.getItem(this.storageKey);
        return data ? JSON.parse(data) : [];
    }

    saveTasks() {
        localStorage.setItem(this.storageKey, JSON.stringify(this.tasks));
    }

    addTask({ title, description, priority }) {
        const task = {
            id: Date.now(),
            title,
            description,
            priority,
            completed: false,
            createdAt: new Date().toISOString()
        };
        this.tasks.push(task);
        this.saveTasks();
        return task;
    }

    deleteTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
        this.saveTasks();
    }

    toggleTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) {
            task.completed = !task.completed;
            this.saveTasks();
        }
    }

    getAllTasks() {
        return [...this.tasks];
    }
}
JS
git add js/task.js
git commit -m "feat: 添加任务管理功能" --quiet
log_info "提交 4: feat: 添加任务管理功能"

# 提交 5: 更新页面结构
cat > index.html << 'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TaskFlow - 任务管理系统</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <header>
        <h1>TaskFlow</h1>
        <nav>
            <a href="#tasks">任务列表</a>
            <a href="#users">用户管理</a>
        </nav>
    </header>

    <main>
        <section id="task-form">
            <h2>创建任务</h2>
            <form id="create-task-form">
                <input type="text" id="task-title" placeholder="任务标题" required>
                <textarea id="task-desc" placeholder="任务描述"></textarea>
                <select id="task-priority">
                    <option value="low">低优先级</option>
                    <option value="medium" selected>中优先级</option>
                    <option value="high">高优先级</option>
                </select>
                <button type="submit">添加任务</button>
            </form>
        </section>

        <section id="tasks">
            <h2>任务列表</h2>
            <div id="task-list"></div>
        </section>
    </main>

    <footer>
        <p>TaskFlow v1.0.0 - Git 教学演示项目</p>
    </footer>

    <script src="js/user.js"></script>
    <script src="js/task.js"></script>
    <script src="js/app.js"></script>
</body>
</html>
HTML
git add index.html
git commit -m "docs: 更新页面结构" --quiet
log_info "提交 5: docs: 更新页面结构"

# --- 显示最终状态 ---
log_step "初始化完成"
echo ""
log_info "提交历史："
show_log
echo ""
log_info "场景目录: $SCENARIO_DIR"
log_info "运行 'cd $SCENARIO_DIR' 进入项目"
log_info "运行 'bash $(dirname "${BASH_SOURCE[0]}")/exercises.sh' 开始练习"
