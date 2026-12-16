// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Uppercase marks the primary stress. Hide that cue until the learner answers.
const stressWords=[
  "TA.ble","WIN.dow","KEY.board","DOC.tor","HAP.py","GAR.den","PIC.ture","COF.fee","MOR.ning","PRO.gram",
  "a.BOUT","be.GIN","be.LIEVE","ar.RIVE","re.PLY","de.CIDE","for.GET","a.LONE","re.LAX","to.DAY",
  "COM.pa.ny","CUS.to.mer","MES.sa.ges","EN.er.gy","YES.ter.day","BEAU.ti.ful","EX.er.cise","IN.ter.net",
  "com.PU.ter","to.MOR.row","im.POR.tant","a.GEN.da","de.VEL.op","re.MEM.ber","to.GE.ther","ex.AM.ple",
  "en.gi.NEER","un.der.STAND","vo.lun.TEER","af.ter.NOON","in.for.MA.tion","ap.pli.CA.tion","ed.u.CA.tion","con.ver.SA.tion",
  "de.VEL.op.ment","tech.NOL.o.gy","a.BIL.i.ty","com.mu.ni.CA.tion","pro.nun.ci.A.tion","u.ni.VER.si.ty"
];
const drillLabels={ear:"Phân biệt âm",stress:"Trọng âm",guessWord:"Đoán từ",gapWord:"Điền từ",ladder:"Hội thoại tăng cấp"};
const stages=["A1","A2","B1","B2","C1","C2"];
let drill=null;
function shuffled(items) {
  const a=[...items];
  for(let i=a.length-1;i>0;i--){
    const j=Math.floor(Math.random()*(i+1));
    [a[i],a[j]]=[a[j],a[i]];
  }
  return a;
}
function soundQuestion(id) {
  const p=soundPairs[id], text=shuffled(p.keys)[0];
  return {text,answer:text,options:p.keys,ask:"Bạn nghe thấy từ nào?",hint:p.name+" · "+p.tip,id};
}
function stressQuestion(word) {
  const parts=word.split("."), text=parts.join("").toLowerCase();
  const options=parts.map((p,i)=>(i+1)+" · "+p.toLowerCase());
  return {text,options,answer:options[parts.findIndex(p=>p===p.toUpperCase())],ask:parts.join(" · ").toLowerCase(),
    hint:word.replaceAll("."," · ")+" — Nhấn vào phần in hoa khi đọc."};
}
function makeDeck(mode) {
  if(mode==="ear"){
    const start=$("material").value==="pairs"?Math.max(0,$("soundChoice").selectedIndex):0;
    const ids=soundPairs.map((_,i)=>i).filter(i=>i!==start);
    return [start,...shuffled(ids).slice(0,4)].map(soundQuestion);
  }
  if(mode==="stress")return shuffled(stressWords).slice(0,5).map(stressQuestion);
  if(mode==="guessWord"){
    const pool=words.slice(0,300).filter(w=>/^[a-z]+$/.test(w[0]));
    const missed=pool.filter(w=>state.review.book[w[0]]?.[2]==="Nghe");
    const targets=[...new Set([...shuffled(missed).slice(0,2),...shuffled(pool)])].slice(0,5);
    return targets.map(w=>({
      answer:w[0],text:w[0],hint:w[2],ask:"Chọn từ vừa nghe",
      options:shuffled([w[0],...shuffled(pool.filter(v=>v!==w)).slice(0,3).map(v=>v[0])])
    }));
  }
  return stages.slice(0,mode==="ladder"?6:5).map(level=>{
    const d=shuffled(dialogues.filter(d=>d.level===level))[0], i=Math.floor(Math.random()*d.cues.length);
    const [text,hint]=d.cues[i];
    if(mode==="ladder")return {text,hint,answer:text,ask:d.title+" · Nghe và gõ cả câu",level,scene:dialogues.indexOf(d),line:i};
    const parts=[...text.matchAll(/[a-z]+(?:'[a-z]+)?/gi)];
    const pick=shuffled(parts.filter(m=>m[0].length>2))[0]||parts[0];
    return {text,hint,answer:pick[0],ask:text.slice(0,pick.index)+"_____"+text.slice(pick.index+pick[0].length),level};
  });
}
function beginDrill(mode,deck=makeDeck(mode)) {
  go("drill");
  $("drill").scrollIntoView({block:"nearest"});
  drill={mode,deck,at:0,hits:[],wrong:[],origin:["ear","stress"].includes(mode)?"speak":"listen"};
  $("drillName").textContent=drillLabels[mode];
  $("drillLang").value=$(drill.origin==="speak"?"voiceLang":"accent").value;
  $("drillTempo").value="1";
  renderQuestion();
}
function playQuestion() {
  if(!drill || drill.at>=drill.deck.length)return;
  stopVoice();
  say(drill.deck[drill.at].text,$("drillLang").value,Number($("drillTempo").value));
}
function drillMeter() {
  const {deck,hits,at}=drill;
  $("drillSteps").replaceChildren(...deck.map((_,i)=>element("span","",i<hits.length?(hits[i]?"hit":"missed"):i===at?"current":"")));
}
function gradeDrill(q,answer) {
  const {mode,deck,at,hits,wrong}=drill;
  const result=$("drillFeedback");
  if(page!=="drill"||q!==deck[at]||hits.length!==at)return;
  if(!tokens(answer).length && !q.options){result.textContent="Nhập câu trả lời trước khi chấm.";return;}
  stopVoice();
  const good=q.options?answer===q.answer:compareWords(q.answer,answer).score===100;
  hits.push(good);drillMeter();
  if(!good)wrong.push(q);
  for(const el of $("drillAnswers").children){
    el.disabled=true;
    if(el.textContent===q.answer)el.classList.add("good");
    else if(!good && el.textContent===answer)el.classList.add("bad");
  }
  const c=state.coach;
  if(mode==="ear"){
    const ids=c.confused.filter(id=>id!==q.id);
    c.confused=(good?ids:[q.id,...ids]).slice(0,20);
  }
  if(!good){
    const missing=mode==="ladder"?compareWords(q.answer,answer).edits.filter(([a,b])=>a&&a!==b).map(([a])=>a):tokens(mode==="stress"?q.text:q.answer);
    for(const w of new Set(missing.map(headword).filter(Boolean)))miss(w,"Nghe");
  }
  c.listens++;c.correct+=Number(good);progressTask("listen");award(good?8:2);markDay();save();
  result.replaceChildren(element("strong",(good?"✓ Chính xác · ":"Đáp án · ")+q.answer),element("p",q.hint));
  const actions=element("div","","controls");
  if(mode==="ear")for(const word of q.options)actions.append(button("▶ "+word,()=>say(word,$("drillLang").value,Number($("drillTempo").value))));
  if(mode==="ladder")actions.append(button("Nói đuổi câu này",()=>{
    $("strategy").value="echo";go("shadow");playScene(q.scene,q.line);
  }));
  const next=button(at===deck.length-1?"Kết quả →":"Tiếp →",()=>{
    stopVoice();drill.at++;renderQuestion();
  },"primary");
  actions.append(next);result.append(actions);next.focus();
}
function renderQuestion() {
  const {mode,deck,at,hits,wrong}=drill;
  const q=deck[at], prompt=$("drillPrompt"), choices=$("drillAnswers");
  drillMeter();
  $("drillFeedback").replaceChildren();choices.replaceChildren();prompt.replaceChildren();
  if(!q) {
    $("drillCount").textContent="Hoàn thành";
    prompt.append(element("h2",hits.filter(Boolean).length+" / "+deck.length+" câu đúng"),element("p",wrong.length?"Ôn lại "+wrong.length+" câu vừa nhầm.":"Đã hoàn thành cả lượt. Thử bộ mới nhé!"));
    if(wrong.length)choices.append(button("Ôn câu sai",()=>beginDrill(mode,wrong.map(v=>mode==="ear"?soundQuestion(v.id):v)),"primary"));
    choices.append(button("Bộ mới",()=>beginDrill(mode)),button("Lộ trình",()=>go("journey")));
    $("drillHelp").textContent="Tiến bộ được lưu trên thiết bị.";
    return;
  }
  $("drillCount").textContent=(q.level?q.level+" · ":"")+"Câu "+(at+1)+" / "+deck.length+" · Đúng "+hits.filter(Boolean).length;
  prompt.append(button("▶ Nghe lại",playQuestion),element("h2",q.ask));
  $("drillHelp").textContent=mode==="stress"?"Chọn âm tiết mang trọng âm chính.":"Nghe bằng giọng có sẵn trên thiết bị. Có thể đổi giọng hoặc tốc độ để nghe lại.";
  if(q.options)for(const label of q.options)choices.append(button(label,()=>gradeDrill(q,label)));
  else{
    const input=element("input","");
    input.maxLength=350;input.placeholder=mode==="ladder"?"Gõ cả câu…":"Từ còn thiếu…";
    input.setAttribute("aria-label",input.placeholder);input.spellcheck=false;
    input.onkeydown=e=>{if(e.key==="Enter"&&!e.isComposing){e.preventDefault();if(e.shiftKey)playQuestion();else gradeDrill(q,input.value);}};
    choices.append(input,button("Kiểm tra ↵",()=>gradeDrill(q,input.value),"primary"));input.focus();
  }
  playQuestion();
}
function pronunciationReview() {
  const ids=state.coach.confused;
  $("weakSound").hidden=!ids.length;
  $("weakSound").textContent="Ôn "+ids.length+" cặp âm";
  $("spokenReview").replaceChildren(...state.coach.retryWords.map(k=>button("Luyện lại · "+k,()=>practiceWord(index.get(k)))));
}
function suggestPronunciation(edits,panel) {
  const c=state.coach;
  const missed=[...new Set(edits.filter(([want,got])=>want && want!==got).map(([w])=>w))];
  const correct=new Set(edits.filter(([a,b])=>a===b).map(([w])=>w));
  c.retryWords=[...new Set([...missed.filter(w=>index.has(w)),...c.retryWords.filter(w=>!correct.has(w))])].slice(0,6);
  if(page==="speak")pronunciationReview();
  if(!missed.length)return;
  panel.append(element("p","Từ thiếu hoặc khác mẫu · Nghe rồi đọc lại"));
  const row=element("div","","controls");
  for(const word of missed.slice(0,8))row.append(button("▶ "+word,()=>say(word,$("voiceLang").value,.75)));
  panel.append(row);
}
function setupDrills(){
  for(const id of Object.keys(drillLabels))$(id).onclick=()=>beginDrill(id);
  $("drillLang").onchange=$("drillTempo").onchange=playQuestion;
  $("leaveDrill").onclick=()=>go(drill.origin);
  $("weakSound").onclick=()=>beginDrill("ear",state.coach.confused.map(soundQuestion));
}
