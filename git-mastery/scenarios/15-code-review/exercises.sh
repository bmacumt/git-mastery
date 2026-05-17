#!/usr/bin/env bash
# ============================================================
# 场景 15：代码审查模拟 — 练习脚本
# ============================================================
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../shared/lib.sh"

show_title "场景 15：代码审查模拟 — 动手练习"

BASE="/tmp/git-mastery/15-code-review"

# ================================================================
# 步骤 1：Alice 创建 feature/login 分支并编写登录功能
# ================================================================
log_step "步骤 1/5：Alice 创建 feature/login 分支并编写登录功能"

log_info "Alice 创建新分支..."
cd "$BASE/alice"
git checkout -b feature/login --quiet

log_info "Alice 编写登录模块..."
cat > auth.js << 'AUTHJS'
// auth.js — 用户认证模块
const users = [
  { id: 1, username: 'admin', password: 'admin123', role: 'admin' },
  { id: 2, username: 'user1', password: 'password', role: 'user' }
];

function login(username, password) {
  const user = users.find(u => u.username === username && u.password === password);
  if (!user) {
    return { success: false, message: 'Invalid credentials' };
  }
  return { success: true, user: { id: user.id, username: user.username, role: user.role } };
}

function generateToken(user) {
  // 简单的 token 生成（仅用于演示）
  return Buffer.from(JSON.stringify(user)).toString('base64');
}

function authenticate(req, res, next) {
  const token = req.headers.authorization;
  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }
  try {
    const decoded = JSON.parse(Buffer.from(token, 'base64').toString());
    req.user = decoded;
    next();
  } catch (e) {
    return res.status(401).json({ error: 'Invalid token' });
  }
}

module.exports = { login, generateToken, authenticate };
AUTHJS

log_info "Alice 添加登录路由..."
cat > routes.js << 'ROUTES'
// routes.js — 路由配置
const express = require('express');
const router = express.Router();
const { login, generateToken } = require('./auth');

// 登录接口
router.post('/api/login', (req, res) => {
  const { username, password } = req.body;
  const result = login(username, password);
  if (!result.success) {
    return res.status(401).json(result);
  }
  const token = generateToken(result.user);
  res.json({ token, user: result.user });
});

module.exports = router;
ROUTES

log_info "Alice 添加登录测试..."
cat > tests/auth.test.js << 'TESTJS'
// tests/auth.test.js
const { login, generateToken, authenticate } = require('../auth');

// 测试登录功能
function testLogin() {
  // 测试有效凭证
  const valid = login('admin', 'admin123');
  console.assert(valid.success === true, 'Valid login should succeed');

  // 测试无效凭证
  const invalid = login('admin', 'wrong');
  console.assert(invalid.success === false, 'Invalid login should fail');
}

// 测试 token 生成
function testToken() {
  const user = { id: 1, username: 'admin' };
  const token = generateToken(user);
  console.assert(typeof token === 'string', 'Token should be a string');
  console.assert(token.length > 0, 'Token should not be empty');
}

testLogin();
testToken();
console.log('All auth tests passed!');
TESTJS

mkdir -p tests 2>/dev/null || true

log_info "Alice 提交并推送 feature/login 分支..."
git add -A
git commit -m "feat(auth): 添加用户登录功能

- 实现 login 函数（用户名/密码验证）
- 实现 token 生成（Base64 编码）
- 添加 authenticate 中间件
- 添加 /api/login 路由
- 添加单元测试" --quiet

git push -u origin feature/login --quiet 2>/dev/null

echo ""
log_info "Alice 的提交记录："
git log main..feature/login --oneline
echo ""
git log main..feature/login --stat

pause

# ================================================================
# 步骤 2：Bob 审查代码，写出审查评论
# ================================================================
log_step "步骤 2/5：Bob 审查代码并写审查评论"

log_info "Bob 拉取最新的远程分支..."
cd "$BASE/bob"
git fetch origin --quiet

log_info "Bob 检出 feature/login 分支..."
git checkout feature/login --quiet 2>/dev/null || git checkout -b feature/login origin/feature/login --quiet

echo ""
log_info "Bob 查看差异（使用三点点号语法）..."
log_cmd "git diff main...feature/login"
git diff main...feature/login

echo ""
log_info "Bob 查看变更统计..."
log_cmd "git diff main...feature/login --stat"
git diff main...feature/login --stat

echo ""
log_info "Bob 编写代码审查评论..."
cat > REVIEW.md << 'REVIEW'
# 代码审查 — feature/login

**审查者**: Bob
**日期**: $(date +%Y-%m-%d)
**分支**: feature/login → main

---

## 总体评价

功能基本完整，但存在一些安全和代码质量问题需要修改。

---

## 必须修改 (MUST)

### 1. [严重] 密码明文存储 — auth.js:2-5
```javascript
const users = [
  { id: 1, username: 'admin', password: 'admin123', role: 'admin' },
```
**问题**: 密码以明文形式硬编码在源码中，这是严重的安全隐患。
**建议**: 使用环境变量存储凭证，密码应该使用 bcrypt 等库进行哈希处理。

