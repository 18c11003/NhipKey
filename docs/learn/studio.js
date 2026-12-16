// SPDX-License-Identifier: GPL-3.0-only
"use strict";
let activeVoice=null;
let localCues=[], timeline=[], cursor=0, playing=false, loopTimer, segmentTimer, sourceURL;
const personal=()=>$("kind").value==="local";
const isStudio=()=>personal() || $("kind").value==="dialog";
function filterScenes() {
  const chosen=dialogues.filter(d=>!$("subject").value||d.topic===$("subject").value);
  const level=$("level").value;
  $("level").replaceChildren();
  option("level","Mọi cấp độ","");
  for (const l of [...new Set(chosen.map(d=>d.level))].sort()) option("level",l,l);
  if (chosen.some(d=>d.level===level)) $("level").value=level;
  $("scene").replaceChildren();
  dialogues.forEach((d,i)=>{
    if (chosen.includes(d) && (!$("level").value||d.level===$("level").value))
      option("scene",(i+1)+". "+d.title+" · "+d.level,i);
  });
  openListening();
}
function openListening() {
  $("cuePractice").replaceChildren();
  stopVoice();
  $("filters").hidden=$("kind").value!=="dialog";
  $("personal").hidden=!personal();
  $("errorReplay").hidden=personal();
  $("accent").hidden=personal();
  $("scope").hidden=!isStudio();
  document.querySelector(".transport").hidden=!isStudio();
  $("subtitle").hidden=$("cueTools").hidden=true;
  $("hear").setAttribute("aria-label","Nghe lại");
  $("nowPlaying").textContent="NGHE CHÉP · ENGLISH";
  if (!isStudio()) return newPrompt();
  const d=dialogues[Number($("scene").value)];
  $("scope").querySelector('[value="chunk"]').disabled=personal();
  if (personal() && $("scope").value==="chunk") $("scope").value="line";
  cursor=0;
  timeline=personal()?localCues:d.cues;
  if (!personal() && $("scope").value==="chunk") {
    timeline=d.cues.flatMap(([en,vi])=>{
      const parts=en.split(" ");
      const mid=Math.ceil(parts.length/2);
      return parts.length<5?[[en,vi]]:[parts.slice(0,mid),parts.slice(mid)].map(p=>[p.join(" "),"Cả câu · "+vi]);
    });
  }
  $("nowPlaying").textContent=personal()?"ÂM THANH CÁ NHÂN":d.topic+"  /  "+d.level+"  ·  "+d.title;
  cuePrompt();
}
function cuePrompt() {
  $("cuePractice").replaceChildren();
  stopVoice();
  transcript=timeline[cursor]?.[0]||"";
  translation=timeline[cursor]?.[1]||"";
  checked=false;
  startedListening=0;
  $("answer").value="";
  $("dictResult").replaceChildren();
  $("notice").textContent="";
  $("position").textContent=timeline.length?(cursor+1)+" / "+timeline.length:"0 / 0";
  $("clue").textContent=transcript?"Nghe rồi nhập phần đang phát. Enter để chấm.":"Chọn phụ đề và tệp âm thanh tương ứng.";
  $("subtitle").hidden=$("cc").getAttribute("aria-pressed")!=="true";
  $("subtitle").replaceChildren();
  $("cueTools").hidden=!transcript;
  for (const token of transcript.split(/(\b[a-z]+\b)/i)) {
    const w=/^[a-z]+$/i.test(token)&&headword(token.toLowerCase());
    $("subtitle").append(w?button(token,()=>{stopVoice();quickLookup(w);}):document.createTextNode(token));
  }
  $("subtitle").append(element("p",translation));
  for (const id of ["hear","answer","grade","giveHint","reveal","forward","previous"])
    $(id).disabled=!transcript || (personal()&&!sourceURL);
}
function moveCue(step) {
  if (!timeline.length) return;
  cursor=(cursor+step+timeline.length)%timeline.length;
  cuePrompt();
}
function nextListening() {
  if (!isStudio()) newPrompt();
  else if (cursor+1===timeline.length && !personal()) {
    const s=$("scene");
    s.selectedIndex=(s.selectedIndex+1)%s.options.length;
    openListening();
  } else moveCue(1);
  playPrompt();
}
function haltPlayback() {
  clearTimeout(loopTimer);
  clearInterval(segmentTimer);
  activeVoice=null;
  playing=false;
  $("audio").pause();
  $("hear").textContent="▶";
  $("hear").setAttribute("aria-label","Nghe lại");
}
function playCue() {
  if (playing) return stopVoice();
  if (!transcript) return;
  playing=true;
  $("hear").textContent="Ⅱ";
  $("hear").setAttribute("aria-label","Dừng");
  if (!checked) $("answer").focus();
  if (!personal()) return say(transcript,$("accent").value,Number($("rate").value));
  const audio=$("audio"),[,,start,end]=timeline[cursor];
  if (!sourceURL || !Number.isFinite(audio.duration) || start>=audio.duration) return mediaError();
  audio.currentTime=start;
  audio.playbackRate=Number($("rate").value);
  segmentTimer=setInterval(()=>{if (audio.currentTime>=end || audio.ended) speechEnded();},35);
  audio.play().catch(mediaError);
}
function mediaError() {
  haltPlayback();
  $("localStatus").textContent="Không phát được đoạn này. Kiểm tra tệp và thời gian phụ đề.";
}
function speechEnded() {
  if (readingAloud) return finishReading();
  if (boothFinished()) return;
  if (!playing) return;
  haltPlayback();
  if (checked) return;
  const all=$("scope").value==="all", repeat=$("loop").getAttribute("aria-pressed")==="true";
  if (!(all && cursor+1<timeline.length) && !repeat) return;
  loopTimer=setTimeout(()=>{
    if (page!=="listen") return;
    // Never erase an unfinished answer during continuous listening.
    if (all && $("answer").value && !checked) return;
    if (all) moveCue(1);
    playCue();
  },550);
}
function playError(edits) {
  stopVoice();
  if (personal()) return playCue();
  const i=edits.findIndex(([a,b])=>a && a!==b);
  const fragment=(i<0?edits:edits.slice(Math.max(0,i-1),i+3)).map(([a])=>a).filter(Boolean).join(" ");
  if (fragment) say(fragment,$("accent").value,Number($("rate").value));
}
function parseCues(text) {
  function seconds(value) {
    const t=value.trim().replace(",",".");
    if (!/^(?:\d{1,3}:)?[0-5]\d:[0-5]\d\.\d{3}$/.test(t)) return NaN;
    return t.split(":").reduce((sum,n)=>sum*60+Number(n),0);
  }
  const result=[];
  for (const block of text.replace(/\r/g,"").trim().split(/\n[ \t]*\n/)) {
    const lines=block.split("\n"), i=lines.findIndex(l=>l.includes("-->"));
    if (i<0) continue;
    const [a,b]=lines[i].split("-->");
    const start=seconds(a),end=seconds(b.trim().split(/\s/)[0]);
    const clean=lines.slice(i+1).map(l=>l.replace(/<[^>]*>/g,"").trim()).filter(Boolean);
    const vi=clean.findIndex((l,j)=>j>0 && /[À-ỹ]/.test(l));
    const en=clean.slice(0,vi<0?clean.length:vi).join(" ");
    if (end>start && en.length<=350 && tokens(en).length)
      result.push([en,vi<0?"":clean.slice(vi).join(" "),start,end]);
  }
  return result.sort((a,b)=>a[2]-b[2]);
}
function setupStudio() {
  option("subject","Mọi chủ đề","");
  for (const t of new Set(dialogues.map(d=>d.topic))) option("subject",t,t);
  $("subject").onchange=$("level").onchange=filterScenes;
  $("scene").onchange=$("scope").onchange=openListening;
  $("previous").onclick=()=>moveCue(-1);
  $("forward").onclick=()=>moveCue(1);
  for (const id of ["loop","cc"]) $(id).onclick=()=>{
    const on=$(id).getAttribute("aria-pressed")!=="true";
    $(id).setAttribute("aria-pressed",String(on));
    if (id==="cc") $("subtitle").hidden=!on;
    if (id==="loop" && !on) clearTimeout(loopTimer);
  };
  $("recording").onchange=()=>{
    const file=$("recording").files[0];
    if (!file) return;
    stopVoice();
    if (sourceURL) URL.revokeObjectURL(sourceURL);
    sourceURL=URL.createObjectURL(file);
    $("audio").classList.toggle("videoFile",/\.mp4$/i.test(file.name));
    $("audio").src=sourceURL;
    $("audio").onerror=mediaError;
    $("localStatus").textContent=localCues.length?localCues.length+" đoạn":"Chọn phụ đề SRT hoặc VTT để nghe chép.";
    openListening();
  };
  $("subtitles").onchange=async()=>{
    const file=$("subtitles").files[0];
    if (!file) return;
    try {localCues=file.size<=2000000?parseCues(await file.text()):[];}
    catch {localCues=[];}
    $("localStatus").textContent=localCues.length?localCues.length+" đoạn · "+(sourceURL?"Sẵn sàng":"Chọn thêm MP3, WAV hoặc MP4"):"Cần SRT hoặc VTT tiếng Anh, tối đa 2 MB.";
    if (page==="listen" && personal()) openListening();
  };
  filterScenes();
}
