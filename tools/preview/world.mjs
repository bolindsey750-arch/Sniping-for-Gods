import path from 'path';import {open,OUT} from './shot.mjs';
const {page,close}=await open(960,540);await page.addScriptTag({url:'/tools/preview/dist/world.js'});await page.evaluate(async()=>{window.extra=await (await fetch('/tests/out/base.json')).json();await load(960,540);});
const V={avenue:[0,42,-10,0,22,120],base:[-20,34,92,-80,24,56],base2:[-34,60,20,-80,24,64],shops:[0,16,712,0,10,640,75],pier:[-20,20,900,-60,4,950],over:[0,900,1500,0,0,0,55],beach:[60,45,860,-20,15,640],plaza:[70,60,60,0,20,-70],desert:[400,70,240,640,40,340],frozen:[430,75,-190,610,45,-320],under:[-400,60,-120,-680,30,-255],olymp:[170,120,-180,0,150,-560],temple:[60,305,-440,0,285,-565],sky:[-470,370,520,-570,350,370],spawn:[0,18,735,0,12,640,70]};
const only=process.argv.slice(2);
for(const k in V){if(only.length&&!only.includes(k))continue;await page.evaluate(v=>view(...v),V[k]);await page.locator('canvas').screenshot({path:path.join(OUT,`world_${k}.png`)});}
await close();
