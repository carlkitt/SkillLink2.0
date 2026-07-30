const test = require('node:test');
const assert = require('node:assert/strict');
const { createServer } = require('../server');
const { io: Client } = require('socket.io-client');

// Note: This test requires installing signaling dependencies:
// cd signaling && npm install

test('signaling handshake forwards offer/answer/ice between peers', async (t) => {
  const srv = await createServer({ port: 4001 });
  const url = srv.url;

  const clientA = new Client(url);
  const clientB = new Client(url);

  await new Promise((res) => clientA.on('connect', res));
  await new Promise((res) => clientB.on('connect', res));

  // Join same room
  const room = 'room-test-1';
  clientA.emit('join-room', room);
  clientB.emit('join-room', room);

  const offer = { room, sdp: 'offer-sdp' };
  const answer = { room, sdp: 'answer-sdp' };
  const ice = { room, candidate: { candidate: 'cand' } };

  let gotOffer = false;
  let gotAnswer = false;
  let gotIce = false;

  let resolveAll;
  const allPromise = new Promise((res) => { resolveAll = res; });

  function checkAll() {
    if (gotOffer && gotAnswer && gotIce) resolveAll();
  }

  clientB.on('call:offer', (payload) => {
    if (payload && payload.sdp === 'offer-sdp') gotOffer = true;
    // Reply with answer
    clientB.emit('call:answer', answer);
    clientB.emit('call:ice-candidate', ice);
    checkAll();
  });

  clientA.on('call:answer', (payload) => {
    if (payload && payload.sdp === 'answer-sdp') gotAnswer = true;
    checkAll();
  });

  clientA.on('call:ice-candidate', (payload) => {
    if (payload && payload.candidate && payload.candidate.candidate === 'cand') gotIce = true;
    checkAll();
  });

  // Start by sending offer from A
  clientA.emit('call:offer', offer);

  // Wait until all events observed, or timeout after 2000ms
  await Promise.race([
    allPromise,
    new Promise((_, rej) => setTimeout(() => rej(new Error('Timeout waiting for signalling events')), 2000))
  ]);

  clientA.close();
  clientB.close();
  await srv.close();

  assert.ok(gotOffer, 'Peer B should receive offer');
  assert.ok(gotAnswer, 'Peer A should receive answer');
  assert.ok(gotIce, 'Peer A should receive ICE candidate');
});
