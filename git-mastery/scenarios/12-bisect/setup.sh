#!/usr/bin/env bash
# ============================================================
# 场景 12：Git Bisect — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# --- 初始化场景 ---
init_scenario "12-bisect"

SCENARIO_DIR="/tmp/git-mastery/12-bisect"
cd "$SCENARIO_DIR"

log_step "创建线性提交历史（20 个提交）"

# --- 初始提交 ---
cat > index.html << 'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>TaskFlow</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div id="app">
        <h1>TaskFlow</h1>
        <div id="task-form"></div>
        <div id="task-list"></div>
    </div>
    <script src="js/task.js"></script>
    <script src="js/app.js"></script>
</body>
</html>
HTML

cat > css/style.css << 'CSS'
/* TaskFlow Base Styles */
* { margin: 0; padding: 0; box-sizing: border-box; }
body { font-family: -apple-system, sans-serif; line-height: 1.6; color: #333; }
.container { max-width: 960px; margin: 0 auto; padding: 20px; }
h1 { margin-bottom: 20px; }
CSS

cat > js/app.js << 'JS'
// TaskFlow Application
const App = {
    name: 'TaskFlow',
    version: '1.0.0',
    init() {
        console.log(this.name + ' initialized');
    }
};
document.addEventListener('DOMContentLoaded', () => App.init());
JS

cat > js/task.js << 'JS'
// Task Module - Good Version
class TaskManager {
    constructor() {
        this.tasks = [];
    }

    addTask(title) {
        const task = {
            id: Date.now(),
            title: title,
            completed: false
        };
        this.tasks.push(task);
        return task;
    }

    removeTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
    }

    getCompletedTasks() {
        return this.tasks.filter(t => t.completed);
    }

    getPendingTasks() {
        return this.tasks.filter(t => !t.completed);
    }

    completeTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) {
            task.completed = true;
        }
        return task;
    }

    getTaskCount() {
        return this.tasks.length;
    }
}
JS

cat > README.md << 'MD'
# TaskFlow

任务管理应用。
MD

cat > .gitignore << 'GI'
node_modules/
.DS_Store
*.tmp
GI

git add .
git commit -m "commit 01: initial project setup" --quiet

# --- 提交 02-11: 正常的功能添加 ---
# Commit 02
create_commit "js/utils.js" \
"// Utility Functions
function generateId() { return Math.random().toString(36).substr(2, 9); }
function formatDate(d) { return new Date(d).toLocaleDateString('zh-CN'); }
" \
"commit 02: add utility functions"

