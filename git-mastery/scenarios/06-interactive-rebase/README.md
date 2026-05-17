# 场景 06: 交互式变基 (Interactive Rebase)

## 学习目标

掌握 `git rebase -i` 的六种操作指令，学会整理和优化提交历史：

- **squash** — 合并多个提交为一个
- **fixup** — 合并并丢弃提交信息
- **reword** — 修改提交信息
- **edit** — 暂停变基以修改提交
- **reorder** — 调整提交顺序
- **drop** — 删除提交

---

## 什么是交互式变基？

`git rebase -i` 允许你在变基过程中**逐个审查和修改**提交，是整理提交历史的最强大工具。

```bash
# 交互式变基最近 N 个提交
git rebase -i HEAD~N

# 交互式变基到指定提交（不含该提交）
git rebase -i <commit-hash>
```

---

## 待办事项列表 (Todo List)

执行 `git rebase -i` 后，Git 会打开编辑器显示待办事项列表：

```
pick e3a1b2f feat: 添加用户功能
pick 7c9d3e1 fix: 修复样式问题
pick 4b8f2a6 docs: 更新文档

# Rebase 操作:
# p, pick <commit> = 使用该提交
# r, reword <commit> = 使用该提交，但修改提交信息
# e, edit <commit> = 使用该提交，但暂停以便修改
# s, squash <commit> = 使用该提交，但合并到前一个提交
# f, fixup <commit> = 类似 squash，但丢弃该提交的信息
# x, exec <command> = 使用 shell 运行命令
# d, drop <commit> = 删除该提交
```

### 列表顺序

列表中的提交**从上到下**按**从旧到新**排列（与 `git log` 相反）。修改这个列表的顺序即改变提交顺序。

---

## 六种操作详解

### 1. pick — 使用该提交（默认）

不做任何修改，保持原样。

```
pick e3a1b2f feat: 添加用户功能
```

### 2. squash (s) — 合并提交

将当前提交合并到**前一个**提交，Git 会打开编辑器让你编辑合并后的提交信息。

```
pick   e3a1b2f feat: 添加用户功能
squash 7c9d3e1 wip: 继续完善用户功能
```

合并后，两个提交变成一个，你可以综合两者的提交信息。

### 3. fixup (f) — 静默合并

类似 squash，但**直接丢弃**当前提交的提交信息，不打开编辑器。

```
pick   e3a1b2f feat: 添加用户功能
fixup  7c9d3e1 typo: 修正拼写错误
```

> 适合用于"修正上一次提交的小错误"这类场景。

### 4. reword (r) — 修改提交信息

保留提交内容，但允许你修改提交信息。

```
reword e3a1b2f wip: 开始工作
# 改为更有意义的提交信息，如: feat: 初始化项目架构
```

### 5. edit (e) — 暂停修改

在处理到该提交时**暂停**变基，允许你：
- 修改文件内容
- 拆分提交（先 `git reset HEAD^`，再分多次 `git add` + `git commit`）
- 增减文件

```bash
# 修改完毕后继续
git rebase --continue
```

### 6. drop (d) — 删除提交

完全移除该提交及其更改。

```
pick  e3a1b2f feat: 添加用户功能
drop  7c9d3e1 wip: 调试中    # 这个提交将被丢弃
```

也可以直接在编辑器中**删除那一行**来达到同样效果。

---

## 操作示例

### 示例 1: 合并 WIP 提交

原始提交：
```
pick a1b2c3d wip: 开始工作
pick d4e5f6a wip: 继续工作
pick g7h8i9b feat: 完成用户功能
```

修改为：
```
squash a1b2c3d wip: 开始工作
squash d4e5f6a wip: 继续工作
pick   g7h8i9b feat: 完成用户功能
```

结果：三个提交合并为一个，提交信息可以重新编辑。

### 示例 2: 重新排序

将 bug fix 提交移到前面：
```
pick c1d2e3f feat: 添加功能 A
pick f4g5h6i fix: 修复关键 Bug
pick i7j8k9l feat: 添加功能 B
```

改为：
```
pick f4g5h6i fix: 修复关键 Bug
pick c1d2e3f feat: 添加功能 A
pick i7j8k9l feat: 添加功能 B
```

### 示例 3: 删除无用提交

```
pick a1b2c3d feat: 重要功能
drop d4e5f6a wip: 调试中        # 删除调试提交
pick g7h8i9b feat: 另一个功能
```

---

## 自动化: GIT_SEQUENCE_EDITOR

手动编辑待办列表效率低，可以通过环境变量自动化：

```bash
# 使用 sed 替换操作
GIT_SEQUENCE_EDITOR="sed -i 's/pick abc123/squash abc123/'" git rebase -i HEAD~3

# 使用脚本
GIT_SEQUENCE_EDITOR="./my-rebase-script.sh" git rebase -i HEAD~5
```

### 常用的 sed 模式

```bash
# 将所有 "wip:" 开头的提交标记为 fixup
GIT_SEQUENCE_EDITOR="sed -i 's/^pick \(.*\) wip:/fixup \1 wip:/'" git rebase -i HEAD~8

# 将第二个 pick 改为 squash
GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/squash/'" git rebase -i HEAD~3

# 删除包含 "调试" 的行
GIT_SEQUENCE_EDITOR="sed -i '/调试/d'" git rebase -i HEAD~8
```

---

## 冲突处理

交互式变基过程中可能遇到冲突：

```bash
# 1. 手动解决冲突
# 2. 标记为已解决
git add <resolved-files>

# 3. 继续变基
git rebase --continue

# 或者跳过当前提交
git rebase --skip

# 或者放弃整个变基
git rebase --abort
```

---

## 重要警告

### 不要变基已推送的提交！

```
                    ✗ 危险操作!
远程: A -- B -- C -- D
                    |
本地: A -- B -- C -- D'  (变基后 D 变成 D')

其他协作者的本地仍然有 D，会导致严重的合并冲突！
```

**规则**: 只对**尚未推送**的本地提交进行交互式变基。

如果已经推送但必须变基，需要 `git push --force`，但这会影响所有协作者。

---

## 实践练习

运行 `setup.sh` 初始化场景后，执行 `exercises.sh` 逐步完成练习。

### 练习概览

| 练习 | 操作 | 学到的技能 |
|------|------|-----------|
| 练习一 | squash + fixup | 合并 WIP 提交 |
| 练习二 | reword | 修改提交信息 |
| 练习三 | reorder | 重新排列提交顺序 |
| 练习四 | drop | 删除无用提交 |

---

## 常见问题

### Q: 交互式变基和普通变基有什么区别？
普通 `git rebase` 只是将提交重新应用到新的基础提交上。交互式变基（`-i`）额外提供了一个编辑器让你逐个控制每个提交的命运。

### Q: squash 和 fixup 应该选哪个？
- 如果想保留被合并提交的信息作为参考 → `squash`
- 如果被合并提交的信息没有保留价值 → `fixup`（更干净）

### Q: 变基中途后悔了怎么办？
随时可以 `git rebase --abort` 回到变基前的状态。

### Q: 怎么知道应该回退多少个提交？
使用 `git log --oneline` 查看历史，计算需要修改的提交数量。也可以用 `git rebase -i <具体的commit-hash>` 来指定基础提交。
