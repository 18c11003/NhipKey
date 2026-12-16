// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const tokens=text=>text.toLowerCase().match(/[a-z]+(?:'[a-z]+)?/g)||[];
let sentences=[...new Map(words.filter(w=>/^[A-Z].+[.?!]$/.test(w[5]) && tokens(w[5]).length>=3)
  .map(w=>[w[5],w])).values()];
let promptWord=null, transcript="", translation="", checked=false, startedListening=0;

function stopVoice() {
  haltPlayback();
  if (native) native.postMessage({action:"stop",value:""});
  else window.speechSynthesis?.cancel();
}
function newPrompt(requested) {
  stopVoice();
  $("notice").textContent="";
  const mode=$("kind").value;
  if (isStudio()) return cuePrompt();
  const pool=mode==="word"?words:mode==="saved"?group("kind"):sentences;
  let pick=requested;
  if (!pick && pool.length) {
    const n=Math.floor(Math.random()*pool.length);
    pick=pool[n]===promptWord?pool[(n+1)%pool.length]:pool[n];
  }
  promptWord=pick;
  transcript=pick?(mode==="sentence"?pick[5]:pick[0]):"";
  translation=pick?(mode==="sentence"?pick[6]:pick[2]):"";
  checked=false;
  startedListening=0;
  $("answer").value="";
  $("dictResult").replaceChildren();
  $("clue").textContent=pick?"Nghe rồi nhập "+(mode==="sentence"?"cả câu":"một từ")+". Không phân biệt hoa thường và dấu câu.":"Hãy lưu một từ trong Từ điển trước.";
  for (const id of ["hear","giveHint","answer","grade","reveal"]) $(id).disabled=!pick;
}
function playPrompt() {
  if (!transcript) return;
  if (!startedListening) startedListening=performance.now();
  if (isStudio()) return playCue();
  say(transcript,$("accent").value,Number($("rate").value));
  if (!checked) $("answer").focus();
}

// Word-level edit distance with backtracking keeps the rest aligned after one missing word.
function compareWords(expected,actual) {
  const a=tokens(expected),b=tokens(actual);
  const cost=Array.from({length:a.length+1},(_,i)=>Array.from({length:b.length+1},(_,j)=>i+j));
  for (let i=1;i<=a.length;i++) for (let j=1;j<=b.length;j++)
    cost[i][j]=Math.min(cost[i-1][j]+1,cost[i][j-1]+1,cost[i-1][j-1]+Number(a[i-1]!==b[j-1]));
  let i=a.length,j=b.length;
  const edits=[];
  while (i||j) {
    if (i&&j&&cost[i][j]===cost[i-1][j-1]+Number(a[i-1]!==b[j-1])) edits.push([a[--i],b[--j]]);
    else if (i&&cost[i][j]===cost[i-1][j]+1) edits.push([a[--i],""]);
    else edits.push(["",b[--j]]);
  }
  return {edits:edits.reverse(),score:Math.round(100*(1-cost[a.length][b.length]/Math.max(a.length,b.length,1)))};
}
function headword(token) {
  const stems=[token,token.replace(/s$/,""),token.replace(/es$/,""),token.replace(/ies$/,"y"),
    token.replace(/(ed|ing)$/,""),token.replace(/(ed|ing)$/,"e")];
  return stems.find(w=>index.has(w));
}
function checkPrompt(reveal=false) {
  if (checked || !transcript) return;
  const attempt=$("answer").value.trim();
  if (!reveal && !tokens(attempt).length) {
    $("clue").textContent="Nhập đáp án hoặc chọn Xem đáp án để bỏ qua.";return;
  }
  stopVoice();
  checked=true;
  $("grade").disabled=$("reveal").disabled=$("answer").disabled=true;
  const {edits,score}=compareWords(transcript,attempt);
  const result=$("dictResult");
  const elapsed=Math.max(1,(performance.now()-startedListening)/1000);
  const chars=edits.reduce((n,[want,got])=>n+(want===got?got.length:0),0);
  const speed=startedListening?Math.round(12*chars/elapsed):null;
  result.append(element("h2",reveal?"Đáp án":score+"% chính xác"+(speed===null?"":" · "+speed+" WPM")));
  const diff=element("div","","diff");
  const wrong=new Set();
  if (!reveal) {
    for (const [want,got] of edits) {
      if (want===got) diff.append(element("span",want,"correct"));
      else {
        if (got) diff.append(element("del",got));
        if (want) {
          diff.append(element("ins",want));
          const id=headword(want);
          if (id && $("kind").value!=="local") wrong.add(id);
        }
      }
    }
    result.append(diff);
    for (const key of wrong) {
      if (!state.saved.includes(key)) state.saved.unshift(key);
      if ($("kind").value!=="local") miss(key,"Nghe");
      schedule.set(key,[Date.now(),0,nextEase(key,0)]);
    }
    queue=[];
    const c=state.coach;
    progressTask("listen");
    c.listens++;
    c.correct+=Number(score===100);
    award(score===100?12:3);
    markDay();save();
  }
  result.append(element("strong",transcript),element("p",translation));
  if (wrong.size) result.append(element("p","Đã thêm vào thẻ đến hạn · "+[...wrong].join(", "),"small"));
  const links=element("div","","controls");
  for (const key of new Set(tokens(transcript).map(headword).filter(Boolean)))
    links.append(button(key,()=>findWord(key)));
  result.append(links);
  if (wrong.size) result.append(button("Ôn lỗi nghe",()=>{$("pack").value="due";go("cards");}));
  if (listeningEvent(score,reveal)) return;
  if (!reveal && score<100 && !personal()) {
    result.append(button("↻ Nghe đoạn sai",()=>playError(edits)));
    if ($("repeatError").checked) playError(edits);
  }
  result.append(button("Nghe tiếp →",nextListening,"primary"));
}
function setupListening() {
  sentences=sentences.filter(w=>tokens(w[5]).every(headword));
  $("kind").onchange=openListening;
  $("hear").onclick=playPrompt;
  $("giveHint").onclick=()=>{$("clue").textContent=tokens(transcript).map(w=>w[0]+"·".repeat(w.length-1)).join("   ");};
  $("nextAudio").onclick=()=>isStudio()?moveCue(1):newPrompt();
  $("grade").onclick=()=>checkPrompt();
  $("reveal").onclick=()=>checkPrompt(true);
  $("answer").onkeydown=e=>{
    if (e.isComposing||e.key!=="Enter") return;
    e.preventDefault();
    if (e.shiftKey) playPrompt(); else checkPrompt();
  };
  $("answer").oninput=()=>{if (!startedListening) startedListening=performance.now();};
}
