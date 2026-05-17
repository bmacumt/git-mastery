// TaskFlow 主应用逻辑

document.addEventListener('DOMContentLoaded', () => {
    const taskManager = new TaskManager();
    const form = document.getElementById('create-task-form');

    form.addEventListener('submit', (e) => {
        e.preventDefault();

        const title = document.getElementById('task-title').value.trim();
        const description = document.getElementById('task-desc').value.trim();
        const priority = document.getElementById('task-priority').value;

        if (!title) {
            alert('请输入任务标题');
            return;
        }

        taskManager.addTask({ title, description, priority });
        form.reset();
        renderTasks(taskManager);
    });

    renderTasks(taskManager);
});

function renderTasks(taskManager) {
    const container = document.getElementById('task-list');
    const tasks = taskManager.getAllTasks();

    if (tasks.length === 0) {
        container.innerHTML = '<p class="empty-state">暂无任务，点击上方创建第一个任务</p>';
        return;
    }

    container.innerHTML = tasks.map(task => `
        <div class="task-item ${task.completed ? 'completed' : ''}" data-id="${task.id}">
            <div>
                <h3>${task.title}</h3>
                <p>${task.description || ''}</p>
                <span class="priority ${task.priority}">${
                    task.priority === 'high' ? '高' :
                    task.priority === 'medium' ? '中' : '低'
                }</span>
            </div>
            <div class="task-actions">
                <button onclick="toggleTask(${task.id})">✓</button>
                <button onclick="deleteTask(${task.id})">×</button>
            </div>
        </div>
    `).join('');
}

function toggleTask(id) {
    const taskManager = new TaskManager();
    taskManager.toggleTask(id);
    renderTasks(taskManager);
}

function deleteTask(id) {
    if (confirm('确定删除此任务？')) {
        const taskManager = new TaskManager();
        taskManager.deleteTask(id);
        renderTasks(taskManager);
    }
}
