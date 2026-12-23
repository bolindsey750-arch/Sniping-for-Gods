import fs from 'fs';import path from 'path';import {open,OUT,ROOT} from './shot.mjs';
const touch=process.argv[2]==='touch';const filt=process.argv.slice(3);
const {page,close}=await open(touch?844:1280,touch?390:720);await page.addScriptTag({url:'/tools/preview/dist/ui.js'});
const names=fs.readdirSync(path.join(ROOT,'tests/out/ui')).map(f=>f.replace('.json','')).filter(n=>n.startsWith('touch_')===touch&&(!filt.length||filt.some(f=>n.includes(f))));
for(const n of names){const iss=await page.evaluate(n=>show(n),n);await page.screenshot({path:path.join(OUT,`ui_${n}.png`)});if(iss.length)console.log(n,'\n   '+iss.slice(0,12).join('\n   '));}
await close();
