const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({args:['--autoplay-policy=no-user-gesture-required']});const p=await b.newPage({viewport:{width:390,height:844}});
const errs=[];p.on('pageerror',e=>errs.push(e.message));p.on('console',m=>m.type()=='error'&&errs.push(m.text()));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(800);
const st=()=>p.evaluate(()=>({page:PAGE,run:!!run,paused:run&&run.paused,parked:run&&run.parked,el:run&&Math.round(run.el),title:(document.querySelector('.nav .nt2')||{}).textContent,back:!!document.querySelector('.nav .nl button'),banner:/Paused · tap to resume/.test(document.body.innerText)}));
for(const id of ['run','str','yoga','box','drive','cook']){
 await p.evaluate(i=>{home();setup(i);speed=4;go()},id);await p.waitForTimeout(1200);
 console.log(id,'live',JSON.stringify(await st()));
 if(id=='run')await p.screenshot({path:'shots/nav_run.png'});
 await p.click('.nav .nl button');await p.waitForTimeout(400);
 console.log(id,'after back',JSON.stringify(await st()));
 if(id=='run')await p.screenshot({path:'shots/nav_today.png'});
 const el0=(await st()).el;await p.waitForTimeout(1500);console.log(' time frozen',el0==(await st()).el);
 await p.click('.resume >> text=Paused');await p.waitForTimeout(800);
 console.log(id,'resumed',JSON.stringify(await st()));
 await p.evaluate(()=>done());await p.waitForTimeout(400);
 if(id=='run'){await p.screenshot({path:'shots/nav_sum.png',fullPage:true});}
 const s=await p.evaluate(()=>({title:document.querySelector('.nav .nt2').textContent,btns:[...document.querySelectorAll('button')].map(x=>x.textContent.trim()).filter(t=>/Done|again/i.test(t))}));console.log(' summary',JSON.stringify(s));
 await p.click('.nav .nl button');await p.waitForTimeout(300);console.log(' home after summary back',await p.evaluate(()=>PAGE+' run='+!!run));}
console.log(errs.join('\n')||'no errors');await b.close()})();