### 2. [严重] 不安全的 Token — auth.js:19-20
```javascript
function generateToken(user) {
  return Buffer.from(JSON.stringify(user)).toString('base64');
```
**问题**: Base64 不是加密，任何人都可以解码。应使用 JWT (JSON Web Token)。
**建议**: 使用 `jsonwebtoken` 库，配合安全的密钥签名。

### 3. [中等] 缺少输入验证 — routes.js:8-9
```javascript
const { username, password } = req.body;
const result = login(username, password);
```
**问题**: 没有验证请求体是否包含 username 和 password。
**建议**: 添加输入验证：
```javascript
if (!username || !password) {
  return res.status(400).json({ error: 'Username and password required' });
}
```

## 建议修改 (SUGGEST)

### 4. 登录失败信息过于具体 — auth.js:11
```javascript
return { success: false, message: 'Invalid credentials' };
```
这条信息没问题，但建议统一错误消息为"用户名或密码错误"，不要提示具体是哪个不对。

### 5. 测试文件位置 — tests/auth.test.js
建议测试文件放在 `tests/` 目录，但需要先创建目录结构。测试用断言库（如 Jest）会更好。

---

## 正面反馈 (NICE)

- 代码结构清晰，模块划分合理
- 有对应的单元测试
- 错误处理比较完整
- 提交信息格式规范

---

## 审查结论

**状态**: Request Changes（要求修改）

请处理上述 3 个 MUST 项后重新提交审查。
REVIEW

git add REVIEW.md
git commit -m "docs: 添加代码审查评论" --quiet

echo ""
log_info "Bob 的审查评论："
cat REVIEW.md

pause

# ================================================================
# 步骤 3：Alice 根据 Bob 的反馈修改代码
# ================================================================
log_step "步骤 3/5：Alice 根据审查反馈修改代码"

log_info "Alice 回到 feature/login 分支..."
cd "$BASE/alice"
git checkout feature/login --quiet

log_info "Alice 修复问题 1：移除明文密码，使用环境变量..."
cat > auth.js << 'AUTHJS_FIXED'
// auth.js — 用户认证模块
const crypto = require('crypto');

// 从环境变量获取配置
const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-key';

// 简单的密码哈希验证（生产环境应使用 bcrypt）
function hashPassword(password) {
  return crypto.createHash('sha256').update(password).digest('hex');
}

// 模拟用户数据库（生产环境应使用真实数据库）
const users = [
  { id: 1, username: 'admin', passwordHash: hashPassword('admin123'), role: 'admin' },
  { id: 2, username: 'user1', passwordHash: hashPassword('password'), role: 'user' }
];

function login(username, password) {
  const passwordHash = hashPassword(password);
  const user = users.find(u => u.username === username && u.passwordHash === passwordHash);
  if (!user) {
    return { success: false, message: '用户名或密码错误' };
  }
  return { success: true, user: { id: user.id, username: user.username, role: user.role } };
}

function generateToken(user) {
  // 使用 HMAC 签名的 token（生产环境应使用 JWT）
  const payload = JSON.stringify({
    id: user.id,
    username: user.username,
    role: user.role,
    exp: Date.now() + 3600000 // 1 小时过期
  });
  const signature = crypto.createHmac('sha256', JWT_SECRET).update(payload).digest('hex');
  return Buffer.from(JSON.stringify({ payload, signature })).toString('base64');
}

function authenticate(req, res, next) {
  const token = req.headers.authorization;
  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }
  try {
    const decoded = JSON.parse(Buffer.from(token, 'base64').toString());
    const { payload, signature } = decoded;
    // 验证签名
    const expectedSig = crypto.createHmac('sha256', JWT_SECRET).update(payload).digest('hex');
    if (signature !== expectedSig) {
      return res.status(401).json({ error: 'Invalid token' });
    }
    const data = JSON.parse(payload);
    // 检查过期
    if (data.exp < Date.now()) {
      return res.status(401).json({ error: 'Token expired' });
    }
    req.user = data;
    next();
  } catch (e) {
    return res.status(401).json({ error: 'Invalid token' });
  }
}

module.exports = { login, generateToken, authenticate };
AUTHJS_FIXED

log_info "Alice 修复问题 3：添加输入验证..."
cat > routes.js << 'ROUTES_FIXED'
// routes.js — 路由配置
const express = require('express');
const router = express.Router();
const { login, generateToken } = require('./auth');

// 登录接口
router.post('/api/login', (req, res) => {
  const { username, password } = req.body;

  // 输入验证
  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password required' });
  }

  if (typeof username !== 'string' || typeof password !== 'string') {
    return res.status(400).json({ error: 'Invalid input type' });
  }

  const result = login(username, password);
  if (!result.success) {
    return res.status(401).json(result);
  }
  const token = generateToken(result.user);
  res.json({ token, user: result.user });
});

