import {THREE,partsToGroup} from './lib.js';
const C={Grass:'6CC24A',Sand:'F6DFA0',Rock:'8A7F78',Limestone:'E6DFCB',Pavement:'EFE7D3',Snow:'F4FBFF',Ice:'9FDDF7',Glacier:'BFE8FA',Basalt:'2B2230',Slate:'4A3A55',CrackedLava:'FF5A1F',Sandstone:'D9A45B',Cobblestone:'CBB994',WoodPlanks:'B98A56',LeafyGrass:'4FA83D'};
let S,R;
window.load=async(w,h)=>{const d=await (await fetch('/tests/out/world.json')).json();window.places=d.places;
 S=new THREE.Scene();S.background=new THREE.Color(0x9fd4f5);S.fog=new THREE.Fog(0xbfe2f5,700,2600);
 S.add(new THREE.HemisphereLight(0xffffff,0x9aa088,1.7));const l=new THREE.DirectionalLight(0xfff2d6,2.6);l.position.set(500,900,600);l.castShadow=true;l.shadow.mapSize.set(4096,4096);Object.assign(l.shadow.camera,{left:-1100,right:1100,top:1100,bottom:-1100,near:10,far:3000});l.shadow.bias=-0.002;S.add(l);
 const n=d.n,g=new THREE.PlaneGeometry(2000,2000,n-1,n-1);g.rotateX(-Math.PI/2);const p=g.attributes.position,col=new Float32Array(n*n*3),c=new THREE.Color();
 for(let j=0;j<n;j++)for(let i=0;i<n;i++){const k=j*n+i,s=i*n+j;p.setY(k,d.h[s]);c.set('#'+(C[d.m[s]]||'ff00ff'));col.set([c.r,c.g,c.b],k*3);}
 g.setAttribute('color',new THREE.BufferAttribute(col,3));g.computeVertexNormals();const t=new THREE.Mesh(g,new THREE.MeshStandardMaterial({vertexColors:true,roughness:.95}));t.receiveShadow=t.castShadow=true;S.add(t);
 const w1=new THREE.Mesh(new THREE.PlaneGeometry(6000,6000),new THREE.MeshStandardMaterial({color:0x1FB5D6,transparent:true,opacity:.75,roughness:.15}));w1.rotation.x=-Math.PI/2;S.add(w1);
 for(const [x,y,z,r] of d.sky){const a=new THREE.Mesh(new THREE.ConeGeometry(r,r*.95,28),new THREE.MeshStandardMaterial({color:0x9a8f84}));a.rotation.x=Math.PI;a.position.set(x,y-6-r*.47,z);S.add(a);const b=new THREE.Mesh(new THREE.CylinderGeometry(r,r,6,28),new THREE.MeshStandardMaterial({color:0x4FA83D}));b.position.set(x,y-3,z);b.receiveShadow=true;S.add(b);}
 S.add(partsToGroup(d.parts.concat(window.extra||[])));
 R=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});R.shadowMap.enabled=true;R.setSize(w,h);document.body.innerHTML='';document.body.appendChild(R.domElement);};
window.view=(px,py,pz,tx,ty,tz,fov=60)=>{const c=new THREE.PerspectiveCamera(fov,R.domElement.width/R.domElement.height,.5,5000);c.position.set(px,py,pz);c.lookAt(tx,ty,tz);R.render(S,c);};

// camera given in a building's own space (front door at -Z), see Config/Places
window.viewIn=(id,a,b,fov)=>{const [x,y,z,t]=window.places[id],r=t*Math.PI/180,c=Math.cos(r),s=Math.sin(r);const w=p=>[x+p[0]*c+p[2]*s,y+p[1],z-p[0]*s+p[2]*c];view(...w(a),...w(b),fov||70);};
