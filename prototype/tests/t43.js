const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1500);
await p.click('#tb button:has-text("Watch")');await p.waitForTimeout(2000);await p.screenshot({path:'shots/y1.png'});
const f=p.frames().find(x=>x.url().includes('watch.html'));await f.click('#crown');await p.waitForTimeout(300);await p.screenshot({path:'shots/y2.png'});
await b.close()})()
