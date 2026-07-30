const test = require('node:test');
const assert = require('node:assert/strict');

const {
  listPosts,
  getPost,
  sharePost,
  nearbyPosts,
  replyComment
} = require('../controllers/postController');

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
    },
    send(payload) {
      this.body = payload;
      return this;
    }
  };
}

function createQueryStub(result, { onPopulate } = {}) {
  const query = {
    data: result,
    populate(options) {
      if (onPopulate) {
        onPopulate(options);
      }
      return this;
    },
    sort() {
      return this;
    },
    lean() {
      return this;
    },
    exec() {
      return Promise.resolve(this.data);
    }
  };

  return query;
}

test('listPosts populates the top-level author and the parentPost author', async () => {
  const res = createResponse();
  const populateCalls = [];
  const Post = {
    find() {
      return createQueryStub([], { onPopulate: (options) => populateCalls.push(options) });
    }
  };

  await listPosts({ query: {} }, res, { Post });

  assert.ok(populateCalls.some((options) => options.path === 'author'));
  assert.ok(populateCalls.some((options) => options.path === 'parentPost' && options.populate && options.populate.path === 'author'));
});

test('getPost returns comments as a nested reply tree', async () => {
  const res = createResponse();
  const post = { _id: 'post-1', body: 'hello', comments: [] };
  const comments = [
    { _id: 'comment-1', text: 'root', parentComment: null, author: { _id: 'user-1', name: 'Ana' }, replies: [] },
    { _id: 'comment-2', text: 'child', parentComment: 'comment-1', author: { _id: 'user-2', name: 'Ben' }, replies: [] },
    { _id: 'comment-3', text: 'grandchild', parentComment: 'comment-2', author: { _id: 'user-3', name: 'Cora' }, replies: [] }
  ];

  const Post = {
    findById() {
      return {
        data: post,
        populate() {
          return this;
        },
        lean() {
          return this;
        },
        exec() {
          return Promise.resolve(this.data);
        }
      };
    }
  };

  const Comment = {
    find() {
      return {
        data: comments,
        populate() {
          return this;
        },
        lean() {
          return this;
        },
        exec() {
          return Promise.resolve(this.data);
        }
      };
    }
  };

  await getPost({ params: { id: 'post-1' } }, res, { Post, Comment });

  assert.equal(res.statusCode, 200);
  assert.equal(res.body.comments[0].replies[0].replies[0].text, 'grandchild');
});

test('sharePost uses the same nested populate pattern for the parent post', async () => {
  const res = createResponse();
  const populateCalls = [];
  const created = { _id: 'post-2', parentPost: 'post-1' };
  const Post = {
    findById() {
      return {
        data: { _id: 'post-1', body: 'original', author: { name: 'Ada' } },
        populate(options) {
          populateCalls.push(options);
          return this;
        },
        lean() {
          return this;
        },
        exec() {
          return Promise.resolve(this.data);
        }
      };
    },
    create(payload) {
      return Promise.resolve({ ...created, ...payload });
    }
  };

  await sharePost({ params: { id: 'post-1' }, body: { message: 'shared' } }, res, { Post });

  assert.equal(res.statusCode, 201);
  assert.ok(populateCalls.some((options) => options.path === 'parentPost' && options.populate && options.populate.path === 'author'));
});

test('replyComment requires a post id in the request body', async () => {
  const res = createResponse();
  const Comment = {
    create() {
      throw new Error('should not create');
    }
  };

  await replyComment({ params: { id: 'comment-1' }, body: { text: 'hello' }, user: { sub: 'user-1' } }, res, { Comment });

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.message, 'post is required in the request body.');
});

test('nearbyPosts applies radius and skill filters', async () => {
  const res = createResponse();
  const filters = [];
  const Post = {
    find(filter) {
      filters.push(filter);
      return createQueryStub([]);
    }
  };

  await nearbyPosts({ query: { lat: '14.5', lng: '121.0', radiusKm: '5', skill: 'plumbing' } }, res, { Post });

  assert.equal(filters.length, 1);
  assert.deepEqual(filters[0].category, 'plumbing');
  assert.ok(filters[0].location);
});
