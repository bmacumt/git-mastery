# 场景 02: 分支管理 — 并行开发的基石

> "分而治之。" — 经典工程原则
>
> 分支是 Git 最强大的特性之一，它让并行开发变得安全而高效。

---

## 学习目标

完成本场景后，你将能够：

- 理解分支的本质和 Git 分支模型
- 熟练创建、切换、删除分支
- 掌握分支命名规范
- 使用 `git log --graph` 理解分支关系
- 在多个分支间进行并行开发

---

## 核心概念：分支的本质

Git 的分支本质上只是一个指向某个提交的**可移动指针**（40 字节的 SHA-1 哈希值）。创建分支实际上只是新建了一个指针，非常轻量。

```
                    分支只是指针！
                    ┌─────────┐
main ─────────────> │ commit C │
                    └────┬────┘
                         │
                    ┌────┴────┐
feature ──────────> │ commit B │
                    └────┬────┘
                         │
                    ┌────┴────┐
                    │ commit A │
                    └─────────┘
```

### HEAD 指针

`HEAD` 是一个特殊的指针，指向当前所在的分支（或提交）。当你切换分支时，`HEAD` 会指向新的分支。

```
切换前:                        切换后:
HEAD -> main                   HEAD -> feature
  |                               |
  v                               v
[c1] -> [c2] -> [c3]           [c1] -> [c2] -> [c3]
```

---

## 命令详解

### 1. git branch — 列出/创建分支

```bash
# 列出所有本地分支
git branch

# 列出所有分支（本地 + 远程）
git branch -a

# 只列出远程分支
git branch -r

# 创建新分支（但不切换）
git branch feature/login

# 查看分支及其最后一次提交
git branch -v

# 查看所有分支的详细关系
git branch -vv
```

### 2. git checkout / git switch — 切换分支

```bash
# 切换到已有分支
git checkout feature/login
# 或使用新命令（推荐）
git switch feature/login

# 创建并切换到新分支（一步完成）
git checkout -b feature/login
# 或使用新命令（推荐）
git switch -c feature/login

# 切换到上一个分支
git switch -
```

> **注意**: Git 2.23+ 引入了 `git switch` 和 `git restore` 命令，将原来 `git checkout` 的职责拆分为两个更明确的命令。推荐使用新命令。

### 3. 删除分支

```bash
# 删除已合并的分支（安全）
git branch -d feature/login

# 强制删除分支（即使未合并，会丢失修改！）
git branch -D feature/login
```

**`-d` vs `-D`**:
- `-d` (小写): 只删除已合并到当前分支的分支，保护你的工作
- `-D` (大写): 强制删除，不管是否已合并。谨慎使用！

---

## 分支命名规范

良好的分支命名让团队协作更高效：

```
feature/     — 新功能开发
  feature/user-login
  feature/shopping-cart
  feature/search-filter

bugfix/      — Bug 修复
  bugfix/null-pointer-error
  bugfix/login-timeout

hotfix/      — 紧急线上修复
  hotfix/security-patch
  hotfix/crash-on-startup

release/     — 发布准备
  release/1.0.0
  release/2.1.0

experiment/  — 实验性功能
  experiment/new-algorithm
```

**命名规则**：
- 使用小写字母
- 用 `-` 分隔单词，不要用空格或 `_`
- 名称要有意义，能反映分支目的
- 包含 issue 编号（如果适用）: `feature/login-#123`

---

## 分支拓扑可视化

### 创建分支时的历史

```
* d4e5f6g (HEAD -> main) docs: 更新文档
* c3d4e5f feat: 添加任务管理
* b2c3d4e chore: 初始化项目

# 创建 feature/login 分支后:
* d4e5f6g (HEAD -> main, feature/login) docs: 更新文档
* c3d4e5f feat: 添加任务管理
* b2c3d4e chore: 初始化项目
```

### 分支开始分叉

```
# main 上有新提交，feature/login 上也有新提交:

* a1b2c3d (feature/login) feat: 添加登录表单
| * e5f6g7h (HEAD -> main) fix: 修复样式问题
|/
* d4e5f6g docs: 更新文档
* c3d4e5f feat: 添加任务管理
* b2c3d4e chore: 初始化项目
```

### 多个特性分支并行

```
* f1g2h3i (feature/dashboard) feat: 仪表盘布局
| * a1b2c3d (feature/login) feat: 添加登录表单
|/
| * e5f6g7h (hotfix/urgent-fix) hotfix: 修复崩溃
|/
* d4e5f6g (HEAD -> main) docs: 更新文档
* c3d4e5f feat: 添加任务管理
* b2c3d4e chore: 初始化项目
```

---

## 使用 git log --graph 查看分支关系

```bash
# 最佳可视化命令
git log --oneline --graph --all --decorate

# 输出示例:
* a1b2c3d (feature/login) feat: 添加登录表单
| * e5f6g7h (main) fix: 修复样式问题
|/
* d4e5f6g docs: 更新文档
* c3d4e5f feat: 添加任务管理
* b2c3d4e chore: 初始化项目
```

---

## 动手练习

运行以下脚本开始练习：

```bash
# 1. 初始化场景
bash setup.sh

# 2. 进入项目目录
cd /tmp/git-mastery/02-branching

# 3. 运行引导练习
bash exercises.sh

# 4. 练习结束后清理
bash cleanup.sh
```

---

## 练习检查清单

- [ ] 理解分支只是指向提交的轻量指针
- [ ] 能使用 `git branch` 列出所有分支
- [ ] 能使用 `git switch -c` 创建并切换分支
- [ ] 理解 `-d` 和 `-D` 删除分支的区别
- [ ] 能使用 `git log --graph` 理解分支拓扑
- [ ] 掌握分支命名规范
- [ ] 能在多个分支间切换进行并行开发

---

## 常见问题

### Q: 创建分支会复制整个项目吗？
不会！Git 的分支极其轻量，创建分支只是创建了一个新的 40 字节的指针。所有分支共享相同的文件系统，切换分支时 Git 只更新有差异的文件。

### Q: `git checkout` 和 `git switch` 有什么区别？
`git switch` 是 Git 2.23 引入的，专门用于切换分支。`git checkout` 功能更杂（还能恢复文件）。推荐使用 `git switch` 切换分支，用 `git restore` 恢复文件。

### Q: 切换分支时工作区有未提交的修改怎么办？
如果修改的文件在两个分支上没有冲突，Git 允许你带着修改切换。如果有冲突，Git 会拒绝切换，你需要先提交或暂存（stash）修改。

---

## 延伸阅读

- [Pro Git — Git 分支](https://git-scm.com/book/zh/v2/Git-分支-分支简介)
- [Git 分支管理策略](https://nvie.com/posts/a-successful-git-branching-model/)
