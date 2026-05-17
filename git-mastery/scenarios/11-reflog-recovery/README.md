# 场景 11：Reflog 与灾难恢复

## 概述

每个 Git 使用者都会犯错。你可能会：

- 不小心执行了 `git reset --hard`，丢失了未提交的工作
- 删除了一个还有未合并提交的分支
- 错误地 rebase 导致一些提交消失了
- 做了一个糟糕的合并想要撤回

**Git reflog** 是你的安全网。它记录了 HEAD 的每一次移动，让你能够"时光倒流"找回丢失的提交。

---

## 一、什么是 Reflog？

### 1.1 Reflog 的本质

Reflog（Reference Log，引用日志）是 Git 维护的一份**本地日志**，记录了每次 HEAD 指针的变化：

```
# 查看 reflog
git reflog

# 输出示例：
a1b2c3d HEAD@{0}: commit: feat: add login page
e4f5g6h HEAD@{1}: checkout: moving from main to feature/login
i7j8k9l HEAD@{2}: commit: fix: resolve merge conflict
m0n1o2p HEAD@{3}: merge feature/api: Merge made by the 'ort' strategy
q3r4s5t HEAD@{4}: pull: fast-forward
```

每一行表示：
- **提交 SHA**：HEAD 移动到的位置
- **HEAD@{N}**：按时间倒序的编号（0 是最新的）
- **操作描述**：什么命令导致了这次移动

### 1.2 Reflog 与 Log 的区别

| 特性 | git log | git reflog |
|------|---------|------------|
| 显示内容 | 提交历史 | HEAD 移动历史 |
| 范围 | 当前分支可达的所有提交 | 仅本地操作记录 |
| 跨分支 | 不显示已删除分支的提交 | 显示所有分支切换和操作 |
| 持久性 | 永久（除非被清理） | 临时（默认 90 天过期） |
| 共享 | 通过 push/pull 同步 | **仅存在于本地** |

### 1.3 Reflog 只存在于本地

这是非常重要的一点：**reflog 不会被 push 到远程仓库**。

- 你不能通过 reflog 恢复别人的操作
- 克隆仓库时不会获得 reflog
- reflog 是每个人本地的"操作日记"

---

## 二、Reflog 基本用法

### 2.1 查看完整 Reflog

```bash
# 查看所有 HEAD 移动记录
git reflog

# 查看最近 10 条记录
git reflog -n 10

# 查看特定分支的 reflog
git reflog show feature/login
```

### 2.2 通过 Reflog 恢复

```bash
# 1. 找到要恢复的提交
git reflog
# 看到类似: a1b2c3d HEAD@{5}: commit: important work

# 2. 恢复到那个提交
git reset --hard HEAD@{5}

# 或者只查看内容，不恢复
git show HEAD@{5}
git diff HEAD@{5} HEAD
```

### 2.3 使用 HEAD@{N} 语法

```bash
HEAD@{0}   # 当前位置
HEAD@{1}   # 上一个位置
HEAD@{2}   # 上上一个位置
HEAD@{5}   # 5 步之前的位置
HEAD@{1.hour.ago}  # 1 小时前的位置
HEAD@{yesterday}   # 昨天的位置
```

---

## 三、常见灾难恢复场景

### 3.1 恢复 `git reset --hard` 丢失的提交

```bash
# 不小心执行了：
git reset --hard HEAD~5    # 丢了 5 个提交！

# 恢复步骤：
git reflog                 # 找到 reset 之前的位置
# 看到: a1b2c3d HEAD@{1}: HEAD~5: updating HEAD

git reset --hard HEAD@{1}  # 恢复到 reset 之前的状态
# 或者使用具体的 SHA
git reset --hard a1b2c3d
```

### 3.2 恢复被删除的分支

```bash
# 不小心删除了一个分支
git branch -D feature/login

# 恢复步骤：
git reflog                                    # 找到分支最后的提交
# 看到: a1b2c3d HEAD@{3}: checkout: moving from feature/login to main

git branch feature/login HEAD@{3}             # 重新创建分支
# 或者
git branch feature/login a1b2c3d              # 使用具体 SHA
```

