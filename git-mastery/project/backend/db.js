// TaskFlow 数据存储模块（内存存储，模拟数据库）

let tasks = [
    {
        id: 1,
        title: '完成项目文档',
        description: '编写项目的 README 和 API 文档',
        priority: 'high',
        completed: false,
        createdAt: '2024-01-15T10:00:00Z'
    },
    {
        id: 2,
        title: '代码审查',
        description: '审查新功能的 Pull Request',
        priority: 'medium',
        completed: true,
        createdAt: '2024-01-14T14:30:00Z'
    },
    {
        id: 3,
        title: '修复登录页面 Bug',
        description: '用户无法使用特殊字符的密码登录',
        priority: 'high',
        completed: false,
        createdAt: '2024-01-13T09:00:00Z'
    }
];

let nextId = 4;

function getTasks() {
    return [...tasks];
}

function addTask(task) {
    const newTask = {
        id: nextId++,
        title: task.title,
        description: task.description || '',
        priority: task.priority || 'medium',
        completed: false,
        createdAt: new Date().toISOString()
    };
    tasks.push(newTask);
    return newTask;
}

function deleteTask(id) {
    tasks = tasks.filter(t => t.id !== id);
}

function toggleTask(id) {
    const task = tasks.find(t => t.id === id);
    if (task) {
        task.completed = !task.completed;
    }
}

module.exports = { getTasks, addTask, deleteTask, toggleTask };
