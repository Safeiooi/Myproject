const GRID_SIZE = 8;
let tool = 'draw';
let selected = 0;
let ink = '#c74a4a';
let pixels = Array(GRID_SIZE * GRID_SIZE).fill(null);

const grid = document.getElementById('grid');
const preview = document.getElementById('preview');
const countEl = document.getElementById('filledCount');

function opaquePixelCount(pix=pixels) {
  return pix.filter(Boolean).length * 256;
}

function renderGrid() {
  grid.replaceChildren();
  for (let i=0;i<pixels.length;i++) {
    const cell=document.createElement('button');
    cell.type='button'; cell.className='pixel'; cell.setAttribute('role','gridcell');
    cell.setAttribute('aria-label',`แถว ${Math.floor(i/8)+1} คอลัมน์ ${(i%8)+1}`);
    if (pixels[i]) cell.style.background=pixels[i];
    cell.addEventListener('click',()=>paint(i));
    grid.appendChild(cell);
  }
  countEl.textContent=pixels.filter(Boolean).length;
  drawPreview();
}

function paint(i) {
  selected=i;
  pixels[i]=tool==='draw'?ink:null;
  renderGrid();
  grid.children[i].focus();
}

function drawPreview() {
  const ctx=preview.getContext('2d');
  ctx.clearRect(0,0,128,128);
  ctx.imageSmoothingEnabled=false;
  pixels.forEach((color,i)=>{
    if(color){ctx.fillStyle=color;ctx.fillRect((i%8)*16,Math.floor(i/8)*16,16,16);}
  });
}

function setTool(next) {
  tool=next;
  document.getElementById('drawTool').className=`tool${next==='draw'?' active':''}`;
  document.getElementById('eraseTool').className=`tool${next==='erase'?' active':''}`;
  document.getElementById('drawTool').setAttribute('aria-pressed',next==='draw');
  document.getElementById('eraseTool').setAttribute('aria-pressed',next==='erase');
}

document.getElementById('inkColor').addEventListener('input',e=>{
  ink=e.target.value;
  document.getElementById('inkName').textContent=ink.toUpperCase();
});
document.getElementById('drawTool').addEventListener('click',()=>setTool('draw'));
document.getElementById('eraseTool').addEventListener('click',()=>setTool('erase'));
document.getElementById('clearGrid').addEventListener('click',()=>{pixels.fill(null);renderGrid();});
grid.addEventListener('keydown',e=>{
  let next=selected;
  if(e.key==='ArrowRight') next=Math.min(63,selected+1);
  if(e.key==='ArrowLeft') next=Math.max(0,selected-1);
  if(e.key==='ArrowDown') next=Math.min(63,selected+8);
  if(e.key==='ArrowUp') next=Math.max(0,selected-8);
  if(e.key===' ') { e.preventDefault(); paint(selected); return; }
  if(next!==selected){e.preventDefault();selected=next;grid.children[selected].focus();}
});
document.getElementById('downloadPng').addEventListener('click',()=>{
  const out=document.createElement('canvas');out.width=128;out.height=128;
  const ctx=out.getContext('2d');ctx.clearRect(0,0,128,128);ctx.imageSmoothingEnabled=false;
  pixels.forEach((color,i)=>{if(color){ctx.fillStyle=color;ctx.fillRect((i%8)*16,Math.floor(i/8)*16,16,16);}});
  const a=document.createElement('a');a.download='pixel-stamp.png';a.href=out.toDataURL('image/png');a.click();
});
window.PixelStamp={getPixels:()=>pixels,paint:(i,c)=>{pixels[i]=c||ink;renderGrid();},erase:i=>{pixels[i]=null;renderGrid();},opaquePixelCount};
renderGrid();
