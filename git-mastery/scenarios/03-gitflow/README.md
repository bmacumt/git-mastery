# 场景 03: Git Flow 工作流 — 团队协作的最佳实践

> "没有流程的协作，只是制造混乱。"
>
> Git Flow 和 GitHub Flow 是两种最流行的 Git 工作流模型，适用于不同的项目规模和发布节奏。

---

## 学习目标

完成本场景后，你将能够：

- 理解 Git Flow 和 GitHub Flow 的区别
- 掌握 Git Flow 的完整生命周期（feature → develop → release → main → hotfix）
- 使用模拟团队环境体验多人协作
- 根据项目特点选择合适的工作流

---

## 一、Git Flow 详解

Git Flow 由 Vincent Driessen 于 2010 年提出，是最经典的 Git 分支模型。

### 分支类型

| 分支 | 命名 | 生命周期 | 用途 |
|------|------|---------|------|
| `main` | main/master | 永久 | 生产环境代码 |
| `develop` | develop | 永久 | 开发集成分支 |
| `feature/*` | feature/xxx | 临时 | 新功能开发 |
| `release/*` | release/x.x.x | 临时 | 发布准备 |
| `hotfix/*` | hotfix/xxx | 临时 | 紧急修复 |

### Git Flow 完整流程图

```
                                  Git Flow 完整流程
 ─────────────────────────────────────────────────────────────────────────────

 main        ●────────────────────────────────────●──────────●──────────●
             │                                    ↑          ↑          ↑
             │                                  merge      merge     merge
             │                                    │          │          │
 hotfix      │                                    │          │    ●────┘
             │                                    │          │    │ (紧急修复)
             │                                    │          │    ↑ from main
             │                                    │          │
 release     │                              ●────┘          │
             │                              │ 发布准备       │
             │                              ↑ merge to main │
             │                              │               │
 develop     ●────●────●────●────●────●────●               │
                  │    │    │    │    │
                  ↑    ↑    ↑    ↑    ↑
 feature          │    │    │    │    │
                  ●────┘    ●────┘    ●────┘
               feature/A  feature/B  feature/C

 ─────────────────────────────────────────────────────────────────────────────
 时间轴 ────────────────────────────────────────────────────────────────────>
```

### 完整 Git Flow 周期

#### 第 1 步: 从 develop 创建 feature 分支

```bash
git checkout develop
git pull origin develop
git checkout -b feature/user-login

# 开发...开发...提交...
git add .
git commit -m "feat: 实现用户登录功能"

# 推送到远程
git push -u origin feature/user-login
```

#### 第 2 步: 完成 feature，合并回 develop

```bash
git checkout develop
git pull origin develop
git merge --no-ff feature/user-login
# 或使用 Pull Request（推荐）
git push origin develop

# 删除已合并的 feature 分支
git branch -d feature/user-login
```

> **为什么用 `--no-ff`？**
> 即使可以快进合并，也强制创建一个合并提交。这保留了 feature 分支的存在痕迹，方便回溯。

#### 第 3 步: 从 develop 创建 release 分支

```bash
git checkout develop
git checkout -b release/1.0.0

# 只做 bug 修复和版本号更新，不加新功能
# 修改 package.json 版本号等...
git commit -m "chore: 更新版本号至 1.0.0"
```

#### 第 4 步: release 合并到 main 和 develop

```bash
# 合并到 main（发布）
git checkout main
git merge --no-ff release/1.0.0
git tag -a v1.0.0 -m "版本 1.0.0"

# 同时合并回 develop（保持 develop 包含修复）
git checkout develop
git merge --no-ff release/1.0.0

# 删除 release 分支
git branch -d release/1.0.0
```

#### 第 5 步: hotfix（紧急修复）

```bash
# 从 main 创建 hotfix
git checkout main
git checkout -b hotfix/security-patch

# 修复...
git commit -m "hotfix: 修复安全漏洞"

# 合并到 main
git checkout main
git merge --no-ff hotfix/security-patch
git tag -a v1.0.1 -m "版本 1.0.1"

# 同时合并到 develop
git checkout develop
git merge --no-ff hotfix/security-patch

# 删除 hotfix 分支
git branch -d hotfix/security-patch
```

---

## 二、GitHub Flow 详解

GitHub Flow 是更简单的工作流，适合持续部署的项目。

### GitHub Flow 流程图

```
 main     ●────●────────────●────●────●──────●────●
               ↑             ↑    ↑           ↑
            初始提交      merge  merge     merge
                             ↑    ↑           ↑
 feature                  ●──┘  ●──┘   ●─────┘
 (PR)                  PR #1   PR #2   PR #3

 ──────────────────────────────────────────────────────────>
                    时间轴
```

