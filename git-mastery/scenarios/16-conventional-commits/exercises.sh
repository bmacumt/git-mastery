#!/usr/bin/env bash
# ============================================================
# 场景 16：规范化提交（Conventional Commits）— 练习脚本
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 16：规范化提交 — 动手练习"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/16-conventional-commits"
cd "$SCENARIO_DIR"

# ================================================================
# 练习 1：按照 Conventional Commits 规范编写提交
# ================================================================
log_step "练习 1：按照规范编写不同类型的提交"

# --- feat: 新功能 ---
log_info "1. feat（新功能）— 添加用户搜索功能"
cat > js/search.js << 'EOF'
// search.js — 用户搜索模块
function searchUsers(query, users) {
  const lowerQuery = query.toLowerCase();
  return users.filter(u =>
    u.name.toLowerCase().includes(lowerQuery) ||
    u.email.toLowerCase().includes(lowerQuery)
  );
}
module.exports = { searchUsers };
EOF

git add js/search.js
git commit -m "feat(search): 添加用户搜索功能

- 支持按名称和邮箱模糊搜索
- 大小写不敏感" --quiet
log_info "已提交: feat(search): 添加用户搜索功能"

# --- fix: Bug 修复 ---
log_info "2. fix（Bug 修复）— 修复任务列表空指针问题"
cat > js/task.js << 'EOF'
// task.js — 任务管理模块
class TaskManager {
  constructor() {
    this.tasks = this.loadTasks() || [];
  }

  loadTasks() {
    try {
      return JSON.parse(localStorage.getItem('tasks'));
    } catch (e) {
      return [];
    }
  }

  addTask(title, priority = 'medium') {
    if (!title || typeof title !== 'string') {
      throw new Error('Task title is required');
    }
    const task = {
      id: Date.now(),
      title: title.trim(),
      priority,
      done: false,
      createdAt: new Date().toISOString()
    };
    this.tasks.push(task);
    return task;
  }

  getTasks(filter) {
    if (!this.tasks || !Array.isArray(this.tasks)) {
      return [];
    }
    if (filter === 'done') return this.tasks.filter(t => t.done);
    if (filter === 'pending') return this.tasks.filter(t => !t.done);
    return this.tasks;
  }
}
module.exports = TaskManager;
EOF

git add js/task.js
git commit -m "fix(task): 修复任务列表空指针异常

- 添加 loadTasks 的 null 安全检查
- getTasks 方法增加数组类型验证
- 防止 localStorage 解析失败导致崩溃" --quiet
log_info "已提交: fix(task): 修复任务列表空指针异常"

# --- docs: 文档更新 ---
log_info "3. docs（文档更新）— 更新 API 文档"
cat > API.md << 'EOF'
# TaskFlow API 文档

## 基础信息

- 基础 URL: `http://localhost:3000/api`
- 数据格式: JSON

## 接口列表

### 获取所有任务
- **GET** `/tasks`
- 返回: `{ tasks: Task[] }`

### 创建任务
- **POST** `/tasks`
- 请求体: `{ title: string, priority?: 'low' | 'medium' | 'high' }`

### 搜索用户
- **GET** `/users/search?q={query}`
- 返回: `{ users: User[] }`
EOF

git add API.md
git commit -m "docs: 添加 API 接口文档

- 包含所有 REST API 端点说明
- 添加请求和响应格式示例" --quiet
log_info "已提交: docs: 添加 API 接口文档"

# --- style: 代码格式 ---
log_info "4. style（代码格式）— 统一代码风格"
cat > js/user.js << 'EOF'
// user.js — 用户管理模块
class UserManager {
  constructor() {
    this.users = [];
  }

  addUser(name, email) {
    const user = {
      id:    Date.now(),
      name:  name,
      email: email,
      role:  'user'
    };
    this.users.push(user);
    return user;
  }

  findById(id) {
    return this.users.find(u => u.id === id);
  }

  findByEmail(email) {
    return this.users.find(u => u.email === email);
  }
}
module.exports = UserManager;
EOF

