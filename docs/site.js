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
// The two captures for each world use the matching in-game HUD language.
const worlds = [
 ['street', '街头', 'Street', '站在条纹遮阳棚上击败猫咪，获得双倍能量。', 'Defeat cats from the striped awnings for double power.'],
 ['sky', '天空', 'Sky', '飞进云层，上下移动，躲开彩虹猫。', 'Weave through the clouds to dodge the rainbow cat.'],
 ['orbit', '宇宙', 'Orbit', '飞过带环的星球，留意迎面而来的陨石。', 'Fly past a ringed planet and watch for incoming meteors.'],
 ['cavern', '洞穴', 'Cavern', '借着头灯的光，在地底的矿车和平台间跳跃。', 'Light the way between mine carts and platforms with your headlamp.'],
 ['asia', '亚洲', 'Asia', '穿过地心，倒立着在屋檐间继续送信。', 'Come out upside down in Asia and hop across the rooftops.']
];
// Use plain text for key names and actions. The fourth field localizes a key label.
const controls = [
 ['Space', '开始游戏或确认菜单选项', 'Start the game or confirm a menu choice'],
 ['1 / 2 / 3', '接单（简单 / 困难 / 挑战）', 'Accept Easy, Hard or Challenge'],
 ['A / D · ← / →', '左右移动', 'Move left or right'],
 ['Space / W / ↑ / Enter', '跳跃，空中再按一次二段跳', 'Jump, then press again to double-jump'],
 ['S / ↓', '穿过平台下落', 'Drop through a platform'],
 ['W / S · ↑ / ↓', '在天空和宇宙中升降', 'Fly up or down in Sky and Orbit'],
 ['J / Z', '按住连发信封', 'Hold to fire envelopes'],
 ['鼠标左键', '按住并移动鼠标，瞄准射击', 'Hold to aim and fire', 'Left mouse button'],
 ['P / Esc', '暂停或继续', 'Pause or resume'],
 ['M', '开关音乐', 'Toggle music'],
 ['方向键 / WASD / Tab', '切换菜单选项', 'Navigate menus', 'Arrow keys / WASD / Tab'],
 ['Enter', '确认选择，结算时继续接单或重试', 'Confirm, continue after delivery or retry after defeat'],
 ['Esc', '返回上级菜单', 'Go back in menus']
];
const labels = [...document.querySelectorAll('[data-en]')];
labels.forEach(el => el.dataset.zh = el.textContent);
let en = !navigator.language.startsWith('zh'), active = 0;
try {
 const saved = localStorage.getItem('cat-street-en');
 if (saved !== null) en = saved === 'true';
} catch { /* The language switch still works without browser storage. */ }

function scene(i) {
 active = i;
 const w = worlds[i];
 const caption = w[en ? 4 : 3];
 const image = 'screenshots/' + w[0] + (en ? '' : '-zh') + '.webp?v=1.0.0';
 $('#full').href = $('#shot').src = image;
 $('#shot').alt = w[en ? 2 : 1] + ' · ' + caption;
 $('#count').textContent = [i + 1, worlds.length].map(n => String(n).padStart(2, '0')).join(' / ');
 $('.caption').textContent = caption;
 [...$('.tabs').children].forEach((button, j) => button.setAttribute('aria-pressed', i === j));
}

function render() {
 document.documentElement.lang = en ? 'en' : 'zh-CN';
 document.title = (en ? 'Cat Street' : '猫猫街 · Cat Street') + ' v1.0.0 · bcli';
 $('h1').setAttribute('aria-label', en ? 'Cat Street' : '猫猫街 Cat Street');
 $('.tabs').setAttribute('aria-label', en ? 'Choose a world' : '选择世界');
 labels.forEach(el => el.textContent = el.dataset[en ? 'en' : 'zh']);
 $('#lang').textContent = en ? '简体中文' : 'English';
 $('#lang').lang = en ? 'zh-CN' : 'en';
 $('.tabs').replaceChildren(...worlds.map((w, i) => {
  const b = document.createElement('button');
  b.type = 'button';
  b.textContent = w[en ? 2 : 1];
  b.onclick = () => scene(i);
  return b;
 }));
 $('#keys').replaceChildren(...controls.map(([key, zh, english, enKey]) => {
  const row = document.createElement('div');
  const term = document.createElement('dt');
  const action = document.createElement('dd');
  term.appendChild(document.createElement('kbd')).textContent = en && enKey ? enKey : key;
  action.textContent = en ? english : zh;
  row.append(term, action);
  return row;
 }));
 scene(active);
}

$('#lang').onclick = () => {
 en = !en;
 try { localStorage.setItem('cat-street-en', JSON.stringify(en)); } catch {}
 render();
};
render();
