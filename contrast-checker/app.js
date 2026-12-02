function normalizeHex(value){
  let v=value.trim();
  if(!v.startsWith('#')) v='#'+v;
  return /^#[0-9A-Fa-f]{6}$/.test(v)?v.toUpperCase():null;
}
function hexToRgb(hex){
  const n=parseInt(hex.slice(1),16);
  return [(n>>16)&255,(n>>8)&255,n&255];
}
function luminance(hex){
  const rgb=hexToRgb(hex).map(v=>{v/=255;return v<=0.04045?v/12.92:Math.pow((v+0.055)/1.055,2.4);});
  return 0.2126*rgb[0]+0.7152*rgb[1]+0.0722*rgb[2];
}
function contrastRatio(a,b){
  const x=luminance(a),y=luminance(b);
  return (Math.max(x,y)+0.05)/(Math.min(x,y)+0.05);
}
function update(){
  const text=normalizeHex(document.getElementById('textHex').value);
  const bg=normalizeHex(document.getElementById('bgHex').value);
  document.getElementById('textError').textContent=text?'':'กรอก HEX 6 หลัก เช่น #777777';
  document.getElementById('bgError').textContent=bg?'':'กรอก HEX 6 หลัก เช่น #FFFFFF';
  if(!text||!bg)return;
  document.getElementById('textColor').value=text.toLowerCase();
  document.getElementById('bgColor').value=bg.toLowerCase();
  const preview=document.getElementById('preview');
  preview.style.color=text; preview.style.background=bg;
  const ratio=contrastRatio(text,bg);
  document.getElementById('ratio').textContent=ratio.toFixed(2);
  setResult('normalResult',ratio>=4.5);
  setResult('largeResult',ratio>=3);
}
function setResult(id,pass){
  const el=document.getElementById(id);el.className=`badge ${pass?'pass':'fail'}`;el.textContent=pass?'ผ่าน':'ต้องปรับ';
}
function bindHex(hexId,colorId){
  document.getElementById(hexId).addEventListener('input',update);
  document.getElementById(colorId).addEventListener('input',e=>{
    document.getElementById(hexId).value=e.target.value.toUpperCase();update();
  });
}
bindHex('textHex','textColor');bindHex('bgHex','bgColor');
document.getElementById('swapColors').addEventListener('click',()=>{
  const t=document.getElementById('textHex'),b=document.getElementById('bgHex');
  const old=t.value;t.value=b.value;b.value=old;update();
});
window.ContrastChecker={normalizeHex,hexToRgb,luminance,contrastRatio};
update();
