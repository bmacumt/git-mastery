// TaskFlow 用户模块测试

const assert = require('assert');

// 模拟 UserManager 的核心逻辑
class UserManagerTest {
    constructor() {
        this.users = [];
        this.currentUser = null;
    }

    register(username, password, email) {
        if (this.users.find(u => u.username === username)) {
            return { success: false, message: '用户名已存在' };
        }
        const user = { id: Date.now(), username, password, email };
        this.users.push(user);
        return { success: true, user };
    }

    login(username, password) {
        const user = this.users.find(u => u.username === username);
        if (user && user.password === password) {
            this.currentUser = user;
            return { success: true, user };
        }
        return { success: false, message: '用户名或密码错误' };
    }

    logout() {
        this.currentUser = null;
    }

    isLoggedIn() {
        return this.currentUser !== null;
    }
}

// 测试用例
function runTests() {
    console.log('运行用户模块测试...\n');

    const um = new UserManagerTest();

    // 测试1: 注册
    const result = um.register('alice', 'pass123', 'alice@test.com');
    assert.strictEqual(result.success, true);
    console.log('✓ 用户注册');

    // 测试2: 重复注册
    const dup = um.register('alice', 'pass456', 'alice2@test.com');
    assert.strictEqual(dup.success, false);
    console.log('✓ 重复注册被拒绝');

    // 测试3: 登录成功
    const login = um.login('alice', 'pass123');
    assert.strictEqual(login.success, true);
    assert.strictEqual(um.isLoggedIn(), true);
    console.log('✓ 登录成功');

    // 测试4: 登录失败
    const fail = um.login('alice', 'wrong');
    assert.strictEqual(fail.success, false);
    console.log('✓ 错误密码被拒绝');

    // 测试5: 登出
    um.logout();
    assert.strictEqual(um.isLoggedIn(), false);
    console.log('✓ 用户登出');

    console.log('\n所有测试通过!');
}

runTests();
