// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// FSRS-6 defaults, 90% target recall. Local policy keeps the one-minute
// relearning step and 180-day cap. Existing due dates survive the upgrade.
// https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm
const weightsFSRS=[.212,1.2931,2.3065,8.2956,6.4133,.8334,3.0194,.001,1.8722,.1666,.796,1.4835,.0614,.2629,1.6483,.6014,1.8729,.5425,.0912,.0658,.1542];
function nextMemory(term,grade,now=new Date()) {
  const w=weightsFSRS, previous=schedule.get(term);
  const clamp=d=>Math.max(1,Math.min(10,d));
  const initial=g=>w[4]-Math.exp(w[5]*g)+1;
  const today=dayNumber(now);
  let d=initial(grade),s=w[grade];
  if (previous) {
    const [due,days,ease,stable,difficulty,last]=previous;
    // Older rows stored only interval and ease. Use them once as estimates.
    const S=stable || Math.max(.2,days);
    const D=difficulty || clamp(6-(ease-200)/40);
    const elapsed=Math.max(0,today-(last??(dayNumber(new Date(due))-days)));
    const r=(1+(.9**(-1/w[20])-1)*elapsed/S)**(-w[20]);
    const delta=-w[6]*(grade-2)*(10-D)/9;
    d=w[7]*initial(3)+(1-w[7])*(D+delta);
    if (!elapsed) {
      const factor=Math.exp(w[17]*(grade-2+w[18]))*S**(-w[19]);
      s=S*(grade>=2?Math.max(1,factor):factor);
    } else if (!grade) {
      s=Math.min(S,w[11]*D**(-w[12])*((S+1)**w[13]-1)*Math.exp(w[14]*(1-r)));
    } else {
      const scale=grade===1?w[15]:grade===3?w[16]:1;
      s=S*(1+Math.exp(w[8])*(11-D)*S**(-w[9])*Math.expm1(w[10]*(1-r))*scale);
    }
  }
  return [Math.max(.01,Math.min(36500,Math.round(s*1000)/1000)),Math.round(clamp(d)*100)/100,today];
}
function intervalFor(term,grade) {
  if (!grade) return 0;
  const [s]=nextMemory(term,grade);
  return Math.min(180,Math.max(1,Math.round(s),grade>1?intervalFor(term,grade-1):1));
}
function queueMistake(term) {
  const row=schedule.get(term);
  schedule.set(term,[Date.now(),0,nextEase(term,0),...(row?.slice(3)||[])]);
}
function prepareDecks() {
  const topics={
    "IELTS · Môi trường và xã hội":"pollution carbon atmosphere environment conservation habitat urban rural energy sustainability waste fossil climate resource growth renewable poverty transport agriculture species population biodiversity migration economy infrastructure equality global society alternative trend survey proportion policy decline issue consumer impact factor consequence evidence global estimate significant sustainable challenge increase solution research",
    "TOEIC · Công việc":"appointment invoice schedule supplier meeting reservation shift interview department manager colleague flight airport passenger baggage receipt shipment deadline budget contract delivery staff office salary position supervisor purchase conference client hotel discount price order refund customer payment sales transaction applicant agenda report promotion equipment expense training board employee employer",
    "Academic · Viết luận":"analyse evaluate demonstrate argument claim contrast illustrate conclusion evidence assess benefit limitation hypothesis methodology data survey imply cite source approach reference outcome significant examine academic context relevant establish measure observation indicate trend framework literature structure experiment review research policy potential conduct compare analysis critical process identify describe effect theory",
    "Dễ nhầm · Phân biệt nghĩa":contrasts.flatMap(row=>row.slice(0,2)).join(" ")
  };
  for (const [name,terms] of Object.entries(topics))
    vocabularySets.set(name,[...new Set(terms.split(" "))].filter(k=>index.has(k)));
}
function vocabMeter() {
  let learned=0,active=0,due=0;
  const now=Date.now();
  for (const [date,interval] of schedule.values()) {
    if (date<=now) due++;
    else if (interval>=21) learned++;
    else active++;
  }
  const meter=$("vocabMeter");
  meter.replaceChildren();
  for (const [label,n] of [["Vững · ≥21 ngày",learned],["Đang học",active],["Đến hạn",due]]) {
    const box=element("div","");
    box.append(element("strong",n.toLocaleString("vi-VN")),element("span",label));
    meter.append(box);
  }
}
function smartCard(card,w,mode) {
  const family=mode==="family", title=card.querySelector("h2");
  const relative=family?[...wordGraph.get(w[0])[0]][0]:"";
  title.textContent=family?"Cùng họ với “"+relative+"”":w[2];
  card.append(element("p",(family?w[2]+" · ":"")+w[0].length+" chữ cái"));
  const answer=element("input","");
  answer.placeholder="Gõ từ tiếng Anh…";answer.spellcheck=false;answer.autocomplete="off";
  answer.setAttribute("aria-label","Đáp án thẻ");
  const result=element("p","");
  const grade=()=>{
    if (page!=="cards"||currentCard!==w||!answer.value.trim()) return;
    const correct=answer.value.trim().toLowerCase()===w[0];
    renderCard(true);
    $("reviewNote").textContent=(correct?"Đúng!":"Đáp án · "+w[0])+" Chọn mức ghi nhớ để hẹn ôn.";
    if (!correct) {miss(w[0],"Thẻ");save();}
  };
  answer.onkeydown=e=>{if(e.key==="Enter"&&!e.isComposing){e.preventDefault();grade();}};
  const controls=element("div","","controls");
  controls.append(answer,button("Kiểm tra",grade,"primary"),button("Lật thẻ",()=>renderCard(true)));
  if(!family) controls.append(button("▶ Nghe",()=>say(w[0],"en-US")));
  card.append(controls,result);
}

// Distinct one-letter neighbours, not a claim that every pair is a homophone.
const neighbours=new Map();
function buildContrastDeck() {
  const buckets=new Map();
  function add(a,b) {
    if (a===b||neighbours.has(a)||neighbours.has(b)||!index.has(a)||!index.has(b)) return;
    neighbours.set(a,b);neighbours.set(b,a);
  }
  for (const [a,b] of contrasts) add(a,b);
  for (const {keys:[a,b]} of soundPairs) add(a,b);
  const pool=vocabularySets.get("Essential 10000");
  for (const term of pool) {
    if(neighbours.size>=1000) break;
    if(term.length<3||term.length>9) continue;
    for (let i=0;i<term.length;i++) {
      const mask=term.slice(0,i)+"."+term.slice(i+1);
      const other=buckets.get(mask);
      if (!other) buckets.set(mask,term);
      else if (!neighbours.has(other)&&index.get(other)[2]!==index.get(term)[2]) {
        add(other,term);break;
      }
    }
  }
  vocabularySets.set("Cặp dễ nhầm · "+neighbours.size/2+" cặp",[...neighbours.keys()]);
}
