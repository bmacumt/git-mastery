# 场景 14：别名与配置

## 学习目标

- 理解 Git 配置的三个层级
- 创建和使用 Git 别名（alias）
- 掌握推荐的 20+ 个实用别名
- 配置 diff 算法和合并策略
- 设置提交模板和凭证助手

---

## 一、Git 配置层级

Git 配置分为三个层级，优先级从高到低：

| 层级 | 文件位置 | 作用范围 | 配置标志 |
|------|---------|---------|---------|
| 本地（local） | `.git/config` | 仅当前仓库 | `--local`（默认） |
| 全局（global） | `~/.gitconfig` | 当前用户的所有仓库 | `--global` |
| 系统（system） | `/etc/gitconfig` | 系统所有用户 | `--system` |

```bash
# 查看所有配置（包含来源）
git config --list --show-origin

# 查看特定配置
git config user.name

# 设置不同层级的配置
git config --local user.name "项目名"
git config --global user.name "你的名字"
git config --system core.autocrlf input
```

**优先级规则**：本地 > 全局 > 系统。如果同一配置在不同层级存在，高优先级的值生效。

---

## 二、Git 别名

### 2.1 什么是别名

别名（alias）是 Git 命令的快捷方式。可以将常用命令简化为更短、更易记的形式：

```bash
# 基本语法
git config alias.别名 "完整命令"

# 示例
git config alias.st "status -sb"
# 之后就可以用：
git st
```

### 2.2 创建别名的两种方式

**方式一：命令行直接设置**

```bash
# 简单别名
git config --global alias.st "status -sb"
git config --global alias.co "checkout"
git config --global alias.br "branch"

# 包含选项的别名
git config --global alias.lg "log --oneline --graph --all --decorate"

# 包含外部命令的别名（以 ! 开头）
git config --global alias.last "log -1 HEAD --stat"
```

**方式二：直接编辑配置文件**

```bash
# 编辑全局配置
git config --global -e
```

在 `[alias]` 部分添加：

```ini
[alias]
    st = status -sb
    co = checkout
    br = branch
    ci = commit
    lg = log --oneline --graph --all --decorate
```

### 2.3 高级别名技巧

**调用外部命令**（别名以 `!` 开头）：

```bash
# 显示上次提交的详细信息
git config alias.last '!git log -1 HEAD --stat'

# 查看所有别名及其对应的完整命令
git config alias.aliases "!git config --get-regexp alias | sed 's/alias\./  /'"

# 撤销上次提交（保留更改）
git config alias.undo '!git reset --soft HEAD~1'
```

**传递参数**（使用 shell 函数）：

```bash
# 创建新分支并切换
git config alias.nb '!f() { git checkout -b "$1"; }; f'

# 按内容搜索提交
git config alias.find '!f() { git log -S "$1"; }; f'
```

---

## 三、推荐的 Git 别名

本项目提供了 `recommended-config.sh` 脚本，包含 20+ 个精心挑选的别名。你可以直接运行它来一键配置：

```bash
bash recommended-config.sh
```

### 核心别名列表

| 别名 | 完整命令 | 说明 |
|------|---------|------|
| `st` | `status -sb` | 简洁的状态显示 |
| `co` | `checkout` | 切换分支 |
| `br` | `branch` | 列出分支 |
| `ci` | `commit` | 提交 |
| `df` | `diff` | 查看差异 |
| `ds` | `diff --staged` | 查看暂存区差异 |
| `unstage` | `reset HEAD --` | 取消暂存 |
| `last` | `log -1 HEAD` | 查看最后一次提交 |
| `lg` | `log --oneline --graph --all --decorate` | 美观的日志图 |
| `amend` | `commit --amend --no-edit` | 修正上次提交 |
| `lol` | 自定义彩色日志 | 彩色日志（带作者信息） |

### 配置项

| 配置 | 值 | 说明 |
|------|---|------|
| `core.autocrlf` | `input` | Windows 行尾处理 |
| `core.editor` | `code --wait` | 默认编辑器（VS Code） |
| `diff.algorithm` | `histogram` | 更精确的 diff 算法 |
| `merge.conflictstyle` | `diff3` | 冲突显示三方差异 |
| `push.default` | `current` | 推送当前分支 |
| `rerere.enabled` | `true` | 记住冲突解决方案 |

---

## 四、Diff 算法

Git 提供多种 diff 算法：

| 算法 | 说明 | 适用场景 |
|------|------|---------|
| `default`（myers） | 标准算法 | 一般使用 |
| `patience` | 基于行签名匹配 | 代码移动较多时 |
| `histogram` | patience 的改进版 | 推荐日常使用 |
| `minimal` | 最小化差异输出 | 需要最紧凑的 diff |

```bash
# 设置 diff 算法
git config --global diff.algorithm histogram

# 临时使用不同算法
git diff --diff-algorithm=patience
```

**histogram 算法的优势**：当代码被移动或重新排列时，它产生的 diff 更符合人类的阅读习惯，减少无意义的"删除+新增"行对。

---

## 五、提交模板

提交模板可以帮助你养成规范的提交习惯：

```bash
# 创建模板文件
cat > ~/.gitmessage << 'EOF'
# <类型>: <简短描述>（不超过 50 字符）
#
# 详细描述（每行不超过 72 字符）
#
# 类型: feat | fix | docs | style | refactor | test | chore
EOF

# 配置 Git 使用模板
git config --global commit.template ~/.gitmessage
```

之后每次运行 `git commit`（不带 `-m`）时，编辑器会自动打开并显示模板。

---

## 六、凭证助手

```bash
# 缓存凭证（内存中，默认 15 分钟）
git config --global credential.helper cache

# 缓存凭证（自定义时间，如 8 小时）
git config --global credential.helper 'cache --timeout=28800'

# Windows：使用 Windows 凭证管理器
git config --global credential.helper manager

# macOS：使用 Keychain
git config --global credential.helper osxkeychain
```

---

## 七、动手练习

现在运行练习脚本来实践：

```bash
bash exercises.sh
```

练习内容：
1. 逐一设置常用别名
2. 创建 `git lol` 别名显示美观的彩色日志
3. 配置 `diff.algorithm = histogram`
4. 设置提交模板
5. 测试每个别名

---

## 八、推荐的一键配置

直接运行推荐配置脚本，快速设置所有别名和配置：

```bash
bash recommended-config.sh
```

---

## 最佳实践

1. **先设置全局别名** — 日常高频操作优先配置
2. **团队统一别名** — 项目级别的别名应写入文档共享
3. **使用 `--global` 谨慎** — 个人偏好的配置用全局，项目相关的用本地
4. **定期审查配置** — `git config --list --show-origin` 检查来源
5. **避免过度别名** — 只为真正高频的命令创建别名，保持可记忆性
