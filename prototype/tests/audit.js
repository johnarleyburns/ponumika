const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
const f=process.argv[2]||'index.html';
await p.goto('http://localhost:8766/'+f);await p.waitForTimeout(1800);const ev=(f,a)=>p.evaluate(f,a);
await ev(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];save&&save()});
const A=async n=>{const r=await ev(()=>{const o={fs:{},rad:{},bh:{},bg:{}};document.querySelectorAll('#app *, #sheet *, #tb *').forEach(e=>{const c=getComputedStyle(e),r=e.getBoundingClientRect();if(!r.width||!r.height||c.display=='none'||c.visibility=='hidden')return;if([...e.childNodes].some(x=>x.nodeType==3&&x.textContent.trim())){o.fs[c.fontSize]=(o.fs[c.fontSize]||0)+1}
 const rd=c.borderTopLeftRadius;if(rd!='0px'&&r.width>30&&r.height>20)o.rad[rd]=(o.rad[rd]||0)+1;if(e.tagName=='BUTTON'&&r.width>40){const k=Math.round(r.height);o.bh[k]=(o.bh[k]||0)+1}});return o});console.log(n,'FS',JSON.stringify(r.fs),'\n   RAD',JSON.stringify(r.rad),'\n   BH',JSON.stringify(r.bh))};
await A('today');
for(const [n,fn] of [['progress',()=>{typeof progTab=='function'?progTab():0}],['more',()=>moreTab()],['cal',()=>calTab()]]){await ev(fn);await p.waitForTimeout(300);await A(n)}
await ev(()=>{home(true);setup('yoga')});await p.waitForTimeout(400);await A('setup-yoga');
await ev(()=>{home(true);setup('str')});await p.waitForTimeout(600);await A('setup-str');
await b.close()})()
