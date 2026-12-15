// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const collections={
  "English for Developers":"developer software bug code debug debugging deploy deployment release version repository branch commit merge pull request server client network cache terminal framework frontend backend api compiler algorithm function variable database query design keyboard shortcut keystroke",
  "Business English":"meeting project deadline team budget manager customer company report product service market money business price decision schedule plan office career",
  "Travel English":"airport flight ticket train station hotel room passport bag map city beach boat bridge road car bicycle trip photo travel luggage boarding",
  "Daily Conversation":"hello thanks welcome goodbye please help listen speak friend family lunch dinner coffee water house day morning tonight tomorrow happy",
  "Academic English":"research analysis result evidence theory method study science library lecture education university document knowledge example student question answer vocabulary",
  "Interview English":"interview experience team work career goal skill project challenge motivation confidence position strength role problem solution success salary job learn",
  "Email English":"email address report document attached review request meeting schedule update confirm file reply message send receive note plan thanks contact"
};
const relations={
  challenge:["challenging","test","", "take on a challenge"],
  learn:["learning learner","study","forget","learn a language"],
  listen:["listening listener","hear","ignore","listen carefully"],
  develop:["developer development","build","", "develop software"],
  success:["successful successfully","achievement","failure","achieve success"],
  fast:["faster fastest","quick","slow","a fast connection"],
  happy:["happiness happily","glad","sad","a happy ending"],
  improve:["improvement","enhance","worsen","improve your skills"],
  create:["creative creation creator","make","destroy","create a project"],
  strong:["strength strongly","powerful","weak","a strong argument"],
  begin:["beginning beginner","start","finish","begin a lesson"],
  work:["worker working","job","rest","work from home"],
  write:["writer writing","compose","", "write a report"],
  read:["reader reading","study","","read aloud"],
  achieve:["achievement","accomplish","fail","achieve a goal"],
  fluent:["fluency fluently","smooth","","fluent in English"],
  speak:["speaker speech","talk","","speak clearly"],
  practice:["practical","exercise","","daily practice"],
  keyboard:["key keystroke","","","keyboard shortcut"],
  type:["typing typist","","","type a message"],
  beautiful:["beauty beautifully","pretty","ugly","a beautiful day"]
};
const specialist={
  commit:"ghi một nhóm thay đổi vào kho mã",branch:"nhánh phát triển",merge:"hợp nhất các nhánh",
  pull:"lấy thay đổi từ kho mã",request:"yêu cầu",cache:"bộ nhớ đệm",terminal:"cửa sổ dòng lệnh",
  library:"thư viện mã",release:"phát hành phiên bản",client:"máy khách",server:"máy chủ"
};
const vocabularySets=new Map();
function levelOf(w) {
  return [cefrj.get(w),octanove.get(w)].filter(Boolean).join(" · ");
}
function setupDictionary() {
  for (const [name,terms] of Object.entries(collections))
    vocabularySets.set(name,terms.split(" ").filter(w=>index.has(w)));
  for (const level of ["A1","A2","B1","B2","C1","C2"])
    vocabularySets.set(level,words.filter(w=>levelOf(w[0]).includes(level)).map(w=>w[0]));
  $("saveLookups").checked=state.coach.remember;
  $("saveLookups").onchange=()=>{
    state.coach.remember=$("saveLookups").checked;
    if (!state.coach.remember) state.coach.recent=[];
    showRecent();save();
  };
  $("importFile").onchange=importList;
  $("csv").onclick=()=>exportList("csv");
  $("json").onclick=()=>exportList("json");
  $("search").onkeydown=e=>{
    if (e.key==="Enter" && !e.isComposing && $("list").children.length) rememberWord(activeWord);
  };
}
function showRecent() {
  $("recent").replaceChildren(...state.coach.recent.map(w=>button(w,()=>findWord(w))));
}
function rememberWord(w) {
  if (!state.coach.remember || !w) return;
  state.coach.recent=[w[0],...state.coach.recent.filter(x=>x!==w[0])].slice(0,12);
  save();showRecent();
}
function findWord(key) {
  const w=index.get(key);
  if (!w) return;
  $("topic").value="";$("search").value=key;activeWord=w;
  go("dict");rememberWord(w);
}
function wordInfo(w) {
  const level=levelOf(w[0]);
  const info=element("div","","wordInfo");
  info.append(element("p",w[7]+(level?" · "+level:""),"small"));
  if (Object.hasOwn(specialist,w[0])) info.append(element("p","Lập trình · "+specialist[w[0]]));
  const links=Object.hasOwn(relations,w[0])?relations[w[0]]:null;
  if (links) {
    const tags=element("div","","controls");
    links.slice(0,3).forEach((part,i)=>{
      const related=part.split(" ").filter(key=>index.has(key));
      if (!related.length) return;
      tags.append(element("span",["Họ từ","Gần nghĩa","Trái nghĩa"][i],"small"));
      for (const key of related) tags.append(button(key,()=>findWord(key)));
    });
    info.append(element("p","Cụm từ · "+links[3]),tags);
  }
  dictionaryNotes(info,w[0]);
  return info;
}
// Bounded Damerau-Levenshtein distance, including adjacent transpositions.
function distance(a,b) {
  if (Math.abs(a.length-b.length)>2) return 3;
  let row=Array.from({length:b.length+1},(_,i)=>i),prev=null;
  for (let i=1;i<=a.length;i++) {
    const next=[i];
    for (let j=1;j<=b.length;j++) {
      next[j]=Math.min(next[j-1]+1,row[j]+1,row[j-1]+Number(a[i-1]!==b[j-1]));
      if (i>1 && j>1 && a[i-2]===b[j-1] && a[i-1]===b[j-2]) next[j]=Math.min(next[j],prev[j-2]+1);
    }
    prev=row;row=next;
  }
  return row[b.length];
}
function suggestions(q) {
  if (!/^[a-z]{3,20}$/.test(q)) return;
  const limit=q.length<6?1:2;
  const hits=group("topic").map(w=>[w[0],distance(q,w[0])]).filter(x=>x[1]<=limit)
    .sort((a,b)=>a[1]-b[1]).slice(0,5);
  if (!hits.length) return;
  $("definition").replaceChildren(element("h3","Có phải bạn muốn tìm…"),
    ...hits.map(([key])=>button(key,()=>findWord(key))));
}
function parseList(text) {
  const raw=text.trim();
  const values=raw.startsWith("[")?JSON.parse(raw):raw.split(/[,\r\n]+/).map(x=>x.trim().replace(/^"|"$/g,""));
  if (!Array.isArray(values)) throw Error();
  return [...new Set(values.filter(w=>typeof w==="string").map(w=>w.trim().toLowerCase()).filter(w=>index.has(w)))];
}
async function importList() {
  const file=$("importFile").files[0];
  if (!file) return;
  try {
    if (file.size>512000) throw Error();
    const keys=parseList(await file.text());
    if (!keys.length) throw Error();
    const before=state.saved.length;
    state.saved=[...new Set([...state.saved,...keys])];
    queue=[];save();
    $("search").value="";$("topic").value="saved";lookup();
    $("listStatus").textContent="Đã thêm "+(state.saved.length-before)+" từ mới. Bỏ qua từ trùng và từ ngoài bộ.";
  } catch { $("listStatus").textContent="Cần tệp CSV một cột hoặc mảng JSON chứa từ tiếng Anh trong bộ, tối đa 500 KB."; }
  $("importFile").value="";
}
function exportList(format) {
  if (!state.saved.length) { $("listStatus").textContent="Hãy lưu từ trước khi xuất.";return; }
  const value=format==="csv"?state.saved.join("\r\n"):JSON.stringify(state.saved);
  if (native) return native.postMessage({action:"export",value,format});
  const a=element("a","");
  a.href=URL.createObjectURL(new Blob([value],{type:format==="csv"?"text/csv":"application/json"}));
  a.download="NhipKey."+format;
  a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000);
}

