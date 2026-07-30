const test = require('node:test');
const assert = require('node:assert/strict');
const { handleSendMessage, handleMessageRead } = require('../sockets/messageEvents');

function createSocket(userId) {
  return {
    user: { sub: userId },
    emitted: [],
    emit(event, payload) {
      this.emitted.push({ event, payload });
    }
  };
}

function createIo() {
  const rooms = new Map();
  return {
    to(room) {
      return {
        emit(event, payload) {
          const roomEvents = rooms.get(room) || [];
          roomEvents.push({ event, payload });
          rooms.set(room, roomEvents);
        }
      };
    },
    sockets: {
      adapter: {
        rooms: new Set()
      }
    },
    emitted: rooms
  };
}

function createMessageModel() {
  return {
    created: [],
    updates: [],
    async create(payload) {
      const result = {
        _id: 'msg-1',
        ...payload,
        createdAt: new Date('2026-01-01T00:00:00.000Z'),
        updatedAt: new Date('2026-01-01T00:00:00.000Z')
      };
      this.created.push(result);
      return result;
    },
    findById(id) {
      return {
        populate() {
          return this;
        },
        lean() {
          return this;
        },
        exec() {
          return Promise.resolve({
            _id: id,
            conversation: 'conv-1',
            sender: { _id: 'user-1', name: 'Jane' },
            text: 'hello',
            attachments: [],
            status: 'sent',
            createdAt: new Date('2026-01-01T00:00:00.000Z'),
            updatedAt: new Date('2026-01-01T00:00:00.000Z')
          });
        }
      };
    },
    updateMany(filter, update) {
      this.updates.push({ filter, update });
      return {
        exec() {
          return Promise.resolve({ modifiedCount: 2 });
        }
      };
    }
  };
}

function createConversationModel() {
  return {
    findById(id) {
      return {
        lean() {
          return this;
        },
        exec() {
          return Promise.resolve({
            _id: id,
            participants: ['user-1', 'user-2'],
            lastMessage: null
          });
        }
      };
    },
    findByIdAndUpdate() {
      return {
        exec() {
          return Promise.resolve();
        }
      };
    }
  };
}

test('handleSendMessage emits message:sent and message:delivered when the recipient is online', async () => {
  const socket = createSocket('user-1');
  const io = createIo();
  io.sockets.adapter.rooms.add('user:user-2');

  const Message = createMessageModel();
  const Conversation = createConversationModel();

  await handleSendMessage(
    socket,
    io,
    {
      conversation: 'conv-1',
      text: 'Hello again',
      attachments: []
    },
    { Message, Conversation }
  );

  const conversationEvents = io.emitted.get('conversation:conv-1');
  assert.ok(conversationEvents, 'Expected conversation room events');
  assert.ok(conversationEvents.some((e) => e.event === 'message:sent'));

  const deliveredEvents = io.emitted.get('user:user-2');
  assert.ok(deliveredEvents, 'Expected recipient room events');
  assert.ok(deliveredEvents.some((e) => e.event === 'message:delivered'));
});

test('handleMessageRead updates messages, decrements unread count, and emits message:read', async () => {
  const socket = createSocket('user-2');
  const io = createIo();
  const Message = createMessageModel();
  const Conversation = createConversationModel();
  let decrementCount = 0;

  Conversation.findByIdAndUpdate = () => ({
    exec() {
      decrementCount += 1;
      return Promise.resolve();
    }
  });

  await handleMessageRead(
    socket,
    io,
    { conversation: 'conv-1' },
    { Message, Conversation }
  );

  const readEvents = io.emitted.get('conversation:conv-1');
  assert.ok(readEvents, 'Expected read events');
  assert.ok(readEvents.some((e) => e.event === 'message:read'));
  assert.equal(Message.updates.length, 1);
  assert.equal(Message.updates[0].filter.conversation, 'conv-1');
  assert.equal(decrementCount, 1);
});
