require('dotenv').config();
const fs = require('fs');
const cloudinary = require('cloudinary').v2;
const fetch = global.fetch || require('node-fetch');
const url = new URL(process.env.CLOUDINARY_URL);
const apiSecret = url.password;
const apiKey = url.username;
const cloudName = url.hostname;
const timestamp = Math.floor(Date.now() / 1000);
const paramsToSign = { timestamp };
const signature = cloudinary.utils.api_sign_request(paramsToSign, apiSecret);
const dataUri = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAoMBgAOR0ZEAAAAASUVORK5CYII=';
const fd = new FormData();
fd.append('file', dataUri);
fd.append('api_key', apiKey);
fd.append('timestamp', timestamp.toString());
fd.append('signature', signature);
fd.append('folder', 'skilllink_test');
(async () => {
  const res = await fetch(`https://api.cloudinary.com/v1_1/${cloudName}/image/upload`, {
    method: 'POST',
    body: fd,
  });
  console.log('status', res.status, res.statusText);
  const text = await res.text();
  console.log('body', text);
})();
