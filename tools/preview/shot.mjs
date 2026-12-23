// Serves the repository locally and opens it in headless Chromium so previews can be photographed.
import http from 'http';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';import {chromium} from 'playwright';
export const HERE=path.dirname(fileURLToPath(import.meta.url));export const ROOT=path.resolve(HERE,'../..');export const OUT=path.join(HERE,'out');
fs.mkdirSync(OUT,{recursive:true});
const TYPES={'.js':'text/javascript','.json':'application/json','.woff2':'font/woff2'};
export async function open(w,h){
 const srv=http.createServer((q,s)=>{const p=decodeURIComponent(q.url.split('?')[0]);if(p==='/'){s.setHeader('content-type','text/html');return s.end('<body style="margin:0;background:#222"></body>');}
  const f=path.join(ROOT,p);if(!f.startsWith(ROOT+path.sep)||!fs.existsSync(f)){s.statusCode=404;return s.end();}s.setHeader('content-type',TYPES[path.extname(f)]||'application/octet-stream');fs.createReadStream(f).pipe(s);});
 await new Promise(r=>srv.listen(0,'127.0.0.1',r));
 const b=await chromium.launch({executablePath:process.env.CHROME_PATH||undefined,args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--no-sandbox']});
 const page=await b.newPage({viewport:{width:w,height:h}});page.on('console',m=>console.log('>',m.text()));page.on('pageerror',e=>console.log('ERR',e.message));
 const base='http://127.0.0.1:'+srv.address().port;await page.goto(base+'/');
 return {page,base,close:async()=>{await b.close();srv.close();}};}
