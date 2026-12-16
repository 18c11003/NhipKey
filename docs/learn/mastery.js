// SPDX-License-Identifier: GPL-3.0-only
"use strict";
function setupMastery() {
  prepareBanks();setupTypingPro();setupReader();
  const theme=$("theme");
  const languages={journey:"My plan",speak:"Speak",shadow:"Shadowing",master:"Typing",listen:"Listen",dict:"Dictionary",
    cards:"Flashcards",today:"Today",study:"Vocabulary",race:"Challenge",review:"Review",stats:"Progress"};
  const navigation=[...document.querySelectorAll("nav [data-page]")];
  const original=navigation.map(b=>b.textContent);
  function paint() {
    document.documentElement.dataset.theme=state.theme||"system";
    theme.textContent=state.theme==="dark"?"☾":state.theme==="light"?"☀":"◐";
    navigation.forEach((b,i)=>b.textContent=state.english?languages[b.dataset.page]:original[i]);
    $("navLanguage").textContent=state.english?"VI":"EN";
    $("quickOpen").textContent=state.english?"Quick lookup":"Tra nhanh";
    $("search").placeholder=state.english?"Search 50,000 words…":"Tìm trong 50.000 từ · keyboard, bàn phím…";
  }
  theme.onclick=()=>{
    state.theme=state.theme==="light"?"dark":state.theme==="dark"?"system":"light";
    paint();save();
  };
  $("navLanguage").onclick=()=>{state.english=!state.english;paint();save();};
  paint();
  $("erase").addEventListener("click",()=>{if(!$("erase").dataset.confirm) paint();});
}
function eventDone(bit) {
  const cup=cupState();
  cup.done=(cup.done||0)|bit;
  if (cup.day===dayNumber()&&cup.done===31&&!state.masteryDays.includes(cup.day)) {
    state.masteryDays.push(cup.day);
    state.masteryDays=state.masteryDays.slice(-30);
    award(100);markDay();
  }
}
function drawCupPath() {
  const panel=$("masteryDays"), cup=cupState(), completed=state.masteryDays.length;
  const line=element("div","","row");
  line.append(element("strong","English Mastery · "+completed+"/30 ngày"),
    element("small","Hoàn thành 5 phần để nhận 100 XP"));
  const progress=element("progress","");
  progress.max=30;progress.value=completed;progress.setAttribute("aria-label","30 ngày thử thách");
  panel.replaceChildren(line,progress);
  if (completed>=30) panel.append(button("Tải chứng nhận 30 ngày",certificate));
  for (const [i,b] of [...$("events").children].entries()) if (cup.done & (1<<i)) b.prepend("✓ ");
}
function speakChallenge() {
  const day=cupDay(), panel=$("masteryDays");
  const list=Array.from({length:3},(_,i)=>speakingLines[(day*3+i)%speakingLines.length]);
  function prompt(i) {
    stopVoice();
    const [en,vi]=list[i];
    const tools=element("div","","controls");
    tools.append(button("▶ Nghe mẫu",()=>say(en,"en-US")),
      button("Tôi đã đọc",()=>{
        if (day!==cupDay()) return showCup();
        if (i<2) return prompt(i+1);
        cupState().scores[5]=3;eventDone(16);markDay();save();stopVoice();showCup();
      },"primary"),button("Quay lại",()=>{stopVoice();showCup();}));
    panel.replaceChildren(element("small","Tự luyện nói · "+(i+1)+"/3 · Không dùng mic"),
      element("h3",en),element("p",vi),tools);
  }
  prompt(0);
}
function certificate() {
  if (state.masteryDays.length<30) return;
  const canvas=document.createElement("canvas");
  canvas.width=1200;canvas.height=630;
  const ctx=canvas.getContext("2d");
  ctx.fillStyle="#073f3d";ctx.fillRect(0,0,1200,630);
  ctx.strokeStyle="#e8bc76";ctx.lineWidth=3;ctx.strokeRect(28,28,1144,574);
  ctx.textAlign="center";
  for (const [line,y,size] of [["N H I P K E Y",130,30],["English Mastery",260,90],
    ["30 DAYS   •   150 CHALLENGES",350,39],["Typing   /   Listening   /   Words   /   Code   /   Speaking",440,28],
    ["Self-reported    ·    "+formatDate(Date.now())+"    ·    github.com/18c11003/NhipKey",542,24]]) {
    ctx.font="bold "+size+"px sans-serif";ctx.fillStyle=y===260?"white":"#f1d49d";ctx.fillText(line,600,y);
  }
  if(native) native.postMessage({action:"png",value:canvas.toDataURL().split(",")[1]});
  else {
    const link=element("a","");link.href=canvas.toDataURL();link.download="NhipKey-30-days.png";link.click();
  }
}
