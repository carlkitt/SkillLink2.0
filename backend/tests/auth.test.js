const test = require('node:test');
const assert = require('node:assert/strict');

const { signup, login } = require('../routes/auth');

function createMockUserModel() {
  const users = [];

  return {
    users,
    async create(payload) {
      const user = {
        _id: String(users.length + 1),
        ...payload,
        createdAt: new Date(),
        async comparePassword(candidate) {
          return payload.password === candidate;
        },
        toPublicJSON() {
          const clone = { ...this };
          delete clone.password;
          delete clone.comparePassword;
          delete clone.toPublicJSON;
          return clone;
        }
      };
      users.push(user);
      return user;
    },
    async findOne(query) {
      const candidate = users.find((entry) => {
        if (query.$or) {
          return query.$or.some((condition) => {
            if (condition.email) {
              return entry.email === condition.email;
            }
            if (condition.phone) {
              return entry.phone === condition.phone;
            }
            return false;
          });
        }

        if (query.email) {
          return entry.email === query.email;
        }

        if (query.phone) {
          return entry.phone === query.phone;
        }

        return false;
      });
      return candidate || null;
    }
  };
}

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

test('signup creates a user and issues a JWT for a valid Philippine phone number', async () => {
  const User = createMockUserModel();
  const res = createResponse();

  await signup({ body: { name: 'Jane Doe', phone: '+639171234567', password: 'secret123' } }, res, { User });

  assert.equal(res.statusCode, 201);
  assert.ok(res.body.token);
  assert.equal(res.body.user.phone, '+639171234567');
  assert.notEqual(res.body.user.password, 'secret123');
  assert.equal(User.users.length, 1);
});

test('signup rejects invalid Philippine phone numbers', async () => {
  const User = createMockUserModel();
  const res = createResponse();

  await signup({ body: { name: 'Jane Doe', phone: '12345', password: 'secret123' } }, res, { User });

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.message, 'Invalid Philippine phone number format.');
});

test('login returns a token when credentials match', async () => {
  const User = createMockUserModel();
  const res = createResponse();
  await User.create({ phone: '+639171234567', password: 'secret123' });

  await login({ body: { phone: '+639171234567', password: 'secret123' } }, res, { User });

  assert.equal(res.statusCode, 200);
  assert.ok(res.body.token);
});

test('login rejects bad credentials without revealing whether the account exists', async () => {
  const User = createMockUserModel();
  const res = createResponse();

  await login({ body: { phone: '+639171234567', password: 'wrong-password' } }, res, { User });

  assert.equal(res.statusCode, 401);
  assert.equal(res.body.message, 'Invalid credentials.');
});
