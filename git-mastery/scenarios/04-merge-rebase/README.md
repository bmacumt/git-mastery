# 场景 04: Merge vs Rebase — 合并策略的深度解析

> "选择正确的合并策略，就像选择正确的工具。"
>
> Merge 和 Rebase 是 Git 中整合分支的两种核心方式。理解它们的区别是成为 Git 高手的必经之路。

---

## 学习目标

完成本场景后，你将能够：

- 理解 Fast-forward merge、Three-way merge 和 Merge commit 的区别
- 深入理解 Rebase 的原理和历史重写机制
- 掌握冲突解决的完整流程
- 根据场景选择正确的合并策略
- 理解 Rebase 的黄金法则

---

## 一、Git Merge 详解

### 1.1 Fast-forward Merge（快进合并）

当目标分支没有新提交时，Git 只需要移动指针，不需要创建合并提交。

```
合并前:
  main:      A ── B ── C
                        \
  feature:               D ── E

合并后 (fast-forward):
  main:      A ── B ── C ── D ── E
                        ↑
  feature:              指针还在，但 main 已前移
```

**条件**: 目标分支（main）自创建 feature 以来没有新提交。

```bash
git checkout main
git merge feature        # 自动快进
# 等同于: git merge --ff feature

# 强制禁止快进（创建合并提交）
git merge --no-ff feature
```

### 1.2 Three-way Merge（三方合并）

当两个分支都有新提交时，Git 找到它们的共同祖先，进行三方比较并创建合并提交。

```
合并前:
          共同祖先
             │
  main:      A ── B ── C ── F
                    │
  feature:          D ── E

三方合并:
             ┌─ C ── F (main)
  A ── B ────┤
             └─ D ── E (feature)

合并后:
          共同祖先
             │
  main:      A ── B ── C ── F ── M (merge commit)
                    │          │
  feature:          D ── E ────┘
```

**三方能合并成功的前提**: 两个分支修改的是不同的文件，或同一文件的不同区域。

```bash
git checkout main
git merge feature
# Git 自动创建合并提交 M
```

### 1.3 Merge Commit

合并提交是一种特殊的提交，它有**两个父提交**。

```
普通提交:  每个提交只有 1 个父提交
  A ← B ← C

合并提交:  有 2 个父提交
  A ← B ← C ← M (parent1=C, parent2=E)
       ↘ D ← E ↗
```

---

## 二、Git Rebase 详解

### 2.1 Rebase 原理

Rebase（变基）的核心思想是：把一个分支的提交"重新播放"到另一个分支的顶部。

```
Rebase 前:
  main:      A ── B ── C
                    │
  feature:          D ── E

# 执行: git checkout feature && git rebase main

Rebase 过程:
  1. 找到 feature 和 main 的分叉点 (B)
  2. 暂存 feature 的独有提交 (D, E)
  3. 将 feature 指针移到 main 的顶部 (C)
  4. 逐个重新应用 D 和 E → 生成 D' 和 E'

Rebase 后:
  main:      A ── B ── C
                           \
  feature:                  D' ── E'
```

**关键区别**: D' 和 E' 是全新的提交（不同的哈希值），但内容相同。

### 2.2 Rebase 后 Fast-forward

Rebase 后，feature 分支的起点在 main 的顶部，可以快进合并：

```
# rebase 后
  main:      A ── B ── C ── D' ── E'
                                     ↑
  feature:                           指针在这里

# 合并时自动 fast-forward
git checkout main
git merge feature    # 线性历史！
```

### 2.3 Rebase 的黄金法则

> **永远不要 rebase 已经推送到远程的公共分支！**

```
安全的 rebase:                     危险的 rebase:
  你本地 feature 分支               已推送并有人基于它开发的分支

  origin/main ── C                   origin/main ── C ── D ── E (同事的提交)
       │                                  │
  feature ── X ── Y                  main ── X' ── Y' (你 rebase 了)
                                           ↑
                                      历史不一致！同事的 D,E 基于旧 main
```

**为什么危险？** Rebase 重写了历史。如果其他人已经基于原始提交进行开发，rebase 会导致他们的提交历史与你冲突。

---

## 三、Merge vs Rebase 对比

