let guests=[];
let tables=[];
let wait=[];
let tableCount=2;
let seatsPerTable=2;

function parseGuests(){
  return document.getElementById('guestNames').value.split(/\r?\n/).map(s=>s.trim()).filter(Boolean);
}
function arrange(){
  guests=parseGuests();
  tableCount=Math.max(1,Number(document.getElementById('tableCount').value)||1);
  seatsPerTable=Math.max(1,Number(document.getElementById('seatsPerTable').value)||1);
  const capacity=tableCount*seatsPerTable;
  tables=Array.from({length:tableCount},(_,i)=>guests.slice(i*seatsPerTable,i*seatsPerTable+seatsPerTable));
  wait=guests.slice(capacity);
  render();
}
function seatPosition(index,total){
  const angle=(Math.PI*2*index/total)-Math.PI/2;
  const radius=total<=4?62:70;
  return {left:50+Math.cos(angle)*radius/170*100+'%',top:50+Math.sin(angle)*radius/170*100+'%'};
}
function render(){
  const host=document.getElementById('tables');host.replaceChildren();
  tables.forEach((seats,t)=>{
    const box=document.createElement('div');box.className='table';
    const circle=document.createElement('div');circle.className='table-circle';
    seats.forEach((name,s)=>{
      const pos=seatPosition(s,seats.length);
      const seat=document.createElement('button');
      seat.type='button';seat.className='seat';seat.style.left=pos.left;seat.style.top=pos.top;
      seat.setAttribute('aria-label',`${name}, โต๊ะ ${t+1} ที่นั่ง ${s+1}`);
      seat.innerHTML=`<span class="seat-name">${escapeHtml(name)}</span><span class="seat-number">ที่นั่ง ${s+1}</span>`;
      seat.dataset.name=name;
      seat.addEventListener('click',()=>selectGuest(name));
      circle.appendChild(seat);
    });
    box.appendChild(circle);host.appendChild(box);
  });
  const waitHost=document.getElementById('waitList');waitHost.replaceChildren();
  wait.forEach(name=>{
    const chip=document.createElement('button');chip.type='button';chip.className='wait-name';chip.textContent=name;
    chip.addEventListener('click',()=>selectGuest(name));waitHost.appendChild(chip);
  });
  document.getElementById('waitCount').textContent=wait.length;
  document.getElementById('seatSummary').textContent=`${tables.flat().filter(Boolean).length}/${tableCount*seatsPerTable} ที่นั่ง`;
  updateGuestOptions();
}
function escapeHtml(s){
  return s.replace(/[&<>"']/g,c=>{
    if(c==='&')return '&amp;';
    if(c==='<' )return '&lt;';
    if(c==='>')return '&gt;';
    if(c==='\"')return '&quot;';
    return '&#39;';
  });
}
function updateGuestOptions(){
  const all=[...guests];
  ['firstGuest','secondGuest'].forEach(id=>{
    const sel=document.getElementById(id),old=sel.value;sel.replaceChildren();
    all.forEach(name=>{const o=document.createElement('option');o.value=name;o.textContent=name;sel.appendChild(o);});
    if(all.includes(old))sel.value=old;
  });
}
function selectGuest(name){
  const first=document.getElementById('firstGuest'),second=document.getElementById('secondGuest');
  if(!first.value||first.value===name)first.value=name;
  else if(!second.value||second.value===name)second.value=name;
  else second.value=name;
}
function findLocations(name){
  const locations=[];
  tables.forEach((seats,t)=>seats.forEach((n,s)=>{if(n===name)locations.push({type:'seat',table:t,seat:s,name:name});}));
  if(wait.includes(name))locations.push({type:'wait',name});
  return locations;
}
function swapGuests(a,b){
  if(!a||!b||a===b)return;
  let aSeat=findLocations(a).find(x=>x.type==='seat');
  let bSeat=findLocations(b).find(x=>x.type==='seat');
  let aWait=wait.includes(a),bWait=wait.includes(b);
  if(aSeat&&bSeat){const tmp=tables[aSeat.table][aSeat.seat];tables[aSeat.table][aSeat.seat]=tables[bSeat.table][bSeat.seat];tables[bSeat.table][bSeat.seat]=tmp;}
  else if(aSeat&&bWait){const wi=wait.indexOf(b);wait[wi]=a;tables[aSeat.table][aSeat.seat]=b;}
  else if(aWait&&bSeat){const wi=wait.indexOf(a);wait[wi]=b;tables[bSeat.table][bSeat.seat]=a;}
  else {const ai=wait.indexOf(a),bi=wait.indexOf(b);if(ai>=0&&bi>=0)[wait[ai],wait[bi]]=[wait[bi],wait[ai]];}
  render();
}
document.getElementById('planSeats').addEventListener('click',arrange);
document.getElementById('swapGuests').addEventListener('click',()=>{
  swapGuests(document.getElementById('firstGuest').value,document.getElementById('secondGuest').value);
});
window.SeatingPlanner={arrange,swapGuests,getTables:()=>tables,getWaitlist:()=>wait,findLocations};
arrange();