git add js/user.js
git commit -m "style(user): 统一用户模块代码缩进和对齐" --quiet
log_info "已提交: style(user): 统一用户模块代码缩进和对齐"

# --- refactor: 重构 ---
log_info "5. refactor（重构）— 重构应用初始化逻辑"
cat > js/app.js << 'EOF'
// app.js — 应用入口（重构版）
const TaskManager = require('./task');
const UserManager = require('./user');
const { searchUsers } = require('./search');

class App {
  constructor() {
    this.tasks = new TaskManager();
    this.users = new UserManager();
  }

  init() {
    console.log('TaskFlow v2.0 initialized');
  }

  search(query) {
    return searchUsers(query, this.users.users);
  }
}

const app = new App();
app.init();

if (typeof module !== 'undefined') {
  module.exports = App;
}
EOF

git add js/app.js
git commit -m "refactor(app): 重构应用初始化逻辑

- 将功能模块化为独立类
- 使用依赖注入模式
- 改善代码可测试性" --quiet
log_info "已提交: refactor(app): 重构应用初始化逻辑"

# --- test: 测试 ---
log_info "6. test（测试）— 添加单元测试"
cat > tests/search.test.js << 'EOF'
// tests/search.test.js
const { searchUsers } = require('../js/search');

const users = [
  { name: 'Alice', email: 'alice@example.com' },
  { name: 'Bob', email: 'bob@example.com' },
  { name: 'Charlie', email: 'charlie@example.com' }
];

function testSearchByName() {
  const results = searchUsers('ali', users);
  console.assert(results.length === 1, 'Should find Alice');
  console.assert(results[0].name === 'Alice', 'Should match Alice');
}

function testSearchByEmail() {
  const results = searchUsers('bob@', users);
  console.assert(results.length === 1, 'Should find Bob');
}

function testSearchCaseInsensitive() {
  const results = searchUsers('CHARLIE', users);
  console.assert(results.length === 1, 'Should find Charlie case-insensitively');
}

testSearchByName();
testSearchByEmail();
testSearchCaseInsensitive();
console.log('All search tests passed!');
EOF

git add tests/search.test.js
git commit -m "test(search): 添加搜索功能单元测试

- 测试按名称搜索
- 测试按邮箱搜索
- 测试大小写不敏感" --quiet
log_info "已提交: test(search): 添加搜索功能单元测试"

# --- chore: 构建/工具 ---
log_info "7. chore（构建/工具）— 更新构建脚本"
cat > package.json << 'EOF'
{
  "name": "taskflow",
  "version": "1.1.0",
  "description": "TaskFlow - 任务管理系统（规范化提交演示）",
  "main": "js/app.js",
  "scripts": {
    "start": "node js/app.js",
    "test": "node tests/search.test.js",
    "lint": "echo 'Linting...'",
    "release": "standard-version"
  },
  "keywords": ["taskflow", "git", "conventional-commits"],
  "license": "MIT"
}
EOF

git add package.json
git commit -m "chore: 更新构建脚本和版本号至 1.1.0" --quiet
log_info "已提交: chore: 更新构建脚本和版本号至 1.1.0"

echo ""
log_info "所有规范化提交已完成"

pause

# ================================================================
# 练习 2：查看规范化提交的 git log
# ================================================================
log_step "练习 2：查看规范化提交的 git log"

log_info "使用 --oneline 查看："
git log --oneline -n 10

echo ""
log_info "按类型分组查看："
echo ""
echo "=== feat（新功能）==="
git log --oneline --grep="^feat" -n 10 || echo "  (无)"

echo ""
echo "=== fix（Bug 修复）==="
git log --oneline --grep="^fix" -n 10 || echo "  (无)"

echo ""
echo "=== docs（文档）==="
git log --oneline --grep="^docs" -n 10 || echo "  (无)"

echo ""
echo "=== refactor（重构）==="
git log --oneline --grep="^refactor" -n 10 || echo "  (无)"

