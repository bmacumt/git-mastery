# 场景 16：规范化提交（Conventional Commits）

## 学习目标

- 掌握 Conventional Commits 规范
- 理解规范化提交对自动化工具的价值
- 学习使用规范化提交自动生成 Changelog
- 了解 commitlint 和 commitizen 工具

---

## 一、什么是 Conventional Commits

Conventional Commits 是一种提交信息的规范化约定，它为提交信息定义了一套标准格式。这使得自动化工具能够解析提交历史，自动生成变更日志和确定版本号。

### 基本格式

```
<类型>[可选范围]: <描述>

[可选正文]

[可选脚注]
```

### 提交类型（type）

| 类型 | 说明 | 语义版本影响 |
|------|------|-------------|
| `feat` | 新功能 | MINOR（次版本） |
| `fix` | 修复 Bug | PATCH（修订版本） |
| `docs` | 文档变更 | 无 |
| `style` | 代码格式（不影响功能） | 无 |
| `refactor` | 重构（不是新功能也不是修复） | 无 |
| `test` | 添加或修改测试 | 无 |
| `chore` | 构建过程或辅助工具变更 | 无 |
| `revert` | 回退之前的提交 | 取决于回退的内容 |
| `perf` | 性能优化 | PATCH |

### 示例

**简单提交**：

```
feat: 添加用户登录功能
```

**带范围（scope）**：

```
feat(auth): 添加 JWT token 验证
fix(api): 修复分页查询的偏移量错误
docs(readme): 更新安装说明
```

**带正文**：

```
feat(auth): 添加用户注册功能

- 实现邮箱验证
- 添加密码强度检查
- 生成确认邮件

Closes #123
```

**破坏性变更（Breaking Change）**：

方式一 — 在类型后加 `!`：

```
feat!: 重新设计 API 接口
```

方式二 — 在脚注中声明：

```
feat: 重新设计 API 接口

BREAKING CHANGE: /api/v1/users 已改为 /api/v2/users
```

**破坏性变更会触发 MAJOR（主版本）号更新。**

---

## 二、为什么规范化提交很重要

### 2.1 自动生成 Changelog

```
feat: 添加搜索功能
fix: 修复分页错误
feat!: 重新设计 API
docs: 更新 README
fix(auth): 修复 token 过期问题
```

通过解析这些提交信息，可以自动生成：

```markdown
# Changelog

## Features
- 添加搜索功能
- 重新设计 API (BREAKING)

## Bug Fixes
- 修复分页错误
- 修复 token 过期问题

## Documentation
- 更新 README
```

### 2.2 自动确定版本号

基于 Semantic Versioning（语义化版本）：

```
当前版本: 1.2.3

feat: 新功能     → 1.3.0  (MINOR +1)
fix: 修复        → 1.2.4  (PATCH +1)
feat!: 破坏性变更 → 2.0.0  (MAJOR +1)
```

### 2.3 团队协作的好处

| 好处 | 说明 |
|------|------|
| **可读性** | 提交历史一目了然 |
| **可搜索** | 可以按类型筛选提交 |
| **自动化** | CI/CD 可以根据类型触发不同流程 |
| **追溯性** | 容易找到引入某个功能的提交 |

---

## 三、工具链

### 3.1 commitlint

commitlint 检查提交信息是否符合 Conventional Commits 规范。

**安装**：

```bash
npm install --save-dev @commitlint/cli @commitlint/config-conventional
```

**配置文件** (`commitlint.config.js`)：

```javascript
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [2, 'always', [
      'feat', 'fix', 'docs', 'style', 'refactor',
      'test', 'chore', 'revert'
    ]],
    'subject-empty': [2, 'never'],
    'header-max-length': [2, 'always', 72]
  }
};
```

### 3.2 commitizen

commitizen 是一个交互式的提交工具，引导你填写符合规范的提交信息。

```bash
npm install --save-dev commitizen cz-conventional-changelog
```

使用 `git cz` 代替 `git commit`：

```
$ git cz
? Select the type of change: feat
? What is the scope: auth
? Write a short description: 添加用户登录功能
? Provide a longer description: (optional)
? Are there any breaking changes? No
? Does this change affect any issues? No
```

### 3.3 标准化 Changelog 工具

```bash
# conventional-changelog
npm install -g conventional-changelog-cli
conventional-changelog -p angular -i CHANGELOG.md -s

# standard-version（自动版本号 + changelog）
npm install --save-dev standard-version
npm run release
```

---

## 四、与 Git Hooks 结合

将 commitlint 与 Git Hooks 结合，在提交时自动验证：

```bash
# 使用 Husky
npx husky add .husky/commit-msg 'npx --no -- commitlint --edit "$1"'
```

这样每次提交时，如果提交信息不符合规范，提交会被拒绝。

---

## 五、动手练习

现在运行练习脚本来实践：

```bash
bash exercises.sh
```

练习内容：
1. 按照规范编写各种类型的提交
2. 查看规范化提交的 git log
3. 根据提交信息生成简单 Changelog
4. 尝试编写不规范的消息对比效果

---

## 六、最佳实践

1. **使用祈使语气** — "添加功能"而非"添加了功能"或"添加了功能"
2. **描述不超过 50 字符** — 正文中可以补充细节
3. **正文每行不超过 72 字符** — 方便在终端中阅读
4. **一个提交只做一件事** — 保持原子性
5. **团队统一规范** — 使用 commitlint + Husky 强制执行
6. **利用 scope 分类** — `feat(auth):`、`fix(api):` 等

---

## 参考资源

- [Conventional Commits 官方规范](https://www.conventionalcommits.org/)
- [commitlint 文档](https://commitlint.js.org/)
- [commitizen GitHub](https://github.com/commitizen/cz-cli)
- [Semantic Versioning](https://semver.org/)
- [conventional-changelog](https://github.com/conventional-changelog/conventional-changelog)
