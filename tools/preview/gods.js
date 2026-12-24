import {THREE,partsToGroup} from './lib.js';
window.go=async(from,to,cols,kind,cell=200)=>{
 const d=await (await fetch('/tests/out/gods.json')).json();
 const list=d[kind].slice(from,to);const rows=Math.ceil(list.length/cols);
 const r=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(cols*cell,rows*cell);document.body.innerHTML='';document.body.appendChild(r.domElement);
 r.setScissorTest(true);r.autoClear=false;
 list.forEach((g,i)=>{const s=new THREE.Scene();s.background=new THREE.Color(0x8fc6ea);s.add(new THREE.HemisphereLight(0xffffff,0x8899aa,2.2));const l=new THREE.DirectionalLight(0xffffff,2);l.position.set(-4,8,-10);s.add(l);
  s.add(partsToGroup(g.parts,false));
  const cam=new THREE.PerspectiveCamera(30,1,.1,200);
  if(kind!=='snipers'){const k=g.scale;cam.position.set(-6*k,3*k,-21*k);cam.lookAt(0,.6*k,0);}else{cam.position.set(-9,3,-2.5);cam.lookAt(0,.4,-2.2);}
  const x=(i%cols)*cell,y=(rows-1-Math.floor(i/cols))*cell;r.setViewport(x,y,cell,cell);r.setScissor(x,y,cell,cell);r.render(s,cam);});
 return list.map(g=>g.id+':'+g.parts.length).join(' ');};
