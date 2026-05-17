# Git 核心概念

理解 Git 的内部模型是掌握 Git 的关键。本文档将深入解析 Git 的底层工作原理。

---

## 1. Git 的设计哲学

Git 与其他版本控制系统（如 SVN）的根本区别：

| 特性 | Git | SVN / 传统 VCS |
|------|-----|-----------------|
| 架构 | 分布式 | 集中式 |
| 数据存储 | 快照（Snapshot） | 差异（Delta） |
| 完整性 | SHA-1 哈希校验 | 无内置校验 |
| 操作速度 | 大部分操作本地完成 | 依赖网络 |
| 分支 | 轻量级指针 | 目录拷贝 |

> **核心思想**：Git 把数据看作是对小型文件系统的一组快照。每次提交，Git 会对当时的全部文件制作一个快照并保存这个快照的索引。

---

## 2. Git 对象模型

Git 是一个内容寻址文件系统。所有内容都以对象的形式存储在 `.git/objects/` 目录中。

### 2.1 四种基本对象

```
┌───────────────────────────────────────────────────────────────┐
│                    Git 对象类型                                 │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │   Blob   │  │   Tree   │  │  Commit  │  │   Tag    │      │
│  │  文件内容  │  │  目录结构  │  │  提交记录  │  │   标签   │      │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘      │
│       │              │              │              │           │
│       ▼              ▼              ▼              ▼           │
│  存储文件快照    存储文件名和    存储提交信息    存储标签信息     │
│  （纯内容）    指向blob的指针  指向tree的指针  指向commit指针   │
│                                                               │
│  所有对象都通过 SHA-1 哈希值（40位十六进制）来唯一标识          │
└───────────────────────────────────────────────────────────────┘
```

### 2.2 Blob 对象（文件内容）

Blob 存储文件的完整内容，不包含文件名和元数据。

```bash
# 手动创建一个 blob 对象
echo "TaskFlow 登录页面" | git hash-object -w --stdin

# 输出示例：a1b2c3d4e5f6...（40位哈希值）

# 查看 blob 内容
git cat-file -p a1b2c3d4e5f6

# 查看对象类型
git cat-file -t a1b2c3d4e5f6
# 输出：blob
```

### 2.3 Tree 对象（目录结构）

Tree 相当于目录，包含指向其他 Tree 或 Blob 的指针。

```
一个 Tree 对象的内容示例：

100644 blob a1b2c3d4...    README.md
100644 blob e5f6g7h8...    package.json
040000 tree i9j0k1l2...    src/
```

```bash
# 查看某个提交对应的 tree
git ls-tree HEAD

# 输出示例：
# 100644 blob a1b2c3d4e5f6789012345678901234567890123    .editorconfig
# 100644 blob b2c3d4e5f6a7890123456789012345678901234    .gitignore
# 040000 tree c3d4e5f6a7b8901234567890123456789012345    docs
# 100644 blob d4e5f6a7b8c9012345678901234567890123456    README.md
```

### 2.4 Commit 对象（提交记录）

Commit 指向一个 Tree 对象，并包含提交元数据。

```
一个 Commit 对象的内容：

tree c3d4e5f6a7b8901234567890123456789012345   ← 指向项目快照
parent a1b2c3d4e5f6789012345678901234567890123  ← 指向父提交
author 张三 <zhangsan@example.com> 1700000000 +0800
committer 张三 <zhangsan@example.com> 1700000000 +0800

feat: 添加任务看板页面
```

```bash
# 查看最新提交的详细信息
git cat-file -p HEAD

# 查看提交的树对象
git cat-file -p HEAD^{tree}
```

### 2.5 Tag 对象（标签）

标签分为轻量标签和附注标签。附注标签是一个独立对象。

```
附注标签对象的内容：

object a1b2c3d4e5f6789012345678901234567890123  ← 指向提交
type commit
tag v1.0.0
tagger 张三 <zhangsan@example.com> 1700000000 +0800

TaskFlow v1.0.0 正式版本发布
```

### 2.6 对象关系图

```
                    Commit (HEAD)
                   /              \
            metadata            parent
                   \              /
                    ↓           
                  Tree (项目根目录)
                 /  |  \     \
               /    |   \     \
             ↓      ↓    ↓     ↓
          Tree    Blob  Blob  Tree
          (src/) (README) (.gitignore) (docs/)
          / \                        |
         ↓   ↓                       ↓
      Blob  Blob                   Blob
     (index) (app.js)           (guide.md)


完整的对象关系：

  Tag ──→ Commit₁ ──→ Commit₂ ──→ Commit₃ (root)
              │             │
              ↓             ↓
            Tree₁         Tree₂
           /    \         /    \
         Blob  Tree    Blob  Tree
                |              |
               Blob           Blob
```

