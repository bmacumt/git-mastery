#!/usr/bin/env bash
# ============================================================
# 场景 03: Git Flow 工作流 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 03: Git Flow 工作流 — 环境初始化"

# --- 初始化场景 ---
log_step "初始化场景"
init_scenario "03-gitflow"

# --- 复制项目模板 ---
log_step "复制项目模板"
copy_project_template

SCENARIO_DIR="/tmp/git-mastery/03-gitflow"
cd "$SCENARIO_DIR"

# --- 创建 main 分支的初始提交 ---
log_step "创建 main 分支基线"
git add .
git commit -m "chore: 初始化项目" --quiet
log_info "main: chore: 初始化项目"

# 给初始提交打标签
git tag -a v0.1.0 -m "初始版本 v0.1.0"
log_info "标签: v0.1.0"

# --- 创建 develop 分支 ---
log_step "创建 develop 分支"
git checkout -b develop 2>/dev/null || git switch -c develop

# 在 develop 上添加一些开发中的功能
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

    getStats() {
        return {
            total: this.tasks.length,
            completed: this.tasks.filter(t => t.completed).length,
            pending: this.tasks.filter(t => !t.completed).length
        };
    }
}
TASKJS
git add js/task.js
git commit -m "feat: 完善任务管理模块" --quiet
log_info "develop: feat: 完善任务管理模块"

# --- 创建 feature/login 分支 ---
log_step "创建 feature/login 分支"
git checkout -b feature/login 2>/dev/null || git switch -c feature/login

cat > js/login.js << 'LOGINJS'
// TaskFlow 登录模块

class LoginManager {
    constructor() {
        this.storageKey = 'taskflow-session';
    }

    login({ email, password }) {
        if (email && password) {
            const session = {
                user: email,
                token: 'mock-token-' + Date.now(),
                loginAt: new Date().toISOString()
            };
            localStorage.setItem(this.storageKey, JSON.stringify(session));
            return { success: true, session };
        }
        return { success: false, error: '邮箱和密码不能为空' };
    }

    logout() {
        localStorage.removeItem(this.storageKey);
    }

    isLoggedIn() {
        return !!localStorage.getItem(this.storageKey);
    }
}
LOGINJS
git add js/login.js
git commit -m "feat: 添加登录管理模块" --quiet
log_info "feature/login: feat: 添加登录管理模块"

# --- 创建 feature/dashboard 分支 ---
log_step "创建 feature/dashboard 分支"
git checkout develop 2>/dev/null || git switch develop
git checkout -b feature/dashboard 2>/dev/null || git switch -c feature/dashboard

cat > js/dashboard.js << 'DASHBOARDJS'
// TaskFlow 仪表盘模块

class DashboardManager {
    constructor(taskManager) {
        this.taskManager = taskManager;
    }

    renderOverview() {
        const stats = this.taskManager.getStats();
        return {
            totalTasks: stats.total,
            completed: stats.completed,
            pending: stats.pending
        };
    }

    renderCharts() {
        return { type: 'bar', data: [] };
    }
}
DASHBOARDJS
git add js/dashboard.js
git commit -m "feat: 添加仪表盘模块" --quiet
log_info "feature/dashboard: feat: 添加仪表盘模块"

# --- 创建 release/1.0.0 分支 ---
log_step "创建 release/1.0.0 分支"
git checkout develop 2>/dev/null || git switch develop
git checkout -b release/1.0.0 2>/dev/null || git switch -c release/1.0.0

# 更新版本号
cat > package.json << 'PKGJSON'
{
  "name": "taskflow",
  "version": "1.0.0",
  "description": "TaskFlow - 任务管理系统（Git教学演示项目）",
  "main": "backend/server.js",
  "scripts": {
    "start": "node backend/server.js",
    "test": "node tests/task.test.js && node tests/user.test.js"
  },
  "keywords": ["taskflow", "git", "tutorial"],
  "license": "MIT"
}
PKGJSON
git add package.json
git commit -m "chore: 更新版本号至 1.0.0" --quiet
log_info "release/1.0.0: chore: 更新版本号至 1.0.0"

# --- 切回 develop ---
git checkout develop 2>/dev/null || git switch develop

# --- 显示最终状态 ---
log_step "初始化完成"
echo ""
log_info "分支结构："
echo ""
log_cmd "git log --oneline --graph --all --decorate"
echo ""
git log --oneline --graph --all --decorate
echo ""
log_info "分支列表："
echo ""
git branch -a
echo ""
log_info "场景目录: $SCENARIO_DIR"
log_info "运行 'cd $SCENARIO_DIR' 进入项目"
log_info "运行 'bash $(dirname "${BASH_SOURCE[0]}")/exercises.sh' 开始练习"
