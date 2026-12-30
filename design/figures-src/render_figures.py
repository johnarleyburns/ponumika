import json, sys, io, math, os
from playwright.sync_api import sync_playwright
from PIL import Image
OUT="/home/claude/ponumika/design/figures"
FPS=int(os.environ.get("FPS","10"))
os.makedirs(OUT,exist_ok=True)
def quant(png_bytes,size=None):
    im=Image.open(io.BytesIO(png_bytes)).convert("RGBA")
    if size: im=im.resize(size,Image.LANCZOS)
    # palette with alpha
    q=im.quantize(colors=48,method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE)
    bio=io.BytesIO(); 
    # preserve alpha by converting back to RGBA palette-free if quantize lost it
    a=im.getchannel("A")
    q2=im.convert("RGB").quantize(colors=47,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    pal=q2.getpalette()[:47*3]+[0,0,0]
    q3=q2.copy(); 
    px=q3.load(); ap=a.load()
    for y in range(im.height):
        for x in range(im.width):
            if ap[x,y]<128: px[x,y]=47
    q3.putpalette(pal)
    q3.info["transparency"]=47
    q3.save(bio,format="PNG",optimize=True,transparency=47)
    return bio.getvalue()
mode=sys.argv[1]  # tile | run
only=sys.argv[2:] 
with sync_playwright() as p:
    b=p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--no-sandbox"])
    pg=b.new_page(viewport={"width":420,"height":340},device_scale_factor=2)
    pg.goto("http://localhost:8766/"); pg.wait_for_timeout(800)
    ids=pg.evaluate("Object.keys(BUD)")
    man={}
    for id in (only or ids):
        if mode=="tile":
            html=pg.evaluate("(id)=>tileFig(id)",id)
        else:
            html=pg.evaluate("(id)=>buddyHtml(id)",id)
        pg.evaluate("(h)=>{document.body.style.background='transparent';document.documentElement.style.background='transparent';document.body.innerHTML='<div id=\"sc\" style=\"width:320px;height:256px;position:fixed;left:10px;top:10px\">'+h+'</div>'; var s=document.querySelector('#sc svg'); s.setAttribute('width','320'); s.setAttribute('height','256'); s.style.background='transparent'; document.querySelectorAll('#sc button,#sc .ctl,#sc i').forEach(e=>e.remove())}",html)
        pg.wait_for_timeout(250)
        timings=pg.evaluate("document.getAnimations().map(a=>{const t=a.effect.getTiming();return [t.duration,t.iterations,t.direction]})")
        loop=0
        for d,it,dr in timings:
            if it in (None,) or d==0: continue
            per=d*(2 if dr and dr.startswith('alternate') else 1)
            loop=max(loop,per)
        if loop==0: loop=1000
        loop=min(loop,12000)
        n=1 if mode=="tile" else max(2,round(loop/1000*FPS))
        frames=[]
        for i in range(n):
            t=(loop*0.25 if mode=="tile" else i*loop/n)
            pg.evaluate("(t)=>document.getAnimations().forEach(a=>{a.pause();a.currentTime=t})",t)
            png=pg.locator("#sc svg").screenshot(omit_background=True)
            fn=f"{mode}-{id}-{i:03d}.png"
            os.makedirs(f"{OUT}/phone",exist_ok=True); os.makedirs(f"{OUT}/watch",exist_ok=True)
            open(f"{OUT}/phone/{fn}","wb").write(quant(png,(480,384)))
            if mode=="run" and i%2==0:
                open(f"{OUT}/watch/{fn}","wb").write(quant(png,(240,192)))
            frames.append(fn)
        man[id]={"loopMs":int(loop),"frames":frames}
        print(id,mode,n,int(loop),sum(os.path.getsize(f"{OUT}/phone/{f}") for f in frames)//1024,"KB",flush=True)
    json.dump(man,open(f"{OUT}/manifest-{mode}.json","w"))
    b.close()
