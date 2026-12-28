// Counts visits and taps, and saves feedback. No cookies, no third-party scripts.
window.Track=(()=>{
  const F=BOOK.firebase,get=(s,k)=>{try{return s.getItem(k)}catch(e){return null}},set=(s,k,v)=>{try{s.setItem(k,v)}catch(e){}};
  const skip=get(localStorage,'nocount')==='1'||/bot|crawl|spider|preview|headless/i.test(navigator.userAgent)&&!!F;
  let sid=get(sessionStorage,'sid');const fresh=!sid;if(!sid){sid=Math.random().toString(36).slice(2,12);set(sessionStorage,'sid',sid)}
  const back=get(localStorage,'seen')==='1';set(localStorage,'seen','1');
  const q=new URLSearchParams(location.search);let src=(q.get('from')||q.get('utm_source')||'').toLowerCase().replace(/[^a-z0-9_-]/g,'').slice(0,30);
  if(!src){try{const h=document.referrer?new URL(document.referrer).hostname.replace(/^www\.|^l\.|^lm\.|^m\./,''):'';src=h&&h!==location.hostname?h.slice(0,30):'direct'}catch(e){src='direct'}}
  if(fresh)set(sessionStorage,'src',src);else src=get(sessionStorage,'src')||src;
  const dev=Math.min(screen.width,screen.height)<600?'mobile':Math.min(screen.width,screen.height)<1000&&'ontouchstart'in window?'tablet':'desktop';
  const enc=o=>Object.fromEntries(Object.entries(o).map(([k,v])=>[k,typeof v==='boolean'?{booleanValue:v}:typeof v==='number'?{integerValue:String(v)}:{stringValue:String(v)}]));
  const id=()=>{let s='';const c='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';for(const b of crypto.getRandomValues(new Uint8Array(20)))s+=c[b%62];return s};
  async function save(col,o){
    if(!F){const a=JSON.parse(get(localStorage,'demo_'+col)||'[]');a.push({...o,at:Date.now(),id:id()});set(localStorage,'demo_'+col,JSON.stringify(a.slice(-2000)));return true}
    const base=`projects/${F.projectId}/databases/(default)/documents`;
    const r=await fetch(`https://firestore.googleapis.com/v1/${base}:commit?key=${F.apiKey}`,{method:'POST',keepalive:true,headers:{'Content-Type':'application/json'},body:JSON.stringify({writes:[{update:{name:`${base}/${col}/${id()}`,fields:enc(o)},updateTransforms:[{fieldPath:'at',setToServerValue:'REQUEST_TIME'}],currentDocument:{exists:false}}]})});
    if(!r.ok)throw new Error('save '+r.status);return true}
  const ev=(type,store='',place='')=>skip?0:save('events',{type,store,place,src,dev,sid,back}).catch(()=>{});
  async function notes(){
    if(!F)return JSON.parse(get(localStorage,'demo_feedback')||'[]').filter(x=>x.approved);
    const r=await fetch(`https://firestore.googleapis.com/v1/projects/${F.projectId}/databases/(default)/documents:runQuery?key=${F.apiKey}`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({structuredQuery:{from:[{collectionId:'feedback'}],where:{fieldFilter:{field:{fieldPath:'approved'},op:'EQUAL',value:{booleanValue:true}}},limit:60}})});
    if(!r.ok)return[];return(await r.json()).filter(x=>x.document).map(x=>{const f=x.document.fields;return{rating:+f.rating.integerValue,text:f.text.stringValue,name:f.name.stringValue,at:Date.parse(f.at.timestampValue)}})}
  if(fresh)ev('visit');
  return{ev,save,notes,src}
})();
