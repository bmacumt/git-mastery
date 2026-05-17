#!/usr/bin/env bash
# ============================================================
# 场景 11：Reflog 与灾难恢复 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# --- 初始化场景 ---
init_scenario "11-reflog-recovery"

SCENARIO_DIR="/tmp/git-mastery/11-reflog-recovery"
cd "$SCENARIO_DIR"

log_step "复制项目模板"
copy_project_template

log_step "创建丰富的提交历史"

# --- 初始提交 ---
git add .
git commit -m "feat: initial project skeleton" --quiet

# --- 在 main 上添加基础功能 (提交 1-5) ---
create_commit "js/app.js" \
"// TaskFlow App v1.0
const App = {
    name: 'TaskFlow',
    version: '1.0.0',
    init() {
        console.log(this.name + ' v' + this.version + ' initialized');
    }
};

document.addEventListener('DOMContentLoaded', () => App.init());
" \
"feat: add basic app initialization"

create_commit "js/task.js" \
"// Task Manager Module
class TaskManager {
    constructor() {
        this.tasks = [];
    }

    addTask(title, priority = 'medium') {
        const task = {
            id: Date.now(),
            title,
            priority,
            completed: false,
            createdAt: new Date()
        };
        this.tasks.push(task);
        return task;
    }

    completeTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) task.completed = true;
    }
}

module.exports = TaskManager;
" \
"feat: add task management module"

create_commit "css/style.css" \
"/* TaskFlow Styles */
* { margin: 0; padding: 0; box-sizing: border-box; }
body { font-family: sans-serif; line-height: 1.6; }
.container { max-width: 960px; margin: 0 auto; padding: 20px; }
.task-item { padding: 10px; border: 1px solid #ddd; margin: 5px 0; }
.task-item.completed { text-decoration: line-through; opacity: 0.6; }
" \
"feat: add base CSS styles"

create_commit "index.html" \
"<!DOCTYPE html>
<html lang=\"zh-CN\">
<head>
    <meta charset=\"UTF-8\">
    <title>TaskFlow - 任务管理</title>
    <link rel=\"stylesheet\" href=\"css/style.css\">
</head>
<body>
    <div class=\"container\">
        <h1>TaskFlow</h1>
        <div id=\"task-form\"></div>
        <div id=\"task-list\"></div>
    </div>
    <script src=\"js/task.js\"></script>
    <script src=\"js/app.js\"></script>
</body>
</html>
" \
"feat: add main HTML page"

create_commit "README.md" \
"# TaskFlow

任务管理应用。

## 功能
- 添加任务
- 完成任务
- 按优先级排序
" \
"docs: add project README"

# --- 创建 feature/user-auth 分支 (提交 6-8) ---
git checkout -b feature/user-auth
git config user.name "学习者"
git config user.email "learner@git-mastery.local"

create_commit "js/user.js" \
"// User Authentication Module
class UserAuth {
    constructor() {
        this.currentUser = null;
        this.isAuthenticated = false;
    }

    login(username, password) {
        if (this.validateCredentials(username, password)) {
            this.currentUser = { username, loginTime: new Date() };
            this.isAuthenticated = true;
            return true;
        }
        return false;
    }

    logout() {
        this.currentUser = null;
        this.isAuthenticated = false;
    }

    validateCredentials(username, password) {
        return username && password && password.length >= 6;
    }
}

module.exports = UserAuth;
" \
"feat: add user authentication module"

create_commit "js/auth-middleware.js" \
"// Auth Middleware
function requireAuth(req, res, next) {
    if (!req.session || !req.session.userId) {
        return res.redirect('/login');
    }
    next();
}

function authRoutes(app) {
    app.post('/login', (req, res) => {
        const { username, password } = req.body;
        // authenticate...
    });

    app.post('/logout', (req, res) => {
        req.session.destroy();
        res.redirect('/');
    });
}

module.exports = { requireAuth, authRoutes };
" \
"feat: add auth middleware and routes"

create_commit "tests/user.test.js" \
"// User Auth Tests
const UserAuth = require('../js/user');

describe('UserAuth', () => {
    let auth;
    beforeEach(() => { auth = new UserAuth(); });

    test('should login with valid credentials', () => {
        expect(auth.login('testuser', 'password123')).toBe(true);
        expect(auth.isAuthenticated).toBe(true);
    });

    test('should reject invalid credentials', () => {
        expect(auth.login('testuser', '123')).toBe(false);
        expect(auth.isAuthenticated).toBe(false);
    });

    test('should logout correctly', () => {
        auth.login('testuser', 'password123');
        auth.logout();
        expect(auth.isAuthenticated).toBe(false);
        expect(auth.currentUser).toBeNull();
    });
});
" \
"test: add user authentication tests"

# --- 回到 main 创建 feature/api 分支 (提交 9-11) ---
git checkout main

git checkout -b feature/api
git config user.name "学习者"
git config user.email "learner@git-mastery.local"

create_commit "backend/routes.js" \
"// API Routes
const express = require('express');
const router = express.Router();

router.get('/tasks', async (req, res) => {
    try {
        const tasks = await Task.find({});
        res.json({ success: true, data: tasks });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

router.post('/tasks', async (req, res) => {
    try {
        const task = new Task(req.body);
        await task.save();
        res.status(201).json({ success: true, data: task });
    } catch (err) {
        res.status(400).json({ success: false, error: err.message });
    }
});

module.exports = router;
" \
"feat: add task API routes"

create_commit "backend/server.js" \
"// Express Server
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use('/api', require('./routes'));

app.listen(PORT, () => {
    console.log('Server running on port ' + PORT);
});

module.exports = app;
" \
"feat: add express server setup"

create_commit "backend/db.js" \
"// Database Configuration
const mongoose = require('mongoose');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/taskflow';

mongoose.connect(MONGO_URI, {
    useNewUrlParser: true,
    useUnifiedTopology: true
}).then(() => {
    console.log('Connected to MongoDB');
}).catch(err => {
    console.error('MongoDB connection error:', err);
});

const TaskSchema = new mongoose.Schema({
    title: { type: String, required: true },
    priority: { type: String, enum: ['low', 'medium', 'high'], default: 'medium' },
    completed: { type: Boolean, default: false }
}, { timestamps: true });

module.exports = { mongoose, Task: mongoose.model('Task', TaskSchema) };
" \
"feat: add database configuration and Task model"

# --- 回到 main 添加更多功能 (提交 12-15) ---
git checkout main

create_commit "js/utils.js" \
"// Utility Functions
function formatDate(date) {
    return new Date(date).toLocaleDateString('zh-CN');
}

function generateId() {
    return Math.random().toString(36).substring(2, 9);
}

function debounce(fn, delay) {
    let timer;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn.apply(this, args), delay);
    };
}

module.exports = { formatDate, generateId, debounce };
" \
"feat: add utility helper functions"

create_commit "js/task.js" \
"// Task Manager Module v2.0
class TaskManager {
    constructor() {
        this.tasks = [];
    }

    addTask(title, priority = 'medium') {
        const task = {
            id: Date.now(),
            title,
            priority,
            completed: false,
            createdAt: new Date()
        };
        this.tasks.push(task);
        return task;
    }

    completeTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) task.completed = true;
    }

    deleteTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
    }

    getTasksByPriority(priority) {
        return this.tasks.filter(t => t.priority === priority);
    }

    getStats() {
        return {
            total: this.tasks.length,
            completed: this.tasks.filter(t => t.completed).length,
            pending: this.tasks.filter(t => !t.completed).length
        };
    }
}