### 3.3 恢复被错误 rebase 丢弃的提交

```bash
# rebase 过程中不慎丢弃了提交
git rebase -i HEAD~5    # 在编辑器中删除了某个提交

# 恢复步骤：
git reflog               # 找到 rebase 之前的 HEAD
# 看到: m0n1o2p HEAD@{2}: rebase -i: updating HEAD

git reset --hard HEAD@{2}     # 恢复到 rebase 之前
# 然后重新做正确的 rebase
```

### 3.4 撤销一个错误的合并

```bash
# 合并了不应该合并的分支
git merge feature/buggy

# 恢复方法 1：使用 reflog
git reflog
# 看到: q3r4s5t HEAD@{1}: merge feature/buggy: Merge made...
git reset --hard HEAD@{1}

# 恢复方法 2：使用 reset 回退
git reset --hard ORIG_HEAD
```

**`ORIG_HEAD`** 是 Git 的一个特殊引用，保存了"上一个危险操作"之前的 HEAD 位置。merge、rebase、reset 等操作前会自动保存。

---

## 四、Git Fsck — 最后的救命稻草

当 reflog 也无法帮助你时（例如 reflog 已过期），`git fsck` 可以找出"悬空对象"：

```bash
# 查找悬空提交
git fsck --lost-found

# 输出类似：
# dangling commit a1b2c3d...
# dangling blob e4f5g6h...

# 查看悬空提交的内容
git show a1b2c3d

# 恢复悬空提交
git branch recovered-branch a1b2c3d
```

### 注意事项

- `git fsck` 只能找到**没有被垃圾回收**的对象
- `git gc`（垃圾回收）会清理无法到达的对象
- 一旦对象被垃圾回收，就无法恢复了
- 垃圾回收的默认触发条件：松散对象超过一定数量

---

## 五、Reflog 过期机制

### 5.1 默认过期时间

```
# 查看当前配置
git config reflog.expire
git config gc.reflogExpire

# 默认值：
# 未合并的 reflog 条目: 90 天后过期
# 已合并的 reflog 条目: 30 天后过期
```

### 5.2 永不过期（紧急恢复时设置）

```bash
# 设置永不过期
git config gc.reflogExpire never

# 手动清理过期条目
git reflog expire --expire=now --all

# 注意：这只是标记过期，实际删除由 gc 完成
```

---

## 六、最佳实践

### 6.1 预防优于恢复

```bash
# 在做危险操作前，先记录当前 HEAD
git rev-parse HEAD > /tmp/backup-sha.txt

# 或创建一个备份分支
git branch backup-before-rebase
```

### 6.2 养成查看 reflog 的习惯

```bash
# 为 reflog 设置别名
git config --global alias.rl "reflog -n 20"

# 使用
git rl
```

### 6.3 灾难恢复检查清单

1. **不要慌**，先执行 `git reflog` 查看
2. 找到灾难发生前的 HEAD 位置
3. 使用 `git show HEAD@{N}` 确认是正确的位置
4. 使用 `git reset --hard HEAD@{N}` 恢复
5. 如果 reflog 找不到，尝试 `git fsck --lost-found`
6. **绝对不要**在恢复前执行 `git gc` 或 `git prune`

---

## 七、本场景练习

本场景将通过模拟 4 种灾难，练习使用 reflog 进行恢复：

1. `git reset --hard` 丢失 5 个提交
2. 删除包含独特提交的分支
3. Rebase 意外丢弃提交
4. 错误的合并需要撤回

每个灾难都有对应的恢复步骤，帮助你建立肌肉记忆。

---

## 八、参考资料

- [Pro Git Book - Git Internals - Reflog](https://git-scm.com/book/zh/v2/Git-%E5%86%85%E9%83%A8%E5%8E%9F%E7%90%86-%E7%BB%B4%E6%8A%A4%E4%B8%8E%E6%95%B0%E6%8D%AE%E6%81%A2%E5%A4%8D)
- [Git Reflog 官方文档](https://git-scm.com/docs/git-reflog)
- [Git Fsck 官方文档](https://git-scm.com/docs/git-fsck)
