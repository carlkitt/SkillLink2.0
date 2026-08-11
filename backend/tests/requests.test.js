const test = require('node:test');
const assert = require('node:assert/strict');
const requestController = require('../controllers/requestController');

function createResponse() {
  return {
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    }
  };
}

function createRequestModel() {
  const records = [];
  return {
    async create(payload) {
      const record = {
        _id: String(records.length + 1),
        status: payload.status || 'pending',
        ...payload,
        createdAt: new Date(),
        updatedAt: new Date()
      };
      records.push(record);
      return record;
    },
    find(filter) {
      const result = records.filter((record) => {
        for (const [key, value] of Object.entries(filter)) {
          if (key === '$or') {
            if (!value.some((clause) => Object.entries(clause).every(([field, expected]) => String(record[field]) === String(expected)))) {
              return false;
            }
            continue;
          }
          if (record[key] !== value) {
            return false;
          }
        }
        return true;
      });
      return {
        populate() { return this; },
        sort() { return this; },
        lean() { return this; },
        exec() { return Promise.resolve(result); }
      };
    },
    async findById(id) {
      return records.find((record) => String(record._id) === String(id)) || null;
    },
    findOne(filter) {
      const match = records.find((record) => {
        for (const [key, value] of Object.entries(filter)) {
          if (record[key] !== value) {
            return false;
          }
        }
        return true;
      });
      return {
        lean() { return this; },
        exec() { return Promise.resolve(match || null); }
      };
    }
  };
}

function createPostModel() {
  const posts = [
    { _id: 'post-1', author: 'user-2', type: 'wanted_post', category: 'plumbing' },
    { _id: 'post-2', author: 'user-3', type: 'skill_showcase', category: 'electrical' },
    { _id: 'post-3', author: 'user-4', type: 'availability', category: 'cleaning' }
  ];

  return {
    findById(id) {
      const post = posts.find((post) => String(post._id) === String(id)) || null;
      return {
        lean() { return this; },
        exec() { return Promise.resolve(post); }
      };
    }
  };
}

function createRequestRecord() {
  return {
    _id: '507f1f77bcf86cd799439011',
    type: 'hire',
    requester: 'user-1',
    recipient: 'user-2',
    post: 'post-2',
    message: 'Need help',
    status: 'pending',
    createdAt: new Date(),
    updatedAt: new Date(),
    save() {
      return Promise.resolve(this);
    }
  };
}

test('applyRequest creates a pending application request for a wanted post', async () => {
  const req = { user: { sub: 'user-1' }, body: { post: 'post-1', message: 'Please help', skill: 'plumbing' } };
  const res = createResponse();
  const Request = createRequestModel();
  const Post = createPostModel();

  await requestController.applyRequest(req, res, { Request, Post });

  assert.equal(res.statusCode, 201);
  assert.equal(res.body.type, 'application');
  assert.equal(res.body.requester, 'user-1');
  assert.equal(res.body.recipient, 'user-2');
  assert.equal(res.body.status, 'pending');
});

test('hireRequest creates a pending hire request for a skill showcase post', async () => {
  const req = { user: { sub: 'user-1' }, body: { post: 'post-2', message: 'I want to hire you', skill: 'electrical' } };
  const res = createResponse();
  const Request = createRequestModel();
  const Post = createPostModel();

  await requestController.hireRequest(req, res, { Request, Post });

  assert.equal(res.statusCode, 201);
  assert.equal(res.body.type, 'hire');
  assert.equal(res.body.requester, 'user-1');
  assert.equal(res.body.recipient, 'user-3');
  assert.equal(res.body.status, 'pending');
});

test('applyRequest rejects duplicate application requests', async () => {
  const req = { user: { sub: 'user-1' }, body: { post: 'post-1', message: 'Please help', skill: 'plumbing' } };
  const res = createResponse();
  const Request = createRequestModel();
  const Post = createPostModel();

  await Request.create({ type: 'application', requester: 'user-1', recipient: 'user-2', post: 'post-1' });
  await requestController.applyRequest(req, res, { Request, Post });

  assert.equal(res.statusCode, 409);
  assert.equal(res.body.message, 'A request for this post already exists.');
});

test('hireRequest rejects duplicate hire requests', async () => {
  const req = { user: { sub: 'user-1' }, body: { post: 'post-2', message: 'I want to hire you', skill: 'electrical' } };
  const res = createResponse();
  const Request = createRequestModel();
  const Post = createPostModel();

  await Request.create({ type: 'hire', requester: 'user-1', recipient: 'user-3', post: 'post-2' });
  await requestController.hireRequest(req, res, { Request, Post });

  assert.equal(res.statusCode, 409);
  assert.equal(res.body.message, 'A request for this post already exists.');
});

test('listApplications filters by status and requester (sent applications)', async () => {
  const req = { user: { sub: 'user-1' }, query: { status: 'pending' } };
  const res = createResponse();
  const Request = createRequestModel();

  // user-1 sent one application, received one application from user-3
  await Request.create({ type: 'application', requester: 'user-1', recipient: 'user-2', post: 'post-1', status: 'pending' });
  await Request.create({ type: 'application', requester: 'user-3', recipient: 'user-1', post: 'post-1', status: 'pending' });
  await Request.create({ type: 'application', requester: 'user-4', recipient: 'user-5', post: 'post-1', status: 'pending' });

  await requestController.listApplications(req, res, { Request });

  assert.equal(res.statusCode, 200);
  // Now only requests where user-1 is the requester are returned
  assert.equal(res.body.length, 1);
});

test('updateRequestStatus allows recipient to move pending to viewed', async () => {
  const req = { user: { sub: 'user-2' }, params: { id: '507f1f77bcf86cd799439011' }, body: { status: 'viewed' } };
  const res = createResponse();
  const Request = { findById(id) { return { exec() { return Promise.resolve(createRequestRecord()); } }; } };

  await requestController.updateRequestStatus(req, res, { Request });

  assert.equal(res.statusCode, 200);
  assert.equal(res.body.status, 'viewed');
});

test('updateRequestStatus returns 400 for malformed id', async () => {
  const req = { user: { sub: 'user-2' }, params: { id: 'abc' }, body: { status: 'viewed' } };
  const res = createResponse();

  await requestController.updateRequestStatus(req, res, {});

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.message, 'Invalid request id.');
});

test('updateRequestStatus allows recipient to decline directly from pending', async () => {
  const req = { user: { sub: 'user-2' }, params: { id: '507f1f77bcf86cd799439011' }, body: { status: 'declined' } };
  const res = createResponse();
  const Request = { findById(id) { return { exec() { return Promise.resolve(createRequestRecord()); } }; } };

  await requestController.updateRequestStatus(req, res, { Request });

  assert.equal(res.statusCode, 200);
  assert.equal(res.body.status, 'declined');
});

test('updateRequestStatus rejects non-recipient user', async () => {
  const req = { user: { sub: 'user-99' }, params: { id: '507f1f77bcf86cd799439011' }, body: { status: 'viewed' } };
  const res = createResponse();
  const Request = { findById(id) { return { exec() { return Promise.resolve(createRequestRecord()); } }; } };

  await requestController.updateRequestStatus(req, res, { Request });

  assert.equal(res.statusCode, 403);
  assert.equal(res.body.message, 'Forbidden.');
});