module.exports = TaskManager;
" \
"feat: enhance task manager with delete and stats"

create_commit "tests/task.test.js" \
"// Task Manager Tests
const TaskManager = require('../js/task');

describe('TaskManager', () => {
    let tm;
    beforeEach(() => { tm = new TaskManager(); });

    test('should add a task', () => {
        const task = tm.addTask('Test task');
        expect(task.title).toBe('Test task');
        expect(tm.tasks.length).toBe(1);
    });

    test('should complete a task', () => {
        const task = tm.addTask('Test task');
        tm.completeTask(task.id);
        expect(task.completed).toBe(true);
    });

    test('should delete a task', () => {
        const task = tm.addTask('Test task');
        tm.deleteTask(task.id);
        expect(tm.tasks.length).toBe(0);
    });

    test('should get stats', () => {
        tm.addTask('Task 1');
        tm.addTask('Task 2');
        const t3 = tm.addTask('Task 3');
        tm.completeTask(t3.id);
        const stats = tm.getStats();
        expect(stats.total).toBe(3);
        expect(stats.completed).toBe(1);
    });
});
" \
"test: add comprehensive task manager tests"

create_commit "package.json" \
'{
  "name": "taskflow",
  "version": "2.0.0",
  "description": "Task management application",
  "main": "js/app.js",
  "scripts": {
    "start": "node backend/server.js",
    "test": "jest"
  },
  "dependencies": {
    "express": "^4.18.0",
    "mongoose": "^7.0.0"
  },
  "devDependencies": {
    "jest": "^29.0.0"
  }
}
' \
"build: add package.json with dependencies"

# --- 合并 feature/user-auth 到 main ---
git merge feature/user-auth -m "merge: integrate user authentication feature" --quiet

log_info "丰富的提交历史已创建"

# --- 保存关键信息供灾难模拟使用 ---
# 保存当前 main 分支的 HEAD（用于灾难 1 恢复验证）
MAIN_HEAD=$(git rev-parse HEAD)
echo "$MAIN_HEAD" > "$SCENARIO_DIR/.main-head-before-disaster"

# 保存 feature/api 的 HEAD（用于灾难 2）
git checkout feature/api
API_HEAD=$(git rev-parse HEAD)
echo "$API_HEAD" > "$SCENARIO_DIR/.api-branch-head"
git checkout main

# 保存当前 main 的 HEAD 用于灾难 3 和 4
echo "$MAIN_HEAD" > "$SCENARIO_DIR/.pre-disaster-head"

log_step "场景 11 初始化完成"
log_info "仓库位置: $SCENARIO_DIR"
log_info "已创建多个分支和 15+ 个提交"

log_cmd "git log --oneline --graph --all"
git log --oneline --graph --all

log_note "请运行 simulate-disaster.sh 制造灾难，然后运行 exercises.sh 进行恢复练习"
