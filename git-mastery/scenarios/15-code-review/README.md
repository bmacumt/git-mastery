# 场景 15：代码审查模拟

## 学习目标

- 理解 Pull Request / Merge Request 的完整生命周期
- 模拟代码审查流程：创建 → 审查 → 反馈 → 修改 → 批准 → 合并
- 学习审查中常用的 Git 操作
- 掌握多人协作中的沟通最佳实践

---

## 一、什么是代码审查（Code Review）

代码审查是软件开发中最重要的质量保障环节之一。在合并代码之前，由其他开发者检查代码变更，确保：

- **代码质量**：符合编码规范、逻辑正确
- **安全隐患**：不引入安全漏洞
- **设计合理性**：架构设计合理、不过度工程
- **知识共享**：团队成员了解代码库的变化

### GitHub/GitLab 上的 PR/MR 流程

```
开发者                  审查者                  维护者
  |                       |                       |
  |-- 1. 创建分支 -------->|                       |
  |-- 2. 编写代码 -------->|                       |
  |-- 3. 推送并创建 PR --->|                       |
  |                       |-- 4. 审查代码 -------->|
  |                       |-- 5. 写审查评论        |
  |<-- 6. 收到反馈 -------|                       |
  |-- 7. 修改代码 -------->|                       |
  |-- 8. 推送更新 -------->|                       |
  |                       |-- 9. 批准（Approve）-->|
  |                       |                       |-- 10. 合并到主分支
  |                       |                       |-- 11. 删除特性分支
```

### Pull Request 的关键概念

| 概念 | 说明 |
|------|------|
| **Source Branch** | 包含新代码的分支（如 `feature/login`） |
| **Target Branch** | 要合并到的目标分支（如 `main`） |
| **Diff** | 源分支与目标分支之间的代码差异 |
| **Review Comments** | 审查者在代码行级别留下的评论 |
| **Approve / Request Changes** | 审查者给出批准或要求修改 |
| **CI Checks** | 自动化测试和检查（如 lint、test） |
| **Merge** | 将 PR 合并到目标分支 |
| **Conflict** | 源分支和目标分支的冲突 |

---

## 二、代码审查的 Git 操作

### 2.1 查看差异

```bash
# 查看 PR 的完整差异（三点点号语法）
git diff main...feature/login

# 统计变更的文件
git diff main...feature/login --stat

# 只看某个文件的变更
git diff main...feature/login -- src/auth.js

# 查看新增的提交
git log main..feature/login --oneline
```

**`...`（三点点号）的含义**：`git diff A...B` 显示从 A 和 B 的共同祖先到 B 的差异。这是审查 PR 时最常用的 diff 方式，因为它只显示**你新增的改动**，不包含其他人后来在 main 上做的改动。

### 2.2 检出并测试

```bash
# 获取远程分支
git fetch origin feature/login

# 检出到本地测试
git checkout feature/login

# 运行测试
npm test

# 检查代码风格
npm run lint
```

### 2.3 审查评论

在实际的 GitHub/GitLab 环境中，审查者会在 PR 界面上直接留言。在本场景中，我们通过创建 `REVIEW.md` 文件来模拟这个过程。

---

## 三、代码审查最佳实践

### 3.1 审查者应该检查什么

| 类别 | 检查内容 |
|------|---------|
| **正确性** | 逻辑是否正确？边界情况是否处理？ |
| **安全性** | 是否有注入漏洞？敏感数据是否暴露？ |
| **性能** | 是否有 N+1 查询？是否有不必要的循环？ |
| **可读性** | 命名是否清晰？是否有必要的注释？ |
| **测试** | 是否有对应的测试？测试覆盖率如何？ |
| **设计** | 是否遵循项目的架构模式？ |

### 3.2 审查评论的类型

```markdown
<!-- 必须修改（阻塞合并）-->
[MUST] 这里有 SQL 注入风险，请使用参数化查询。

<!-- 建议修改（非阻塞）-->
[SUGGEST] 这个变量名可以更具描述性，比如用 userId 替代 id。

<!-- 问题/讨论 -->
[QUESTION] 这里为什么选择递归而不是迭代？是否考虑过栈溢出？

<!-- 赞赏（正面反馈）-->
[NICE] 这个错误处理写得很棒！
```

### 3.3 审查礼仪

- 对事不对人，评论代码而非评论人
- 使用建议性语气（"可以考虑..."而非"你应该..."）
- 解释为什么需要修改，而不仅仅说"改一下"
- 对好的代码也给出正面反馈

---

## 四、动手练习

本场景模拟完整的 PR 生命周期：

1. **Alice**（开发者）创建 `feature/login` 分支，添加登录功能
2. **Bob**（审查者）检出分支，审查代码，写审查评论
3. **Alice** 根据反馈修改代码
4. **Carol**（维护者）最终批准并合并到 main

运行练习脚本：

```bash
bash exercises.sh
```

---

## 五、真实环境中的工具

| 平台 | 术语 | 创建命令 | 审查界面 |
|------|------|---------|---------|
| GitHub | Pull Request (PR) | `gh pr create` | github.com/pulls |
| GitLab | Merge Request (MR) | GitLab Web UI | gitlab.com/merge_requests |
| Bitbucket | Pull Request | Bitbucket Web UI | bitbucket.org/pull-requests |
| Gitea | Pull Request | Gitea Web UI | gitea 实例/pulls |

---

## 参考资源

- [GitHub 文档 - About pull requests](https://docs.github.com/en/pull-requests)
- [Google Engineering Practices - Code Review](https://google.github.io/eng-practices/review/)
- [Effective Code Reviews](https://github.com/lyft/human-interpretation-of-code)
