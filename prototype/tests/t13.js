const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({args:['--autoplay-policy=no-user-gesture-required']});const p=await b.newPage({viewport:{width:390,height:844}});
const errs=[];p.on('console',m=>{if(m.type()=='error')errs.push(m.text())});p.on('pageerror',e=>errs.push('PE '+e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1200);
const ids=await p.evaluate(()=>A.map(a=>a.id));
for(const id of ids){await p.evaluate(i=>{home();setup(i);speed=1;go()},id);await p.waitForTimeout(700);
 const r=await p.evaluate(()=>({b:!!document.getElementById('buddy'),page:PAGE,mix:RQ?RQ.label:null,au:sel.au,mp:!!document.querySelector('#mp button[onclick*=voiceToggle]')}));
 console.log(id,JSON.stringify(r));
 await p.locator('#buddy').screenshot({path:'/home/claude/build/shots/b_'+id+'.png'}).catch(e=>console.log('shot fail',id));
 await p.evaluate(()=>done());}
console.log(errs.join('\n')||'no errors');await b.close()})();
