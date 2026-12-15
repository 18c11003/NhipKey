// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
let seed=0, randomState=0, rival=null;
const raceModes=Object.keys(races);
const raceHome="https://18c11003.github.io/NhipKey/learn/";
function battleCode(result) {
  const parts=[seed,raceModes.indexOf($("mode").value),Number($("seconds").value)];
  if (result) parts.push(result.hits,result.accuracy);
  return "v1-"+parts.join("-");
}
function joinBattle(value) {
  const code=value.trim().split("#race/").pop();
  const match=/^v1-(\d{1,10})-([0-3])-(15|30|60|120)(?:-(\d{1,5})-(\d{1,3}))?$/.exec(code);
  if (!match || +match[1]<1 || +match[1]>4294967295 || +match[4]>+match[3]*60 || +match[5]>100) {
    $("notice").textContent="Mã thi đấu không hợp lệ.";return;
  }
  seed=+match[1];
  $("mode").value=raceModes[+match[2]];
  $("seconds").value=match[3];
  rival=match[4]?{hits:+match[4],accuracy:+match[5]}:null;
  go("race");
}
function setBattle(daily=false) {
  rival=null;
  seed=daily?dayNumber():crypto.getRandomValues(new Uint32Array(1))[0]||1;
  if (daily) {$("mode").value="English";$("seconds").value="60";}
  begin();
}
function prepareBattle() {
  if (!seed) seed=dayNumber();
  randomState=seed;
  $("invite").value=raceHome+"#race/"+battleCode();
  $("opponent").textContent="Đề "+seed+(rival?" · Đối thủ "+Math.round(12*rival.hits/Number($("seconds").value))+" WPM · "+rival.accuracy+"%":"");
}
function raceText() {
  // v1 uses fixed phrase lists. Keep their order stable for shared links.
  randomState=(Math.imul(randomState,1664525)+1013904223)>>>0;
  const pool=races[$("mode").value];
  return pool[Math.floor((randomState/4294967296)*pool.length)]+" ";
}
function finishBattle(result) {
  result.code=battleCode(result);
  $("invite").value=raceHome+"#race/"+result.code;
  if (rival) {
    const delta=result.hits-rival.hits||result.accuracy-rival.accuracy;
    $("detail").append(element("div",delta>0?"Bạn thắng!":delta<0?"Đối thủ dẫn trước":"Hoà điểm"));
  }
}
async function copyBattle(post) {
  const result=round?.finished && lastResult?.code?lastResult:null;
  const message=post && result?"Mình đạt "+result.wpm+" WPM · "+result.accuracy+"% trên NhipKey. Thử cùng đề nhé! ":"";
  const value=message+$("invite").value;
  if (native) native.postMessage({action:"copy",value});
  else {
    try { await navigator.clipboard.writeText(value); }
    catch { $("invite").select(); $("notice").textContent="Nhấn ⌘C hoặc Ctrl+C để sao chép liên kết.";return; }
  }
  $("notice").textContent="Đã sao chép. Gửi liên kết để bạn bè thi cùng đề.";
}
function setupBattle() {
  $("newBattle").onclick=()=>setBattle();
  $("dayBattle").onclick=()=>setBattle(true);
  $("join").onclick=()=>joinBattle($("joinCode").value);
  $("copyBattle").onclick=()=>copyBattle(false);
  $("copyScore").onclick=()=>copyBattle(true);
  for (const id of ["mode","seconds"]) $(id).onchange=()=>{rival=null;begin();};
  window.addEventListener("hashchange",()=>{if (location.hash.startsWith("#race/")) joinBattle(location.hash);});
}
