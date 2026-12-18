const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1500);const ev=f=>p.evaluate(f);
await ev(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];home(true);cuForm()});
await p.click('.seg button:has-text("Exercise")');
await p.click('.seg button:text-is("45")');await p.screenshot({path:'shots/d1.png'});
await p.fill('input[aria-label="Custom minutes"]','50');await p.press('input[aria-label="Custom minutes"]','Tab');
console.log('min',await ev(()=>CU.min),'scroll kept',await ev(()=>document.querySelector('#sheet .shp').scrollTop));
await ev(()=>closeSheet());
// schedule strength weekly with checkboxes
await ev(()=>{calTab();calNew()});
await p.selectOption('#evact','str');
await p.click('.seg button:has-text("Weekly")');
await p.check('label:has-text("Tuesday") input');await p.check('label:has-text("Thursday") input');
await p.screenshot({path:'shots/d2.png'});
await p.click('text=Strength setup');await p.waitForTimeout(500);
console.log('sched page',await ev(()=>[PAGE,document.querySelector('.startbar').textContent,!!document.body.innerText.match(/Choose a routine/)]));
await p.screenshot({path:'shots/d3.png'});
await p.click('text=Choose a routine');await p.waitForTimeout(300);await p.screenshot({path:'shots/d4.png'});
await ev(()=>rtProg(0,0));await p.waitForTimeout(300);
console.log('plan',await ev(()=>[PL.items.length,PL.src]));
await p.click('text=Save to schedule');await p.waitForTimeout(400);
console.log('back in form',await ev(()=>[PAGE,EV.days.join(),EV.cfg&&EV.cfg.sum,EV.cfg.pl.length,PL.items.length]));
await p.screenshot({path:'shots/d5.png'});
await p.click('#sheet button.pri:text-is("Save")');await p.waitForTimeout(300);
console.log('saved',await ev(()=>[S.cal.length,S.cal[0].days.join(),S.cal[0].cfg.sum]));
// start from calendar on a matching day
await ev(()=>{S.cal[0].days=[new Date().getDay()];S.cal[0].time=('0'+new Date().getHours()).slice(-2)+':00';save();calTab()});
await p.screenshot({path:'shots/d6.png'});
await p.click('button:has-text("Start")');await p.waitForTimeout(800);
console.log('running',await ev(()=>[!!run,cur.id,PL.items.length]));
await b.close()})()
