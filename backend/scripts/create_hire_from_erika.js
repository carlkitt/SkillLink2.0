const BACKEND = process.env.BACKEND_URL || 'http://localhost:4000';
const email = 'erika.navarro@example.com';
const password = 'Password123!';
const TARGET_POST_ID = '6a7aaf87fa3d77b9469c5805'; // Carlo's skill_showcase

async function wait(ms){ return new Promise(r => setTimeout(r, ms)); }
async function tryFetch(url, opts){
  for (let i = 0; i < 10; i++){
    try{ const res = await fetch(url, opts); return res; }catch(e){ if (i===9) throw e; await wait(500); }
  }
}

(async ()=>{
  try{
    const loginRes = await tryFetch(`${BACKEND}/auth/login`, {
      method:'POST', headers:{'Content-Type':'application/json','Accept':'application/json'}, body: JSON.stringify({email,password})
    });
    if (!loginRes.ok){ console.error('Login failed', await loginRes.text()); process.exit(2); }
    const loginJson = await loginRes.json(); const token = loginJson.token; console.log('Erika token obtained');

    const createRes = await tryFetch(`${BACKEND}/requests/hire`, {
      method:'POST', headers:{'Content-Type':'application/json','Accept':'application/json','Authorization':`Bearer ${token}`}, body: JSON.stringify({post: TARGET_POST_ID, message:'Test hire from Erika', skill:'Electrical'})
    });
    const txt = await createRes.text(); console.log('Create status', createRes.status, 'body', txt);

    // confirm Carlo's hire-requests (as recipient) will include this — but we need Carlo's token to fetch; just finish
    process.exit(0);
  }catch(err){ console.error(err); process.exit(1); }
})();
