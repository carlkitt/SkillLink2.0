module.exports = function createCallHandlers(socket, io) {
	// Track rooms per-socket to avoid single-room overwrite and enable
	// membership checks before forwarding messages.
	if (!socket.joinedRooms) socket.joinedRooms = new Set();

	socket.on('join-room', (roomId, cb) => {
		socket.join(roomId);
		socket.joinedRooms.add(roomId);
		if (typeof cb === 'function') cb({ ok: true });
	});

	socket.on('leave-room', (roomId, cb) => {
		socket.leave(roomId);
		socket.joinedRooms.delete(roomId);
		if (typeof cb === 'function') cb({ ok: true });
	});

	socket.on('call:offer', (payload) => {
		// payload: { room, sdp, meta }
		if (payload && payload.room && socket.joinedRooms.has(payload.room)) {
			// broadcast to others in room
			socket.to(payload.room).emit('call:offer', { from: socket.id, sdp: payload.sdp, meta: payload.meta });
		}
	});

	socket.on('call:answer', (payload) => {
		if (payload && payload.room && socket.joinedRooms.has(payload.room)) {
			socket.to(payload.room).emit('call:answer', { from: socket.id, sdp: payload.sdp, meta: payload.meta });
		}
	});

	socket.on('call:ice-candidate', (payload) => {
		if (payload && payload.room && socket.joinedRooms.has(payload.room)) {
			socket.to(payload.room).emit('call:ice-candidate', { from: socket.id, candidate: payload.candidate });
		}
	});

	socket.on('call:end', (payload) => {
		if (payload && payload.room && socket.joinedRooms.has(payload.room)) {
			socket.to(payload.room).emit('call:end', { from: socket.id });
		}
	});

	socket.on('disconnect', (reason) => {
		// Notify peers in all rooms the socket was a member of
		try {
			for (const roomId of socket.joinedRooms || []) {
				socket.to(roomId).emit('peer:disconnected', { id: socket.id, reason });
			}
		} catch (e) {
			// Best-effort; do not throw on disconnect
			console.error('Error notifying rooms on disconnect', e);
		}
	});
};
