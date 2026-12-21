const {chromium}=require('playwright');(async()=>{const b=await chromium.launch(),p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('http://localhost:8766/index.html');await p.waitForTimeout(1500);const ev=f=>p.evaluate(f);
await ev(()=>{S.hist=[];S.cfg={};S.custom=[];S.cal=[];home(true)});
await ev(()=>cuForm());await p.fill('#cun','Judo');await ev(()=>{CU.base='box';CU.cat=0;CU.min=60;cuDraw()});await p.screenshot({path:'shots/c1.png'});
await ev(()=>cuSave());console.log('custom',await ev(()=>[!!aOf(S.custom[0].id),CATS[0][1].slice(-1)[0]==S.custom[0].id,typeof BUD[S.custom[0].id]]));
await ev(()=>{calTab()});
// weekly yoga class Tue/Thu + one-off painting
await ev(()=>{CAL.sel=iso(new Date());calNew();EV.act='yoga';EV.title='Yoga class';EV.rep='weekly';EV.days=[2,4,new Date().getDay()];var n=new Date();n.setMinutes(n.getMinutes()+30);EV.time=('0'+n.getHours()).slice(-2)+':'+('0'+n.getMinutes()).slice(-2);EV.dur=60;evSave()});
await ev(()=>{calNew();EV.act=S.custom[0].id;EV.rep='once';EV.time='07:00';evSave()});
await p.waitForTimeout(200);await p.screenshot({path:'shots/c2.png'});
console.log('cal',await ev(()=>[S.cal.length,calOcc(iso(new Date())).length,PAGE,document.querySelectorAll('#tb .tbb').length]));
await ev(()=>{calNew();EV.act='yoga';EV.rep='weekly';calDraw()});await p.screenshot({path:'shots/c3.png'});await ev(()=>closeSheet());
await ev(()=>home(true));await p.screenshot({path:'shots/c4.png'});
console.log('hero',await ev(()=>[document.querySelector('.cmhero h2').textContent,document.querySelector('.cmhero .cmt span')?document.querySelector('.cmhero .cmt span').textContent:'',!!document.querySelector('.cmgo')]));
await ev(()=>{calEdit(S.cal[0].id);evSkip()});console.log('skip',await ev(()=>S.cal[0].skip.length));
console.log(errs.length?errs:'no errors');await b.close()})()
