require('dotenv').config();
const util = require('util');
const cloudinary = require('cloudinary').v2;
const { URL } = require('url');
const url = new URL(process.env.CLOUDINARY_URL);
cloudinary.config({ cloud_name: url.hostname, api_key: url.username, api_secret: url.password, secure: true });

const data = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAoMBgAOR0ZEAAAAASUVORK5CYII=';
cloudinary.uploader.upload(data, { folder: 'skilllink_test' }, (err, result) => {
  if (err) {
    console.error('upload err', util.inspect(err, { showHidden: true, depth: 10 }));
    if (err.http_body) {
      console.error('http_body', err.http_body);
    }
    if (err.http_headers) {
      console.error('http_headers', err.http_headers);
    }
    process.exit(1);
  }
  console.log('upload result', util.inspect(result, { depth: 10 }));
  process.exit(0);
});
