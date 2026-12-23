import {THREE,partsToGroup} from './lib.js';
// Lays out a dumped Roblox GUI tree with Roblox's rules and draws it with HTML.
const rgb=(c,a=1)=>`rgba(${c.map(x=>Math.round(x*255)).join(',')},${a})`;
const cv=document.createElement('canvas').getContext('2d');
const FONT="'Fredoka One','Fredoka','Baloo 2','Noto Color Emoji',sans-serif";
const ff=new FontFace('Fredoka One',"url(/tools/preview/node_modules/@fontsource/fredoka-one/files/fredoka-one-latin-400-normal.woff2)");ff.load().then(f=>document.fonts.add(f));
const norm=o=>{if(!Array.isArray(o.k))o.k=[];if(o.parts&&!Array.isArray(o.parts))o.parts=[];if(o.tr&&!Array.isArray(o.tr))o.tr=null;o.k.forEach(norm);return o;};
let R;
function icon(o,w,h){w=Math.max(4,Math.round(w));h=Math.max(4,Math.round(h));if(!R){R=new THREE.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});}
 R.setSize(w,h);const s=new THREE.Scene();s.add(new THREE.HemisphereLight(0xffffff,0x99a0b0,o.dark?.9:2.3));const l=new THREE.DirectionalLight(0xffffff,o.dark?.5:1.8);l.position.set(-4,8,-9);s.add(l);s.add(partsToGroup(o.parts,false));
 const c=new THREE.PerspectiveCamera(30,w/h,.1,300),f=o.cam;const m=new THREE.Matrix4();m.set(f[3],f[4],f[5],f[0],f[6],f[7],f[8],f[1],f[9],f[10],f[11],f[2],0,0,0,1);c.matrixAutoUpdate=false;c.matrix.copy(m);c.matrixWorldNeedsUpdate=true;R.render(s,c);return R.domElement.toDataURL();}
const find=(o,c)=>o.k.find(x=>x.c===c);
const strip=t=>t.replace(/<[^>]+>/g,'');
function measure(o,s){cv.font=`400 ${o.TextSize*s}px ${FONT}`;const ls=strip(o.Text||'').split('\n');return [Math.max(...ls.map(l=>cv.measureText(l).width))+2,ls.length*o.TextSize*s*1.2];}
window.issues=[];
function sizeOf(o,pw,ph,s){const sc=find(o,'UIScale');const own=sc?sc.s:1;let w=(pw*o.size[0]+o.size[1]*s)*own,h=(ph*o.size[2]+o.size[3]*s)*own;const S=s*own;
 if(o.auto&&o.auto!=='None'){const pad=find(o,'UIPadding');let cw=0,ch=0;if(o.Text)[cw,ch]=measure(o,S);
  const kids=o.k.filter(k=>k.size&&k.Visible!==false);const li=find(o,'UIListLayout');let ax=0,ay=0;kids.forEach((k,i)=>{const [a,b]=sizeOf(k,w,h,S);if(li&&li.dir==='Vertical'){ax=Math.max(ax,a);ay+=b+(i?li.gap*S:0);}else{ax=Math.max(ax,a);ay=Math.max(ay,b);}});
  cw=Math.max(cw,ax);ch=Math.max(ch,ay);if(pad){cw+=(pad.p[0]+pad.p[1])*S;ch+=(pad.p[2]+pad.p[3])*S;}
  if(o.auto.includes('X'))w=Math.max(w,cw);if(o.auto.includes('Y'))h=Math.max(h,ch);}
 const ar=find(o,'UIAspectRatioConstraint');if(ar){if(w/h>ar.ar)w=h*ar.ar;else h=w/ar.ar;}
 return [w,h,S];}
