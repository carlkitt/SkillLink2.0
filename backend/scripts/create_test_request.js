const fs = require('fs');

const BACKEND = process.env.BACKEND_URL || 'http://localhost:4000';
const email = 'carlo.tan@example.com';
const password = 'Password123!';
// target a wanted_post (Miguel's post) from seedData
const TARGET_POST_ID = '6a7aaf87fa3d77b9469c5810';

async function wait(ms){ return new Promise(r => setTimeout(r, ms)); }

async function tryFetch(url, opts){
  for (let i = 0; i < 10; i++){
    try{
      const res = await fetch(url, opts);
      return res;
    }catch(err){
      if (i === 9) throw err;
      await wait(500);
    }
  }
}

(async () => {
  try{
    const loginRes = await tryFetch(`${BACKEND}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
      body: JSON.stringify({ email, password }),
    });

    if (!loginRes.ok) {
      const txt = await loginRes.text();
      console.error('Login failed:', loginRes.status, txt);
      process.exit(2);
    }

    const loginJson = await loginRes.json();
    const token = loginJson.token;
    console.log('Login token received.');

    const createRes = await tryFetch(`${BACKEND}/requests/apply`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json', 'Authorization': `Bearer ${token}` },
      body: JSON.stringify({ post: TARGET_POST_ID, message: 'Test application created by automation', skill: 'Tutoring' }),
    });

    const createText = await createRes.text();
    console.log('Create response status:', createRes.status);
    try{
      console.log('Create response body:', JSON.parse(createText));
    }catch(e){
      console.log('Create response body (raw):', createText);
    }

    // confirm applications list
    const listRes = await tryFetch(`${BACKEND}/requests/applications?status=pending`, {
      method: 'GET',
      headers: { 'Accept': 'application/json', 'Authorization': `Bearer ${token}` },
    });
    const listJson = await listRes.json();
    console.log('Applications for Carlo (pending):', listJson.length);
    for (const r of listJson) {
      console.log('- id:', r.id || r._id, 'type:', r.type, 'post:', (r.post && (r.post.title || r.post)));
    }

    process.exit(0);
  }catch(err){
    console.error('Script error:', err);
    process.exit(1);
  }
})();
