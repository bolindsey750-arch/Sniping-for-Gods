import path from 'path';import {open,OUT} from './shot.mjs';
const {page,close}=await open(1600,1000);await page.addScriptTag({url:'/tools/preview/dist/gods.js'});
const jobs=[['bosses',0,6,3,'bosses',520],['z1',0,8,4,'gods',400],['z2',44,52,4,'gods',400],['z3',84,92,4,'gods',400],['g1',0,24,8,'gods'],['g2',24,48,8,'gods'],['g3',48,72,8,'gods'],['g4',72,96,8,'gods'],['g5',96,106,8,'gods'],['s1',0,16,4,'snipers',300]];
for(const [n,...a] of jobs){if(process.argv[2]&&!process.argv[2].split(',').includes(n))continue;const t=await page.evaluate(a=>go(...a),a);console.log(n,t);await page.locator('canvas').screenshot({path:path.join(OUT,`${n}.png`)});}
await close();
