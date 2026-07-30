const http = require('http');
const { Server } = require('socket.io');
const createCallHandlers = require('./handlers/callHandshake');

function createServer({ port = 3001 } = {}) {
	const httpServer = http.createServer();
	const io = new Server(httpServer, {
		cors: { origin: process.env.CORS_ORIGIN || '*' }
	});

	// Attach handlers for each connection
	io.on('connection', (socket) => {
		createCallHandlers(socket, io);
	});

	return new Promise((resolve) => {
		httpServer.listen(port, () => {
			const url = `http://localhost:${port}`;
			console.log(`Signaling server listening on ${url}`);
			resolve({ httpServer, io, url, close: () => new Promise((res) => httpServer.close(res)) });
		});
	});
}

if (require.main === module) {
	// Run when invoked directly
	createServer({ port: process.env.PORT || 3001 });
}

module.exports = { createServer };
