# 场景 01: Git 基础 — 从零开始掌握核心命令

> "千里之行，始于足下。" — 老子
>
> 掌握 Git 的第一步，就是理解它的核心工作流程。

---

## 学习目标

完成本场景后，你将能够：

- 理解 Git 的三个工作区域（工作区、暂存区、仓库）
- 熟练使用 `git init`、`git add`、`git commit` 完成基本提交
- 使用 `git status` 和 `git diff` 检查仓库状态
- 使用 `git log` 的各种格式查看提交历史
- 理解 `git push` 和 `git pull` 的基本用途
- 掌握撤销暂存和修改提交的技巧

---

## 核心概念：Git 的三个区域

Git 管理你的文件时，涉及三个重要区域：

```
┌──────────────┐     git add      ┌──────────────┐    git commit    ┌──────────────┐
│              │  ──────────────>  │              │  ──────────────> │              │
│   工作区      │                   │   暂存区      │                   │   仓库        │
│ (Working Dir)│  <──────────────  │  (Staging)   │  <──────────────  │ (Repository) │
│              │   git restore     │              │   git checkout   │              │
└──────────────┘                   └──────────────┘                   └──────────────┘
     你编辑文件                     下一次提交的快照                    完整的项目历史
```

### 工作区（Working Directory）
你实际编辑文件的地方。这里是你看到和修改的项目文件。

### 暂存区（Staging Area / Index）
介于工作区和仓库之间的中间层。你可以把暂存区理解为"下一次提交的预览"。通过 `git add` 命令，你选择性地将修改放入暂存区。

### 仓库（Repository）
存储所有提交历史的地方。分为本地仓库（`.git` 目录）和远程仓库。

---

## 命令详解

### 1. git init — 初始化仓库

```bash
git init
```

**作用**：在当前目录创建一个新的 Git 仓库。执行后会在目录下生成一个隐藏的 `.git` 文件夹，其中包含仓库的所有元数据。

**内部原理**：`.git` 目录包含：
- `objects/` — 存储所有 Git 对象（blob、tree、commit）
- `refs/` — 存储分支和标签的引用
- `HEAD` — 指向当前分支的指针
- `config` — 仓库级别的配置

---

### 2. git add — 添加到暂存区

```bash
# 添加单个文件
git add index.html

# 添加多个文件
git add index.html css/style.css

# 添加所有修改
git add .

# 交互式添加（可以逐块选择）
git add -p
```

**作用**：将工作区的修改添加到暂存区，为下一次提交做准备。

**核心理解**：`git add` 不是简单的"上传文件"，而是为每个文件创建一个快照（blob 对象），并将其注册到暂存区的索引中。你可以分多次 `add` 不同的文件或同一文件的不同部分。

---

### 3. git commit — 创建提交

```bash
# 提交暂存区的内容
git commit -m "feat: 添加用户登录功能"

# 打开编辑器编写详细的提交信息
git commit

# 跳过暂存区，直接提交所有已跟踪文件的修改
git commit -a -m "fix: 修复导航栏样式"

# 修改上一次提交（慎用！）
git commit --amend -m "新的提交信息"
```

**作用**：将暂存区的快照永久记录到仓库历史中。每次提交都会生成一个唯一的 SHA-1 哈希值。

**提交信息规范**（Conventional Commits）：
- `feat:` 新功能
- `fix:` 修复 bug
- `docs:` 文档变更
- `style:` 代码格式调整
- `refactor:` 代码重构
- `test:` 测试相关
- `chore:` 构建/工具变更

---

### 4. git status — 查看状态

```bash
# 详细状态
git status

# 简洁输出
git status -s
```

**输出解读**：

```
On branch main
Changes to be committed:          # 已暂存（绿色）
  modified:   index.html

Changes not staged for commit:    # 已修改但未暂存（红色）
  modified:   css/style.css

Untracked files:                  # 未跟踪（红色）
  js/new-feature.js
```

