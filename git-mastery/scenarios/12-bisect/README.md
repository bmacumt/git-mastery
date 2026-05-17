# 场景 12：Git Bisect（二分查找定位 Bug）

## 概述

当你的项目突然出现一个 Bug，但你不知道是哪个提交引入的，该怎么办？逐个提交检查？如果有几百甚至上千个提交呢？

**Git Bisect** 使用二分查找算法（Binary Search）帮你快速定位问题提交。它能在 **log2(N)** 步内找到 Bug，其中 N 是提交数量。

### 数学原理

- 10 个提交 → 约 3-4 步
- 100 个提交 → 约 7 步
- 1,000 个提交 → 约 10 步
- 100,000 个提交 → 约 17 步
- **1,000,000 个提交 → 约 20 步！**

这就是二分查找的威力：即使在一百万个提交中，也只需要约 20 步就能找到引入 Bug 的那个提交。

---

## 一、Git Bisect 工作原理

### 1.1 基本概念

Bisect 在一个"好的"提交和一个"坏的"提交之间进行二分查找：

```
好的提交（没有 Bug）          坏的提交（有 Bug）
     |                              |
     v                              v
  [1] [2] [3] [4] [5] [6] [7] [8] [9] [10]
                                    ^
                              Bug 在某个提交引入

第 1 步: 检查中间提交 [5]
  - 如果 [5] 是好的 → Bug 在 [6]-[10] 之间
  - 如果 [5] 是坏的 → Bug 在 [1]-[5] 之间

第 2 步: 在剩余范围检查中间提交
  ...继续二分...

最终: 找到第一个坏提交
```

### 1.2 Bisect 的三个状态

在 bisect 过程中，你需要标记每个测试的提交：

- **bad**（坏的）：该提交包含 Bug
- **good**（好的）：该提交没有 Bug
- **skip**（跳过）：无法测试该提交（如编译失败）

---

## 二、手动 Bisect

### 2.1 启动 Bisect

```bash
# 启动 bisect
git bisect start

# 标记当前（坏的）提交
git bisect bad

# 标记已知的好的提交（例如 10 个提交之前）
git bisect good HEAD~10

# 或者使用具体的提交 SHA
git bisect good abc1234
```

### 2.2 测试并标记

启动后，Git 会自动切换到中间的提交。你需要：

```bash
# 1. 测试当前提交
# 运行你的测试、手动检查等

# 2. 根据测试结果标记
git bisect good    # 当前提交没有 Bug
git bisect bad     # 当前提交有 Bug
git bisect skip    # 无法确定，跳过

# 3. Git 自动切换到下一个候选提交
# 重复步骤 1-2，直到找到第一个坏提交
```

### 2.3 Bisect 完成

当找到第一个坏提交时，Git 会输出：

```
abc1234 is the first bad commit
commit abc1234
Author: Developer <dev@example.com>
Date:   Mon Jan 15 10:30:00 2024 +0800

    feat: update task push logic

 diff --git a/js/task.js b/js/task.js
 ...
```

### 2.4 结束 Bisect

```bash
# 非常重要：完成后必须重置！
git bisect reset

# 这会回到 bisect 之前的分支和提交
```

---

## 三、自动 Bisect

### 3.1 使用测试脚本

如果你有一个能自动检测 Bug 的脚本，bisect 可以完全自动化：

```bash
# 创建测试脚本
cat > test.sh << 'EOF'
#!/bin/bash
# 测试脚本返回:
#   0 - 表示"好的"（没有 Bug）
#   1 - 表示"坏的"（有 Bug）

# 运行测试
npm test
# 或者检查特定条件
grep -q "bugPattern" source.js && exit 1 || exit 0
EOF

chmod +x test.sh

# 启动自动 bisect
git bisect start HEAD good-commit-sha
git bisect run ./test.sh
```

### 3.2 自动 Bisect 的输出

```
running ./test.sh
Bisecting: 5 revisions left to test after this (roughly 3 steps)
[abc1234] feat: add user module
running ./test.sh
Bisecting: 2 revisions left to test after this (roughly 1 step)
[def5678] fix: update validation
running ./test.sh
def5678 is the first bad commit
```

### 3.3 测试脚本要求

测试脚本必须：
- 退出码 **0** 表示"好的"提交
- 退出码 **1**（或任何非零）表示"坏的"提交
- 退出码 **125** 表示"跳过"（无法测试）
- 脚本需要是可执行的

---

## 四、实际使用技巧

### 4.1 在好的和坏的之间有合并提交

Bisect 能正确处理合并提交。它会沿着第一个父提交链进行二分，但最终结果不受影响。

### 4.2 跳过无法测试的提交

```bash
# 手动跳过
git bisect skip

# 跳过多个提交
git bisect skip abc1234 def5678

# 提供范围
git bisect skip abc1234..def5678
```

### 4.3 查看 Bisect 状态

```bash
# 查看当前 bisect 的状态
git bisect log

# 查看剩余的候选提交
git bisect visualize
# 或
git bisect view
```

### 4.4 重置 Bisect

```bash
# 如果想放弃 bisect
git bisect reset

# 重置到特定分支
git bisect reset main
```

---

## 五、常见场景

### 场景 1：回归测试

项目一直正常工作，更新后发现某个功能坏了：

```bash
# 上一个版本是好的，当前版本是坏的
git bisect start
git bisect bad HEAD           # 当前版本是坏的
git bisect good v1.0.0        # v1.0.0 是好的
# 然后 bisect 会帮你找到引入问题的提交
```

### 场景 2：性能回归

某个操作变慢了：

```bash
cat > perf-test.sh << 'EOF'
#!/bin/bash
# 如果操作超过 1 秒，认为是"坏的"
start=$(date +%s%N)
# 运行你的操作
./your-slow-operation
end=$(date +%s%N)
elapsed=$(( (end - start) / 1000000 ))  # 毫秒
[ $elapsed -gt 1000 ] && exit 1 || exit 0
EOF

git bisect start HEAD known-good-sha
git bisect run ./perf-test.sh
```

### 场景 3：配合单元测试

```bash
# 使用已有的测试套件
git bisect start HEAD HEAD~50
git bisect run npm test -- --testPathPattern="failing-test"
```

---

## 六、注意事项

1. **必须标记正确**：如果误标了一个提交，最终结果会不准确
2. **必须 reset**：bisect 结束后一定要执行 `git bisect reset`
3. **工作目录要干净**：启动 bisect 前最好提交或 stash 所有更改
4. **编译项目**：如果项目需要编译，测试脚本应包含编译步骤
5. **跳过坏提交**：如果某个提交无法编译，使用 `git bisect skip` 跳过

---

## 七、本场景练习

本场景将通过以下练习帮助你掌握 Bisect：

1. 手动 Bisect：标记好/坏提交，逐步定位 Bug
2. 自动 Bisect：使用测试脚本自动定位 Bug
3. 重置 Bisect 状态

练习中，我们在 20 个提交中的第 12 个引入了一个微妙的 Bug，
你需要使用 bisect 找到它。

---

## 八、参考资料

- [Pro Git Book - Git Bisect](https://git-scm.com/book/zh/v2/Git-%E5%B7%A5%E5%85%B7-%E4%BA%8C%E5%88%86%E6%9F%A5%E6%89%BE)
- [Git Bisect 官方文档](https://git-scm.com/docs/git-bisect)
- [GitHub Docs - Troubleshoot with bisect](https://docs.github.com/en/repositories/viewing-activity-and-changes-for-your-repository/troubleshooting-commits-with-git-bisect)
