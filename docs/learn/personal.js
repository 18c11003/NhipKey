// SPDX-License-Identifier: GPL-3.0-only
"use strict";
function typingProfile() {
  const keys=weakKeys().filter(k=>k===" "||fingerOf(k)>=0);
  const totals=fingers.map(()=>[0,0]);
  for(const [k,[n,bad]] of Object.entries(state.coach.keys)){
    const i=fingerOf(k);
    if(i>=0){totals[i][0]+=n;totals[i][1]+=bad;}
  }
  // Smooth the error rate so a single typo does not dominate a well sampled finger.
  const finger=totals.map(([n,bad],i)=>[i,bad/(n+5)]).sort((a,b)=>b[1]-a[1])[0];
  const focus=finger[1]>0?finger[0]:null;
  const missed=Object.entries(state.review.book).filter(([k,v])=>v[2]==="Gõ" && /^[a-z]+$/.test(k))
    .sort((a,b)=>b[1][0]-a[1][0]).slice(0,4).map(([k])=>k);
  const label=keys.length?keys.map(k=>k===" "?"Space":k.toUpperCase()).join(" · "):"Khởi động";
  return {keys,focus,missed,label:label+(focus===null?"":" · Ngón "+fingers[focus])};
}
function ownLesson() {
  const {keys,focus,missed,label}=typingProfile();
  const groupKeys=focus===null?"fjdk":groups[focus];
  const candidates=words.slice(0,1500).map(w=>w[0]).filter(w=>/^[a-z]{3,9}$/.test(w));
  const sequence=[...missed];
  for(const key of keys){
    const pool=candidates.filter(w=>w.includes(key)&&!sequence.includes(w));
    sequence.push(pool.length?shuffled(pool)[0]:key===" "?"a s d f":key.repeat(3));
  }
  const score=w=>[...w].reduce((v,c)=>v+Number(groupKeys.includes(c))+2*Number(keys.includes(c)),0);
  const chosen=shuffled(candidates).filter(w=>!sequence.includes(w)&&score(w)>0)
    .sort((a,b)=>score(b)-score(a)).slice(0,5);
  const warm=[...groupKeys].reverse().join("");
  customTyping([groupKeys,warm,...sequence,...chosen,...missed].join(" "),"Bài gõ riêng",
    label+(missed.length?" · Ôn "+missed.join(", "):" · Thả lỏng tay, giữ nhịp đều."));
}
function customTyping(text,label,objective,day=null) {
  go("master");
  $("objective").textContent=objective;
  startRound(text,label);
  round.custom=true;
  round.practice={text,label,objective,day};
  entry.focus();
}
function retryTyping() {
  const p=round?.practice;
  if(p)customTyping(p.text,p.label,p.objective,p.day);
  else {begin();entry.focus();}
}
function updateTypingFocus() {
  $("typingFocus").textContent=typingProfile().label;
}
function showSuggestion() {
  const c=state.coach, profile=typingProfile(), due=dueWords().length;
  const candidates=[];
  if(c.retryWords.length)candidates.push(["Đọc lại “"+c.retryWords[0]+"”","Từ này khác mẫu ở lượt khớp lời trước.",()=>practiceWord(index.get(c.retryWords[0]))]);
  if(c.confused.length)candidates.push(["Ôn "+c.confused.length+" cặp âm","Nghe lại các cặp bạn vừa chọn nhầm.",()=>beginDrill("ear",c.confused.map(soundQuestion))]);
  if(due)candidates.push([due+" thẻ đến hạn","Ôn các từ đã hẹn trước khi thêm từ mới.",()=>{$("pack").value="due";$("side").value="en";go("cards");}]);
  if(profile.keys.length)candidates.push(["Gõ chính xác hơn",profile.label,ownLesson]);
  candidates.push(["Bạn nghe thấy từ nào?","Bắt đầu bằng 5 cặp âm. Mỗi lần nghe sai, bạn có thể thử lại ngay.",()=>beginDrill("ear")]);
  const [title,detail,run]=candidates[0];
  const actions=element("div","","controls");
  actions.append(button("Luyện ngay →",run,"primary"),button("Nghe điền từ",()=>beginDrill("gapWord")),button("Gõ 60 giây",startSprint));
  $("suggestion").replaceChildren(element("div","PERSONAL ENGLISH COACH · GỢI Ý CHO BẠN","eyebrow"),element("h2",title),element("p",detail),actions);
}
function memoryForecast() {
  const today=dayNumber(),bins=Array(7).fill(0);
  for(const [due] of schedule.values()){
    const i=Math.max(0,dayNumber(new Date(due))-today);
    if(i<7)bins[i]++;
  }
  $("memorySummary").textContent="Smart Memory · "+bins.reduce((a,b)=>a+b,0)+" lượt trong 7 ngày";
  const peak=Math.max(1,...bins);
  $("forecast").replaceChildren(...bins.map((n,i)=>{
    const date=new Date();date.setDate(date.getDate()+i);
    const col=element("span",""),bar=element("progress","");
    bar.max=peak;bar.value=n;bar.setAttribute("aria-label",formatDate(date)+" · "+n+" thẻ");
    col.append(element("b",n),bar,element("small",i?date.getDate()+"/"+(date.getMonth()+1):"Nay"));
    return col;
  }));
}
// Bounded per-card ease. Keep the original starting intervals for old and new decks.
function easeFor(word) {return schedule.get(word)?.[2]??200;}
function nextEase(word,grade) {
  return Math.min(280,Math.max(130,easeFor(word)+[-35,-15,5,20][grade]));
}
function badgeField(field,label,url) {
  const escaped=encodeURIComponent(label).replaceAll("-","--");
  field.value="[![NhipKey](https://img.shields.io/badge/NhipKey-"+escaped+"-006b5f)]("+url+")";
  field.hidden=false;
  field.focus();field.select();
  if(native)native.postMessage({action:"copy",value:field.value});
  else navigator.clipboard?.writeText(field.value).catch(()=>field.select());
}
function startSprint() {
  opponentDay=null;go("race");speedEvent("English");
  $("race").classList.add("short");$("sprintHeader").hidden=false;
  entry.focus();$("race").scrollIntoView({block:"start"});
}
function finishPersonal(result) {
  if(page==="master")updateTypingFocus();
  const p=round.practice;
  if(p){
    if(p.day!==null){
      const scores=state.coach.codeBest, old=scores[p.day];
      if(!old||result.accuracy>old[1]||result.accuracy===old[1]&&result.wpm>old[0])scores[p.day]=[result.wpm,result.accuracy];
      $("detail").append(button("Xem thành tích",()=>go("journey")));
    } else $("detail").append(button("Tạo bài mới",ownLesson));
  }
  if(!result.code || result.duration!==60 || $("mode").value!=="English")return;
  const level=result.accuracy<90?"Ưu tiên gõ đúng":result.wpm<30?"Khởi động":result.wpm<50?"Vững nhịp":result.wpm<80?"Nhanh":"Bứt tốc";
  const field=element("input","","badgeText");field.readOnly=true;field.hidden=true;
  field.setAttribute("aria-label","Markdown huy hiệu tốc độ");
  $("detail").append(element("p","Mốc luyện gõ · "+level),button("Huy hiệu tốc độ",()=>{
    badgeField(field,result.wpm+" WPM | "+result.accuracy+"%",raceHome+"#race/"+result.code);
  }),field);
}
function devChallenge() {
  const t=trainingDay(),current=Math.min(29,t.days.length-Number(t.days.includes(t.day)));
  const path=$("path"),scores=state.coach.codeBest;
  const choices=Array.from({length:30},(_,i)=>{
    const b=button(String(i+1),()=>select(i),i< t.days.length?"earned":i===current?"current":"");
    b.setAttribute("aria-label","Ngày "+(i+1)+(scores[i]?" · Đã gõ code":""));
    return b;
  });
  function select(i){
    choices.forEach((b,j)=>b.setAttribute("aria-pressed",String(i===j)));
    const lang=Object.keys(snippets)[i%8],code=snippets[lang][Math.floor(i/8)+i%4];
    const title="Ngày "+(i+1)+" · "+lang;
    const best=scores[i];
    $("devDay").replaceChildren(element("strong",title),element("code",code),
      element("p",best?"Kỷ lục · "+best[1]+"% đúng · "+best[0]+" WPM":"Gõ lại đoạn mã, ưu tiên độ chính xác. Bài này không thực thi mã.","small"));
    $("codeDay").textContent=i===current?"Gõ code hôm nay":"Gõ code ngày "+(i+1);
    $("codeDay").onclick=()=>customTyping(code,title,"Developer Challenge · "+title,i);
  }
  path.replaceChildren(...choices);select(current);
  const n=Object.keys(scores).length;
  $("devMarkdown").hidden=true;
  $("devBadge").onclick=()=>badgeField($("devMarkdown"),t.days.length+" of 30 days | "+n+" code drills",raceHome+"#journey");
  $("devBadge").textContent="Huy hiệu GitHub · "+n+"/30 bài code";
}
function setupPersonal() {
  $("personalKeys").onclick=ownLesson;
  $("sprint").onclick=startSprint;
  $("allRaces").onclick=()=>go("race");
}