---

## 3. 引用（Refs）

引用是指向 Git 对象的指针，存储在 `.git/refs/` 目录中。

### 3.1 引用的类型

```
.git/
├── HEAD                  ← 当前分支/提交的指针
├── refs/
│   ├── heads/            ← 分支引用
│   │   ├── main          ← main 分支指向的提交哈希
│   │   ├── develop       ← develop 分支指向的提交哈希
│   │   └── feature/login ← feature/login 分支指向的提交哈希
│   ├── tags/             ← 标签引用
│   │   ├── v1.0.0        ← 轻量标签（直接存储哈希）
│   │   └── v2.0.0        ← 附注标签对象（的哈希）
│   └── remotes/          ← 远程引用
│       └── origin/
│           ├── main
│           └── develop
```

### 3.2 HEAD 指针

HEAD 是一个特殊指针，指向当前所在分支的最新提交。

```
正常状态（附加在分支上）：

  HEAD → refs/heads/main → Commit₃ → Commit₂ → Commit₁

分离头指针状态（直接指向某个提交）：

  HEAD → Commit₂ (直接指向提交对象，而非分支)
```

```bash
# 查看 HEAD 指向
cat .git/HEAD
# 输出：ref: refs/heads/main（附加在分支上）

# 查看HEAD指向的提交哈希
git rev-parse HEAD

# 进入分离头指针状态
git checkout a1b2c3d   # 直接用哈希值检出

cat .git/HEAD
# 输出：a1b2c3d4e5f6789012345678901234567890123（直接指向提交）
```

### 3.3 分支的本质

分支只是一个指向某个提交的可移动指针。创建分支就是创建一个新指针。

```
创建分支前：

  main → Commit₃

创建分支后：

  main     → Commit₃
              ↑
  feature   ┘  (新分支指向同一个提交)

在新分支上提交后：

  main     → Commit₃
                \
  feature   → Commit₄ → Commit₅  (分支指针向前移动)
```

```bash
# 创建分支：只是在 refs/heads/ 下创建一个文件
git branch feature/login
# 等同于：echo <hash> > .git/refs/heads/feature/login

# 分支名对应的提交哈希
git rev-parse main
git rev-parse feature/login
```

---

## 4. 三个区域

Git 项目有三个重要的区域，理解它们的关系是掌握 Git 的关键。

### 4.1 区域定义

```
┌─────────────────────────────────────────────────────────────────┐
│                                                                 │
│   工作目录          暂存区（索引）         本地仓库              │
│   Working          Staging Area           Repository           │
│   Directory        (Index)                                     │
│                                                                 │
│  ┌──────────┐     ┌──────────┐         ┌──────────┐            │
│  │ 你直接    │     │ 下一次    │         │ 所有提交  │            │
│  │ 编辑的    │ ──▶ │ 提交的    │ ──────▶ │ 的永久    │            │
│  │ 文件     │     │ 快照     │         │ 存储     │            │
│  └──────────┘     └──────────┘         └──────────┘            │
│                                                                 │
│  f:/git/taskflow   .git/index          .git/objects/           │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### 4.2 文件的四种状态

```
                    git add
  Untracked ──────────────────▶ Staged (已暂存)
     │                              │
     │  编辑已跟踪文件               │  git commit
     │                              ↓
  Modified ◀──── Modified ──── Committed (已提交)
  (未暂存)     (已修改但       (安全存储在
               未暂存)         本地仓库)
```

更准确的状态流转图：

```
                    ┌─────────────────────────────────────┐
                    │              Git 区域                │
                    │                                      │
  新文件 ──▶ Untracked ──(git add)──▶ Staged ──(git commit)──▶ Committed
                    │                        ▲
                    │  编辑已跟踪的文件         │
                    ▼                        │
               Modified ────(git add)────────┘
               (未暂存)

               Committed ──(编辑文件)──▶ Modified
```

### 4.3 查看文件状态

```bash
# 查看整体状态
git status

# 简短输出
git status -s

