// TaskFlow 任务管理模块

class TaskManager {
    constructor() {
        this.storageKey = 'taskflow-tasks';
        this.tasks = this.loadTasks();
    }

    loadTasks() {
        const data = localStorage.getItem(this.storageKey);
        return data ? JSON.parse(data) : [];
    }

    saveTasks() {
        localStorage.setItem(this.storageKey, JSON.stringify(this.tasks));
    }

    addTask({ title, description, priority }) {
        const task = {
            id: Date.now(),
            title,
            description,
            priority,
            completed: false,
            createdAt: new Date().toISOString()
        };
        this.tasks.push(task);
        this.saveTasks();
        return task;
    }

    deleteTask(id) {
        this.tasks = this.tasks.filter(t => t.id !== id);
        this.saveTasks();
    }

    toggleTask(id) {
        const task = this.tasks.find(t => t.id === id);
        if (task) {
            task.completed = !task.completed;
            this.saveTasks();
        }
    }

    getAllTasks() {
        return [...this.tasks];
    }

    getTaskById(id) {
        return this.tasks.find(t => t.id === id) || null;
    }

    getTasksByPriority(priority) {
        return this.tasks.filter(t => t.priority === priority);
    }

    getCompletedTasks() {
        return this.tasks.filter(t => t.completed);
    }

    getPendingTasks() {
        return this.tasks.filter(t => !t.completed);
    }

    getStats() {
        return {
            total: this.tasks.length,
            completed: this.getCompletedTasks().length,
            pending: this.getPendingTasks().length,
            high: this.getTasksByPriority('high').length
        };
    }
}
