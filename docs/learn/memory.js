// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";

// Use a calendar ordinal for streaks and local wall time for review dates.
const dayNumber = (date=new Date()) =>
  Date.UTC(date.getFullYear(),date.getMonth(),date.getDate())/86400000;
const schedule = new Map();
let currentCard=null, requestedCard=null, dailyWord=null, displayedDay;
const formatDate = value=>new Date(value).toLocaleDateString("vi-VN");

function restoreMemory(data) {
  const days=Array.isArray(data.days) ? data.days :
    data.history.filter(r=>r?.hits>0).map(r=>dayNumber(new Date(r.date)));
  state.days=[...new Set(days.filter(Number.isSafeInteger))].sort((a,b)=>a-b);
  const m=data.mission;
  if (m && Number.isInteger(m.day) && Array.isArray(m.done)) {
    // Keep today's v0.14 set until the next local midnight.
    const size=m.size===5000 || !data.schema ? 5000 : data.schema===15 || m.size===10000 ? 10000 : data.schema===16 || m.size===20000 ? 20000 : data.schema<20 || m.size===30000 ? 30000 : words.length;
    state.mission={day:m.day,size,done:dailyWords(m.day,size).map(w=>w[0]).filter(w=>m.done.includes(w))};
  }
  if (!Array.isArray(data.reviews)) return;
  for (const row of data.reviews) {
    if (!Array.isArray(row) || !index.has(row[0]) || !Array.isArray(row[1])) continue;
    const [due,interval,ease,s,d,last]=row[1];
    const memory=s>=.01 && s<=36500 && d>=1 && d<=10 && Number.isFinite(s) &&
      Number.isFinite(d) && Number.isSafeInteger(last) ? [s,d,last] : [];
    if (Number.isSafeInteger(due) && Number.isInteger(interval) && interval>=0 && interval<=180)
      schedule.set(row[0],[due,interval,Number.isInteger(ease)&&ease>=130&&ease<=280?ease:200,...memory]);
  }
}

function markDay() {
  const today=dayNumber();
  if (!state.days.includes(today)) {
    state.days.push(today);
    state.days.sort((a,b)=>a-b);
  }
}
function streaks() {
  const today=dayNumber();
  let last=null, current=0, best=0;
  for (const day of state.days) {
    if (day>today) break;
    current=last===day-1 ? current+1 : 1;
    best=Math.max(best,current);
    last=day;
  }
  return [last<today-1 ? 0 : current,best];
}
function updateStreak() {
  const days=streaks()[0];
  $("streak").textContent=days ? "🔥 "+days+" ngày" : "✦ 5 từ hôm nay";
}
function renderCalendar() {
  const [current,best]=streaks();
  const week=element("div","","week");
  for (let i=6;i>=0;i--) {
    const d=new Date();
    d.setDate(d.getDate()-i);
    const active=state.days.includes(dayNumber(d));
    const cell=element("span",i===0?"Nay":d.getDate()+"/"+(d.getMonth()+1),active?"active":"");
    cell.prepend(element("b",active?"✓":"·"));
    week.append(cell);
  }
  $("calendar").replaceChildren(element("strong","🔥 "+current+" ngày liên tiếp · Kỷ lục "+best+" ngày"),
    week,element("p","Hoàn thành một bài gõ hoặc tự đánh giá một thẻ mỗi ngày để giữ chuỗi.","small"),
    button("Ôn "+dueWords().length+" thẻ đến hạn",()=>{$("pack").value="due";go("cards");}),
    button("5 từ hôm nay",()=>go("today")));
}

// Each record holds the next due time, interval and an optional ease factor.
function dueWords() {
  const now=Date.now();
  return [...schedule].filter(([,v])=>v[0]<=now).sort((a,b)=>a[1][0]-b[1][0]).map(([w])=>index.get(w));
}
function rate(w,grade) {
  if (w!==currentCard || page!=="cards") return;
  const days=intervalFor(w[0],grade);
  const due=new Date();
  if (!days) due.setTime(due.getTime()+60000);
  else due.setDate(due.getDate()+days);
  schedule.set(w[0],[due.getTime(),days,nextEase(w[0],grade),...nextMemory(w[0],grade)]);
  if (!grade) miss(w[0],"Thẻ");
  progressTask("vocab");
  award(3);
  markDay();
  save();
  showCards();
  $("reviewNote").textContent="Đã hẹn ôn “"+w[0]+"” "+(days?"ngày "+formatDate(due):"sau 1 phút")+".";
}

