# 场景 13：.gitignore 与 .gitattributes

## 学习目标

- 掌握 `.gitignore` 的各种匹配模式
- 理解全局忽略文件（`~/.gitignore_global`）
- 学会忽略已被跟踪的文件
- 掌握 `.gitattributes` 配置行尾、差异和合并策略
- 使用 `git check-ignore` 验证忽略规则

---

## 一、为什么需要 .gitignore

在实际项目中，有很多文件不应该进入版本控制：

| 类别 | 示例 | 原因 |
|------|------|------|
| 敏感信息 | `.env`、`*.key`、`credentials.json` | 安全风险 |
| 构建产物 | `dist/`、`build/`、`*.o` | 可重新生成，浪费空间 |
| 依赖目录 | `node_modules/`、`vendor/` | 体积大，可通过包管理器恢复 |
| 系统文件 | `.DS_Store`、`Thumbs.db` | 与项目无关 |
| IDE 配置 | `.vscode/`、`.idea/` | 个人偏好，因人而异 |
| 日志文件 | `*.log`、`logs/` | 运行时产物 |

---

## 二、.gitignore 匹配模式

### 2.1 基本规则

```gitignore
# 这是注释
*.log              # 忽略所有 .log 文件
build/             # 忽略 build 目录及其所有内容
TODO               # 忽略名为 TODO 的文件或目录
```

### 2.2 Glob 模式（通配符）

```gitignore
*          # 匹配任意字符（不包括 /）
?          # 匹配单个字符
[abc]      # 匹配 a、b 或 c 中的任意一个
**         # 匹配任意层级的目录
```

示例：

```gitignore
*.log              # 匹配所有 .log 文件
debug*.log         # 匹配 debug0.log、debug_test.log 等
**/logs            # 匹配任意目录下的 logs
**/logs/**         # 匹配 logs 目录下的所有内容
dist/**/temp       # 匹配 dist/a/temp、dist/a/b/temp 等
```

### 2.3 否定模式（!）

用 `!` 前缀可以取消之前的忽略规则：

```gitignore
*.log              # 忽略所有日志文件
!important.log     # 但 important.log 不忽略
```

**注意**：如果父目录已被忽略，子文件的 `!` 否定无效。必须先否定父目录：

```gitignore
# 错误 — 这不会生效
node_modules/
!node_modules/important.js

# 正确 — 先否定目录，再重新忽略其内容
node_modules/*
!node_modules/important.js
```

### 2.4 目录层级与作用范围

`.gitignore` 的规则**相对于它所在的目录**。子目录中可以有独立的 `.gitignore` 文件：

```
project/
  .gitignore          # 作用于整个项目
  src/
    .gitignore        # 只作用于 src/ 目录
  tests/
    .gitignore        # 只作用于 tests/ 目录
```

---

## 三、全局忽略文件

除了项目级别的 `.gitignore`，你可以设置全局忽略文件：

```bash
# 查看全局忽略文件位置
git config --global core.excludesFile

# 设置全局忽略文件
git config --global core.excludesFile ~/.gitignore_global

# 编辑全局忽略文件
cat > ~/.gitignore_global << 'EOF'
# 操作系统文件
.DS_Store
Thumbs.db
Desktop.ini

# IDE 配置
.vscode/
.idea/
*.swp
*.swo
*~

# 个人笔记
NOTES.md
TODO.md
EOF
```

**全局 vs 项目的区别**：

| 维度 | 全局 | 项目 |
|------|------|------|
| 影响范围 | 当前用户的所有仓库 | 仅当前项目 |
| 提交到版本控制 | 否 | 是 |
| 团队共享 | 否 | 是 |
| 适用内容 | 个人 IDE 配置、系统文件 | 项目特定的构建产物、依赖 |

---

## 四、忽略已被跟踪的文件

**问题**：你意外提交了 `.env` 文件，现在想忽略它，但直接加入 `.gitignore` 无效，因为文件已被跟踪。

**解决方案**：

```bash
# 第一步：从 Git 索引中移除文件（但保留本地文件）
git rm --cached .env

# 第二步：将 .env 加入 .gitignore
echo ".env" >> .gitignore

# 第三步：提交更改
git add .gitignore
git commit -m "chore: 从版本控制中移除 .env 并添加到 .gitignore"
```