### GitHub Flow 规则

1. `main` 分支始终可部署
2. 创建分支描述新功能或修复（`feature/xxx` 或 `bugfix/xxx`）
3. 频繁提交并推送到同名远程分支
4. 打开 Pull Request 进行代码审查
5. 审查通过后合并到 `main`
6. 合并后立即部署

### GitHub Flow 操作流程

```bash
# 1. 从 main 创建分支
git checkout main
git pull origin main
git checkout -b feature/add-search

# 2. 开发并提交
git add .
git commit -m "feat: 添加搜索功能"
git push -u origin feature/add-search

# 3. 在 GitHub/GitLab 上创建 Pull Request

# 4. 代码审查通过后合并（在 Web 界面操作）

# 5. 部署 main 分支
git checkout main
git pull origin main
# 部署...
```

---

## 三、Git Flow vs GitHub Flow 对比

| 特性 | Git Flow | GitHub Flow |
|------|----------|-------------|
| 复杂度 | 较高 | 简单 |
| 分支数量 | 5 种类型 | 2 种（main + feature） |
| 适用项目 | 有明确版本发布的软件 | 持续部署的 Web 应用 |
| 发布节奏 | 定期发布（周/月） | 持续部署（每天多次） |
| release 分支 | 有 | 无 |
| hotfix 分支 | 从 main 创建 | 直接在 feature 分支修复 |
| develop 分支 | 有（开发集成分支） | 无（main 就是开发分支） |
| 团队规模 | 中大型团队 | 小型到中型团队 |

### 选择建议

```
你的项目是？
│
├── 有明确的版本号和发布周期？
│   └── 是 → Git Flow
│
├── 持续部署的 Web/SaaS 产品？
│   └── 是 → GitHub Flow
│
├── 开源项目？
│   └── 是 → GitHub Flow + Fork 模型
│
└── 移动 App？
    └── Git Flow（需要严格的版本控制）
```

---

## 四、团队协作中的 Pull Request

### Pull Request 流程

```
开发者 (Alice)                  审查者 (Bob)                  维护者 (Carol)
    │                               │                              │
    ├─ 创建 feature 分支 ─────────> │                              │
    ├─ 提交代码                     │                              │
    ├─ 推送到远程                   │                              │
    ├─ 创建 Pull Request ─────────> │                              │
    │                               ├─ 审查代码                    │
    │                               ├─ 提出修改意见 ────────────>  │
    ├─ <──── 修改并更新 PR ─────────┤                              │
    │                               ├─ 批准 (Approve)              │
    │                               ├─ 通知维护者 ───────────────> │
    │                               │                              ├─ 合并 PR
    │                               │                              ├─ 删除 feature 分支
    │                               │                              ├─ 部署
```

---

## 动手练习

运行以下脚本开始练习：

```bash
# 1. 初始化场景
bash setup.sh

# 2. 运行引导练习
bash exercises.sh

# 3. 练习结束后清理
bash cleanup.sh
```

---

## 练习检查清单

- [ ] 理解 Git Flow 的五种分支类型
- [ ] 能完成完整的 Git Flow 周期（feature → develop → release → main）
- [ ] 理解 hotfix 的处理流程
- [ ] 理解 GitHub Flow 的简洁模型
- [ ] 能根据项目特点选择合适的工作流
- [ ] 体验多人协作的 Pull Request 流程

---

## 常见问题

### Q: 一定要用 `--no-ff` 吗？
不强制，但强烈建议。`--no-ff`（no fast-forward）会创建一个合并提交，即使可以快进。这保留了功能分支的历史痕迹，方便以后查看每个功能的边界。

### Q: small 团队用 Git Flow 会不会太复杂？
如果团队少于 5 人且持续部署，建议用 GitHub Flow。Git Flow 的优势在于有明确的发布流程和版本管理，适合需要版本追踪的项目。

### Q: develop 和 main 的区别？
- `main` 始终反映**生产环境**的代码状态
- `develop` 是**开发集成分支**，包含正在开发的功能
- release 分支从 develop 创建，最终合并到 main

---

## 延伸阅读

- [A successful Git branching model (Vincent Driessen)](https://nvie.com/posts/a-successful-git-branching-model/)
- [GitHub Flow (Scott Chacon)](https://scottchacon.com/2011/08/31/github-flow.html)
- [Git Flow 和 Trunk-Based 对比](https://www.atlassian.com/git/tutorials/comparing-workflows)