echo ""
echo "=== test（测试）==="
git log --oneline --grep="^test" -n 10 || echo "  (无)"

echo ""
echo "=== chore（工具）==="
git log --oneline --grep="^chore" -n 10 || echo "  (无)"

echo ""
log_note "规范化的提交信息让 git log --grep 非常强大！"

pause

# ================================================================
# 练习 3：自动生成 Changelog
# ================================================================
log_step "练习 3：根据提交信息生成 Changelog"

CHANGELOG="$SCENARIO_DIR/CHANGELOG.md"

cat > "$CHANGELOG" << 'HEADER'
# Changelog

所有重要的项目变更都会记录在此文件中。

HEADER

# 获取版本号
VERSION=$(git log --oneline --grep="^chore" -n 1 | grep -oP '[\d.]+' || echo "1.1.0")

echo "## v$VERSION ($(date +%Y-%m-%d))" >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

# Features
echo "### Features" >> "$CHANGELOG"
git log --format="- %s" --grep="^feat" | sed 's/^feat(\([^)]*\)): /\1: /' | sed 's/^feat: //' >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

# Bug Fixes
echo "### Bug Fixes" >> "$CHANGELOG"
git log --format="- %s" --grep="^fix" | sed 's/^fix(\([^)]*\)): /\1: /' | sed 's/^fix: //' >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

# Documentation
echo "### Documentation" >> "$CHANGELOG"
git log --format="- %s" --grep="^docs" | sed 's/^docs(\([^)]*\)): /\1: /' | sed 's/^docs: //' >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

# Refactoring
echo "### Code Refactoring" >> "$CHANGELOG"
git log --format="- %s" --grep="^refactor" | sed 's/^refactor(\([^)]*\)): /\1: /' | sed 's/^refactor: //' >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

# Tests
echo "### Tests" >> "$CHANGELOG"
git log --format="- %s" --grep="^test" | sed 's/^test(\([^)]*\)): /\1: /' | sed 's/^test: //' >> "$CHANGELOG"
echo "" >> "$CHANGELOG"

log_info "Changelog 已生成！"
echo ""
cat "$CHANGELOG"

echo ""
log_info "提交 Changelog..."
git add CHANGELOG.md
git commit -m "docs: 添加自动生成的 Changelog" --quiet

pause

# ================================================================
# 练习 4：对比不规范提交
# ================================================================
log_step "练习 4：对比不规范提交的效果"

log_info "现在来看看不规范的提交信息是什么样的..."
echo ""
log_note "以下是一些常见的不规范提交信息："
echo ""
echo "  ❌ 'update'"
echo "  ❌ 'fix bug'"
echo "  ❌ 'WIP'"
echo "  ❌ '修改了一些东西'"
echo "  ❌ 'final final version 2'"
echo "  ❌ 'asdfgh'"
echo ""

log_info "创建一个故意不规范的提交来做对比..."
echo "// bad code" >> js/app.js
git add js/app.js
git commit -m "update" --quiet

echo ""
log_info "查看混合了规范和不规范提交的日志："
git log --oneline -n 10

echo ""
log_note "注意：'update' 这个提交没有任何有用信息！"
log_note "你无法从 git log 中知道它做了什么，也无法用 --grep 筛选它。"
echo ""
log_note "这就是为什么 Conventional Commits 如此重要："
echo "  - 每个提交都有清晰的类型和描述"
echo "  - 可以用 --grep '^feat' 筛选特定类型"
echo "  - 可以自动生成 Changelog"
echo "  - 可以自动确定语义化版本号"

echo ""
separator
log_info "所有练习完成！"
echo ""
log_note "总结："
echo "  1. feat/fix/docs/style/refactor/test/chore 是最常用的 7 种类型"
echo "  2. scope 可以进一步细分变更范围（如 feat(auth):)"
echo "  3. 破坏性变更使用 ! 或 BREAKING CHANGE 标记"
echo "  4. 规范化提交让 git log --grep 成为强大的搜索工具"
echo "  5. 可以从提交历史自动生成 Changelog 和确定版本号"
