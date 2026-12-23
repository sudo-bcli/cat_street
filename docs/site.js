const $ = s => document.querySelector(s);
const glyph = {
 C:[15,16,16,16,16,16,15], A:[14,17,17,31,17,17,17],
 T:[31,4,4,4,4,4,4], S:[15,16,16,14,1,1,30],
 R:[30,17,17,30,20,18,17], E:[31,16,16,30,16,16,31]
};
['CAT','STREET'].forEach((word,y)=>[...word].forEach((letter,x)=>{
 let d='';
 glyph[letter].forEach((row,j)=>{
  for(let i=0;i<5;i++) if(row & (16>>i)) d+='M'+(x*6+i)+' '+(y*8+j)+'h1v1h-1z';
 });
 const path=document.createElementNS('http://www.w3.org/2000/svg','path');
 path.setAttribute('d',d);
 path.setAttribute('fill',y?'#ffa552':'#fff5df');
 $('#title').append(path);
}));
const worlds=[
 ['street.png','街头','Street','在条纹遮阳棚上发射信封，赚取双倍能量。','Fire from the striped awnings for double power.'],
 ['sky.webp','天空','Sky','离开地面，在云层中上下飞行。','Leave the pavement and weave through the clouds.'],
 ['orbit.webp','轨道','Orbit','飞越云顶，在星球上空迎战敌猫。','Face the cats in orbit high above the clouds.'],
 ['cavern.webp','洞穴','Cavern','戴上头灯，在地底的平台之间跳跃。','Light the way with your headlamp underground.'],
 ['asia.webp','亚洲','Asia','穿过地心，在倒转的世界继续投递。','Emerge on the other side of Earth, upside down.']
];
const controls=[
 ['A / D · ← / →','左右移动','Move'],
 ['Space × 2','跳跃、空中再跳','Jump, then jump in midair'],
 ['S / ↓','穿过平台下落','Drop through a platform'],
 ['W / S · ↑ / ↓','飞行时升降','Fly up or down'],
 ['J / Z','按住连发信封','Hold to fire envelopes'],
 ['鼠标左键','按住瞄准并射击','Hold to aim and fire','Left click'],
 ['P / Esc','暂停或继续','Pause or resume'],
 ['B','切换舒适模式','Toggle Calm View'],
 ['M','开关音乐','Toggle music']
];
const labels=[...document.querySelectorAll('[data-en]')];
labels.forEach(el=>el.dataset.zh=el.textContent);
let en=!navigator.language.startsWith('zh'), active=0;
try { en=JSON.parse(localStorage.getItem('cat-street-en')??String(en)); } catch {}
function scene(i){
 active=i;
 const w=worlds[i];
 $('#full').href=$('#shot').src='screenshots/'+w[0];
 $('#shot').alt=w[en?2:1]+' · '+w[en?4:3];
 $('#count').textContent='0'+(i+1)+' / 05';
 $('.caption').textContent=w[en?4:3];
 [...$('.tabs').children].forEach((b,j)=>b.setAttribute('aria-pressed',i===j));
}
function render(){
 document.documentElement.lang=en?'en':'zh-CN';
 labels.forEach(el=>el.textContent=el.dataset[en?'en':'zh']);
 $('#lang').textContent=en?'简体中文':'English';
 $('.tabs').replaceChildren(...worlds.map((w,i)=>{
  const b=document.createElement('button');
  b.textContent=w[en?2:1];
  b.onclick=()=>scene(i);
  return b;
 }));
 $('#keys').innerHTML=controls.map(k=>'<div><dt><kbd>'+(en&&k[3]||k[0])+'</kbd></dt><dd>'+k[en?2:1]+'</dd></div>').join('');
 scene(active);
}
$('#lang').onclick=()=>{
 en=!en;
 try {localStorage.setItem('cat-street-en',JSON.stringify(en))} catch {}
 render();
};
render();
