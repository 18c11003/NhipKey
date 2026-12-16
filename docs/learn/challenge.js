// SPDX-License-Identifier: GPL-3.0-only
"use strict";
let cupRun=null, opponentDay=null;
function leaveSession(id) {
  clearTimeout(maskTimer);
  cupRun=null;
  $("recall").disabled=false;
  $("reviewPlan").hidden=$("notebook").parentElement.hidden=false;
  $("listen").classList.remove("contest");
  $("kind").disabled=false;
  focusMode(false);
}
function cupDay() {return opponentDay?.day??dayNumber();}
function cupState() {
  const day=cupDay();
  // Replaying an older invitation must not replace today's personal best.
  if (day!==dayNumber()) return opponentDay.attempt;
  if (state.review.cup.day!==day) state.review.cup={day,scores:[0,0,0,0,0,0]};
  return state.review.cup;
}
function scoreboard([wpm,acc,listen,vocab,code,speak=0]) {
  return wpm+" WPM · "+acc+"% đúng · Nghe "+listen+"% · Từ "+vocab+"/10 · Code "+code+" WPM · Nói "+speak+"/3";
}
function showCup() {
  const {day,scores}=cupState();
  $("cupDate").textContent=new Date(day*86400000).toISOString().slice(0,10);
  $("events").replaceChildren(button("60 giây",()=>speedEvent("English"),"primary"),button("5 câu nghe",startListeningEvent),
    button("10 từ",()=>{
      const list=Array.from({length:10},(_,i)=>words[(day*17+i*31)%300][0]);
      go("review");cupRun={type:"words"};
      $("recall").value="meaning";$("recall").disabled=true;
      $("reviewPlan").hidden=$("notebook").parentElement.hidden=true;
      startReview(list);
    }),button("Code",()=>speedEvent("Code")),button("3 câu nói",speakChallenge));
  drawCupPath();
  $("scores").textContent="Bạn · "+scoreboard(scores);
  if (opponentDay) $("scores").append(element("p","Bạn bè · "+scoreboard(opponentDay.scores)),button("Về hôm nay",()=>{opponentDay=null;showCup();}));
  $("dailyURL").value=raceHome+"#daily/"+[day,...scores].join("-");
  $("shareDay").hidden=!scores.some(Boolean);
}
function speedEvent(mode) {
  rival=null; seed=cupDay();
  $("seconds").value="60";$("mode").value=mode;
  begin();round.cup=mode;entry.focus();
}
function finishSpeed(result) {
  const s=cupState().scores;
  if (round.cup==="Code") s[4]=Math.max(s[4],result.wpm);
  else if (result.wpm>s[0] || (result.wpm===s[0] && result.accuracy>s[1])) [s[0],s[1]]=[result.wpm,result.accuracy];
  if(result.hits) eventDone(round.cup==="Code"?8:1);
  showCup();
}
function startListeningEvent() {
  $("kind").value="dialog";$("scope").value="line";
  $("subject").value="";$("level").value="";
  filterScenes();$("scene").value=cupDay()%dialogues.length;
  $("cc").setAttribute("aria-pressed","false");$("loop").setAttribute("aria-pressed","false");
  go("listen");
  $("listen").classList.add("contest");$("kind").disabled=true;
  cupRun={type:"listen",sum:0};
}
function listeningEvent(score,reveal) {
  if (cupRun?.type!=="listen") return false;
  cupRun.sum+=reveal?0:score;
  if (cursor===4) {
    const scores=cupState().scores;
    scores[2]=Math.max(scores[2],Math.round(cupRun.sum/5));
    eventDone(2);save();go("race");
  } else $("dictResult").append(button("Câu tiếp →",()=>{moveCue(1);playCue();},"primary"));
  return true;
}
function wordEvent(score) {
  if (cupRun?.type!=="words") return false;
  const scores=cupState().scores;
  scores[3]=Math.max(scores[3],score);
  eventDone(4);save();go("race");return true;
}
function readChallenge(hash) {
  const match=/^#daily\/(\d{5})-(\d{1,3})-(\d{1,3})-(\d{1,3})-(\d{1,2})-(\d{1,3})(?:-([0-3]))?$/.exec(hash);
  opponentDay=null;
  if (match) {
    const [day,...scores]=match.slice(1).map(v=>Number(v||0));
    if (scores[1]<=100 && scores[2]<=100 && scores[3]<=10 && day>0) opponentDay={day,scores,attempt:{day,scores:[0,0,0,0,0,0]}};
  }
  go("race");
  if (!opponentDay) $("notice").textContent="Liên kết thi không hợp lệ.";
}
function setupCup() {
  const join=$("join").onclick;
  $("join").onclick=()=>{
    const code=$("joinCode").value.trim();
    if (code.includes("#daily/")) readChallenge(code.slice(code.indexOf("#daily/")));
    else join();
  };
  for (const id of ["badge","dayCopy"]) $(id).onclick=async()=>{
    const s=cupState().scores, url=raceHome+"#daily/"+[cupDay(),...s].join("-");
    const value=id==="badge"?"[![NhipKey](https://img.shields.io/badge/NhipKey-"+s[0]+"%20WPM%20%7C%20"+s[1]+"%25-006b5f)]("+url+")":url;
    $("dailyURL").value=value;
    if (native) native.postMessage({action:"copy",value});
    else try {await navigator.clipboard.writeText(value);}
    catch {$("dailyURL").select();return;}
    $("notice").textContent="Đã chép";
  };
  $("dayPng").onclick=()=>share(true);
  window.addEventListener("hashchange",()=>{if(location.hash.startsWith("#daily/"))readChallenge(location.hash);});
}
