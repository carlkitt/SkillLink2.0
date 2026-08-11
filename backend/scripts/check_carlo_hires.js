const BACKEND = process.env.BACKEND_URL || 'http://localhost:4000';
const email='carlo.tan@example.com'; const password='Password123!';
async function wait(ms){ return new Promise(r=>setTimeout(r,ms)); }
async function tryFetch(url,opts){ for(let i=0;i<10;i++){ try{ const res=await fetch(url,opts); return res; }catch(e){ if(i===9) throw e; await wait(300);} } }
(async ()=>{
  try{
    const loginRes = await tryFetch(`${BACKEND}/auth/login`,{method:'POST',headers:{'Content-Type':'application/json','Accept':'application/json'},body:JSON.stringify({email,password})});
    const loginJson = await loginRes.json(); const token = loginJson.token; 
    const listRes = await tryFetch(`${BACKEND}/requests/hire-requests?status=pending`,{method:'GET',headers:{'Accept':'application/json','Authorization':`Bearer ${token}`}});
    const listJson = await listRes.json(); console.log('Hire requests for Carlo (pending):', listJson.length); console.log(listJson);
    process.exit(0);
  }catch(err){ console.error(err); process.exit(1); }
})();
