#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

# ============================================================
# 场景 06: 交互式变基 — 环境初始化
# ============================================================

init_scenario "06-interactive-rebase"

# --- 创建初始提交 ---
create_commit "index.html" "<!DOCTYPE html>
<html lang='zh-CN'>
<head>
  <meta charset='UTF-8'>
  <title>我的应用</title>
</head>
<body>
  <h1>欢迎使用我的应用</h1>
</body>
</html>" "feat: 初始化项目"

# --- 创建 8 个有问题的提交（用于交互式变基练习） ---
# 这些提交故意使用了不好的提交信息和不必要的 WIP 提交

# 1. "wip: 开始工作"
create_commit "css/style.css" "/* 基础样式 */
body {
  font-family: 'Microsoft YaHei', sans-serif;
  margin: 0;
  padding: 20px;
  background-color: #f5f5f5;
}

h1 {
  color: #333;
}" "wip: 开始工作"

# 2. "wip: 继续工作"
create_commit "css/style.css" "/* 基础样式 */
body {
  font-family: 'Microsoft YaHei', sans-serif;
  margin: 0;
  padding: 20px;
  background-color: #f5f5f5;
}

h1 {
  color: #333;
}

.container {
  max-width: 960px;
  margin: 0 auto;
}" "wip: 继续工作"

# 3. "fix: 修复样式问题"
create_commit "css/style.css" "/* 基础样式 */
body {
  font-family: 'Microsoft YaHei', sans-serif;
  margin: 0;
  padding: 20px;
  background-color: #ffffff;
}

h1 {
  color: #2c3e50;
  border-bottom: 2px solid #3498db;
  padding-bottom: 10px;
}

.container {
  max-width: 960px;
  margin: 0 auto;
  background: #fff;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}" "fix: 修复样式问题"

# 4. "wip: 中间状态"
create_commit "js/app.js" "// 应用入口 - 临时调试版本
console.log('调试模式开启');
function init() {
  console.log('初始化中...');
}" "wip: 中间状态"

# 5. "feat: 添加用户功能"
create_commit "js/user.js" "// 用户模块
class User {
  constructor(name, email) {
    this.name = name;
    this.email = email;
  }

  getDisplayName() {
    return this.name;
  }
}

function createUser(name, email) {
  return new User(name, email);
}" "feat: 添加用户功能"

# 6. "typo: 修正拼写"
create_commit "js/user.js" "// 用户模块
class User {
  constructor(name, email) {
    this.name = name;
    this.email = email;
  }

  getDisplayName() {
    return this.name;
  }

  getEmail() {
    return this.email;
  }
}

function createUser(name, email) {
  return new User(name, email);
}" "typo: 修正拼写"

# 7. "wip: 调试中"
create_commit "js/app.js" "// 应用入口
console.log('调试模式开启');
console.log('更多调试信息');
function init() {
  console.log('初始化中...');
  console.log('调试: 检查用户模块');
}
init();" "wip: 调试中"

# 8. "feat: 完成登录功能"
create_commit "js/auth.js" "// 认证模块
function login(username, password) {
  if (!username || !password) {
    return { success: false, message: '请输入用户名和密码' };
  }
  return { success: true, token: 'mock-jwt-token' };
}

function logout() {
  console.log('用户已登出');
}

function isAuthenticated() {
  return !!localStorage.getItem('token');
}" "feat: 完成登录功能"

log_info "场景 06 初始化完成!"
log_info "共 $(git rev-list --count HEAD) 个提交（含初始提交）"
echo ""
log_info "提交历史（需要整理）:"
git log --oneline
echo ""
log_note "注意: 有多个 'wip:' 提交和不规范的提交信息"
log_note "运行 exercises.sh 开始交互式变基练习"
