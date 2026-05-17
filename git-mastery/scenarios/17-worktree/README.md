# 场景 17：Git Worktree（多工作树）

## 学习目标

- 理解 Git Worktree 的概念和使用场景
- 掌握 `git worktree add/list/remove` 命令
- 学会在多个分支上并行工作
- 了解 Worktree 的限制和注意事项

---

## 一、什么是 Git Worktree

Git Worktree 允许你从同一个仓库中**检出多个分支到不同的目录**，每个目录都是一个独立的工作树。

### 传统方式 vs Worktree

**传统方式**（只有一个工作目录）：

```
你在 feature/dashboard 分支上开发中...
突然接到紧急 Bug 修复任务！

方案 A（stash）:
  1. git stash          # 保存当前工作
  2. git checkout hotfix/bug-123
  3. ... 修复 bug ...
  4. git checkout feature/dashboard
  5. git stash pop      # 恢复之前的工作

方案 B（clone）:
  1. 重新 clone 整个仓库
  2. 在新目录中修复 bug
  3. 浪费磁盘空间和时间
```

**Worktree 方式**：

```
你只需要一条命令：
  git worktree add ../hotfix hotfix/bug-123

现在有两个目录同时打开：
  project/           → feature/dashboard 分支（继续你的工作）
  ../hotfix/         → hotfix/bug-123 分支（修复 bug）

修完后：
  git worktree remove ../hotfix
```

---

## 二、核心概念

### 2.1 主工作树与附加工作树

| 概念 | 说明 |
|------|------|
| **主工作树（Main Worktree）** | `git init` 或 `git clone` 创建的原始目录 |
| **附加工作树（Linked Worktree）** | 通过 `git worktree add` 创建的额外目录 |

### 2.2 工作原理

```
.git/                          ← 共享的 Git 仓库数据
├── HEAD                       ← 主工作树的 HEAD
├── worktrees/                 ← 附加工作树的元数据
│   └── hotfix/
│       ├── HEAD               ← 附加工作树的 HEAD
│       ├── commondir          ← 指向 .git 的路径
│       └── gitdir             ← 指向附加工作树的 .git 文件
└── ...

project/                       ← 主工作树（feature/dashboard）
../hotfix/                     ← 附加工作树（hotfix/bug-123）
```

**关键特性**：
- 所有工作树**共享同一个 .git 仓库**
- 对象、引用、配置都是共享的
- 每个工作树有**独立的 HEAD、索引和工作目录**
- 不能在两个工作树中检出同一个分支

---

## 三、基本命令

### 3.1 创建工作树

```bash
# 基本用法 — 检出已有分支到新目录
git worktree add ../hotfix hotfix/bug-123

# 创建新分支并检出
git worktree add -b feature/new-feature ../new-feature main

# 基于指定提交创建
git worktree add --detach ../temp-work abc1234

# 创建裸仓库的工作树（适用于 bare repo）
git worktree add ../main main
```

### 3.2 列出工作树

```bash
# 列出所有工作树
git worktree list

# 输出示例：
# /home/user/project        abc1234 [feature/dashboard]
# /home/user/hotfix         def5678 [hotfix/bug-123]
```

### 3.3 在工作树中工作

```bash
# 直接进入附加工作树目录
cd ../hotfix

# 正常使用 Git 命令
git status
git add .
git commit -m "fix: 修复紧急 bug"
git push

# 回到主工作树
cd ../project
```

### 3.4 删除工作树

```bash
# 方式一：使用 git worktree remove
git worktree remove ../hotfix

# 方式二：手动删除目录后清理
rm -rf ../hotfix
git worktree prune

# 强制删除（有未提交的更改时）
git worktree remove --force ../hotfix
```

---

## 四、实际应用场景

### 场景 1：紧急修复（Hotfix）

你正在开发一个需要数天才能完成的大功能，突然收到生产环境的紧急 Bug 报告。

```bash
# 当前在 feature/big-feature 分支
git worktree add ../hotfix-$(date +%m%d) -b hotfix/urgent-fix main

cd ../hotfix-0515
# ... 修复 bug ...
git add .
git commit -m "fix: 修复生产环境登录超时问题"
git push

# 合并到 main
git checkout main  # 不需要！在另一个终端直接操作
cd ../project
git merge hotfix/urgent-fix

# 清理
git worktree remove ../hotfix-0515
git branch -d hotfix/urgent-fix
```

### 场景 2：并行开发多个功能

```bash
# 同时开发多个独立功能
git worktree add ../feature-auth -b feature/auth main
git worktree add ../feature-api -b feature/api main
git worktree add ../feature-ui -b feature/ui main

# 在不同的终端/编辑器中打开不同目录
code ../feature-auth    # 终端 1
code ../feature-api     # 终端 2
code ../feature-ui      # 终端 3
```

### 场景 3：代码对比

```bash
# 创建一个旧版本的工作树用于对比
git worktree add ../v1-compare v1.0.0

# 使用 diff 工具对比两个目录
diff -r . ../v1-compare/src/

# 或使用 VS Code 对比
code --diff ./src/app.js ../v1-compare/src/app.js
```

### 场景 4：运行长时间测试

```bash
# 在主工作树继续编码
# 在附加工作树运行耗时测试
git worktree add ../test-run HEAD
cd ../test-run
npm test  # 运行测试，不影响主工作树
```

---

## 五、限制和注意事项

### 5.1 不能检出同一分支

```bash
# 错误！不能在两个工作树中检出同一个分支
git worktree add ../another main
# fatal: 'main' is already checked out at '/home/user/project'
```

**原因**：如果两个工作树都可以修改同一个分支，会导致数据冲突。

### 5.2 子模块

附加工作树中的子模块需要单独初始化：

```bash
cd ../hotfix
git submodule update --init --recursive
```

### 5.3 工作树清理

如果直接删除工作树目录（不使用 `git worktree remove`），元数据会残留：

```bash
# 清理过时的工作树记录
git worktree prune

# 查看哪些工作树需要清理
git worktree prune --dry-run
```

### 5.4 磁盘空间

工作树之间共享 `.git` 目录，所以每个附加工作树只占用工作文件的空间，不会重复存储 Git 对象。

---

## 六、动手练习

现在运行练习脚本来实践：

```bash
bash exercises.sh
```

练习内容：
1. 在开发中创建 hotfix 工作树
2. 列出所有工作树
3. 在两个工作树中独立工作
4. 合并 hotfix 到 main
5. 删除工作树
6. 模拟紧急生产 Bug 修复的完整流程

---

## 七、Worktree vs 其他方案

| 方案 | 优点 | 缺点 |
|------|------|------|
| **git stash** | 简单，不需要额外目录 | 需要来回切换，容易遗忘 |
| **git clone** | 完全独立 | 重复存储，浪费空间 |
| **git worktree** | 共享 .git，轻量，快速 | 不能检出同一分支 |
| **新分支** | 简单 | 只有一个工作目录 |

**推荐**：对于需要频繁切换分支的场景，Worktree 是最佳选择。

---

## 参考资源

- [Git 官方文档 - git-worktree](https://git-scm.com/docs/git-worktree)
- [Pro Git - Git Worktree](https://git-scm.com/book/en/v2/Git-Internals-Git-Objects)
- [Multiple Working Directories with Git Worktree](https://benhoyt.com/writings/git-worktree/)
