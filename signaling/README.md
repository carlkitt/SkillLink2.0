Signaling server (Socket.io) for SkillLink

This folder contains a standalone Socket.io signaling server for WebRTC
call handshake (offer/answer/ICE). It is intentionally isolated from the
Main Backend and does not persist any data.

Quick start:

```bash
cd signaling
npm install
npm start
```

Run tests (requires `npm install`):

```bash
cd signaling
npm test
```

Deployment notes:
- Deploy as a separate process (Koyeb) exposing a public WebSocket endpoint.
- Use environment variable `PORT` to configure listening port.
- Do not route audio/video through this server — only signaling messages
  (SDP and ICE candidates) should flow through it.