module.exports = router;
ROUTES_FIXED

log_info "Alice 更新测试..."
cat > tests/auth.test.js << 'TESTJS_FIXED'
// tests/auth.test.js
const { login, generateToken, authenticate } = require('../auth');

function testLogin() {
  // 测试有效凭证
  const valid = login('admin', 'admin123');
  console.assert(valid.success === true, 'Valid login should succeed');
  console.assert(valid.user.username === 'admin', 'Should return user info');

  // 测试无效凭证
  const invalid = login('admin', 'wrongpassword');
  console.assert(invalid.success === false, 'Invalid login should fail');

  // 测试不存在用户
  const unknown = login('nonexistent', 'password');
  console.assert(unknown.success === false, 'Unknown user should fail');
}

function testToken() {
  const user = { id: 1, username: 'admin', role: 'admin' };
  const token = generateToken(user);
  console.assert(typeof token === 'string', 'Token should be a string');
  console.assert(token.length > 0, 'Token should not be empty');

  // Token 应该包含签名（不只是 Base64 编码的用户信息）
  const decoded = JSON.parse(Buffer.from(token, 'base64').toString());
  console.assert(decoded.signature !== undefined, 'Token should contain signature');
  console.assert(decoded.payload !== undefined, 'Token should contain payload');
}

testLogin();
testToken();
console.log('All auth tests passed!');
TESTJS_FIXED

log_info "Alice 提交修复并推送..."
git add -A
git commit -m "fix(auth): 根据代码审查反馈修复安全和验证问题

- 密码使用 SHA-256 哈希存储（非明文）
- Token 使用 HMAC 签名（非简单 Base64）
- 添加 token 过期检查
- 添加输入验证（空值检查、类型检查）
- 统一错误消息为中文
- 更新测试覆盖新逻辑

Fixes: #REVIEW-1, #REVIEW-2, #REVIEW-3" --quiet

git push origin feature/login --quiet 2>/dev/null

echo ""
log_info "Alice 修复后的提交历史："
git log main..feature/login --oneline

pause

# ================================================================
# 步骤 4：Carol 批准并合并 PR
# ================================================================
log_step "步骤 4/5：Carol 审查修复并合并到 main"

log_info "Carol 拉取最新的 feature/login 分支..."
cd "$BASE/carol"
git fetch origin --quiet
git checkout main --quiet

log_info "Carol 查看 feature/login 的完整提交记录..."
git log main..origin/feature/login --oneline

echo ""
log_info "Carol 查看最终差异..."
git diff main...origin/feature/login --stat

echo ""
log_info "Carol 确认无冲突，合并 feature/login 到 main..."
git merge origin/feature/login --no-ff -m "Merge branch 'feature/login' — 添加用户登录功能

Code Review: Approved by Bob
Changes: 登录认证、Token签名、输入验证
Tests: All passing" --quiet

git push origin main --quiet 2>/dev/null

echo ""
log_info "合并后的主分支日志："
git log --oneline --graph -n 10

echo ""
log_info "Carol 可选：删除已合并的远程特性分支"
git push origin --delete feature/login --quiet 2>/dev/null || true
log_info "远程 feature/login 分支已删除"

pause

# ================================================================
# 步骤 5：所有人拉取最新代码并验证
# ================================================================
log_step "步骤 5/5：所有人同步最新代码"

log_info "Alice 拉取并验证..."
cd "$BASE/alice"
git checkout main --quiet
git pull origin main --quiet 2>/dev/null
log_info "Alice 验证文件完整性："
ls -la auth.js routes.js tests/auth.test.js 2>/dev/null || log_warn "Alice 的分支上没有这些文件（正常，因为 Alice 之前在 feature 分支）"
echo "  当前分支: $(git branch --show-current)"
echo "  提交数量: $(git rev-list --count HEAD)"
git log --oneline -n 5

echo ""
log_info "Bob 拉取并验证..."
cd "$BASE/bob"
git checkout main --quiet
git pull origin main --quiet 2>/dev/null
echo "  当前分支: $(git branch --show-current)"
echo "  提交数量: $(git rev-list --count HEAD)"
git log --oneline -n 5

echo ""
log_info "Carol 验证..."
cd "$BASE/carol"
echo "  当前分支: $(git branch --show-current)"
echo "  提交数量: $(git rev-list --count HEAD)"
git log --oneline -n 5

echo ""
separator
log_info "所有练习完成！完整的 PR 生命周期模拟结束"
echo ""
log_note "总结："
echo "  1. Alice 在 feature/login 分支上开发新功能"
echo "  2. Bob 使用 git diff main...feature/login 审查代码差异"
echo "  3. Bob 在 REVIEW.md 中写审查评论（MUST/SUGGEST/NICE）"
echo "  4. Alice 根据反馈修复问题并推送更新"
echo "  5. Carol 用 --no-ff 合并 PR，保留完整的分支历史"
echo "  6. 合并后删除远程特性分支保持仓库整洁"
