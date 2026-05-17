#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 07: Git 标签 — 环境初始化
# ============================================================

init_scenario "07-tagging"

# --- 复制项目模板 ---
copy_project_template

# --- 创建跨越多个"版本"的提交历史 ---

# === v0.9.0 阶段: 早期开发 ===
git add .
git commit -m "feat: 初始化项目结构" --quiet

create_commit "js/app.js" "// 应用入口 v0.1
function init() {
  console.log('应用启动');
}
init();" "feat: 添加应用入口"

create_commit "css/style.css" "/* 基础样式 */
body {
  font-family: sans-serif;
  margin: 0;
  padding: 20px;
}" "feat: 添加基础样式"

create_commit "index.html" "<!DOCTYPE html>
<html lang='zh-CN'>
<head>
  <meta charset='UTF-8'>
  <title>任务管理</title>
  <link rel='stylesheet' href='css/style.css'>
</head>
<body>
  <h1>任务管理</h1>
  <div id='app'></div>
  <script src='js/app.js'></script>
</body>
</html>" "feat: 添加主页面"

create_commit "js/task.js" "// 任务模块 v0.1
function getTasks() {
  return [];
}

function addTask(name) {
  return { name, done: false };
}" "feat: 添加任务模块"

# 这是 v0.9.0 候选版本的最后一个提交
V090_COMMIT=$(git rev-parse HEAD)

# === v1.0.0 阶段: 正式发布准备 ===
create_commit "js/user.js" "// 用户模块
function getUser(id) {
  return { id, name: '用户' + id };
}

function listUsers() {
  return [];
}" "feat: 添加用户管理模块"

create_commit "backend/server.js" "// 服务器入口
const PORT = process.env.PORT || 3000;

function startServer() {
  console.log('服务器运行在端口:', PORT);
}

module.exports = { startServer };" "feat: 添加后端服务器"

create_commit "backend/routes.js" "// 路由配置
const routes = {
  'GET /': 'index',
  'GET /api/tasks': 'getTasks',
  'POST /api/tasks': 'addTask',
  'GET /api/users': 'getUsers'
};

module.exports = routes;" "feat: 添加 API 路由"

create_commit "js/app.js" "// 应用入口 v1.0
function init() {
  console.log('任务管理应用 v1.0');
  loadTasks();
  loadUsers();
}

function loadTasks() {
  console.log('加载任务列表');
}

function loadUsers() {
  console.log('加载用户列表');
}

init();" "feat: 完善应用入口，集成所有模块"

# 这是 v1.0.0 的提交
V100_COMMIT=$(git rev-parse HEAD)

# === v1.0.1 阶段: Bug 修复 ===
create_commit "js/task.js" "// 任务模块 v1.0.1
function getTasks() {
  return [];  // 修复: 返回正确的空数组
}

function addTask(name) {
  if (!name) return null;  // 修复: 验证任务名
  return { name, done: false, createdAt: new Date() };
}

function completeTask(task) {
  task.done = true;  // 修复: 添加完成功能
  return task;
}" "fix: 修复任务模块的空值问题和添加完成功能"

create_commit "js/app.js" "// 应用入口 v1.0.1
function init() {
  console.log('任务管理应用 v1.0.1');
  loadTasks();
  loadUsers();
}

function loadTasks() {
  console.log('加载任务列表');
}

function loadUsers() {
  console.log('加载用户列表');
}

init();" "fix: 更新版本号"

# === v1.1.0 阶段: 新功能 ===
create_commit "js/auth.js" "// 认证模块
function login(username, password) {
  return { success: true, token: 'jwt-token' };
}

function logout() {
  console.log('已登出');
}

function checkAuth() {
  return !!localStorage.getItem('token');
}" "feat: 添加用户认证模块"

create_commit "css/style.css" "/* v1.1.0 样式 */
body {
  font-family: 'Microsoft YaHei', sans-serif;
  margin: 0;
  padding: 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  min-height: 100vh;
  color: #333;
}

.container {
  max-width: 960px;
  margin: 0 auto;
  background: white;
  padding: 30px;
  border-radius: 12px;
  box-shadow: 0 10px 40px rgba(0,0,0,0.1);
}

.login-form {
  padding: 20px;
}

.login-form input {
  width: 100%;
  padding: 10px;
  margin: 8px 0;
  border: 1px solid #ddd;
  border-radius: 4px;
}" "feat: 重新设计 UI，添加登录页面样式"

create_commit "docs/CHANGELOG.md" "# 更新日志

## v1.1.0
- 新增: 用户认证模块（登录/登出）
- 新增: 全新 UI 设计
- 改进: 更好的样式和布局

## v1.0.1
- 修复: 任务模块空值验证
- 修复: 添加任务完成功能

## v1.0.0
- 初始正式发布
- 用户管理功能
- 任务管理功能
- 后端 API 支持

## v0.9.0
- 预发布版本
- 基础任务管理功能" "docs: 添加更新日志"

# 这是 v1.1.0 的提交
V110_COMMIT=$(git rev-parse HEAD)

echo ""
log_info "场景 07 初始化完成!"
log_info "共 $(git rev-list --count HEAD) 个提交"
echo ""
log_info "提交历史:"
git log --oneline
echo ""
log_note "历史中包含多个适合打标签的版本节点"
log_note "运行 exercises.sh 开始标签练习"
