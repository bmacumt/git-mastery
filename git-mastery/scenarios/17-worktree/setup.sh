#!/usr/bin/env bash
# ============================================================
# 场景 17：Git Worktree — 环境初始化
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 17：Git Worktree"
log_info "初始化场景环境..."

# --- 初始化场景 ---
init_scenario "17-worktree"

GIT_MASTERY_TMP="/tmp/git-mastery"
SCENARIO_DIR="$GIT_MASTERY_TMP/17-worktree"
cd "$SCENARIO_DIR"

# --- 复制项目模板 ---
copy_project_template

# --- 在 main 分支上创建初始提交 ---
git add -A
git commit -m "chore: 初始化 TaskFlow 项目" --quiet

# --- 在 main 上添加一些基础功能 ---
create_commit "js/app.js" "// TaskFlow v1.0 - Application Entry
const App = {
  name: 'TaskFlow',
  version: '1.0.0',
  start() { console.log('App started'); }
};
module.exports = App;" "feat: 添加应用入口模块"

create_commit "js/router.js" "// router.js - Route Configuration
const routes = {
  '/': 'home',
  '/tasks': 'tasks',
  '/users': 'users'
};
module.exports = routes;" "feat: 添加路由配置"

create_commit "js/store.js" "// store.js - Data Store
class Store {
  constructor() { this.data = {}; }
  set(key, value) { this.data[key] = value; }
  get(key) { return this.data[key]; }
}
module.exports = Store;" "feat: 添加数据存储模块"

# --- 创建 feature/dashboard 分支，模拟正在开发中的功能 ---
git checkout -b feature/dashboard --quiet

create_commit "js/dashboard.js" "// dashboard.js - Dashboard Module (WIP)
class Dashboard {
  constructor() {
    this.widgets = [];
    this.layout = 'grid';
  }

  addWidget(widget) {
    // TODO: 实现拖拽添加
    this.widgets.push(widget);
  }

  render() {
    // TODO: 实现渲染逻辑
    console.log('Rendering dashboard with', this.widgets.length, 'widgets');
  }
}
module.exports = Dashboard;" "feat(dashboard): 开始开发仪表盘模块（WIP）"

append_commit "js/dashboard.js" "
// 图表组件（开发中）
class ChartWidget {
  constructor(type) {
    this.type = type; // bar, line, pie
    this.data = [];
  }
  setData(data) {
    this.data = data;
  }
}
module.exports = { Dashboard, ChartWidget };" "feat(dashboard): 添加图表组件骨架"

# 回到 main
git checkout main --quiet

log_step "环境已就绪"
log_info "主分支 (main)：包含基础框架（3 个提交）"
log_info "功能分支 (feature/dashboard)：包含正在开发的仪表盘功能（2 个 WIP 提交）"
echo ""
log_info "分支结构："
show_log
echo ""
log_info "接下来请阅读 README.md，然后运行 bash exercises.sh 完成练习"
