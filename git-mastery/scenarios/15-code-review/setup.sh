#!/usr/bin/env bash
# ============================================================
# 场景 15：代码审查模拟 — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../../shared/simulate-team.sh"

show_title "场景 15：代码审查模拟"
log_info "初始化团队协作环境..."

# --- 设置团队环境 ---
# Alice = 开发者（PR 作者）
# Bob   = 审查者（Code Reviewer）
# Carol = 维护者（Maintainer，有权合并）
setup_team "15-code-review"

# --- 在 main 上添加一些基础设施代码 ---
BASE="/tmp/git-mastery/15-code-review"

cd "$BASE/alice"
git pull origin main --quiet 2>/dev/null || true

# 添加项目基础文件
cat > server.js << 'EOF'
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());

// 路由
app.get('/', (req, res) => {
  res.json({ name: 'TaskFlow', version: '1.0.0' });
});

app.get('/api/tasks', (req, res) => {
  res.json({ tasks: [] });
});

app.listen(PORT, () => {
  console.log(`TaskFlow server running on port ${PORT}`);
});
EOF

cat > package.json << 'EOF'
{
  "name": "taskflow",
  "version": "1.0.0",
  "scripts": {
    "start": "node server.js",
    "test": "echo 'All tests passed'"
  }
}
EOF

git add .
git commit -m "feat: 添加项目基础框架和任务 API" --quiet
git push origin main --quiet 2>/dev/null

log_info "Alice 推送了基础框架代码"

# 同步 Bob 和 Carol
cd "$BASE/bob"
git pull origin main --quiet 2>/dev/null

cd "$BASE/carol"
git pull origin main --quiet 2>/dev/null

log_step "团队环境已就绪"
log_info "  Alice (开发者/PR 作者) — $BASE/alice"
log_info "  Bob   (审查者)          — $BASE/bob"
log_info "  Carol (维护者)          — $BASE/carol"
log_info "  远程仓库                — $BASE/origin.git"
echo ""
log_info "接下来请阅读 README.md，然后运行 bash exercises.sh 完成练习"
