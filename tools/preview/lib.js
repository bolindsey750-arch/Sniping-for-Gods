import * as THREE from 'three';
export {THREE};
const geo={};
geo.Block=new THREE.BoxGeometry(1,1,1);
geo.Ball=geo.Ellipsoid=new THREE.SphereGeometry(.5,18,14);
{const g=new THREE.CylinderGeometry(.5,.5,1,22);g.rotateZ(Math.PI/2);geo.Cylinder=g;}
{ // Roblox wedge: slope faces -Z/up; full height at +Z
 const v=[[-.5,-.5,-.5],[.5,-.5,-.5],[-.5,-.5,.5],[.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]];
 const f=[[0,1,3],[0,3,2],[2,3,5],[2,5,4],[0,4,5],[0,5,1],[0,2,4],[1,5,3]];
 const p=[];f.forEach(t=>t.forEach(i=>p.push(...v[i])));
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(p,3));g.computeVertexNormals();geo.Wedge=geo.Corner=g;}
export function partsToGroup(parts,shadow=true){
 const buckets={};
 for(const p of parts){const neon=p.m==='Neon';const k=p.s+'|'+neon+'|'+(p.a>0.02?p.a.toFixed(2):0)+'|'+(p.m==='Metal'||p.m==='Glass'||p.m==='Ice'?'g':'');(buckets[k]=buckets[k]||[]).push(p);}
 const g=new THREE.Group();const m=new THREE.Matrix4(),sc=new THREE.Matrix4(),col=new THREE.Color();
 for(const k in buckets){const ps=buckets[k];const [s,neon,a,gl]=k.split('|');
  const mat=neon==='true'?new THREE.MeshBasicMaterial({}):new THREE.MeshStandardMaterial({roughness:gl?.35:.75,metalness:gl?.15:0,side:THREE.DoubleSide});
  if(+a>0){mat.transparent=true;mat.opacity=1-+a;}
  const im=new THREE.InstancedMesh(geo[s]||geo.Block,mat,ps.length);
  ps.forEach((p,i)=>{const f=p.f;m.set(f[3],f[4],f[5],f[0],f[6],f[7],f[8],f[1],f[9],f[10],f[11],f[2],0,0,0,1);
   sc.makeScale(p.z[0],p.z[1],p.z[2]);m.multiply(sc);im.setMatrixAt(i,m);
   col.setRGB(p.c[0],p.c[1],p.c[2],THREE.SRGBColorSpace);im.setColorAt(i,col);});
  im.castShadow=shadow&&neon!=='true';im.receiveShadow=shadow;im.frustumCulled=false;g.add(im);}
 return g;}