# Commit 03
append_commit "css/style.css" \
"
.task-item { padding: 12px; border: 1px solid #e0e0e0; margin: 8px 0; border-radius: 4px; }
.task-item.completed { opacity: 0.6; text-decoration: line-through; }
" \
"commit 03: add task item styles"

# Commit 04
create_commit "js/render.js" \
"// Render Functions
function renderTask(task) {
    return '<div class=\"task-item' + (task.completed ? ' completed' : '') + '\">' +
        '<span>' + task.title + '</span>' +
        '</div>';
}

function renderTaskList(tasks) {
    return tasks.map(renderTask).join('');
}
" \
"commit 04: add task rendering functions"

# Commit 05
append_commit "js/app.js" \
"
// Add event handling
App.handleAddTask = function(title) {
    const manager = new TaskManager();
    const task = manager.addTask(title);
    return task;
};
" \
"commit 05: add event handling for tasks"

# Commit 06
create_commit "js/storage.js" \
"// Local Storage Module
const Storage = {
    KEY: 'taskflow_tasks',

    save(tasks) {
        localStorage.setItem(this.KEY, JSON.stringify(tasks));
    },

    load() {
        const data = localStorage.getItem(this.KEY);
        return data ? JSON.parse(data) : [];
    },

    clear() {
        localStorage.removeItem(this.KEY);
    }
};
" \
"commit 06: add local storage persistence"

# Commit 07
append_commit "css/style.css" \
"
.btn { padding: 8px 16px; border: none; border-radius: 4px; cursor: pointer; }
.btn-primary { background: #007bff; color: white; }
.btn-danger { background: #dc3545; color: white; }
" \
"commit 07: add button styles"

# Commit 08
create_commit "js/validators.js" \
"// Validation Functions
function validateTitle(title) {
    return title && title.trim().length > 0 && title.length <= 200;
}

function validatePriority(priority) {
    return ['low', 'medium', 'high'].includes(priority);
}

function validateTask(task) {
    return validateTitle(task.title);
}
" \
"commit 08: add input validation"

# Commit 09
append_commit "js/app.js" \
"
// Initialize with sample data
App.loadSampleData = function() {
    const manager = new TaskManager();
    manager.addTask('Learn Git Basics');
    manager.addTask('Practice Branching');
    manager.addTask('Master Rebasing');
    return manager;
};
" \
"commit 09: add sample data loader"

# Commit 10
create_commit "js/filters.js" \
"// Task Filter Functions
function filterByStatus(tasks, completed) {
    return tasks.filter(t => t.completed === completed);
}

function filterByKeyword(tasks, keyword) {
    return tasks.filter(t => t.title.toLowerCase().includes(keyword.toLowerCase()));
}

function sortByDate(tasks) {
    return [...tasks].sort((a, b) => a.id - b.id);
}
" \
"commit 10: add task filtering and sorting"

# Commit 11
append_commit "css/style.css" \
"
.task-form { margin-bottom: 20px; }
.task-form input { padding: 8px; width: 300px; margin-right: 8px; }
.task-count { color: #666; font-size: 14px; }
" \
"commit 11: add form and count styles"

# ============================================
# Commit 12: 引入 Bug!
# 在 addTask 方法中，this.tasks.push(task) 被改为
# this.tasks.push(undefined)，导致添加的任务丢失
# ============================================
create_commit "js/task.js" \
"// Task Module - BUGGY Version (commit 12)
class TaskManager {
    constructor() {
        this.tasks = [];
    }

    addTask(title) {
        const task = {
            id: Date.now(),
            title: title,
            completed: false
        };
        this.tasks.push(undefined);  // BUG: should be push(task)
        return task;
    }

    removeTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
    }

    getCompletedTasks() {
        return this.tasks.filter(t => t.completed);
    }

    getPendingTasks() {
        return this.tasks.filter(t => !t.completed);
    }

    completeTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) {
            task.completed = true;
        }
        return task;
    }

    getTaskCount() {
        return this.tasks.length;
    }
}
" \
"commit 12: update task module"

# --- 提交 13-20: Bug 存在，但开发者没注意到 ---

# Commit 13
append_commit "js/app.js" \
"
// Add export feature
App.exportTasks = function(tasks) {
    return JSON.stringify(tasks, null, 2);
};
" \
"commit 13: add task export feature"

# Commit 14
create_commit "js/stats.js" \
"// Statistics Module
const Stats = {
    completionRate(tasks) {
        if (tasks.length === 0) return 0;
        const completed = tasks.filter(t => t.completed).length;
        return Math.round((completed / tasks.length) * 100);
    },

    summary(tasks) {
        return {
            total: tasks.length,
            completed: tasks.filter(t => t.completed).length,
            pending: tasks.filter(t => !t.completed).length,
            rate: this.completionRate(tasks)
        };
    }
};
" \
"commit 14: add statistics module"

# Commit 15
append_commit "css/style.css" \
"
.stats { display: flex; gap: 20px; margin: 20px 0; }
.stat-card { padding: 16px; border: 1px solid #e0e0e0; border-radius: 8px; text-align: center; min-width: 100px; }
.stat-value { font-size: 24px; font-weight: bold; }
" \
"commit 15: add statistics card styles"

# Commit 16
append_commit "js/app.js" \
"
// Theme support
App.setTheme = function(theme) {
    document.body.className = 'theme-' + theme;
    localStorage.setItem('theme', theme);
};
" \
"commit 16: add theme support"

# Commit 17
create_commit "js/notifications.js" \
"// Notification Module
const Notifications = {
    show(message, type = 'info') {
        console.log('[' + type.toUpperCase() + '] ' + message);
    },
    success(msg) { this.show(msg, 'success'); },
    error(msg) { this.show(msg, 'error'); },
    warning(msg) { this.show(msg, 'warning'); }
};
" \
"commit 17: add notification module"

# Commit 18
append_commit "css/style.css" \
"
.notification { padding: 12px; margin: 8px 0; border-radius: 4px; }
.notification.success { background: #d4edda; color: #155724; }
.notification.error { background: #f8d7da; color: #721c24; }
.notification.warning { background: #fff3cd; color: #856404; }
" \
"commit 18: add notification styles"

# Commit 19
append_commit "js/app.js" \
"
// Keyboard shortcuts
App.setupShortcuts = function() {
    document.addEventListener('keydown', (e) => {
        if (e.ctrlKey && e.key === 'n') {
            e.preventDefault();
            console.log('New task shortcut triggered');
        }
    });
};
" \
"commit 19: add keyboard shortcuts"

# Commit 20
append_commit "README.md" \
"

## 版本历史
- v1.0: 基础任务管理
- v1.1: 添加过滤和排序
- v1.2: 添加统计和通知
" \
"commit 20: update README with version history"

log_info "20 个提交已创建"

# --- 保存第一个提交的 SHA 供 bisect 使用 ---
FIRST_COMMIT=$(git rev-list --max-parents=0 HEAD)
echo "$FIRST_COMMIT" > "$SCENARIO_DIR/.first-commit-sha"

# 记录坏提交的 SHA（用于验证）
BAD_COMMIT=$(git log --oneline | grep "commit 12" | awk '{print $1}')
echo "$BAD_COMMIT" > "$SCENARIO_DIR/.bug-introduced-sha"

# --- 创建测试脚本 ---
cat > test.sh << 'TESTSCRIPT'
#!/usr/bin/env bash
# ============================================================
# Bisect 测试脚本
# 检查 js/task.js 中的 addTask 方法是否包含 Bug
#
# 退出码:
#   0 = 好的（没有 Bug）
#   1 = 坏的（有 Bug）
# ============================================================

# 检查 js/task.js 是否存在
if [[ ! -f "js/task.js" ]]; then
    # 文件不存在，说明是更早的提交，跳过
    exit 0
fi

# Bug 标志: this.tasks.push(undefined) 而不是 this.tasks.push(task)
# 正确的代码应该包含 this.tasks.push(task)
# 有 Bug 的代码包含 this.tasks.push(undefined)

if grep -q "this.tasks.push(undefined)" js/task.js 2>/dev/null; then
    # 发现 Bug!
    exit 1
else
    # 没有 Bug
    exit 0
fi
TESTSCRIPT

chmod +x test.sh

log_step "场景 12 初始化完成"
log_info "仓库位置: $SCENARIO_DIR"
log_info "共 20 个提交，Bug 在第 12 个提交引入"
log_info ""
log_info "提交历史:"
log_cmd "git log --oneline"
git log --oneline

echo ""
log_note "测试脚本 test.sh 已创建，可用于自动化 bisect"
log_note "请运行 exercises.sh 开始练习"
