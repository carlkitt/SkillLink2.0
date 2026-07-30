module.exports = function createCallHandlers(socket, io) {
	// rooms map is implicit via socket.join/leave; we forward messages to others in room
	socket.on('join-room', (roomId, cb) => {
		socket.join(roomId);
		socket.roomId = roomId;
		if (typeof cb === 'function') cb({ ok: true });
	});

	socket.on('leave-room', (roomId, cb) => {
		socket.leave(roomId);
		socket.roomId = null;
		if (typeof cb === 'function') cb({ ok: true });
	});

	socket.on('call:offer', (payload) => {
		// payload: { room, sdp, meta }
		if (payload && payload.room) {
			// broadcast to others in room
			socket.to(payload.room).emit('call:offer', { from: socket.id, sdp: payload.sdp, meta: payload.meta });
		}
	});

	socket.on('call:answer', (payload) => {
		if (payload && payload.room) {
			socket.to(payload.room).emit('call:answer', { from: socket.id, sdp: payload.sdp, meta: payload.meta });
		}
	});

	socket.on('call:ice-candidate', (payload) => {
		if (payload && payload.room) {
			socket.to(payload.room).emit('call:ice-candidate', { from: socket.id, candidate: payload.candidate });
		}
	});

	socket.on('call:end', (payload) => {
		if (payload && payload.room) {
			socket.to(payload.room).emit('call:end', { from: socket.id });
		}
	});

	socket.on('disconnect', (reason) => {
		if (socket.roomId) {
			socket.to(socket.roomId).emit('peer:disconnected', { id: socket.id, reason });
		}
	});
};
