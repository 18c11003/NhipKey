// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Preserve earlier course IDs. Each additional lesson practises a different
// statement, beginning with short phrases and building up to full sentences.
for(let section=0;section<10;section++) {
  const first=lessons.length;
  for(let i=0;i<20;i++) {
    const d=dialogues[200+section*20+i];
    const [line,vi]=d.cues[i%10];
    lessons.push([d.title+" "+(i+1),vi,line]);
  }
  tracks.push({first,end:lessons.length,name:dialogues[200+section*20].title,speed:40+section*4});
}
function initPace(r) {
  r.times=[];r.perFinger=fingers.map(()=>[0,0]);r.perSecond=[];
  r.course=page==="master" && r.label.startsWith("Bài ")?$("lesson").selectedIndex:null;
  r.best=state.training.ghosts[r.course];
  $("analysis").replaceChildren();showGhost(r);
}
function paceKey(r,c,correct) {
  const ms=Math.round(elapsed()*1000),sec=Math.floor(ms/1000);
  const n=c===" "?(fingerOf(r.text[r.pos-1]||"f")<5?5:4):fingerOf(c);
  if(n>=0) {
    r.perFinger[n][0]++;
    if(correct)r.perFinger[n][1]++;
  }
  if(correct) {
    if(r.course!==null)r.times.push(ms);
    if(sec<600)r.perSecond[sec]=(r.perSecond[sec]||0)+1;
  }
}
function showGhost(r) {
  const hide=!r.best||!$("ghost").checked;
  $("ghostLine").hidden=hide;
  if(hide)return;
  const ms=r.began===null?-1:elapsed()*1000;
  const n=r.best.filter(stamp=>stamp<=ms).length;
  $("ghostBar").value=n/r.text.length;
  const delta=r.hits-n;
  $("gap").textContent="Kỷ lục · "+n+"/"+r.text.length+" phím   ·   "+(delta>0?"Bạn dẫn "+delta:delta<0?"Bạn chậm "+(-delta):"Ngang nhau")+" phím";
}
function finishPace(result) {
  const r=round, total=Math.max(1,elapsed());
  if(r.course!==null && r.times.length===r.text.length && (!r.best||r.times.at(-1)<r.best.at(-1)))
    state.training.ghosts[r.course]=r.times;
  if (r.vocabulary) {
    const links=element("div","","controls");
    for (const term of r.vocabulary) links.append(button(term,()=>quickLookup(term)));
    $("detail").append(links);
  }
  const samples=Array.from({length:Math.min(600,Math.max(1,Math.floor(total)))},(_,i)=>r.perSecond[i]||0);
  const mean=samples.reduce((a,b)=>a+b,0)/samples.length;
  const sd=Math.sqrt(samples.reduce((n,v)=>n+(v-mean)**2,0)/samples.length);
  const stability=mean&&samples.length>1?Math.max(0,Math.round(100*(1-sd/mean)))+"%":"—";
  const graph=element("div","","rhythm"), peak=Math.max(1,...samples);
  samples.forEach((v,i)=>{
    const bar=element("progress","");bar.max=peak;bar.value=v;
    bar.title="Giây "+(i+1)+" · "+v+" phím đúng";graph.append(bar);
  });
  const fingersUsed=element("details","");
  fingersUsed.append(element("summary","Đúng / lượt theo ngón"));
  for (const [i,[count,hits]] of r.perFinger.entries()) if(count)
    fingersUsed.append(element("p",fingers[i]+" · "+hits+"/"+count+" · "+Math.round(60*hits/total)+" CPM","small"));
  $("analysis").replaceChildren(element("p","Raw "+Math.round(12*r.tries/total)+" WPM · "+Math.round(60*r.hits/total)+" CPM · Ổn định "+stability,"small"),graph,fingersUsed);
  if (r.course!==null) $("analysis").append(element("p","Chọn Luyện lại để đua với kỷ lục của bạn.","small"));
}
