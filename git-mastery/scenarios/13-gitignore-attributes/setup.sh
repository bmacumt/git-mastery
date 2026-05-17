#!/usr/bin/env bash
# ============================================================
# 场景 13：.gitignore 与 .gitattributes — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 13：.gitignore 与 .gitattributes"
log_info "初始化场景环境..."

# --- 初始化场景 ---
init_scenario "13-gitignore-attributes"

# --- 创建 Node.js 项目文件 ---
log_step "创建模拟 Node.js 项目文件"

# 主代码文件
mkdir -p src routes middleware
cat > index.js << 'EOF'
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use('/api', require('./routes/api'));

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
EOF

cat > src/app.js << 'EOF'
class TaskFlow {
  constructor() {
    this.tasks = [];
  }
  addTask(title) {
    this.tasks.push({ id: Date.now(), title, done: false });
  }
}
module.exports = TaskFlow;
EOF

cat > routes/api.js << 'EOF'
const express = require('express');
const router = express.Router();
router.get('/tasks', (req, res) => res.json([]));
module.exports = router;
EOF

cat > middleware/auth.js << 'EOF'
function authMiddleware(req, res, next) {
  const token = req.headers.authorization;
  if (!token) return res.status(401).send('Unauthorized');
  next();
}
module.exports = authMiddleware;
EOF

cat > package.json << 'EOF'
{
  "name": "taskflow",
  "version": "1.0.0",
  "description": "TaskFlow - 任务管理系统",
  "main": "index.js",
  "scripts": {
    "start": "node index.js",
    "build": "webpack",
    "test": "jest"
  },
  "dependencies": {
    "express": "^4.18.0"
  }
}
EOF

# --- 创建敏感文件 ---
log_step "创建敏感和不应跟踪的文件"

# 环境变量文件（包含敏感信息）
cat > .env << 'EOF'
# 生产环境配置 — 绝对不能提交！
DATABASE_URL=postgresql://admin:password123@localhost:5432/taskflow
JWT_SECRET=my-super-secret-key-2024
AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
SMTP_PASSWORD=email_password_123
EOF

# API 密钥文件
cat > config/keys.json << 'EOF'
{
  "stripe_secret": "sk_live_abc123",
  "google_api": "AIzaSyExample123"
}
EOF
mkdir -p config

# --- 创建构建产物 ---
log_step "创建构建产物和依赖目录"

# 构建输出
mkdir -p dist/css dist/js
cat > dist/index.html << 'EOF'
<!DOCTYPE html><html><head><link rel="stylesheet" href="css/style.css"></head></html>
EOF
cat > dist/js/bundle.min.js << 'EOF'
!function(e){var t={};function n(r){if(t[r])return t[r].exports;var o=t[r]={i:r,l:!1,exports:{}};return e[r].call(o.exports,o,o.exports,n),o.l=!0,o.exports}n.m=e,n.c=t}([]);
EOF
cat > dist/css/style.css << 'EOF'
body{margin:0;padding:0;font-family:sans-serif}
EOF

# 模拟 node_modules
mkdir -p node_modules/express node_modules/lodash
cat > node_modules/express/index.js << 'EOF'
// express 模拟文件
module.exports = {};
EOF
cat > node_modules/lodash/index.js << 'EOF'
// lodash 模拟文件
module.exports = {};
EOF

# --- 创建系统文件 ---
log_step "创建系统和 IDE 文件"

# macOS 系统文件
touch .DS_Store
touch src/.DS_Store

# Windows 系统文件
touch Thumbs.db

# IDE 配置
mkdir -p .vscode .idea
cat > .vscode/settings.json << 'EOF'
{ "editor.fontSize": 14, "editor.tabSize": 2 }
EOF
cat > .vscode/launch.json << 'EOF'
{ "version": "0.2.0", "configurations": [] }
EOF
cat > .idea/workspace.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project version="4" />
EOF

# --- 创建日志文件 ---
mkdir -p logs
cat > debug.log << 'EOF'
2024-01-15 10:00:00 [DEBUG] Server started
2024-01-15 10:00:01 [DEBUG] Database connected
2024-01-15 10:00:02 [INFO] Routes registered
EOF
cat > error.log << 'EOF'
2024-01-15 10:05:00 [ERROR] Connection timeout
EOF
cat > logs/app.log << 'EOF'
2024-01-15 10:00:00 [INFO] Application started
2024-01-15 10:01:00 [INFO] User logged in
EOF

# --- 创建临时和测试产物 ---
mkdir -p coverage tmp .cache
cat > coverage/lcov.info << 'EOF'
TN:
SF:src/app.js
DA:1,1
end_of_record
EOF
touch tmp/temp_data.json
touch .cache/bundle.cache

# --- 创建初始提交 ---
git add -A
git commit -m "chore: 初始化项目（包含不应提交的文件）" --quiet

log_step "环境已就绪"
log_info "项目目录结构："
echo ""
ls -la
echo ""
log_warn "注意：当前仓库包含许多不应提交的文件（.env, node_modules, dist, .DS_Store 等）"
log_info "接下来请阅读 README.md，然后运行 bash exercises.sh 完成练习"
