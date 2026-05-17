#!/usr/bin/env bash
# ============================================================
# 场景 01: Git 基础 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 01: Git 基础 — 环境初始化"

# --- 初始化场景 ---
log_step "初始化场景"
init_scenario "01-basics"

# --- 复制项目模板 ---
log_step "复制项目模板"
copy_project_template

# --- 创建基线提交 ---
SCENARIO_DIR="/tmp/git-mastery/01-basics"
cd "$SCENARIO_DIR"

log_step "创建基线提交"

# 提交 1: 初始化项目（所有文件）
git add .
git commit -m "chore: 初始化项目" --quiet
log_info "提交 1: chore: 初始化项目"

# 提交 2: 添加任务管理功能（修改 task.js）
cat > js/task.js << 'TASKJS'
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

    getTaskById(id) {
        return this.tasks.find(t => t.id === id) || null;
    }

    getTasksByPriority(priority) {
        return this.tasks.filter(t => t.priority === priority);
    }

    getCompletedTasks() {
        return this.tasks.filter(t => t.completed);
    }

    getPendingTasks() {
        return this.tasks.filter(t => !t.completed);
    }

    getStats() {
        return {
            total: this.tasks.length,
            completed: this.getCompletedTasks().length,
            pending: this.getPendingTasks().length,
            high: this.getTasksByPriority('high').length
        };
    }

    // 新增：按关键字搜索任务
    searchTasks(keyword) {
        return this.tasks.filter(t =>
            t.title.includes(keyword) || (t.description && t.description.includes(keyword))
        );
    }

    // 新增：批量完成任务
    completeMultiple(ids) {
        ids.forEach(id => this.toggleTask(id));
    }
}
TASKJS
git add js/task.js
git commit -m "feat: 添加任务管理功能" --quiet
log_info "提交 2: feat: 添加任务管理功能"

# 提交 3: 更新 README（修改 index.html 的 footer 信息）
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
            <a href="#stats">统计面板</a>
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
            <div id="task-list">
                <!-- 任务动态渲染 -->
            </div>
        </section>
    </main>

    <footer>
        <p>TaskFlow v1.1.0 - Git 教学演示项目</p>
    </footer>

    <script src="js/user.js"></script>
    <script src="js/task.js"></script>
    <script src="js/app.js"></script>
</body>
</html>
HTML
git add index.html
git commit -m "docs: 更新 README" --quiet
log_info "提交 3: docs: 更新 README"

# --- 显示最终状态 ---
log_step "初始化完成"
show_log
echo ""
log_info "场景目录: $SCENARIO_DIR"
log_info "运行 'cd $SCENARIO_DIR' 进入项目"
log_info "运行 'bash $(dirname "${BASH_SOURCE[0]}")/exercises.sh' 开始练习"