# 输出说明：
# ?? file.txt     — 未跟踪
# A  file.txt     — 新增已暂存
# M  file.txt     — 已修改已暂存（暂存区有修改）
#  M file.txt     — 已修改未暂存（工作区有修改）
# MM file.txt     — 部分暂存（暂存区和工作区都有修改）
# D  file.txt     — 已删除已暂存
#  D file.txt     — 已删除未暂存
# R  file.txt     — 已重命名已暂存
```

---

## 5. 命令如何移动数据

### 5.1 完整的数据流转图

```
                        git add .
  ┌──────────┐    ◀═══════════════════    ┌──────────┐
  │          │    ║                      │          │
  │  工作目录  │    ║   git restore        │   暂存区   │
  │  Working  │    ║   --staged           │  Staging  │
  │ Directory │    ═══════════════════▶   │   Area    │
  │          │    git add / git restore   │  (Index)  │
  └──────────┘                            └──────────┘
       ▲                                       │ ▲
       │                                       │ │
       │  git checkout /                        │ │ git commit
       │  git restore                          │ │
       │  (从某版本还原)                          ↓ │
       │                                 ┌──────────┐
       │  git checkout HEAD -- file       │          │
       └──────────────────────────────── │  本地仓库  │
                                        │ Repository│
                                        └──────────┘
                                             │ ▲
                                             │ │
                                    git push │ │ git fetch
                                             ↓ │ git pull
                                        ┌──────────┐
                                        │          │
                                        │  远程仓库  │
                                        │  Remote   │
                                        └──────────┘
```

### 5.2 各命令的数据流

#### git add（工作目录 → 暂存区）

```bash
# 添加单个文件
git add README.md

# 添加所有更改
git add .

# 添加已跟踪文件的修改（不包括新文件）
git add -u

# 交互式添加
git add -p
```

```
执行 git add README.md：

  工作目录           暂存区
  ┌────────┐        ┌────────┐
  │ README │ ─────▶ │ README │  (文件的快照被复制到暂存区)
  │ v2版本 │        │ v2版本 │
  └────────┘        └────────┘
```

#### git commit（暂存区 → 本地仓库）

```bash
# 提交暂存区的内容
git commit -m "feat: 添加登录页面"

# 提交并添加所有已跟踪文件的更改
git commit -a -m "fix: 修复登录按钮样式"

# 修改上一次提交
git commit --amend
```

```
执行 git commit：

  暂存区             本地仓库
  ┌────────┐        ┌────────────────────────┐
  │ README │ ─────▶ │ Commit对象              │
  │ v2版本 │        │  tree → 项目的完整快照   │
  └────────┘        │  parent → 上一次提交     │
                    │  author → 提交者信息     │
                    │  message → 提交信息      │
                    └────────────────────────┘
```

#### git restore（反向操作）

```bash
# 撤销工作区的修改（从暂存区复制到工作目录）
git restore README.md

# 撤销暂存（从仓库复制到暂存区）
git restore --staged README.md
```

```
git restore README.md：         git restore --staged README.md：

  暂存区       工作目录            本地仓库       暂存区
  ┌──────┐    ┌──────┐           ┌──────┐      ┌──────┐
  │ v2版 │ ──▶│ v2版 │           │ v1版 │ ───▶ │ v1版 │
  │ (源) │    │ (覆) │           │ (源) │      │ (覆) │
  └──────┘    └──────┘           └──────┘      └──────┘
```

#### git reset（移动分支指针）

```bash
# 软重置：只移动 HEAD，保留暂存区和工作目录
git reset --soft HEAD~1

# 混合重置（默认）：移动 HEAD，重置暂存区，保留工作目录
git reset --mixed HEAD~1

# 硬重置：移动 HEAD，重置暂存区和工作目录（危险！）
git reset --hard HEAD~1
```

```
git reset --soft HEAD~1：

  重置前：                          重置后：
  HEAD/main                         HEAD/main
      ↓                                 ↓
  Commit₃ → Commit₂ → Commit₁     Commit₂ → Commit₁ → Commit₃(仍在)
  (暂存区=Commit₃的快照)            (暂存区=Commit₃的快照，不变)

git reset --mixed HEAD~1：

  HEAD/main                         HEAD/main
      ↓                                 ↓
  Commit₃ → Commit₂ → Commit₁     Commit₂ → Commit₁
  (暂存区=Commit₃的快照)            (暂存区=Commit₂的快照，工作目录保留修改)

git reset --hard HEAD~1：

  HEAD/main                         HEAD/main
      ↓                                 ↓
  Commit₃ → Commit₂ → Commit₁     Commit₂ → Commit₁
  (暂存区=Commit₃的快照)            (暂存区=Commit₂的快照，工作目录=Commit₂)
  (工作目录=Commit₃)                (Commit₃的修改全部丢失！)
```

---

## 6. 提交历史图解

### 6.1 线性历史

```
Commit₁ ← Commit₂ ← Commit₃ ← Commit₄
  ^                              ^
  |                              |
