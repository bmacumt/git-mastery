# 场景 05: Cherry-pick、Stash、Revert 与 Reset

## 学习目标

本场景将深入掌握四个高级 Git 操作命令：

- **cherry-pick** — 精准挑选特定提交应用到当前分支
- **stash** — 临时保存未提交的更改
- **revert** — 安全地撤销已推送的提交
- **reset** — 重置分支指针到指定状态

---

## 1. git cherry-pick — 精挑细选

### 什么是 cherry-pick？

`git cherry-pick` 允许你将某个分支上的**特定提交**复制到当前分支，而不是合并整个分支。

### 使用场景

```
develop 分支:  A -- B -- C(修复了严重Bug) -- D -- E
                              |
main 分支:     F -- G -------+ (只需要这个修复)
                          cherry-pick C
```

### 基本语法

```bash
# 挑选单个提交
git cherry-pick <commit-hash>

# 挑选多个提交
git cherry-pick <hash1> <hash2> <hash3>

# 挑选一个范围（不含 start，包含 end）
git cherry-pick <start>..<end>

# 只挑选但不自动提交（可修改后再提交）
git cherry-pick -n <commit-hash>

# 解决冲突后继续
git cherry-pick --continue

# 放弃 cherry-pick
git cherry-pick --abort
```

### 注意事项

- cherry-pick 会创建**新的提交**（新的 hash），不是移动原提交
- 如果遇到冲突，需要手动解决后 `git cherry-pick --continue`
- 不要对已经 cherry-pick 过的提交重复操作

---

## 2. git stash — 临时储物柜

### 什么是 stash？

`git stash` 将工作目录和暂存区的更改临时保存起来，让工作目录回到干净状态。

### 典型场景

你正在 `feature` 分支上开发新功能，写到一半时，主管说 `main` 分支有个紧急 Bug 需要立即修复：

```bash
# 1. 保存当前工作进度
git stash save "新功能开发到一半"

# 2. 切换到 main 修复 Bug
git checkout main
# ... 修复 Bug 并提交 ...

# 3. 回到 feature 恢复工作
git checkout feature
git stash pop
```

### 常用命令

```bash
# 保存当前更改
git stash                        # 不带消息
git stash save "描述信息"         # 带消息
git stash -u                     # 包含未跟踪的文件
git stash --all                  # 包含所有文件（含忽略的文件）

# 查看 stash
git stash list                   # 列出所有 stash
git stash show                   # 查看最新 stash 的概要
git stash show -p                # 查看最新 stash 的完整 diff
git stash show stash@{1} -p      # 查看指定 stash 的 diff

# 恢复 stash
git stash pop                    # 恢复并删除最新的 stash
git stash apply                  # 恢复但保留 stash
git stash apply stash@{2}        # 恢复指定的 stash
git stash pop stash@{0}          # 恢复指定的 stash 并删除

# 从 stash 创建分支
git stash branch new-branch stash@{0}

# 删除 stash
git stash drop stash@{1}         # 删除指定 stash
git stash clear                  # 删除所有 stash
```

### stash 栈结构

```
stash@{0}: On feature: 新功能开发到一半      ← 最新
stash@{1}: On main: 实验性更改
stash@{2}: On develop: WIP: 重构数据库层     ← 最旧
```

### pop vs apply 的区别

| 操作 | 恢复更改 | 删除 stash | 适用场景 |
|------|---------|-----------|---------|
| `pop` | 是 | 是 | 确定只需要恢复一次 |
| `apply` | 是 | 否 | 需要在多个分支上应用同一 stash |

---

## 3. git revert — 安全的撤销

### 什么是 revert？

`git revert` 创建一个**新的提交**来撤销指定提交的更改，不修改历史记录。

### revert vs reset 对比

```
原始历史:  A -- B -- C(有问题) -- D
                                  |
git revert C:  A -- B -- C -- D -- C'(撤销C的更改)   # 安全，新增提交
git reset:     A -- B                                # 危险，删除历史
```

### 基本语法

```bash
# 撤销最近一次提交
git revert HEAD

# 撤销指定提交
git revert <commit-hash>

# 撤销多个提交（按顺序逐个撤销）
git revert <hash1> <hash2>

# 撤销一个范围
git revert <oldest>..<newest>

# 不自动提交（可以合并多个 revert 为一个提交）
git revert -n <commit-hash>

# 解决冲突后继续
git revert --continue

# 放弃 revert
git revert --abort
```

### 多次 revert 的注意事项

撤销多个提交时，建议**从最新到最旧**依次撤销，以减少冲突：

```bash
# 假设要撤销 C、D、E 三个提交
git revert E   # 先撤销最新的
git revert D
git revert C   # 最后撤销最旧的

# 或者一次性撤销，使用 -n 延迟提交
git revert -n E..C
git commit -m "revert: 撤销 C、D、E 三个提交"
```

