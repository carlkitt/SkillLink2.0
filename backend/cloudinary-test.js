require('dotenv').config();
const cloudinary = require('cloudinary').v2;
cloudinary.config({ cloudinary_url: process.env.CLOUDINARY_URL, secure: true });
const data = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAoMBgAOR0ZEAAAAASUVORK5CYII=';
cloudinary.uploader.upload(data, { folder: 'skilllink_test', upload_preset: 'ml_default' }, (err, result) => {
  if (err) {
    console.error('upload err', err);
    process.exit(1);
  }
  console.log('upload result', result);
  process.exit(0);
});
