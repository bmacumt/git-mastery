# 场景 09：Submodule 与 Subtree

## 概述

在实际项目中，我们经常需要在一个 Git 仓库中引用另一个仓库的代码。例如：
- 项目依赖一个共享的 UI 组件库
- 多个项目共用同一套工具函数
- 引入第三方开源库并需要跟踪其更新

Git 提供了两种主要的解决方案：**Submodule**（子模块）和 **Subtree**（子树）。

---

## 一、Git Submodule（子模块）

### 1.1 什么是 Submodule？

Submodule 允许你将一个 Git 仓库作为另一个 Git 仓库的子目录。它实际上是在父仓库中保存一个**指向子仓库特定提交的指针**，而不是将子仓库的完整代码直接复制进来。

```
taskflow-app/           ← 主仓库（父仓库）
├── .gitmodules         ← 记录子模块信息
├── src/
├── lib/
│   └── taskflow-ui/    ← 子模块（一个独立的 Git 仓库）
└── README.md
```

### 1.2 添加子模块

```bash
# 将外部仓库添加为子模块
git submodule add https://github.com/user/taskflow-ui.git lib/taskflow-ui

# 这个命令会：
# 1. 克隆 taskflow-ui 到 lib/taskflow-ui/
# 2. 创建 .gitmodules 文件记录子模块信息
# 3. 在 .git/config 中注册子模块
# 4. 将子模块的当前提交记录到暂存区
```

### 1.3 .gitmodules 文件

添加子模块后，会自动创建 `.gitmodules` 文件：

```ini
[submodule "lib/taskflow-ui"]
    path = lib/taskflow-ui
    url = https://github.com/user/taskflow-ui.git
```

这个文件需要提交到仓库中，这样其他开发者才能知道有哪些子模块。

### 1.4 克隆包含子模块的仓库

```bash
# 方法一：递归克隆（推荐）
git clone --recursive https://github.com/user/taskflow-app.git

# 方法二：先克隆，再初始化子模块
git clone https://github.com/user/taskflow-app.git
cd taskflow-app
git submodule init          # 初始化子模块配置
git submodule update        # 拉取子模块代码

# 方法三：已经克隆了仓库，补全子模块
git submodule update --init --recursive
```

### 1.5 更新子模块

当子模块的上游仓库有新的提交时：

```bash
# 进入子模块目录
cd lib/taskflow-ui

# 拉取最新代码
git fetch
git checkout main
git pull origin main

# 回到主仓库，提交子模块的更新
cd ../..
git add lib/taskflow-ui
git commit -m "chore: update taskflow-ui submodule to latest"

# 或者使用快捷命令（在主仓库根目录执行）
git submodule update --remote lib/taskflow-ui
```

### 1.6 对所有子模块执行操作

```bash
# 更新所有子模块到最新的远程提交
git submodule update --remote

# 在所有子模块中执行命令
git submodule foreach 'git pull origin main'

# 查看所有子模块的状态
git submodule status

# 查看子模块概要（是否有变更）
git submodule summary
```

### 1.7 Detached HEAD 问题

子模块默认处于 **detached HEAD**（分离头指针）状态。这意味着：

- 子模块不会在任何分支上
- 如果你在子模块中做修改但没有创建分支，切换提交后修改可能丢失

```bash
# 进入子模块后，先切换到分支再工作
cd lib/taskflow-ui
git checkout main
git checkout -b feature/new-button

# 做修改后提交
git add .
git commit -m "feat: add new button component"

# 推送子模块的修改
git push origin feature/new-button

# 回到主仓库，更新子模块引用
cd ../..
git add lib/taskflow-ui
git commit -m "chore: update taskflow-ui with new button"
```

### 1.8 删除子模块

Git 没有直接的 `git submodule remove` 命令（Git 2.17+ 有），需要手动操作：

```bash
# Git 2.17+ 的简单方式
git submodule deinit -f lib/taskflow-ui
rm -rf .git/modules/lib/taskflow-ui
git rm -f lib/taskflow-ui
git commit -m "chore: remove taskflow-ui submodule"

# 手动方式的完整步骤：
# 1. 反初始化子模块
git submodule deinit -f -- lib/taskflow-ui
# 2. 删除 .git/modules 中的子模块数据
rm -rf .git/modules/lib/taskflow-ui
# 3. 从工作目录和索引中删除
git rm -rf lib/taskflow-ui
# 4. 提交
git commit -m "chore: remove taskflow-ui submodule"
```