初始提交                        HEAD / main
```

### 6.2 分支与合并

```
                    分支创建
                       │
          Commit₁ ← Commit₂ ← Commit₃ ← Commit₅ (feature)
                      │                ↑
                      │     Commit₄ ←─┘ (main 继续开发)
                      │                ↑
                      │            HEAD / main
                      │
                  合并后：
                  
          Commit₁ ← Commit₂ ← Commit₄ ← Merge Commit ← Commit₇
                      │                ↑       ↑
                      └ Commit₃ ← Commit₅ ────┘
                        
                        HEAD / main
```

### 6.3 变基（Rebase）

```
变基前：
  Commit₁ ← Commit₂ ← Commit₄ (main)
                │
                └─ Commit₃ ← Commit₅ (feature)

执行 git rebase main（在 feature 分支上）：

变基过程：
  1. 找到两个分支的共同祖先 Commit₂
  2. 保存 feature 分支的修改（Commit₃, Commit₅ 的 diff）
  3. 将 main 的最新状态（Commit₄）作为新基底
  4. 重新应用 feature 的修改

变基后：
  Commit₁ ← Commit₂ ← Commit₄ (main)
                              │
                              └─ Commit₃' ← Commit₅' (feature)
                              
  注意：Commit₃' 和 Commit₅' 是新的提交（不同的哈希值）
```

---

## 7. .git 目录结构

```
.git/
├── HEAD              # 当前 HEAD 指针
├── config            # 仓库级别的 Git 配置
├── description       # 仓库描述（GitWeb 使用）
├── hooks/            # Git 钩子脚本
│   ├── pre-commit    # 提交前执行
│   ├── pre-push      # 推送前执行
│   └── commit-msg    # 验证提交信息
├── index             # 暂存区（二进制文件）
├── info/
│   └── exclude       # 本地忽略规则（类似 .gitignore 但不提交）
├── objects/          # 所有 Git 对象
│   ├── pack/         # 打包的对象（压缩存储）
│   ├── ab/           # 哈希前两位为 ab 的对象
│   │   └── cdef1234...  # 哈希后 38 位为文件名
│   └── ...
└── refs/             # 所有引用
    ├── heads/        # 本地分支
    │   └── main      # main 分支指向的提交哈希
    ├── tags/         # 标签
    │   └── v1.0.0
    └── remotes/      # 远程跟踪分支
        └── origin/
            └── main
```

```bash
# 查看仓库内的实际结构
find .git -type f | head -30

# 查看 HEAD 的内容
cat .git/HEAD
# ref: refs/heads/main

# 查看 main 分支指向的提交
cat .git/refs/heads/main
# a1b2c3d4e5f6789012345678901234567890123

# 查看暂存区内容
git ls-files -s
```

---

## 8. 数据完整性

Git 使用 SHA-1 哈希（正在迁移到 SHA-256）来保证数据完整性。

### 8.1 哈希的计算

```bash
# 手动计算某个内容的哈希值
echo "TaskFlow" | git hash-object --stdin

# 查看某个提交的完整哈希
git rev-parse HEAD

# 查看简短哈希
git rev-parse --short HEAD
```

### 8.2 相同内容 = 相同哈希

```bash
# 在不同目录创建相同内容的文件
echo "hello world" > file1.txt
echo "hello world" > file2.txt

# 添加到 Git
git add file1.txt file2.txt

# 查看暂存区：两个文件指向同一个 blob！
git ls-files -s
# 输出：
# 3b18e512dba79e4c8300dd08aeb37f8e728b8dad 1 file1.txt
# 3b18e512dba79e4c8300dd08aeb37f8e728b8dad 1 file2.txt
#                  ↑ 相同的哈希值！
```

---

## 9. 关键概念总结

```
┌─────────────────────────────────────────────────────────────────┐
│                      Git 核心概念速记                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  1. Git 存储快照，不存储差异                                     │
│                                                                 │
│  2. 四种对象：Blob(内容) Tree(目录) Commit(提交) Tag(标签)       │
│                                                                 │
│  3. 分支只是指向提交的可移动指针                                  │
│                                                                 │
│  4. HEAD 指向当前分支（或直接指向提交 = 分离头指针）              │
│                                                                 │
│  5. 三个区域：工作目录 → 暂存区 → 本地仓库                       │
│                                                                 │
│  6. 每个操作都是将数据从一个区域移动到另一个区域                  │
│                                                                 │
│  7. SHA-1 哈希保证数据完整性，相同内容产生相同哈希                │
│                                                                 │
│  8. 几乎所有操作都是本地的，不依赖网络                           │
│                                                                 │
│  9. 每个克隆都是完整仓库，包含所有历史                           │
│                                                                 │
│  10. 一旦提交到本地仓库，数据就安全了                            │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

> 理解了核心概念后，接下来请阅读 `03-企业级工作流总览.md` 了解企业中常用的 Git 工作流。
