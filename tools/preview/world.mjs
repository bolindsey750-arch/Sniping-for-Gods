import path from 'path';import {open,OUT} from './shot.mjs';
const {page,close}=await open(960,540);await page.addScriptTag({url:'/tools/preview/dist/world.js'});await page.evaluate(async()=>{window.extra=await (await fetch('/tests/out/base.json')).json();await load(960,540);});
const V={avenue:[0,42,-10,0,22,120],base:[-20,34,92,-80,24,56],base2:[-34,60,20,-80,24,64],shops:[0,16,712,0,10,640,75],pier:[-20,20,900,-60,4,950],over:[0,900,1500,0,0,0,55],beach:[60,45,860,-20,15,640],plaza:[70,60,60,0,20,-70],desert:[400,70,240,640,40,340],frozen:[430,75,-190,610,45,-320],under:[-400,60,-120,-680,30,-255],olymp:[170,120,-180,0,150,-560],temple:[60,305,-440,0,285,-565],sky:[-470,370,520,-570,350,370],spawn:[0,18,735,0,12,640,70]};
// inside and outside every building: [place, camera, target, fov]
const B={tides_out:['tides',[-50,40,-85],[0,12,0]],tides_in:['tides',[0,7,-30],[0,9,20],85],tides_up:['tides',[24,19,20],[-10,2,-8],85],galleon_out:['galleon',[-55,30,-30],[0,14,0]],galleon_in:['galleon',[-3,7,-24],[2,4,20],85],light_out:['lighthouse',[-50,40,-50],[0,34,0]],light_in:['lighthouse',[0,5,-9],[0,14,6],95],
pyr_out:['pyramid',[-60,50,-150],[0,25,0]],pyr_in:['pyramid',[0,8,-48],[0,10,30],85],pyr_up:['pyramid',[-38,22,36],[20,2,-20],85],tomb_out:['tomb',[-40,40,-90],[0,12,0]],tomb_in:['tomb',[0,7,-22],[10,5,10],90],
castle_out:['castle',[-70,70,-150],[0,25,0]],castle_yard:['castle',[-30,10,-52],[10,16,0],85],castle_in:['castle',[0,8,-9],[0,14,45],90],castle_up:['castle',[33,24,38],[-20,6,0],85],castle_side:['castle',[-22,8,-8],[-38,12,24],90],igloo:['castle',[-40,8,-60],[-40,5,-90],70],
skull_out:['skull',[-45,40,-110],[0,28,0]],skull_in:['skull',[0,8,-38],[0,14,30],90],skull_eye:['skull',[10,22,-20],[16,21,-42],80],judge_out:['judgement',[-40,34,-60],[0,10,0]],judge_in:['judgement',[0,7,-15],[0,8,12],90],crypt:['crypt1',[-16,12,-26],[0,5,0]],crypt_in:['crypt1',[0,6,-8],[0,3,6],85],nyx_out:['nyxtower',[-45,40,-60],[0,32,0]],nyx_in:['nyxtower',[0,5,-8],[0,16,5],95],
col_out:['colosseum',[-60,60,-120],[0,14,0]],col_in:['colosseum',[0,8,-34],[0,12,30],90],col_up:['colosseum',[40,42,-20],[-10,4,8],80],
obs_out:['observatory',[-50,40,-90],[0,22,0]],obs_in:['observatory',[0,8,-29],[0,14,20],90],lib_out:['library',[-40,30,-60],[0,14,0]],lib_in:['library',[0,7,-14],[0,12,12],95]};
const only=process.argv.slice(2);
for(const k in V){if(only.length&&!only.includes(k))continue;await page.evaluate(v=>view(...v),V[k]);await page.locator('canvas').screenshot({path:path.join(OUT,`world_${k}.png`)});}
for(const k in B){if(only.length&&!only.includes(k)&&!only.includes('buildings'))continue;await page.evaluate(v=>viewIn(...v),B[k]);await page.locator('canvas').screenshot({path:path.join(OUT,`world_${k}.png`)});}
await close();
