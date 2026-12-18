// Static server for the prototype: node prototype/serve.js [port]  ->  http://localhost:8766/
const http=require('http'),fs=require('fs'),path=require('path');
const root=path.join(__dirname,'site'),port=+process.argv[2]||8766;
const T={'.html':'text/html','.js':'text/javascript','.css':'text/css','.json':'application/json','.mp3':'audio/mpeg','.wav':'audio/wav','.jpg':'image/jpeg','.png':'image/png','.webp':'image/webp','.svg':'image/svg+xml'};
http.createServer((q,r)=>{let u=decodeURIComponent(q.url.split('?')[0]);if(u.endsWith('/'))u+='index.html';const f=path.join(root,u);
if(!f.startsWith(root)||!fs.existsSync(f)||fs.statSync(f).isDirectory()){r.writeHead(404);return r.end()}
const s=fs.statSync(f),h={'Content-Type':T[path.extname(f)]||'application/octet-stream','Accept-Ranges':'bytes'};
const m=/bytes=(\d*)-(\d*)/.exec(q.headers.range||'');
if(m){const a=m[1]?+m[1]:0,b=m[2]?+m[2]:s.size-1;h['Content-Range']=`bytes ${a}-${b}/${s.size}`;h['Content-Length']=b-a+1;r.writeHead(206,h);fs.createReadStream(f,{start:a,end:b}).pipe(r)}
else{h['Content-Length']=s.size;r.writeHead(200,h);fs.createReadStream(f).pipe(r)}}).listen(port,()=>console.log('prototype on http://localhost:'+port));
