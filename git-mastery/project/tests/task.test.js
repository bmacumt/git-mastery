// TaskFlow 任务模块测试

const assert = require('assert');

// 模拟 TaskManager 的核心逻辑（不依赖浏览器 localStorage）
class TaskManagerTest {
    constructor() {
        this.tasks = [];
        this.nextId = 1;
    }

    addTask({ title, description, priority }) {
        const task = {
            id: this.nextId++,
            title,
            description: description || '',
            priority: priority || 'medium',
            completed: false
        };
        this.tasks.push(task);
        return task;
    }

    deleteTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
    }

    toggleTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) task.completed = !task.completed;
    }

    getAllTasks() { return [...this.tasks]; }
    getCompletedTasks() { return this.tasks.filter(t => t.completed); }
    getPendingTasks() { return this.tasks.filter(t => !t.completed); }
}

// 测试用例
function runTests() {
    console.log('运行任务模块测试...\n');

    // 测试1: 添加任务
    const tm = new TaskManagerTest();
    const task = tm.addTask({ title: '测试任务', description: '测试描述', priority: 'high' });
    assert.strictEqual(task.title, '测试任务');
    assert.strictEqual(task.priority, 'high');
    assert.strictEqual(task.completed, false);
    assert.strictEqual(tm.getAllTasks().length, 1);
    console.log('✓ 添加任务');

    // 测试2: 切换任务状态
    tm.toggleTask(task.id);
    assert.strictEqual(task.completed, true);
    console.log('✓ 切换任务状态');

    // 测试3: 删除任务
    tm.deleteTask(task.id);
    assert.strictEqual(tm.getAllTasks().length, 0);
    console.log('✓ 删除任务');

    // 测试4: 多任务过滤
    tm.addTask({ title: '任务1', priority: 'high' });
    tm.addTask({ title: '任务2', priority: 'low' });
    tm.toggleTask(1);
    assert.strictEqual(tm.getCompletedTasks().length, 1);
    assert.strictEqual(tm.getPendingTasks().length, 1);
    console.log('✓ 多任务过滤');

    console.log('\n所有测试通过!');
}

runTests();