### 为什么 revert 是安全的？

- 不改变已有的提交历史
- 已经推送到远程的提交不会受影响
- 团队其他成员 `git pull` 只会看到新的撤销提交
- 原始提交仍然可以通过 `git reflog` 找回

---

## 4. git reset — 三棵树模型

### 理解三棵树

Git 内部维护三个关键区域，理解它们是掌握 reset 的关键：

```
┌─────────────────────────────────────────────────┐
│                  三棵树模型                       │
├─────────────┬─────────────┬─────────────────────┤
│   HEAD      │   Index     │   Working Directory │
│  (提交历史)  │  (暂存区)    │    (工作目录)        │
├─────────────┼─────────────┼─────────────────────┤
│ git commit  │ git add     │  编辑文件            │
│ 的结果      │ 后的快照     │  的实际文件          │
└─────────────┴─────────────┴─────────────────────┘
```

### reset 的三种模式

#### `git reset --soft` — 只移动 HEAD

```
reset 前:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   C        C         C

git reset --soft B

reset 后:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   B        C         C      ← Index 和 Working Dir 保持不变
                                   更改已准备好重新提交
```

**效果**：撤销了提交，但更改仍在暂存区，可以立即重新提交。

**使用场景**：提交信息写错了，想重新整理提交。

#### `git reset --mixed`（默认）— 移动 HEAD，重置 Index

```
reset 前:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   C        C         C

git reset --mixed B

reset 后:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   B        B         C      ← Index 被重置到 B
                                   更改保留在工作目录但未暂存
```

**效果**：撤销了提交，更改回到工作目录（未暂存状态）。

**使用场景**：提交后想修改哪些文件应该包含在提交中。

#### `git reset --hard` — 全部重置

```
reset 前:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   C        C         C

git reset --hard B

reset 后:
  HEAD    Index   Working Dir
   ↓        ↓         ↓
   B        B         B      ← 全部回到 B 的状态
                                   所有未提交的更改丢失!
```

**效果**：彻底回到指定提交的状态，所有后续提交和未提交的更改都会丢失。

**使用场景**：确定要丢弃所有更改，从头开始。

> **警告**: `--hard` 会丢失数据！仅在确定不再需要这些更改时使用。

### 三种模式对比

| 模式 | HEAD | Index | Working Dir | 数据丢失风险 |
|------|------|-------|-------------|-------------|
| `--soft` | 回退 | 不变 | 不变 | 无 |
| `--mixed` | 回退 | 回退 | 不变 | 无（未暂存的更改保留） |
| `--hard` | 回退 | 回退 | 回退 | **有！未提交的更改全部丢失** |

### 常用 reset 命令

```bash
# 撤销最后一次提交，保留更改在暂存区
git reset --soft HEAD~1

# 撤销最后一次提交，保留更改在工作目录（未暂存）
git reset HEAD~1          # --mixed 是默认选项
git reset --mixed HEAD~1

# 撤销最后 3 次提交，保留所有更改在工作目录
git reset HEAD~3

# 彻底丢弃所有更改，回到上一个提交
git reset --hard HEAD~1

# 回到远程分支的状态
git reset --hard origin/main

# 取消暂存（不改变 HEAD）
git reset HEAD <file>     # 将文件从暂存区移出
```

---

## 实践练习

运行 `setup.sh` 初始化场景后，执行 `exercises.sh` 逐步完成练习。

### 练习概览

| 练习 | 命令 | 学到的技能 |
|------|------|-----------|
| 练习一 | cherry-pick | 从其他分支挑选特定提交 |
| 练习二 | stash | 保存和恢复工作进度 |
| 练习三 | revert | 安全地撤销已推送的提交 |
| 练习四 | reset --soft/--mixed/--hard | 理解三种重置模式的区别 |

---

## 常见问题

### Q: cherry-pick 遇到冲突怎么办？
```bash
# 1. 手动解决冲突文件
# 2. 标记为已解决
git add <resolved-file>
# 3. 继续 cherry-pick
git cherry-pick --continue
# 或者放弃
git cherry-pick --abort
```

### Q: stash 的更改可以应用到其他分支吗？
可以。`git stash` 保存的更改不绑定分支。你可以在任何分支上 `git stash pop` 或 `git stash apply`。

### Q: revert 和 reset 应该用哪个？
- 已推送到远程的提交 → 用 `revert`（安全，不改历史）
- 仅在本地未推送的提交 → 可以用 `reset`（更简洁）

### Q: reset --hard 后还能恢复吗？
如果在 reset 之前有过提交，可以用 `git reflog` 找到之前的提交 hash，然后 `git reset --hard <hash>` 恢复。