**短格式标志**（`git status -s`）：
- `M`  — 已修改（左列=暂存，右列=工作区）
- `A`  — 新添加到暂存区
- `D`  — 已删除
- `??` — 未跟踪文件
- `!!` — 被忽略文件

---

### 5. git log — 查看历史

```bash
# 完整日志
git log

# 单行简洁模式
git log --oneline

# 图形化分支历史
git log --graph --oneline --all --decorate

# 最近 5 条
git log -5

# 查看文件变更统计
git log --stat

# 查看具体的代码差异
git log -p

# 按作者筛选
git log --author="Alice"

# 按日期筛选
git log --since="2024-01-01" --until="2024-12-31"
```

**每个提交包含的信息**：
- 哈希值（如 `a1b2c3d`）
- 作者信息（姓名 + 邮箱）
- 日期时间
- 提交信息
- 指向父提交的指针

---

### 6. git diff — 查看差异

```bash
# 工作区 vs 暂存区（未暂存的修改）
git diff

# 暂存区 vs 仓库（已暂存但未提交的修改）
git diff --staged
# 或
git diff --cached

# 比较两个提交
git diff HEAD~2 HEAD

# 只看文件名
git diff --name-only

# 统计变更行数
git diff --stat
```

**差异输出解读**：

```diff
-            <p>旧版本</p>      ← 红色：删除的行
+            <p>新版本</p>      ← 绿色：新增的行
```

---

### 7. git push 和 git pull — 远程同步

```bash
# 推送到远程仓库
git push origin main

# 设置上游并推送
git push -u origin main

# 拉取远程更新并合并
git pull origin main

# 只拉取不合并（更安全）
git fetch origin
git fetch origin  # 之后可以 git diff origin/main 查看差异
```

**push/pull 流程图**：

```
本地仓库 ──── push ────> 远程仓库
                              │
本地仓库 <──── pull ────────┘
                (fetch + merge)
```

---

### 8. 撤销操作

```bash
# 撤销暂存（文件回到工作区，内容不变）
git restore --staged <file>
# 旧语法（仍可用）：git reset HEAD <file>

# 撤销工作区的修改（危险！会丢失未保存的更改）
git restore <file>
# 旧语法：git checkout -- <file>

# 修改上一次提交
git commit --amend -m "修正后的信息"
git commit --amend --no-edit   # 不修改提交信息，只补充暂存的修改
```

---

## 动手练习

运行以下脚本开始练习：

```bash
# 1. 初始化场景
bash setup.sh

# 2. 进入项目目录
cd /tmp/git-mastery/01-basics

# 3. 运行引导练习
bash exercises.sh

# 4. 练习结束后清理
bash cleanup.sh
```

---

## 练习检查清单

- [ ] 理解工作区、暂存区、仓库的区别
- [ ] 能使用 `git status -s` 快速判断文件状态
- [ ] 能使用 `git diff` 和 `git diff --staged` 查看不同层面的差异
- [ ] 能使用 `git log --oneline --graph` 查看简洁历史
- [ ] 会使用 `git restore --staged` 撤销暂存
- [ ] 会使用 `git commit --amend` 修改最后一次提交
- [ ] 理解提交信息的最佳实践

---

## 常见问题

### Q: `git add .` 和 `git add --all` 有什么区别？
`git add .` 添加当前目录及其子目录下的所有修改，而 `git add --all` 添加整个仓库的所有修改（无论你当前在哪个目录）。

### Q: 什么时候该用 `git commit --amend`？
当你发现刚刚的提交有小错误（如拼写错误、漏了一个文件），且还没有推送到远程仓库时。**已经推送的提交绝对不要 amend！**

### Q: `git pull` 和 `git fetch` 的区别？
`git pull` = `git fetch` + `git merge`。`fetch` 只下载远程更新但不合并，让你先查看再决定是否合并，更加安全。

---

## 延伸阅读

- [Pro Git 书籍 — Git 基础](https://git-scm.com/book/zh/v2/Git-基础-获取-Git-仓库)
- [Git 官方文档](https://git-scm.com/doc)