function draw(o,box,parent,s,z){ // box: x,y,w,h of parent content, in parent-element coordinates
 if(o.Visible===false)return null;
 let [w,h,S]=o._fixed||sizeOf(o,box.w,box.h,s);
 let x,y;if(o._at){[x,y]=o._at;}else{x=box.x+box.w*o.pos[0]+o.pos[1]*s-o.anchor[0]*w;y=box.y+box.h*o.pos[2]+o.pos[3]*s-o.anchor[1]*h;}
 const e=document.createElement('div');Object.assign(e.style,{position:'absolute',left:x+'px',top:y+'px',width:w+'px',height:h+'px',zIndex:o.ZIndex||1,isolation:'isolate',boxSizing:'border-box'});
 if(o.Rotation)e.style.transform=`rotate(${o.Rotation}deg)`;
 const g=find(o,'UIGradient'),cr=find(o,'UICorner');const st=o.k.filter(k=>k.c==='UIStroke'&&k.en!==false);
 let rad=0;if(cr){rad=Math.min(w,h)*cr.r[0]+cr.r[1]*S;rad=Math.min(rad,Math.min(w,h)/2);}
 const a=1-(o.BackgroundTransparency??0);
 const bg=document.createElement('div');Object.assign(bg.style,{position:'absolute',inset:0,borderRadius:rad+'px',opacity:a});
 if(g&&a>0){const stops=(g.tr&&g.tr.length>1?g.tr.map(t=>`${rgb(o.bg,1-t[1])} ${t[0]*100}%`):g.stops.map(k=>`${rgb([k[1]*o.bg[0],k[2]*o.bg[1],k[3]*o.bg[2]])} ${k[0]*100}%`)).join(',');bg.style.background=`linear-gradient(${90+g.rot}deg,${stops})`;}
 else bg.style.background=rgb(o.bg);
 if(a>0)e.appendChild(bg);
 const bs=st.find(k=>k.mode==='Border');if(bs){const b=document.createElement('div');const t=bs.t*S;Object.assign(b.style,{position:'absolute',inset:0,borderRadius:rad+'px',boxShadow:`0 0 0 ${t}px ${rgb(bs.col,1-(bs.a||0))}`});e.appendChild(b);}
 if(o.c==='ViewportFrame'){const im=new Image();im.src=icon(o,w,h);Object.assign(im.style,{position:'absolute',left:0,top:0,width:w+'px',height:h+'px'});e.appendChild(im);}
 if(o.Text){const t=document.createElement('div');const cs=st.find(k=>k.mode==='Contextual');
  Object.assign(t.style,{position:'absolute',inset:0,display:'flex',fontFamily:FONT,fontSize:o.TextSize*S+'px',lineHeight:1.12,color:rgb(o.tc,1-(o.TextTransparency||0)),whiteSpace:o.TextWrapped?'pre-wrap':'pre',justifyContent:{Left:'flex-start',Center:'center',Right:'flex-end'}[o.xa],textAlign:o.xa.toLowerCase(),alignItems:{Top:'flex-start',Center:'center',Bottom:'flex-end'}[o.ya]});
  if(cs){t.style.webkitTextStroke=cs.t*2*S+'px '+rgb(cs.col);t.style.paintOrder='stroke fill';}
  const sp=document.createElement('span');sp.innerHTML=o.RichText?o.Text.replace(/<font color="([^"]+)">/g,'<span style="color:$1">').replace(/<font size="(\d+)">/g,'<span>').replace(/<\/font>/g,'</span>').replace(/\n/g,'<br>'):o.Text.replace(/&/g,'&amp;').replace(/</g,'&lt;');
  t.appendChild(sp);e.appendChild(t);
  // overflow check
  const [mw]=measure(o,S);if(!o.TextWrapped&&mw>w+3&&o.auto==='None')window.issues.push(`cut: "${strip(o.Text).slice(0,40)}" ${Math.round(mw)}>${Math.round(w)}`);
  if(o.TextWrapped){cv.font=`400 ${o.TextSize*S}px ${FONT}`;let lines=0;for(const para of strip(o.Text).split('\n')){let l='';lines++;for(const wd of para.split(' ')){const n=l?l+' '+wd:wd;if(cv.measureText(n).width>w&&l){lines++;l=wd;}else l=n;}}if(lines*o.TextSize*S*1.05>h+4)window.issues.push(`tall: "${strip(o.Text).slice(0,40)}" ${lines} lines in ${Math.round(h)}px`);}
 }
 parent.appendChild(e);
 // children
 const pad=find(o,'UIPadding');const c={x:0,y:0,w,h};if(pad){c.x=pad.p[0]*S;c.y=pad.p[2]*S;c.w-=(pad.p[0]+pad.p[1])*S;c.h-=(pad.p[2]+pad.p[3])*S;}
 let kids=o.k.filter(k=>k.size&&k.Visible!==false);
 const li=find(o,'UIListLayout'),gr=find(o,'UIGridLayout');
 if(li){kids.sort((p,q)=>(p.LayoutOrder||0)-(q.LayoutOrder||0));const sz=kids.map(k=>sizeOf(k,c.w,c.h,S));const V=li.dir==='Vertical';const tot=sz.reduce((q,t)=>q+t[V?1:0],0)+li.gap*S*Math.max(0,kids.length-1);
  let cur=V?({Top:0,Center:(c.h-tot)/2,Bottom:c.h-tot}[li.va]||0):({Left:0,Center:(c.w-tot)/2,Right:c.w-tot}[li.ha]||0);
  kids.forEach((k,i)=>{const [kw,kh]=sz[i];k._at=V?[c.x+({Left:0,Center:(c.w-kw)/2,Right:c.w-kw}[li.ha]),c.y+cur]:[c.x+cur,c.y+({Top:0,Center:(c.h-kh)/2,Bottom:c.h-kh}[li.va]||0)];cur+=(V?kh:kw)+li.gap*S;});
  if(!V&&tot>c.w+4)window.issues.push(`row too wide in ${o.Name}: ${Math.round(tot)}>${Math.round(c.w)}`);}
 if(gr){kids.sort((p,q)=>(p.LayoutOrder||0)-(q.LayoutOrder||0));const cw=gr.cell[1]*S,ch=gr.cell[3]*S,gx=gr.gap[1]*S,gy=gr.gap[3]*S;const n=Math.max(1,Math.floor((c.w+gx+.5)/(cw+gx)));kids.forEach((k,i)=>{k._fixed=[cw,ch,S];k._at=[c.x+(i%n)*(cw+gx),c.y+Math.floor(i/n)*(ch+gy)];});
  const rows=Math.ceil(kids.length/n);if(!o.scroll&&rows*(ch+gy)-gy>c.h+6)window.issues.push(`grid overflows ${o.Name}: ${Math.round(rows*(ch+gy))}>${Math.round(c.h)}`);}
 if(o.scroll||o.ClipsDescendants)e.style.overflow='hidden';
 kids.forEach((k,i)=>draw(k,c,e,S,i));return e;}
window.show=async(name)=>{window.issues=[];document.body.innerHTML='';const d=await (await fetch('/tests/out/ui/'+name+'.json')).json();
 const bgc=document.createElement('div');Object.assign(document.body.style,{background:'linear-gradient(#8fd0f5,#bfe6f7 45%,#f0dca0 46%,#e8cd86)',overflow:'hidden'});
 await document.fonts.load("20px 'Fredoka One'");
 const root=document.createElement('div');Object.assign(root.style,{position:'absolute',left:0,top:0,width:d.w+'px',height:d.h+'px',overflow:'hidden'});document.body.appendChild(root);
 const kids=norm(d.tree).k;kids.forEach(k=>draw(k,{x:0,y:0,w:d.w,h:d.h},root,1,1));
 await new Promise(r=>setTimeout(r,250));return [...new Set(window.issues)];};
