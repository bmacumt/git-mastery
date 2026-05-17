# Git Mastery — 企业级 Git 工作流实战教学

从基础操作到企业级多人协作，通过 17 个动手场景掌握 Git 的全部核心能力。

## 项目简介

本项目模拟一个名为 **TaskFlow**（任务管理系统）的真实 Web 应用项目，通过精心设计的 17 个独立场景，带你掌握企业开发中必需的 Git 技能。

**适合人群**：已经会 `git add/commit/push`，但想要系统掌握分支策略、冲突解决、代码审查等进阶技能的开发者。

## 环境要求

- Windows 11 + Git Bash（或任意支持 bash 的终端）
- Git 2.30+ （`git --version` 检查）
- 代码编辑器（推荐 VS Code）

## 快速开始

详见 [START-HERE.md](START-HERE.md)

## 学习路线

```
入门 → 01-basics → 02-branching → 03-gitflow → 04-merge-rebase
                ↓
进阶 → 05-cherry-pick-stash → 06-interactive-rebase → 07-tagging → 08-hooks
                ↓
高级 → 09-submodules-subtree → 10-lfs → 11-reflog-recovery → 12-bisect
                ↓
实践 → 13-gitignore-attributes → 14-aliases-config → 15-code-review
     → 16-conventional-commits → 17-worktree
```

## 场景总览

| # | 场景 | 核心技能 | 预计时长 |
|---|------|---------|---------|
| 01 | [基础操作回顾](scenarios/01-basics/) | init, add, commit, status, log, diff, push, pull | 45 min |
| 02 | [分支策略](scenarios/02-branching/) | branch, checkout, switch, 分支命名规范 | 40 min |
| 03 | [Git Flow / GitHub Flow](scenarios/03-gitflow/) | 完整工作流：feature → develop → release → main | 60 min |
| 04 | [合并与变基](scenarios/04-merge-rebase/) | merge, rebase, 冲突检测与解决 | 60 min |
| 05 | [Cherry-pick 与 Stash](scenarios/05-cherry-pick-stash/) | cherry-pick, stash, revert, reset | 50 min |
| 06 | [交互式变基](scenarios/06-interactive-rebase/) | squash, reword, edit, reorder, drop | 45 min |
| 07 | [标签与版本管理](scenarios/07-tagging/) | tag, 语义化版本, 发布流程 | 30 min |
| 08 | [Git Hooks](scenarios/08-hooks/) | pre-commit, commit-msg, Husky, lint-staged | 50 min |
| 09 | [子模块与子树](scenarios/09-submodules-subtree/) | submodule, subtree, 依赖管理 | 45 min |
| 10 | [Git LFS](scenarios/10-lfs/) | 大文件存储, 指针文件, LFS 迁移 | 30 min |
| 11 | [Reflog 与灾难恢复](scenarios/11-reflog-recovery/) | reflog, fsck, 恢复丢失提交和分支 | 45 min |
| 12 | [Bisect 定位 Bug](scenarios/12-bisect/) | bisect, 二分查找, 自动化测试 | 30 min |
| 13 | [.gitignore 与 .gitattributes](scenarios/13-gitignore-attributes/) | 忽略规则, 属性配置, 行尾处理 | 30 min |
| 14 | [别名与配置](scenarios/14-aliases-config/) | git config, alias, 推荐配置 | 25 min |
| 15 | [代码审查模拟](scenarios/15-code-review/) | PR/MR 流程, 多人协作, Code Review | 60 min |
| 16 | [规范化提交](scenarios/16-conventional-commits/) | Conventional Commits, commitlint, changelog | 35 min |
| 17 | [Git Worktree](scenarios/17-worktree/) | 多工作树, 并行开发, 紧急修复 | 30 min |

## 文档

- [学习路线图](docs/00-学习路线图.md) — 建议的学习顺序和时间规划
- [环境搭建指南](docs/01-环境搭建指南.md) — Git 安装和配置
- [Git 核心概念](docs/02-Git核心概念.md) — 内部模型：对象、引用、暂存区
- [企业级工作流总览](docs/03-企业级工作流总览.md) — Git Flow / GitHub Flow / Trunk-Based
- [命令速查表](docs/04-命令速查表.md) — 按分类的命令参考
- [常见问题与陷阱](docs/05-常见问题与陷阱.md) — 20 个常见错误及恢复方法
- [最佳实践清单](docs/06-最佳实践清单.md) — 企业级最佳实践
- [团队协作规范模板](docs/07-团队协作规范模板.md) — 可直接使用的模板

## 如何使用每个场景

```bash
# 1. 进入场景目录
cd scenarios/01-basics/

# 2. 阅读教程文档
cat README.md

# 3. 初始化环境
bash setup.sh

# 4. 跟随 README 中的步骤操作

# 5. 完成后清理
bash cleanup.sh
```

## 项目结构

```
git-mastery/
├── README.md              # 本文件
├── START-HERE.md          # 快速开始
├── project/               # 模拟项目 TaskFlow
├── shared/                # 共享工具库
├── scenarios/             # 17 个教学场景
└── docs/                  # 技术文档
```
