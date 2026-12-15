// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const tasks={vocab:"Từ vựng",listen:"Nghe chép",speak:"Luyện nói",type:"Luyện gõ",review:"Ôn lỗi"};
function newTraining(){
  return {purpose:0,days:[],day:dayNumber(),counts:{},matches:[],favorites:[],ghosts:{}};
}
function restoreTraining(data) {
  const t=newTraining();
  if(!data)return t;
  if(Number.isInteger(data.purpose)&&data.purpose>=0&&data.purpose<6)t.purpose=data.purpose;
  if(Array.isArray(data.days))t.days=[...new Set(data.days.filter(Number.isSafeInteger))].slice(-30);
  if(data.day===t.day)for(const k of Object.keys(tasks))
    if(Number.isSafeInteger(data.counts?.[k])&&data.counts[k]>0)t.counts[k]=data.counts[k];
  if(Array.isArray(data.matches))t.matches=data.matches.filter(x=>Number.isInteger(x)&&x>=0&&x<=100).slice(-20);
  if(Array.isArray(data.favorites))t.favorites=data.favorites.filter(k=>{
    if(typeof k!=="string"||!/^\d+-\d+$/.test(k))return false;
    const [d,i]=k.split("-");return !!dialogues[d]?.cues[i];
  }).slice(0,80);
  for(const [i,stamps] of Object.entries(data.ghosts||{}))
    if(/^\d+$/.test(i)&&Array.isArray(stamps)&&stamps.length===lessons[i]?.[2].length&&
      stamps.every((v,n)=>Number.isSafeInteger(v)&&v>=0&&(!n||v>=stamps[n-1])))t.ghosts[i]=stamps;
  return t;
}
function trainingDay() {
  const t=state.training;
  if(t.day!==dayNumber()){t.day=dayNumber();t.counts={};}
  return t;
}
function targets(t) {
  const scale=state.coach.goal/10;
  const focus=["listen","listen","speak","speak","type","vocab"][t.purpose];
  return Object.fromEntries(Object.keys(tasks).map((key,i)=>[key,Math.max(1,Math.round([4,2,2,1,2][i]*scale*(focus===key?1.5:1)))]));
}
function progressTask(key) {
  const t=trainingDay();
  t.counts[key]=(t.counts[key]||0)+1;
  const goals=targets(t);
  if(t.purpose===0 && t.days.length<30 && !t.days.includes(t.day) && Object.keys(tasks).every(k=>t.counts[k]>=goals[k])) {
    t.days.push(t.day);award(50);
  }
}
function journeyScene(t) {
  if(t.purpose===0){
    const n=Math.max(0,Math.min(29,t.days.length-Number(t.days.includes(t.day))));
    return [200,100,220,120,240,260][Math.floor(n/5)]+n%5;
  }
  const pool=dialogues.filter(d=>d.topic===[dev,home,job,home,dev,uni][t.purpose]);
  return dialogues.indexOf(pool[t.day%pool.length]);
}
function drawJourney() {
  const t=trainingDay(),goals=targets(t),d=journeyScene(t);
  $("purpose").selectedIndex=t.purpose;
  $("journeyTitle").textContent=dialogues[d].title+" · "+dialogues[d].level;
  $("journeyXP").textContent=state.coach.xp+" XP · "+state.coach.goal+" phút";
  const controls=$("tasks");controls.replaceChildren();
  const actions={
    vocab:()=>{$("pack").value=t.purpose===0?"English for Developers":"";go("cards");},
    listen:()=>{
      $("subject").value="";$("level").value="";$("scope").value="line";$("kind").value="dialog";
      filterScenes();$("scene").value=d;go("listen");
      cursor=(t.counts.listen||0)%timeline.length;cuePrompt();
    },
    speak:()=>{if(t.purpose===3)go("speak");else{
      $("dialogue").value=d;turn=(t.counts.speak||0)%dialogues[d].cues.length;
      startAB=endAB=null;go("shadow");
    }},
    type:()=>{
      if (weakKeys().length && t.purpose===4) return adaptive();
      const id=lessons.findIndex((_,i)=>!state.lessons.includes(i));
      $("lesson").selectedIndex=t.purpose===0 && d>=200?300+d-200:Math.max(0,id);
      go("master");entry.focus();
    },
    review:()=>go("review")
  };
  let done=0;
  for(const [k,name] of Object.entries(tasks)){
    const n=t.counts[k]||0;
    if(n>=goals[k])done++;
    const b=button(name,actions[k]);
    b.append(element("strong",(n>=goals[k]?"✓ ":"")+n+" / "+goals[k]));
    controls.append(b);
  }
  $("dayProgress").value=done;
  $("daysDone").textContent=t.days.length+" / 30";
  $("path").replaceChildren(...Array.from({length:30},(_,i)=>element("span",i+1,i<t.days.length?"earned":"")));
  const best=Math.max(0,...state.history.map(r=>r.wpm));
  const awards=[...([50,80,100].filter(v=>best>=v).map(v=>v+" WPM"))];
  if(t.matches.length>=5)awards.push("Speaking Explorer");
  if(state.coach.correct>=10)awards.push("Listening Master");
  if(state.learned.length>=1000)awards.push("1.000 từ");
  if(t.days.length===30)awards.push("Developer English Champion");
  $("medals").replaceChildren(...awards.map(v=>element("span","★ "+v,"earned")));
  if(!awards.length)$("medals").textContent="Đạt 50 WPM hoặc nghe đúng 10 câu để nhận huy hiệu.";
}
function specialCard(card,w,revealed) {
  const mode=$("side").value;
  if(revealed||mode==="en"||mode==="vi")return false;
  const title=card.querySelector("h2");
  if(mode==="audio"){
    title.textContent="Bạn nghe thấy từ gì?";
    card.append(button("▶ Nghe",()=>say(w[0],"en-US")));
  } else if(mode==="picture")title.textContent=w[1]||w[2];
  else if(mode==="gap")title.textContent=w[5]?.replace(new RegExp("\\b"+w[0]+"\\b","gi"),"____")||w[2];
  else card.append(button("Luyện nói",()=>practiceWord(w)));
  card.append(button("Lật thẻ",()=>renderCard(true),"primary"));
  return true;
}
function setupTraining(){
  $("purpose").onchange=()=>{state.training.purpose=$("purpose").selectedIndex;save();drawJourney();};
  $("ghost").onchange=()=>{if(round)showGhost(round);};
}
