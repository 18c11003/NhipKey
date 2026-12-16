// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
function newCoach() {
  return {goal:10,day:dayNumber(),seconds:0,xp:0,keys:{},listens:0,correct:0,
    codeBest:{},confused:[],retryWords:[],remember:false,recent:[],remind:"",reminded:0};
}
function restoreCoach(raw) {
  const c=newCoach();
  if (!raw) return c;
  for (const name of ["day","seconds","xp","listens","correct","reminded"])
    if (Number.isSafeInteger(raw[name]) && raw[name]>=0) c[name]=raw[name];
  if ([5,10,15,30].includes(raw.goal)) c.goal=raw.goal;
  if (/^\d\d:\d\d$/.test(raw.remind)) c.remind=raw.remind;
  c.remember=raw.remember===true;
  if (c.remember && Array.isArray(raw.recent)) c.recent=raw.recent.filter(k=>index.has(k)).slice(0,12);
  for (const [key,pair] of Object.entries(raw.keys||{}))
    if (key.length===1 && Array.isArray(pair) && pair.length===2 && pair.every(n=>Number.isSafeInteger(n)&&n>=0)) c.keys[key]=pair;
  if(Array.isArray(raw.confused))c.confused=[...new Set(raw.confused.filter(i=>Number.isInteger(i)&&i>=0&&i<soundPairs.length))].slice(0,20);
  if(Array.isArray(raw.retryWords))c.retryWords=[...new Set(raw.retryWords.filter(w=>index.has(w)))].slice(0,6);
  for(const [i,v] of Object.entries(raw.codeBest||{}))
    if(/^(?:[0-9]|[12][0-9])$/.test(i) && Array.isArray(v) && v.length===2 && v.every(n=>Number.isSafeInteger(n)&&n>=0) && v[1]<=100)c.codeBest[i]=v;
  return c;
}
function resetDay() {
  const c=state.coach;
  if (c.day!==dayNumber()) {c.day=dayNumber();c.seconds=0;}
}
function award(amount) {
  resetDay();
  state.coach.xp+=amount;
}
function countKey(expected,correct) {
  const id=baseKey(expected);
  const tally=state.coach.keys[id]??=[0,0];
  tally[0]++;
  if (!correct) tally[1]++;
}
function weakKeys() {
  return Object.entries(state.coach.keys).filter(([,v])=>v[1])
    .sort((a,b)=>b[1][1]/b[1][0]-a[1][1]/a[1][0]||b[1][1]-a[1][1]).slice(0,5).map(e=>e[0]);
}
function chart() {
  const days=Number($("span").value), values=Array.from({length:days},()=>[]);
  for (const r of state.history) {
    const i=days-1-dayNumber()+dayNumber(new Date(r.date));
    if (values[i] && r.duration>=5) values[i].push(r.wpm);
  }
  const means=values.map(v=>v.length?Math.round(v.reduce((a,b)=>a+b,0)/v.length):0);
  const graph=$("trend");
  graph.replaceChildren();
  const peak=Math.max(...means,1);
  means.forEach((v,i)=>{
    const date=new Date();
    date.setDate(date.getDate()+i+1-days);
    const col=element("div","","bar");
    col.title=formatDate(date)+" · "+v+" WPM";
    const bar=element("progress","");
    bar.max=peak;bar.value=v;
    bar.setAttribute("aria-label",col.title);
    col.append(element("small",v||"·"),bar,element("small",date.getDate()));
    graph.append(col);
  });
}
function coach() {
  resetDay();
  const c=state.coach,weak=weakKeys(),due=dueWords().length;
  $("goal").value=c.goal;
  $("reminder").value=c.remind;
  $("xp").textContent="Cấp "+(Math.floor(c.xp/100)+1)+" · "+c.xp+" XP";
  $("minutes").textContent=Math.floor(c.seconds/60)+" phút "+c.seconds%60+" giây / "+c.goal+" phút";
  $("goalBar").max=c.goal*60;$("goalBar").value=c.seconds;
  const learned=[...schedule.values()].filter(r=>r[1]>=14).length;
  $("notes").textContent=c.correct+"/"+c.listens+" lượt nghe đúng · "+schedule.size+" thẻ đã ôn · "+learned+" thẻ có lịch từ 14 ngày";
  const badges=[];
  if (state.lessons.length) badges.push("⌨ Khởi động");
  if (c.correct>=5) badges.push("🎧 Tai thính");
  if (learned>=10) badges.push("★ Nhớ lâu");
  if (streaks()[1]>=7) badges.push("🔥 Một tuần");
  if (c.seconds>=c.goal*60) badges.push("✓ Đủ mục tiêu");
  $("badges").textContent=badges.join("   ·   ");
  const plan=$("plan");plan.replaceChildren();
  if (weak.length) plan.append(button("Luyện phím yếu",ownLesson,"primary"));
  if (due) plan.append(button("Ôn "+due+" thẻ",()=>{$("pack").value="due";go("cards");}));
  const next=lessons.findIndex((_,i)=>!state.lessons.includes(i));
  if (next>=0) plan.append(button("Học bài "+(next+1),()=>{$("lesson").selectedIndex=next;go("master");}));
  plan.append(button("Nghe chép",()=>go("listen")));
  const fingersUsed=fingers.map(()=>[0,0]);
  const map=$("heat");map.replaceChildren();
  for (const row of ["1234567890-=","qwertyuiop[]","asdfghjkl;'","zxcvbnm,./"," "]) {
    const line=element("div","","controls");
    for (const key of row) {
      const [tries,misses]=c.keys[key]||[0,0];
      const rate=tries?Math.round(100-100*misses/tries):null;
      const finger=fingerOf(key);
      if (finger>=0) { fingersUsed[finger][0]+=tries;fingersUsed[finger][1]+=misses; }
      const tile=element("span",key===" "?"Space":key.toUpperCase(),tries?(rate<80?"cold":rate<95?"warm":"correct"):"");
      tile.title=misses+" lỗi / "+tries+" lượt";
      tile.append(element("small",rate===null?"·":rate+"%"));
      line.append(tile);
    }
    map.append(line);
  }
  const ranked=fingersUsed.map(([n,errors],i)=>[i,n?Math.round(100*errors/n):0]).sort((a,b)=>b[1]-a[1]);
  $("fingerAdvice").textContent=ranked[0][1]?"Luyện thêm ngón "+fingers[ranked[0][0]]+" · "+ranked[0][1]+"% lỗi trên nhóm phím này.":"Gõ một bài để xem tỷ lệ đúng theo phím.";
  chart();
}
function setupCoach() {
  $("goal").onchange=()=>{state.coach.goal=Number($("goal").value);save();coach();};
  $("span").onchange=chart;
  $("reminder").onchange=()=>{state.coach.remind=$("reminder").value;save();};
  $("disableReminder").onclick=()=>{$("reminder").value=state.coach.remind="";save();};
  let activity=0;
  for (const id of ["trainer","listen","cards","speak","shadow","booth","drill"]) {
    for (const event of ["keydown","pointerdown","input"]) $(id).addEventListener(event,()=>{activity=Date.now();});
  }
  setInterval(()=>{
    const c=state.coach;
    resetDay();
    if (!document.hidden && document.hasFocus() && Date.now()-activity<12000 &&
        (round&&!round.finished || page==="listen"&&!checked || page==="cards"&&currentCard || practicing() || page==="drill"&&drill?.at<drill?.deck.length)) {
      c.seconds++;
      if (c.seconds%15===0) save();
    }
    const d=new Date();
    if (c.remind && c.remind===d.toTimeString().slice(0,5) && c.reminded!==c.day) {
      c.reminded=c.day;
      $("remindBanner").hidden=false;
      save();
    }
  },1000);
  $("remindBanner").onclick=()=>{$("remindBanner").hidden=true;go("stats");};
}