**`git rm --cached` 的含义**：

- `--cached` 只从 Git 的索引（暂存区）中移除文件
- **不会删除**工作目录中的实际文件
- 文件从此不再被 Git 跟踪

**批量停止跟踪**：

```bash
# 停止跟踪所有已被忽略的文件
git rm -r --cached .

# 重新添加（会遵守 .gitignore 规则）
git add .

# 提交
git commit -m "chore: 应用 .gitignore 规则，移除已忽略的已跟踪文件"
```

---

## 五、.gitattributes 配置

`.gitattributes` 用于为文件指定属性，最常见的用途是**统一行尾符**。

### 5.1 行尾符问题

不同操作系统使用不同的行尾符：

| 操作系统 | 行尾符 | 符号 |
|---------|--------|------|
| Windows | CRLF | `\r\n` |
| Linux/macOS | LF | `\n` |

这会导致 `git diff` 显示大量虚假差异。

### 5.2 配置行尾符

```gitattributes
# 自动检测文本文件并规范化为 LF
* text=auto

# 特定文件类型使用 LF
*.js text eol=lf
*.css text eol=lf
*.html text eol=lf
*.sh text eol=lf

# Windows 批处理文件使用 CRLF
*.bat text eol=crlf
*.cmd text eol=crlf

# 二进制文件不处理
*.png binary
*.jpg binary
*.zip binary
```

**`text=auto` 的工作原理**：

1. Git 自动检测文件是否为文本文件
2. 文本文件在仓库中统一存储为 LF
3. 检出时根据 `eol` 设置转换行尾符
4. 二进制文件不做任何转换

### 5.3 Diff 驱动程序

为特定文件类型自定义 diff 显示方式：

```gitattributes
# Word 文档使用特殊的 diff 工具
*.docx diff=word

# Excel 文件
*.xlsx diff=excel
```

配置对应的 diff 驱动：

```bash
git config diff.word.textconv "pandoc --to plain"
git config diff.excel.textconv "ssconvert --export-type=csv"
```

### 5.4 合并驱动程序

```gitattributes
# 使用 union 合并策略（合并两个版本的更改）
package-lock.json merge=union

# 自定义合并驱动
*.generated merge=generated
```

配置合并驱动：

```bash
git config merge.generated.driver "merge-generated %O %A %B"
```

---

## 六、git check-ignore 命令

`git check-ignore` 用于测试哪些忽略规则会匹配指定文件：

```bash
# 检查文件是否被忽略
git check-ignore .env
# 输出: .env（表示被忽略）

# 显示匹配的规则
git check-ignore -v .env
# 输出: .gitignore:3:*.env    .env

# 检查多个文件
git check-ignore -v debug.log dist/index.js .DS_Store

# 不匹配时无输出（退出码 1）
git check-ignore README.md
# （无输出，说明未被忽略）
```

---

## 七、动手练习

现在运行练习脚本来实践：

```bash
bash exercises.sh
```

练习内容：
1. 为 Node.js 项目编写完整的 `.gitignore`
2. 跟踪 `.env` 文件后取消跟踪
3. 设置 `.gitattributes` 统一行尾符
4. 验证忽略规则是否生效
5. 使用 `git check-ignore` 检查规则

---

## 八、最佳实践

1. **项目一开始就创建 `.gitignore`** — 避免意外提交敏感信息
2. **使用 GitHub 的模板** — [github/gitignore](https://github.com/github/gitignore) 提供了各种语言/框架的模板
3. **区分全局和项目忽略** — 个人偏好放全局，项目相关放项目
4. **定期清理已跟踪的忽略文件** — 使用 `git rm --cached` 移除
5. **始终配置 `.gitattributes`** — 行尾符问题是跨平台协作的头号烦恼
6. **二进制文件标记为 binary** — 避免无效 diff 和合并尝试

---

## 参考资源

- [Git 官方文档 - gitignore](https://git-scm.com/docs/gitignore)
- [Git 官方文档 - gitattributes](https://git-scm.com/docs/gitattributes)
- [GitHub .gitignore 模板集](https://github.com/github/gitignore)
