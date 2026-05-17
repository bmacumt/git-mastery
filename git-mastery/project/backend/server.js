// TaskFlow 后端服务器

const http = require('http');
const { handleRoutes } = require('./routes');

const PORT = 3000;

const server = http.createServer((req, res) => {
    res.setHeader('Content-Type', 'application/json');
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

    if (req.method === 'OPTIONS') {
        res.writeHead(200);
        res.end();
        return;
    }

    handleRoutes(req, res);
});

server.listen(PORT, () => {
    console.log(`TaskFlow 服务器运行在 http://localhost:${PORT}`);
});

module.exports = server;
