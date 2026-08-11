const test = require('node:test');
const assert = require('node:assert/strict');
const { uploadImage, getCloudinaryUploadOptions } = require('../controllers/uploadController');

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

test('getCloudinaryUploadOptions omits upload_preset when CLOUDINARY_URL is present', () => {
  const originalUrl = process.env.CLOUDINARY_URL;
  const originalPreset = process.env.CLOUDINARY_UPLOAD_PRESET;

  process.env.CLOUDINARY_URL = 'cloudinary://key:secret@cloudname';
  process.env.CLOUDINARY_UPLOAD_PRESET = 'ml_default';

  const options = getCloudinaryUploadOptions();

  assert.deepEqual(options, {});

  process.env.CLOUDINARY_URL = originalUrl;
  process.env.CLOUDINARY_UPLOAD_PRESET = originalPreset;
});

test('getCloudinaryUploadOptions uses upload_preset when no CLOUDINARY_URL is present', () => {
  const originalUrl = process.env.CLOUDINARY_URL;
  const originalPreset = process.env.CLOUDINARY_UPLOAD_PRESET;

  delete process.env.CLOUDINARY_URL;
  process.env.CLOUDINARY_UPLOAD_PRESET = 'ml_default';

  const options = getCloudinaryUploadOptions();

  assert.deepEqual(options, { upload_preset: 'ml_default' });

  if (originalUrl !== undefined) {
    process.env.CLOUDINARY_URL = originalUrl;
  }
  process.env.CLOUDINARY_UPLOAD_PRESET = originalPreset;
});

test('uploadImage returns 400 when file is missing', async () => {
  const res = createResponse();
  await uploadImage({ headers: {}, file: null, user: { sub: 'user1' } }, res);

  assert.equal(res.statusCode, 400);
  assert.equal(res.body.message, 'No file provided.');
});
