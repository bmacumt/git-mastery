#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 05: Cherry-pick、Stash、Revert、Reset — 环境初始化
# ============================================================

init_scenario "05-cherry-pick-stash"

# --- 复制项目模板 ---
copy_project_template

# --- 在 main 分支上创建提交历史 ---
git add .
git commit -m "feat: 初始化项目结构" --quiet

create_commit "js/app.js" "// 主应用入口
console.log('App v1.0');

function init() {
  console.log('初始化应用');
}

init();" "feat: 添加主应用入口"

create_commit "js/user.js" "// 用户模块
function getUser(id) {
  return { id, name: '张三' };
}

function updateUser(id, data) {
  console.log('更新用户:', id);
}" "feat: 添加用户模块"

create_commit "css/style.css" "/* 基础样式 */
body {
  margin: 0;
  padding: 0;
  font-family: sans-serif;
}

.container {
  max-width: 960px;
  margin: 0 auto;
}" "feat: 添加基础样式"

# 一个"坏"提交 — 引入了调试代码
create_commit "js/task.js" "// 任务模块
function getTasks() {
  console.log('获取任务列表');  // 调试代码，不应提交
  return [];
}

function addTask(name) {
  console.log('添加任务:', name);  // 更多调试代码
  return { name, done: false };
}" "wip: 添加任务模块（包含调试代码）"

create_commit "index.html" "<!DOCTYPE html>
<html lang='zh-CN'>
<head>
  <meta charset='UTF-8'>
  <title>任务管理应用</title>
  <link rel='stylesheet' href='css/style.css'>
</head>
<body>
  <div class='container'>
    <h1>任务管理</h1>
    <div id='app'></div>
  </div>
  <script src='js/app.js'></script>
</body>
</html>" "feat: 添加主页面"

# 另一个"好"提交
create_commit "backend/routes.js" "// 路由模块
const routes = {
  '/': 'index',
  '/users': 'users',
  '/tasks': 'tasks'
};

module.exports = routes;" "feat: 添加后端路由"

# 一个"有问题的"提交 — 用于 revert 练习
create_commit "backend/server.js" "// 服务器入口
const port = 3000;

// BUG: 硬编码的连接字符串，不应该提交
const DB_CONNECTION = 'mongodb://admin:password123@prod-db.example.com:27017/prod';

function startServer() {
  console.log('服务器启动在端口:', port);
  console.log('数据库连接:', DB_CONNECTION);  // 敏感信息泄露
}

startServer();" "feat: 添加服务器入口（包含敏感信息）"

# 恢复后的提交
create_commit "backend/db.js" "// 数据库模块
const config = require('./config');

function connect() {
  // 使用环境变量代替硬编码
  const uri = process.env.DB_URI || 'mongodb://localhost:27017/dev';
  console.log('连接数据库...');
  return uri;
}

module.exports = { connect };" "feat: 添加数据库模块"

# --- 创建 develop 分支并添加一些有用的提交 ---
git checkout -b develop --quiet

create_commit "js/utils.js" "// 工具函数
function formatDate(date) {
  const d = new Date(date);
  return d.toLocaleDateString('zh-CN');
}

function debounce(fn, delay) {
  let timer;
  return function(...args) {
    clearTimeout(timer);
    timer = setTimeout(() => fn.apply(this, args), delay);
  };
}

module.exports = { formatDate, debounce };" "feat: 添加工具函数"

# develop 分支上的 bug 修复（用于 cherry-pick 练习）
create_commit "js/app.js" "// 主应用入口
console.log('App v1.0');

function init() {
  console.log('初始化应用');
  loadUserPreferences();  // 修复: 添加用户偏好加载
}

function loadUserPreferences() {
  console.log('加载用户偏好');
}

init();" "fix: 修复初始化时未加载用户偏好的问题"

create_commit "tests/task.test.js" "// 任务模块测试
describe('Task Module', () => {
  test('getTasks 返回数组', () => {
    const tasks = getTasks();
    expect(Array.isArray(tasks)).toBe(true);
  });

  test('addTask 创建正确的任务', () => {
    const task = addTask('测试任务');
    expect(task.name).toBe('测试任务');
    expect(task.done).toBe(false);
  });
});" "test: 添加任务模块测试"

# --- 切回 main ---
git checkout main --quiet

log_info "场景 05 初始化完成!"
log_info "main 分支: $(git rev-list --count HEAD) 个提交"
git checkout develop --quiet
log_info "develop 分支: $(git rev-list --count HEAD) 个提交"
git checkout main --quiet
log_step "运行 exercises.sh 开始练习"