function openCard(w) {
  requestedCard=w;
  $("pack").value="";
  $("side").value="en";
  go("cards");
}
function showCards() {
  memoryForecast();vocabMeter();
  const due=dueWords(), pack=$("pack").value;
  const style=$("side").value;
  const pool=(pack==="due"?due:group("pack")).filter(w=>
    style==="family"?wordGraph.get(w[0])?.[0].size:style==="picture"?Boolean(w[1]||pictureHints.get(w[0])):style==="gap"?Boolean(w[5]&&new RegExp("\\b"+w[0]+"\\b","i").test(w[5])):true);
  const fresh=pool.filter(w=>!schedule.has(w[0]));
  const members=new Set(pool);
  const firstDue=due.find(w=>members.has(w));
  currentCard=requestedCard || firstDue || fresh[Math.floor(Math.random()*fresh.length)] || null;
  requestedCard=null;
  $("counts").replaceChildren(element("strong",fresh.length.toLocaleString("vi-VN")+" thẻ mới · "+pool.length.toLocaleString("vi-VN")+" thẻ trong bộ"),
    button(due.length+" đến hạn →",()=>{$("pack").value="due";showCards();}));
  $("reviewNote").textContent="Thẻ đến hạn sẽ xuất hiện trước thẻ mới. Lật thẻ rồi chọn mức độ ghi nhớ.";
  $("rating").replaceChildren();
  const card=$("flip");
  if (!currentCard) {
    $("reviewNote").textContent="";
    const empty=pack==="saved" && !pool.length;
    const upcoming=pack==="due"?[...schedule.keys()].map(k=>index.get(k)):pool;
    const next=Math.min(...upcoming.map(w=>schedule.get(w[0])[0]));
    card.replaceChildren(element("h2",empty?"Chưa có từ đã lưu":"Đã ôn xong!"));
    if (Number.isFinite(next)) card.append(element("p","Lần ôn tới · "+new Date(next).toLocaleString("vi-VN")));
    card.append(button(empty?"Mở từ điển":"Xem tất cả thẻ",()=>{
      if (empty) go("dict");
      else {$("pack").value="";showCards();}
    },"primary"));
    return;
  }
  renderCard(false);
  ($("flip").querySelector("input")||$("flip")).focus({preventScroll:true});
}
function renderCard(revealed) {
  const w=currentCard, reverse=$("side").value==="vi";
  const tools=element("div","","row");
  const saved=state.saved.includes(w[0]);
  tools.append(element("span",w[7]+" · "+(schedule.has(w[0])?"Ôn lại":"Thẻ mới"),"eyebrow"),
    button(saved?"★ Đã lưu":"☆ Lưu từ",()=>{
      if (saved) state.saved=state.saved.filter(x=>x!==w[0]);
      else state.saved.unshift(w[0]);
      queue=[];save();
      if (saved && $("pack").value==="saved") showCards(); else renderCard(revealed);
    }));
  const card=$("flip");
  card.replaceChildren(tools,element("h2",reverse?w[2]:w[0]));
  if (!revealed && ["family","spell"].includes($("side").value)) return smartCard(card,w,$("side").value);
  if (specialCard(card,w,revealed)) return;
  if (!reverse || revealed) {
    const voices=element("div","","controls");
    voices.append(button("▶ UK"+(w[3]?" /"+w[3]+"/":""),()=>say(w[0],"en-GB")),
      button("▶ US"+(w[4]?" /"+w[4]+"/":""),()=>say(w[0],"en-US")));
    card.append(voices);
    if (masteryWords.get(w[0])?.[4]) card.append(element("small","Có phiên âm ước tính tự động"));
  }
  if (!revealed) {
    card.append(button("Lật thẻ",()=>renderCard(true),"primary"));
    return;
  }
  card.append(element("h3",(w[1]?w[1]+" ":"")+(reverse?w[0]:w[2])));
  const example=usage(w);
  if (example) card.append(example);
  const labels=["Học lại","Khó","Nhớ","Dễ"];
  $("rating").replaceChildren(...labels.map((label,i)=>{
    const days=intervalFor(w[0],i);
    const b=button(label,()=>rate(w,i),i===2?"primary":"");
    b.append(element("span",days?days+" ngày":"1 phút"));
    return b;
  }));
  $("reviewNote").textContent="Chọn một mức để hẹn lần ôn tiếp theo.";
}