| 特性 | Merge | Rebase |
|------|-------|--------|
| 历史 | 保留完整的分支历史 | 创建线性的历史 |
| 提交 | 创建合并提交 | 重写提交（新哈希） |
| 复杂度 | 简单，一次性操作 | 逐个重放提交，可能多次冲突 |
| 可逆性 | 容易（reset 合并提交） | 困难（需要逐个回退） |
| 安全性 | 安全，不修改历史 | 有风险，重写历史 |
| 适用 | 公共分支合并 | 个人分支整理 |

### 什么时候用 Merge？

- 合并 feature 分支到 main/develop
- 公共分支之间的合并
- 想保留分支历史记录

### 什么时候用 Rebase？

- 在推送 feature 分支之前，同步 main 的最新更新
- 清理本地提交历史（interactive rebase）
- 保持提交历史的线性

---

## 四、冲突解决

### 4.1 冲突标记

当两个分支修改了同一文件的同一区域时，Git 无法自动合并，产生冲突：

```
<<<<<<< HEAD (当前分支)
<header class="main-header">
    <h1>TaskFlow Pro</h1>
</header>
=======
<header>
    <h1>TaskFlow</h1>
    <nav>菜单</nav>
</header>
>>>>>>> feature/new-header (被合并分支)
```

**标记说明**:
- `<<<<<<< HEAD` — 当前分支的内容开始
- `=======` — 分隔线
- `>>>>>>> feature/new-header` — 被合并分支的内容结束

### 4.2 解决冲突的步骤

```bash
# 1. 手动编辑冲突文件，选择要保留的内容
#    删除 <<<<<<<, =======, >>>>>>> 标记
#    保留你需要的代码

# 2. 标记冲突已解决
git add <冲突文件>

# 3a. 如果是 merge 冲突，完成合并
git commit   # 自动生成合并提交信息

# 3b. 如果是 rebase 冲突，继续 rebase
git rebase --continue

# 4. 如果想放弃
git merge --abort     # 放弃合并
git rebase --abort    # 放弃 rebase
```

### 4.3 使用 git mergetool（可选）

```bash
# 配置合并工具
git config --global merge.tool vimdiff

# 使用工具解决冲突
git mergetool
```

---

## 五、ASCII 流程图总结

### Merge 产生的非线性历史

```
    * merge: 合并 feature (M)
   / \
  *   * feature: D (E)
  |   |
  *   * feature: C (D)
   \ /
    * main: B
    |
    * main: A
```

### Rebase 产生的线性历史

```
    * feature: D' (E')
    |
    * feature: C' (D')
    |
    * main: B
    |
    * main: A
```

---

## 动手练习

运行以下脚本开始练习：

```bash
# 1. 初始化场景
bash setup.sh

# 2. 进入项目目录
cd /tmp/git-mastery/04-merge-rebase

# 3. 运行引导练习
bash exercises.sh

# 4. 练习结束后清理
bash cleanup.sh
```

---

## 练习检查清单

- [ ] 理解 Fast-forward merge 的条件
- [ ] 能执行三方合并并解决冲突
- [ ] 理解 Rebase 的工作原理
- [ ] 能使用 Rebase 整理提交历史
- [ ] 掌握冲突标记的解读和手动解决
- [ ] 理解 Rebase 的黄金法则
- [ ] 能使用 --abort 放弃合并/rebase

---

## 常见问题

### Q: Rebase 后原来的提交去哪了？
原来的提交仍然存在（通过 `git reflog` 可以看到），只是不可达了。大约 30 天后会被 Git 的垃圾回收机制（GC）清理。

### Q: 合并冲突了怎么办？不要慌！
冲突是正常的协作现象。按以下步骤处理：
1. 打开冲突文件
2. 搜索 `<<<<<<<`
3. 选择保留哪部分代码（或合并两者）
4. 删除冲突标记
5. `git add` + `git commit`（或 `git rebase --continue`）

### Q: 可以部分 rebase 吗？
可以！使用 `git rebase -i`（交互式 rebase）可以选择性地 rebase、编辑、合并或跳过提交。

---

## 延伸阅读

- [Pro Git — Git 分支 - 变基](https://git-scm.com/book/zh/v2/Git-分支-变基)
- [Merge vs Rebase](https://www.atlassian.com/git/tutorials/merging-vs-rebasing)
- [Oh Shit, Git!?!](https://ohshitgit.com/)
