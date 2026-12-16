// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const freshReview=()=>({pairs:{},book:{},cup:{}});
function restoreReview(raw) {
  const r=freshReview();
  const valid=(a,n)=>Array.isArray(a)&&a.length===n&&a.every(x=>Number.isSafeInteger(x)&&x>=0);
  for (const [pair,v] of Object.entries(raw?.pairs||{}))
    if (/^[ -~]{2}$/.test(pair)&&valid(v,3)&&v[0]>0) r.pairs[pair]=v;
  for (const [key,v] of Object.entries(raw?.book||{}))
    if (index.has(key)&&Array.isArray(v)&&valid(v.slice?.(0,2),2)&&["Gõ","Nghe","Thẻ","Ôn"].includes(v[2])) r.book[key]=v;
  const cup=raw?.cup;
  if ((valid(cup?.scores,5)||valid(cup?.scores,6))&&Number.isSafeInteger(cup.day))
    r.cup={day:cup.day,scores:[...cup.scores.slice(0,5),Math.min(3,cup.scores[5]||0)],done:(cup.done||0)&31};
  return r;
}
function miss(key,source) {
  if (!index.has(key)) return;
  const book=state.review.book;
  book[key]=[(book[key]?.[0]||0)+1,0,source];
  if (Object.keys(book).length>300) delete book[Object.keys(book)[0]];
}
let reviewList=[], reviewAt=0, maskTimer, totalRight=0;
function showReview() {
  clearTimeout(maskTimer);
  const keys=Object.keys(state.review.book).sort((a,b)=>state.review.book[b][0]-state.review.book[a][0]);
  $("queueSize").textContent=keys.length+" từ cần ôn";
  const notebook=$("notebook");
  notebook.replaceChildren();
  for (const k of keys) {
    const [n,hits,why]=state.review.book[k];
    notebook.append(button(k+" · "+why+" × "+n+" · "+hits+"/2",()=>startReview([k])));
  }
  if (!keys.length) notebook.textContent="Chưa có lỗi. Bắt đầu với từ đã lưu hoặc từ trong ngày.";
  const items=[...new Set([...keys,...dueWords().map(w=>w[0]),...state.saved,...dailyWords(dayNumber()).map(w=>w[0])])].slice(0,10);
  const plan=element("div","","controls");
  plan.append(button("Ôn "+items.length+" từ",()=>startReview(items),"primary"),button("Luyện nghe",()=>go("listen")));
  if (weakKeys().length) plan.append(button("Phím yếu",ownLesson));
  if (hardPairs().length) plan.append(button("Tổ hợp chậm",drillPairs));
  $("reviewPlan").replaceChildren(element("h3","Kế hoạch hôm nay · "+state.coach.goal+" phút"),plan);
  startReview(items);
}
function startReview(items) {
  reviewList=items;reviewAt=totalRight=0;
  askWord();
}
function askWord() {
  stopVoice();
  clearTimeout(maskTimer);
  const w=index.get(reviewList[reviewAt]), style=$("recall").value;
  $("guess").value="";
  $("reviewForm").hidden=!w;
  $("reviewResult").replaceChildren();
  $("reviewCount").textContent=w?"Từ "+(reviewAt+1)+" / "+reviewList.length:"Đúng "+totalRight+" / "+reviewList.length;
  const box=$("question");
  box.replaceChildren();
  if (!w) {
    if (wordEvent(totalRight)) return;
    box.append(button("Xem kế hoạch mới",showReview));return;
  }
  if (style==="memory") {
    const cover=element("h2",w[0]);
    box.append(cover);
    $("reviewForm").hidden=true;
    maskTimer=setTimeout(()=>{
      cover.textContent="•".repeat(w[0].length);
      $("reviewForm").hidden=false;
      $("guess").focus();
    },1600);
  } else if (style==="sound") {
    box.append(button("▶ Nghe lại",()=>say(w[0],"en-US")));
    say(w[0],"en-US");
  } else if (style==="gap" && w[5] && new RegExp("\\b"+w[0]+"\\b","i").test(w[5])) {
    box.append(element("h3",w[5].replace(new RegExp("\\b"+w[0]+"\\b","gi"),"____")),element("p",w[6]));
  } else box.append(element("h2",w[2]),element("p",w[0][0]+" · "+w[0].length+" chữ cái"));
}
function setupReview() {
  $("recall").onchange=askWord;
  $("reviewForm").onsubmit=e=>{
    e.preventDefault();
    if ($("reviewForm").hidden || !$("guess").value.trim()) return;
    const key=reviewList[reviewAt], w=index.get(key), good=$("guess").value.trim().toLowerCase()===key;
    const note=state.review.book[key];
    if (good) {
      totalRight++;
      if (note && ++note[1]>=2) delete state.review.book[key];
    } else {
      miss(key,"Ôn");
      queueMistake(key);
    }
    if (!cupRun) {
      const n=Object.keys(state.review.book).length;
      $("queueSize").textContent=n+" từ cần ôn";
      if (note) {
        const node=Array.from($("notebook").children).find(b=>b.textContent.startsWith(key+" · "));
        if (node && !state.review.book[key]) node.remove();
        else if (node) node.textContent=key+" · "+state.review.book[key][2]+" × "+state.review.book[key][0]+" · "+state.review.book[key][1]+"/2";
      }
    }
    progressTask("review");
    markDay();award(good?6:1);save();
    $("reviewForm").hidden=true;
    const next=button("Tiếp tục →",()=>{
      reviewAt++;
      if (!cupRun && reviewAt===reviewList.length) {
        const score=totalRight, count=reviewList.length;
        showReview();$("reviewResult").textContent="Lượt vừa rồi · "+score+"/"+count+" đúng";
      } else askWord();
    },"primary");
    $("reviewResult").replaceChildren(element("strong",(good?"Đúng · ":"Đáp án · ")+key+" — "+w[2]),next,button("Tra từ",()=>findWord(key)));
    next.focus();
  };
}