---

## 二、Git Subtree（子树）

### 2.1 什么是 Subtree？

Subtree 将外部仓库的代码**直接合并到你的仓库的子目录中**。与 Submodule 不同，Subtree 会将所有代码历史复制到你的仓库里。

```
taskflow-app/           ← 主仓库（包含子树的完整代码）
├── src/
├── utils/              ← 子树（实际代码在这里，不是指针）
│   ├── helpers.js
│   └── format.js
└── README.md
```

### 2.2 添加子树

```bash
# 先添加远程仓库
git remote add taskflow-utils https://github.com/user/taskflow-utils.git

# 添加子树
git subtree add --prefix=utils taskflow-utils main --squash

# --squash 选项：将子树的所有历史压缩为一个提交
# 不使用 --squash：保留子树的完整提交历史
```

### 2.3 从子树的上游拉取更新

```bash
# 拉取子树的最新更新
git subtree pull --prefix=utils taskflow-utils main --squash

# 这会：
# 1. 从远程仓库获取最新的变更
# 2. 将变更合并到 utils/ 目录
# 3. 生成一个新的合并提交
```

### 2.4 推送修改到上游子树

```bash
# 如果你在子树目录中做了修改，可以推送回原始仓库
git subtree push --prefix=utils taskflow-utils main
```

### 2.5 拆分子树

```bash
# 如果你想将某个目录拆分为独立的仓库
git subtree split --prefix=utils -b split-utils

# 这会创建一个新分支 split-utils，其中只包含 utils/ 目录的历史
```

---

## 三、Submodule vs Subtree 对比

| 特性 | Submodule | Subtree |
|------|-----------|---------|
| 存储方式 | 指针（引用特定提交） | 实际代码（复制到仓库中） |
| 克隆复杂度 | 需要 `--recursive` 或手动初始化 | 简单，代码都在仓库中 |
| 仓库大小 | 主仓库很小 | 主仓库包含所有子树代码 |
| 更新方式 | `git submodule update` | `git subtree pull` |
| 修改子项目 | 复杂（需在子模块中操作） | 简单（直接修改文件） |
| 权限管理 | 可以引用私有仓库 | 引用需要远程配置 |
| 学习曲线 | 较陡峭 | 较平缓 |
| CI/CD 友好度 | 需要额外配置 | 开箱即用 |

### 何时使用 Submodule？
- 引用不频繁修改的外部依赖
- 需要严格版本控制（锁定到特定提交）
- 多个仓库共享同一依赖

### 何时使用 Subtree？
- 需要频繁修改子项目的代码
- 团队对 Git 不够熟悉，想要更简单的工作流
- CI/CD 中不想额外处理子模块

---

## 四、常见陷阱

### 陷阱 1：忘记初始化子模块
克隆后子模块目录是空的。解决办法：
```bash
git submodule update --init --recursive
```

### 陷阱 2：子模块指向错误的提交
如果别人更新了子模块的引用，你需要：
```bash
git pull                          # 先拉取主仓库的最新
git submodule update --init       # 更新子模块到正确提交
```

### 陷阱 3：在 detached HEAD 中修改子模块
修改前务必先 `git checkout main`，否则提交可能丢失。

### 陷阱 4：子树合并冲突
子树合并时如果本地和上游都修改了同一文件，需要手动解决冲突：
```bash
git subtree pull --prefix=utils taskflow-utils main --squash
# 如果有冲突：
git mergetool                    # 解决冲突
git commit                       # 完成合并
```

---

## 五、本场景练习

本场景将通过以下练习帮助你掌握 Submodule 和 Subtree：

1. 将 `taskflow-ui` 添加为子模块
2. 使用 `--recursive` 克隆含子模块的仓库
3. 更新子模块到新的提交
4. 将 `taskflow-utils` 添加为子树
5. 使用 `git subtree pull` 拉取上游更新
6. 删除一个子模块

---

## 六、参考资料

- [Git Submodule 官方文档](https://git-scm.com/book/en/v2/Git-Tools-Submodules)
- [Git Subtree 官方文档](https://github.com/git/git/blob/master/contrib/subtree/git-subtree.txt)
- [Pro Git Book - 子模块](https://git-scm.com/book/zh/v2/Git-%E5%B7%A5%E5%85%B7-%E5%AD%90%E6%A8%A1%E5%9D%97)