// 997 is coprime to 20000, so each daily set contains five distinct words.
function dailyWords(day,size=words.length) {
  return Array.from({length:5},(_,i)=>words[((day*5+i)*997%size+size)%size]);
}
function daily(start=true) {
  const day=dayNumber();
  if (state.mission?.day!==day) state.mission={day,done:[]};
  const done=state.mission.done;
  const set=dailyWords(day,state.mission.size);
  if (start || done.length===5) dailyWord=set.find(w=>!done.includes(w[0]));
  $("todayDate").textContent=formatDate(Date.now());
  const steps=element("div","","steps");
  set.forEach((w,i)=>steps.append(element("span",done.includes(w[0])?"✓ "+w[0]:"Từ "+(i+1),
    done.includes(w[0])?"active":w===dailyWord?"now":"")));
  const panel=$("mission");
  panel.replaceChildren(steps);
  $("trainer").hidden=!dailyWord;
  if (!dailyWord) {
    panel.append(element("h2","Hoàn thành 5/5 từ hôm nay!"),element("p","Ngày mai sẽ có 5 từ mới."),
      button("Xem tiến bộ",()=>go("stats"),"primary"));
    return;
  }
  const w=dailyWord;
  const row=element("div","","row");
  row.append(element("strong",w[2]),button("▶ Nghe",()=>say(w[0],"en-US")));
  panel.append(row);
  if (start) startRound(w[0],"Hôm nay · "+(done.length+1)+"/5");
}
function finishDaily() {
  const w=dailyWord;
  if (state.mission.day!==dayNumber()) {
    $("detail").append(element("div","Đã sang ngày mới. Bấm tiếp để nhận bộ từ mới."));
    return;
  }
  if (!state.mission.done.includes(w[0])) state.mission.done.push(w[0]);
  if (!state.learned.includes(w[0])) state.learned.push(w[0]);
  const example=usage(w);
  if (example) $("detail").append(example);
  daily(false);
}
function setupMemory() {
  displayedDay=dayNumber();
  $("pack").value="";
  $("pack").onchange=()=>{$("pack").blur(); showCards();};
  $("side").onchange=()=>{$("side").blur(); showCards();};
  $("streak").onclick=()=>go("today");
  document.addEventListener("keydown",event=>{
    if (page!=="cards" || !currentCard || event.ctrlKey || event.metaKey ||
        event.altKey || event.isComposing || event.repeat) return;
    const editing=event.target.closest("select,input,textarea");
    if (editing && (event.key!==" " || event.target.closest("input,textarea"))) return;
    if (event.key===" " && !$("rating").childElementCount) {
      if (event.target.closest("select,button:not(#cards .primary)")) return;
      event.preventDefault();
      renderCard(true);
    } else if (/^[1-4]$/.test(event.key) && $("rating").childElementCount) {
      event.preventDefault();
      rate(currentCard,Number(event.key)-1);
    }
  });
  const refresh=()=>{
    if (document.hidden) return;
    if (dayNumber()!==displayedDay) {
      displayedDay=dayNumber();
      updateStreak();
      if (page==="today") begin();
      if (page==="stats") stats();
      if (page==="journey") drawJourney();
      if (page==="cards") memoryForecast();
    }
    if (page==="cards") {
      const due=dueWords(), count=due.length;
      $("counts").lastChild.textContent=count+" đến hạn →";
      if (!currentCard && count) {
        const pool=new Set(group("pack"));
        if ($("pack").value==="due" || due.some(w=>pool.has(w))) showCards();
      }
    }
  };
  document.addEventListener("visibilitychange",refresh);
  setInterval(refresh,15000);
}
