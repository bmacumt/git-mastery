// TaskFlow 路由处理

const { getTasks, addTask, deleteTask, toggleTask } = require('./db');

function handleRoutes(req, res) {
    const url = new URL(req.url, `http://${req.headers.host}`);
    const path = url.pathname;
    const method = req.method;

    // GET /api/tasks — 获取所有任务
    if (method === 'GET' && path === '/api/tasks') {
        res.writeHead(200);
        res.end(JSON.stringify({ success: true, data: getTasks() }));
        return;
    }

    // POST /api/tasks — 创建任务
    if (method === 'POST' && path === '/api/tasks') {
        let body = '';
        req.on('data', chunk => { body += chunk; });
        req.on('end', () => {
            const task = JSON.parse(body);
            const created = addTask(task);
            res.writeHead(201);
            res.end(JSON.stringify({ success: true, data: created }));
        });
        return;
    }

    // PUT /api/tasks/:id/toggle — 切换任务状态
    if (method === 'PUT' && path.match(/^\/api\/tasks\/\d+\/toggle$/)) {
        const id = parseInt(path.split('/')[3]);
        toggleTask(id);
        res.writeHead(200);
        res.end(JSON.stringify({ success: true }));
        return;
    }

    // DELETE /api/tasks/:id — 删除任务
    if (method === 'DELETE' && path.match(/^\/api\/tasks\/\d+$/)) {
        const id = parseInt(path.split('/')[3]);
        deleteTask(id);
        res.writeHead(200);
        res.end(JSON.stringify({ success: true }));
        return;
    }

    // 404
    res.writeHead(404);
    res.end(JSON.stringify({ success: false, message: '接口不存在' }));
}

module.exports = { handleRoutes };
