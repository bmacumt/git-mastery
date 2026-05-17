# 场景 08: Git Hooks

## 学习目标

掌握 Git Hooks 的完整知识体系：

- 理解所有钩子类型及其触发时机
- 学会编写和使用钩子脚本
- 了解安全注意事项
- 了解 Husky 等现代工具的集成方式

---

## 1. 什么是 Git Hooks？

Git Hooks 是在特定 Git 事件发生时**自动执行**的脚本。它们类似于数据库的触发器，让你可以在关键时刻注入自定义逻辑。

### 钩子存放位置

```
项目仓库/
└── .git/
    └── hooks/
        ├── applypatch-msg.sample
        ├── commit-msg.sample
        ├── pre-commit.sample
        ├── pre-push.sample
        └── ...
```

每个 `.sample` 文件是示例模板，**去掉 `.sample` 后缀即可激活**。

---

## 2. 钩子分类

### 提交相关钩子

| 钩子 | 触发时机 | 用途 | 可否阻止操作 |
|------|---------|------|-------------|
| `pre-commit` | `git commit` 执行前 | 代码质量检查 | 是（exit 1） |
| `prepare-commit-msg` | 编辑器打开前 | 自动生成提交信息模板 | 是 |
| `commit-msg` | 提交信息编辑后 | 验证提交信息格式 | 是 |
| `post-commit` | 提交完成后 | 通知、日志记录 | 否 |

### 远程操作钩子

| 钩子 | 触发时机 | 用途 | 可否阻止操作 |
|------|---------|------|-------------|
| `pre-push` | `git push` 执行前 | 运行测试、阻止推送 | 是（exit 1） |
| `pre-rebase` | `git rebase` 执行前 | 检查是否安全变基 | 是 |

### 其他钩子

| 钩子 | 触发时机 | 用途 |
|------|---------|------|
| `applypatch-msg` | `git am` 应用补丁时 | 验证补丁消息 |
| `pre-applypatch` | `git am` 应用补丁前 | 检查补丁内容 |
| `post-applypatch` | `git am` 应用补丁后 | 通知 |
| `pre-receive` | 服务端: 收到 push 时 | 服务端验证 |
| `update` | 服务端: 更新引用时 | 服务端验证 |
| `post-receive` | 服务端: push 完成后 | 部署、通知 |

---

## 3. 钩子执行流程

### 提交流程

```
git commit
    │
    ▼
┌─────────────┐   exit 1   ┌──────────┐
│ pre-commit  │ ──────────► │ 提交中止  │
└──────┬──────┘             └──────────┘
       │ exit 0
       ▼
┌──────────────────┐  exit 1  ┌──────────┐
│prepare-commit-msg│ ────────►│ 提交中止  │
└──────┬───────────┘          └──────────┘
       │ exit 0
       ▼
┌───────────┐  打开编辑器  ┌──────────┐
│ 生成消息   │ ───────────►│ 编辑消息  │
└───────────┘             └────┬─────┘
                               │
                               ▼
                    ┌──────────────┐  exit 1  ┌──────────┐
                    │ commit-msg   │ ────────►│ 提交中止  │
                    └──────┬───────┘          └──────────┘
                           │ exit 0
                           ▼
                    ┌──────────────┐
                    │ 创建提交      │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ post-commit  │
                    └──────────────┘
```

### 推送流程

```
git push
    │
    ▼
┌──────────┐   exit 1   ┌──────────┐
│ pre-push │ ──────────► │ 推送中止  │
└────┬─────┘             └──────────┘
     │ exit 0
     ▼
  执行推送
```

---

## 4. 编写钩子脚本

钩子就是普通的 Shell 脚本，关键要求：

1. **必须有执行权限** (`chmod +x`)
2. **必须以 shebang 开头** (`#!/usr/bin/env bash`)
3. **通过退出码控制行为**: `exit 0` 允许操作，`exit 1` 阻止操作

### 示例: pre-commit 钩子

```bash
#!/usr/bin/env bash
# 检查 JS 文件中是否有 console.log
if git diff --cached --name-only | grep '\.js$' | xargs grep -l 'console\.log'; then
    echo "错误: 发现 console.log 语句!"
    echo "请移除后再提交。"
    exit 1
fi
exit 0
```

