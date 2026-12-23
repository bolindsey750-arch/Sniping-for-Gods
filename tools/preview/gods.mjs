import path from 'path';import {open,OUT} from './shot.mjs';
const {page,close}=await open(1600,1000);await page.addScriptTag({url:'/tools/preview/dist/gods.js'});
const jobs=[['g1',0,24,8,'gods'],['g2',24,48,8,'gods'],['g3',48,72,8,'gods'],['g4',72,87,8,'gods'],['s1',0,16,4,'snipers',300]];
for(const [n,...a] of jobs){if(process.argv[2]&&!process.argv[2].includes(n))continue;const t=await page.evaluate(a=>go(...a),a);console.log(n,t);await page.locator('canvas').screenshot({path:path.join(OUT,`${n}.png`)});}
await close();
