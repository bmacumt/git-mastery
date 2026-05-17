// TaskFlow 用户管理模块

class UserManager {
    constructor() {
        this.storageKey = 'taskflow-users';
        this.currentUser = null;
    }

    login(username, password) {
        const users = this.loadUsers();
        const user = users.find(u => u.username === username);
        if (user && user.password === password) {
            this.currentUser = user;
            localStorage.setItem('taskflow-current-user', JSON.stringify(user));
            return { success: true, user };
        }
        return { success: false, message: '用户名或密码错误' };
    }

    logout() {
        this.currentUser = null;
        localStorage.removeItem('taskflow-current-user');
    }

    register(username, password, email) {
        const users = this.loadUsers();
        if (users.find(u => u.username === username)) {
            return { success: false, message: '用户名已存在' };
        }
        const user = {
            id: Date.now(),
            username,
            password,
            email,
            createdAt: new Date().toISOString()
        };
        users.push(user);
        this.saveUsers(users);
        return { success: true, user };
    }

    loadUsers() {
        const data = localStorage.getItem(this.storageKey);
        return data ? JSON.parse(data) : [];
    }

    saveUsers(users) {
        localStorage.setItem(this.storageKey, JSON.stringify(users));
    }

    getCurrentUser() {
        if (!this.currentUser) {
            const data = localStorage.getItem('taskflow-current-user');
            this.currentUser = data ? JSON.parse(data) : null;
        }
        return this.currentUser;
    }

    isLoggedIn() {
        return this.getCurrentUser() !== null;
    }
}