### 示例: commit-msg 钩子

```bash
#!/usr/bin/env bash
# 验证提交信息符合 Conventional Commits 规范
MSG_FILE="$1"
MSG=$(cat "$MSG_FILE")

if ! echo "$MSG" | grep -qE "^(feat|fix|docs|style|refactor|test|chore)(\(.+\))?: .{1,100}"; then
    echo "错误: 提交信息不符合 Conventional Commits 规范!"
    echo "格式: type(scope): description"
    echo "示例: feat(auth): 添加登录功能"
    exit 1
fi
exit 0
```

---

## 5. 安全注意事项

### 钩子不会被 Git 传输

```
git clone / git pull / git push
          │
          └── .git/hooks/ 不会被传输!
```

这意味着：
- 克隆仓库后，钩子**不会自动获取**
- 推送代码时，钩子**不会推送到远程**
- 不同的开发者可能有不同的钩子配置

### 解决方案

#### 方案一: 将钩子放在仓库中管理

```
项目/
├── .git/hooks/          ← Git 管理，不传输
├── hooks/               ← 项目管理，会传输
│   ├── pre-commit
│   ├── commit-msg
│   └── pre-push
└── package.json         ← 安装脚本将 hooks/ 复制到 .git/hooks/
```

在 `package.json` 中添加安装步骤：
```json
{
  "scripts": {
    "prepare": "cp hooks/* .git/hooks/ && chmod +x .git/hooks/*"
  }
}
```

#### 方案二: 使用 Husky

[Husky](https://typicode.github.io/husky/) 是最流行的 Git Hooks 管理工具：

```bash
# 安装
npm install husky --save-dev

# 初始化
npx husky init

# 添加钩子
echo 'npm run lint' > .husky/pre-commit
echo 'npm test' > .husky/pre-push
```

Husky 的优势：
- 钩子存放在 `.husky/` 目录，**被 Git 跟踪**
- 安装时自动配置
- 支持多种编程语言编写钩子
- 与 `npm`/`yarn`/`pnpm` 集成良好

#### 方案三: core.hooksPath

Git 2.9+ 支持自定义钩子目录：

```bash
# 将钩子目录指向项目中的 hooks/
git config core.hooksPath hooks/
```

---

## 6. 环境变量和参数

不同钩子可以访问不同的环境变量和参数：

| 钩子 | 参数/环境变量 |
|------|-------------|
| `pre-commit` | 无参数，用 `git diff --cached` 获取暂存内容 |
| `commit-msg` | `$1` = 存放提交信息的临时文件路径 |
| `prepare-commit-msg` | `$1` = 消息文件, `$2` = 消息来源, `$3` = 提交 hash |
| `pre-push` | `stdin`: 本地 ref + 远程 ref（每行一组） |

---

## 实践练习

运行 `setup.sh` 初始化场景后，执行 `exercises.sh` 逐步完成练习。

### 练习概览

| 练习 | 钩子 | 学到的技能 |
|------|------|-----------|
| 练习一 | pre-commit | 安装钩子，检测 console.log |
| 练习二 | commit-msg | 验证提交信息格式 |
| 练习三 | post-commit | 编写自定义钩子 |
| 练习四 | --no-verify | 绕过钩子 |

---

## 常见问题

### Q: 钩子可以用其他语言编写吗？
可以。只要脚本是可执行的（有 shebang 行且具有执行权限），Python、Node.js、Ruby 等都可以。

### Q: 如何临时跳过钩子？
```bash
git commit --no-verify    # 跳过 pre-commit 和 commit-msg
git push --no-verify      # 跳过 pre-push
```

### Q: 钩子中如何获取暂存的文件列表？
```bash
git diff --cached --name-only           # 文件名
git diff --cached --name-only --diff-filter=ACM  # 仅新增/修改的文件
```

### Q: 钩子执行失败后怎么处理？
- 查看 Git 输出的错误信息
- 检查钩子脚本的逻辑
- 使用 `bash -x .git/hooks/pre-commit` 调试
