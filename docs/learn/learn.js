// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const native = window.webkit?.messageHandlers?.nhipLearn;
const key = "nhipkey.learn.v1";
const index = new Map(words.map(w=>[w[0],w]));
const topics = [...new Set(words.map(w=>w[7]))];
const pages = ["master","dict","study","race","stats","cards","today","listen","review","speak","shadow","journey"];
const pageSize = 60;
const searchTerms = new Map(words.map(w=>[w[0],norm(w[2])]));
let offset = 0;
let page, activeWord = words[0], studying = words[0], queue = [], lastResult;
const emptyState = () => ({schema:20,masteryDays:[],training:newTraining(),review:freshReview(),coach:newCoach(),history:[],saved:[],learned:[],lessons:[],reviews:[],days:[],mission:null});
let state = emptyState();
const warnStorage = () => $("storage").textContent = "Không lưu được tiến bộ lâu dài.";
try {
  const raw = native ? window.nhipProgress : localStorage.getItem(key);
  if (raw) {
    const data = JSON.parse(raw);
    for (const field of ["saved","learned","lessons","history"]) {
      if (!Array.isArray(data[field])) throw Error("Invalid data");
    }
    if (Array.isArray(data.masteryDays))
      state.masteryDays=[...new Set(data.masteryDays.filter(n=>Number.isSafeInteger(n)&&n>0&&n<=dayNumber()))].slice(-30);
    if (["light","dark","system"].includes(data.theme)) state.theme=data.theme;
    state.english=data.english===true;
    state.coach=restoreCoach(data.coach);
    state.review=restoreReview(data.review);
    state.training=restoreTraining(data.training);
    if (!data.schema || data.schema<15) data.lessons=data.lessons.map(i=>oldLessonPositions[i]);
    state.lessons = [...new Set(data.lessons.filter(i=>Number.isInteger(i) && !!lessons[i]))];
    restoreMemory(data);
    state.history = data.history.filter(r=>r && Number.isFinite(r.wpm) && Number.isFinite(r.date)).slice(0,100);
    for (const field of ["saved","learned"]) state[field] = data[field].filter(w=>index.has(w));
  }
} catch { warnStorage(); }
function save() {
  updateStreak();
  try {
    state.reviews = [...schedule];
    const value = JSON.stringify(state);
    if (native) native.postMessage({action:"progress",value});
    else localStorage.setItem(key,value);
  } catch { warnStorage(); }
}
function element(tag,text,cls="") {
  const el = document.createElement(tag);
  el.textContent = text;
  el.className = cls;
  return el;
}
function button(label,fn,cls) {
  const b=element("button",label,cls);
  b.onclick=fn;
  return b;
}
function option(select,label,value) {
  const opt=element("option",label);
  opt.value=value;
  $(select).append(opt);
}
function norm(s) {
  return s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/đ/g,"d");
}
function say(word,lang,rate=0.84) {
  $("notice").textContent="";
  if (native) return native.postMessage({action:"speak",value:word,lang,rate:String(rate)});
  const unavailable = () => { speechFailed(); haltPlayback(); $("notice").textContent="Không có giọng đọc. Hãy kiểm tra giọng tiếng Anh trên thiết bị."; };
  if (!window.speechSynthesis) return unavailable();
  speechSynthesis.cancel();
  const u = new SpeechSynthesisUtterance(word);
  u.onboundary=e=>highlightSpeech(e.charIndex);
  u.onend=()=>{if (u===activeVoice) speechEnded();};
  activeVoice=u;
  u.lang=lang; u.rate=rate;
  const voice = speechSynthesis.getVoices().find(v=>v.localService && v.lang.replace("_","-").toLowerCase()===lang.toLowerCase());
  if (!voice) return unavailable();
  u.voice=voice;
  u.onerror=e=>{if (!["interrupted","canceled"].includes(e.error)) unavailable();};
  speechSynthesis.speak(u);
}
function group(id) {
  const value=$(id).value;
  if (vocabularySets.has(value)) return vocabularySets.get(value).map(w=>index.get(w));
  if (value==="examples") return words.filter(w=>w[5]);
  if (value==="saved") return state.saved.map(w=>index.get(w));
  return words.filter(w=>!value || w[7]===value);
}
function wordHead(w,hidden=false) {
  const head=element("div","","wordHead");
  const info=element("div","");
  info.append(element("h2",hidden?w[2]:w[0]),element("p",hidden?w[7]+" · "+w[0].length+" chữ cái":w[2]));
  const picture=w[1]||pictureHints.get(w[0]);
  if (picture) head.append(element("div",picture,"glyph"));
  else if (!hidden && topicCues.has(w[0])) {
    const [icon,name]=topicCues.get(w[0]);
    head.append(element("div",icon,"glyph"));
    info.append(element("small","Gợi ý chủ đề · "+name,"small"));
  }
  head.append(info);
  return head;
}
function showWord(w) {
  activeWord=w;
  const card=$("definition");
  const sound=pronunciation(w);
  const example=usage(w);
  const controls=element("div","","controls");
  const saved = state.saved.includes(w[0]);
  controls.append(button("Flashcard",()=>openCard(w)),button("Luyện từ này →",()=>{
    $("deck").value=w[7]; queue=[];
    studying=w; go("study");
    entry.focus();
  },"primary"), button(saved?"★ Đã lưu":"☆ Lưu từ",()=>{
    if (saved) state.saved=state.saved.filter(x=>x!==w[0]);
    else state.saved.unshift(w[0]);
    queue=[]; save(); lookup(w);
  }));
  controls.append(button("Phát âm",()=>practiceWord(w)));
  controls.append(button("Nghe chép",()=>{
    $("kind").value="word";go("listen");newPrompt(w);playPrompt();
  }));
  card.replaceChildren(wordHead(w),sound);
  if (example) card.append(example);
  card.append(wordInfo(w),sensePanel(w),referenceLinks(w[0]),controls);
  for (const b of $("list").children) b.classList.toggle("selected",b.dataset.word===w[0]);
}
function usage(w) {
  if (!w[5]) return null;
  const example=element("div",w[5],"example");
  example.append(element("p",w[6]));
  return example;
}
function lookup(prefer,requested=0) {
  if (searchBank()) return;
  showEssentialProgress();
  const q=norm($("search").value.trim());
  const root=showRoot(q);
  const rank=w=>w[0]===q?0:w[0]===root?1:w[0].startsWith(q)?2:searchTerms.get(w[0])===q?3:4;
  const matches=group("topic").filter(w=>w[0]===root||w[0].includes(q)||searchTerms.get(w[0]).includes(q));
  if (q) matches.sort((a,b)=>rank(a)-rank(b)||Number(!!b[1])-Number(!!a[1])||a[0].localeCompare(b[0]));
  $("total").textContent = matches.length.toLocaleString("vi-VN") + " / 50.000 từ";
  const at=matches.indexOf(prefer);
  offset=at>=0 ? Math.floor(at/pageSize)*pageSize : requested;
  $("pager").hidden=matches.length<=pageSize;
  $("prevPage").disabled=offset===0;
  $("nextPage").disabled=offset+pageSize>=matches.length;
  $("pageNo").textContent=(offset/pageSize+1)+" / "+Math.ceil(matches.length/pageSize);
  $("list").replaceChildren(...matches.slice(offset,offset+pageSize).map(w=>{
    const b=button(w[0],()=>{showWord(w);rememberWord(w);});
    b.dataset.word=w[0];
    if (w[1]) b.prepend(element("span",w[1]));
    return b;
  }));
  if (!matches.length) {
    $("definition").textContent = "Chưa có từ phù hợp trong bộ này. Thử nhóm khác hoặc tìm bằng tiếng Việt.";
    suggestions(q);
    return;
  }
  const w=at>=0?prefer:matches[offset];
  showWord(w);
  const current=$("list").querySelector(".selected");
  $("list").scrollTop = current.offsetTop - $("list").firstChild.offsetTop;
  $("list").scrollLeft = current.offsetLeft - $("list").firstChild.offsetLeft;
}
function nextWord() {
  const pool=group("deck");
  if (!queue.length) {
    queue=pool.filter(w=>w!==studying || pool.length===1);
    for (let i=queue.length-1;i>0;i--) {
      const j=Math.floor(Math.random()*(i+1));
      [queue[i],queue[j]]=[queue[j],queue[i]];
    }
    const learned=new Set(state.learned);
    queue.sort((a,b)=>Number(learned.has(a[0]))-Number(learned.has(b[0])));
  }
  studying=queue.shift();
  begin();
}
function begin() {
  clearInterval(tick);
  round=null;
  $("notice").textContent="";
  $("trainer").hidden=false;
  if (page==="today") return daily();
  if (page==="study") {
    const w=studying;
    $("skip").disabled=!w;
    if (!w) {
      $("trainer").hidden=true;
      $("prompt").textContent="Hãy lưu từ trong Từ điển hoặc chọn bộ từ khác.";
      return;
    }
    const tools=element("div","","controls");
    tools.append(button("▶ Nghe",()=>say(w[0],"en-US")),button("Tra nghĩa",()=>{
      $("topic").value=""; $("search").value=w[0]; activeWord=w; go("dict");
    }));
    const line=element("div","","row");
    line.append(wordHead(w,true),tools);
    $("prompt").replaceChildren(line);
    startRound(w[0],"Học từ");
  } else if (page==="race") {
    prepareBattle();
    const seconds=Number($("seconds").value);
    startRound(raceText(),$("mode").value+" · "+seconds+" s",seconds);
  } else {
    const i=Number($("lesson").value);
    selectTrack(i);
    const [name,objective,text]=lessons[i];
    $("objective").textContent=objective;
    startRound(text,"Bài "+(i+1)+" · "+name);
  }
}
function record(result) {
  lastResult=result;
  finishCourse(result);
  finishPace(result);
  if (result.hits) progressTask("type");
  const normal = result.label!=="Luyện phím hay sai";
  if (result.hits) {markDay();award(Math.min(30,Math.ceil(result.hits/5)));}
  $("copyScore").hidden=page!=="race" || !normal;
  if (page==="race" && normal) finishBattle(result);
  if (normal && page==="today") finishDaily();
  if (normal && page==="study") {
    if (!state.learned.includes(studying[0])) state.learned.push(studying[0]);
    const sentence = usage(studying);
    if (sentence && result.label==="Học từ") {
      sentence.append(button("Gõ cả câu →",()=>{
        startRound(studying[5],"Gõ câu");
        entry.focus();
      }));
    }
    if (sentence) $("detail").append(sentence);
  }
  if (normal && !round.custom && page==="master") {
    const id=$("lesson").selectedIndex;
    if (!state.lessons.includes(id)) state.lessons.push(id);
    markLessons();
  }
  $("next").textContent=page==="race"?"Đua tiếp":page==="master"?"Bài tiếp →":"Từ tiếp →";
  finishPersonal(result);
  state.history.unshift(result);
  state.history.length=Math.min(100,state.history.length);
  save();
}
function markLessons() {
  const passed=new Set(state.lessons);
  Array.from($("lesson").options).forEach((opt,i)=>{
    const text=(passed.has(i)?"✓ ":"")+(i+1)+". "+lessons[i][0];
    if (opt.textContent!==text) opt.textContent=text;
  });
}
function stats() {
  coach();
  showTransitions();
  renderCalendar();
  lastResult=state.history[0];
  const best=Math.max(0,...state.history.filter(r=>/ s$/.test(r.label)).map(r=>r.wpm));
  $("totals").replaceChildren(...[[state.lessons.length+"/"+lessons.length,"Bài đã xong"],[state.learned.length,"Từ đã luyện"],[state.saved.length,"Từ đã lưu"],[best,"WPM đua tốt nhất"]].map(([value,name])=>{
    const card=element("div",name,"card");card.prepend(element("strong",value));return card;
  }));
  $("history").replaceChildren(...state.history.map(r=>{
    const line=element("div",r.label,"row");
    line.append(element("span",new Date(r.date).toLocaleDateString("vi-VN")+" · "+r.wpm+" WPM · "+r.accuracy+"%"));
    return line;
  }));
  if (!lastResult) $("history").textContent="Hoàn thành một bài để xem kết quả ở đây.";
  $("stats").querySelector(".share").disabled=!lastResult;
}
function share(dailyScore=false) {
  const daily=dailyScore===true;
  if (!daily && !lastResult) return;
  const scores=daily?cupState().scores:null;
  const r=daily?{wpm:scores[0],accuracy:scores[1]}:lastResult;
  const canvas=document.createElement("canvas");
  canvas.width=1200; canvas.height=630;
  const ctx=canvas.getContext("2d");
  ctx.fillStyle="#064643";ctx.fillRect(0,0,1200,630);
  ctx.fillStyle="#d3f4ac";ctx.font="bold 43px sans-serif";
  ctx.fillText("NhipKey   /   English Mastery",70,95);
  ctx.fillStyle="white";ctx.font="bold 124px sans-serif";
  ctx.fillText(r.wpm+" WPM",65,265);
  ctx.font="bold 46px sans-serif";
  if (daily) {
    ctx.fillText(scoreboard(scores),70,355,1060);
    ctx.font="36px sans-serif";ctx.fillText("Daily Challenge   /   "+$("cupDate").textContent,70,435);
    ctx.font="28px sans-serif";ctx.fillText(state.masteryDays.length+"/30 days   ·   "+state.lessons.length+" lessons   ·   "+state.learned.length+" words   ·   Self-reported",70,493);
  } else {
  ctx.fillText(r.accuracy+"% chính xác   ·   "+r.hits+" phím đúng",70,350);
  ctx.font="36px sans-serif";ctx.fillText(r.label+"   /   "+r.duration+" giây",70,431,1060);
  ctx.fillStyle="#d3f4ac";ctx.font="bold 35px sans-serif";
  if (r.code) ctx.fillText("Thi cùng đề · "+r.code,70,492);
  }
  ctx.fillStyle="#d3f4ac";ctx.font="bold 35px sans-serif";
  ctx.fillText("github.com/18c11003/NhipKey",70,560);
  if (native) return native.postMessage({action:"png",value:canvas.toDataURL("image/png").split(",")[1]});
  canvas.toBlob(blob=>{
    if (!blob) { $("notice").textContent="Không tạo được ảnh."; return; }
    const link=document.createElement("a");
    link.href=URL.createObjectURL(blob); link.download="NhipKey-English-Mastery.png"; link.click();
    setTimeout(()=>URL.revokeObjectURL(link.href),30000);
  });
}
function go(id) {
  if (page) {stopReading();stopVoice();leaveBooth();}
  leaveSession(id);
  drill=null;
  $("race").classList.remove("short");$("sprintHeader").hidden=true;
  $("drill").hidden=id!=="drill";
  clearInterval(tick);
  round=null;
  $("erase").dataset.confirm="";
  $("erase").textContent="Xoá tiến bộ và từ đã lưu…";
  page=pages.includes(id)||id==="drill"?id:"master";
  $("notice").textContent="";
  for (const b of document.querySelectorAll("[data-page]")) {
    if (b.dataset.page===page) b.setAttribute("aria-current","page");
    else b.removeAttribute("aria-current");
  }
  for (const name of pages) $(name).hidden=name!==page;
  $("trainer").hidden=true;
  updateStreak();
  if (page==="race") showCup();
  $("typingTools").hidden=$("heatTools").hidden=page!=="master";
  if (page==="drill") return;
  if (page==="master")updateTypingFocus();
  if (page==="speak") {showSound();pronunciationReview();}
  else if (page==="shadow") showShadow();
  else if (page==="journey") drawJourney();
  else if (page==="dict") {showRecent();lookup(activeWord);}
  else if (page==="listen") openListening();
  else if (page==="review") showReview();
  else if (page==="cards") showCards();
  else if (page==="stats") stats();
  else if (page==="study" && !group("deck").includes(studying)) nextWord();
  else begin();
}
if (native) document.body.classList.add("native");
else window.speechSynthesis?.getVoices();
setupDictionary();
option("pack","Đến hạn ôn","due");
for (const id of ["topic","deck","pack"]) {
  option(id,id==="pack"?"Tất cả thẻ":"Tất cả nhóm","");
  option(id,"★ Từ đã lưu","saved");
  option(id,"Có ví dụ song ngữ","examples");
  for (const t of vocabularySets.keys()) option(id,t,t);
  for (const t of topics) option(id,t,t);
}
lessons.forEach(([name],i)=>option("lesson",name,i));
setupAcademy();
setupListening();
setupStudio();
setupReview();
setupBattle();
setupCup();
setupCourses();
setupTraining();
setupBooth();
setupShadow();
setupCoach();
setupPersonal();
setupMastery();
setupDrills();
markLessons();
makeKeyboard();
for (const b of document.querySelectorAll("[data-page]")) b.onclick=()=>go(b.dataset.page);
for (const b of document.querySelectorAll(".share")) b.onclick=share;
setupMemory();
$("prevPage").onclick=()=>lookup(null,offset-pageSize);
$("nextPage").onclick=()=>lookup(null,offset+pageSize);
$("search").oninput=$("topic").onchange=()=>lookup();
$("deck").onchange=()=>{queue=[];nextWord();};
$("skip").onclick=nextWord;
$("lesson").onchange=begin;
$("reset").onclick=$("retry").onclick=retryTyping;
$("next").onclick=()=>{
  if (page==="master") $("lesson").selectedIndex=($("lesson").selectedIndex+1)%lessons.length;
  if (page==="study") nextWord(); else begin();
  entry.focus();
};
$("erase").onclick=()=>{
  const el=$("erase");
  if (el.dataset.confirm!=="yes") {
    el.dataset.confirm="yes";
    el.textContent="Xác nhận xoá tất cả trong 5 giây";
    setTimeout(()=>{el.dataset.confirm="";el.textContent="Xoá tiến bộ và từ đã lưu…";},5000);
    return;
  }
  state=emptyState(); opponentDay=null; schedule.clear(); currentCard=null;
  $("saveLookups").checked=false;chosenWord=null;$("material").value="pairs";showRecent();$("remindBanner").hidden=true;
  queue=[];save();markLessons();stats();el.dataset.confirm="";
  el.textContent="Xoá tiến bộ và từ đã lưu…";
};
if (location.hash==="#reader") {go("listen");$("readingRoom").open=true;}
else if (location.hash.startsWith("#race/")) {go("race");joinBattle(location.hash);}
else if (location.hash.startsWith("#daily/")) readChallenge(location.hash);
else if (/^#dict\/[a-z]{1,50}$/.test(location.hash) && index.has(location.hash.slice(6))) findWord(location.hash.slice(6));
else if (/^#essential\/(3000|5000|10000)$/.test(location.hash)) chooseEssential(Number(location.hash.slice(11)));
else if(location.hash==="#sprint")startSprint();
else go(pages.includes(location.hash.slice(1))?location.hash.slice(1):"master");