const phrases={
  look:"look up · tra cứu",take:"take over · tiếp quản",get:"get along · hòa thuận",
  give:"give up · từ bỏ",put:"put off · trì hoãn",run:"run out of · dùng hết",
  turn:"turn down · từ chối",find:"find out · tìm ra",set:"set up · thiết lập",
  come:"come across · tình cờ gặp",go:"go over · xem lại",carry:"carry on · tiếp tục",
  check:"check in · làm thủ tục",work:"work out · tìm ra cách giải quyết",bring:"bring up · đề cập",
  break:"break down · hỏng",call:"call off · hủy",pick:"pick up · đón",show:"show up · xuất hiện",
  log:"log in · đăng nhập",back:"back up · sao lưu",sign:"sign up · đăng ký"
};
const contrasts=[
  ["ship","sheep","tàu · cừu"],["affect","effect","tác động đến · kết quả"],
  ["advice","advise","lời khuyên · khuyên"],["quiet","quite","yên tĩnh · khá"],
  ["accept","except","chấp nhận · ngoại trừ"],["lose","loose","đánh mất · lỏng"],
  ["desert","dessert","sa mạc · món tráng miệng"],["borrow","lend","mượn · cho mượn"],
  ["hear","listen","nghe thấy · chú ý nghe"],["price","prize","giá · giải thưởng"],
  ["then","than","sau đó · hơn"],["weather","whether","thời tiết · liệu rằng"]
];
function dictionaryNotes(info,key) {
  if (Object.hasOwn(phrases,key)) info.append(element("p","Cụm động từ · "+phrases[key]));
  const pair=contrasts.find(([a,b])=>a===key||b===key);
  if (pair) {
    const [a,b,meaning]=pair, other=a===key?b:a;
    info.append(element("p",a+" / "+b+" · "+meaning));
    if (index.has(other)) info.append(button("So sánh với "+other,()=>findWord(other)));
  }
  const examples=moreExamples.get(key);
  if (examples?.length) {
    const details=element("details","");
    details.append(element("summary","Thêm "+examples.length+" ví dụ"));
    for (const [en,vi] of examples) details.append(element("strong",en),element("p",vi));
    info.append(details);
  }
}
