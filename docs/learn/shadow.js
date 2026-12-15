// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const soundGroups=[
  ["ɪ · iː","Giữ lưỡi cao hơn và kéo dài âm thứ hai.","ship sheep|sit seat|bit beat|fill feel|live leave|hit heat|fit feet|slip sleep|chip cheap|hill heel"],
  ["æ · e","Mở hàm rộng hơn ở âm đầu. Thử giữ môi thả lỏng.","bad bed|bat bet|man men|bag beg|pan pen|sat set|had head|sad said|mat met|band bend"],
  ["ʌ · æ","Nghe sự thay đổi độ mở hàm ở nguyên âm giữa.","cup cap|cut cat|luck lack|bug bag|hut hat|run ran|much match|bud bad|mud mad|uncle ankle"],
  ["ʊ · uː","Âm thứ hai thường dài hơn, môi tròn hơn.","full fool|pull pool|look Luke|could cooed|hood hoot|wood wooed|stood stewed|foot food|good mood|book boot"],
  ["θ · t","Đưa nhẹ đầu lưỡi giữa hai hàm răng và đẩy hơi cho âm θ.","thin tin|thick tick|thank tank|thought taught|three tree|theme team|through true|bath bat|both boat|path pat"],
  ["s · ʃ","Với ʃ, lùi lưỡi một chút và hơi tròn môi.","see she|sip ship|seat sheet|sell shell|sock shock|sort short|suit shoot|sigh shy|sign shine|so show"],
  ["r · l","Khi đọc l, đầu lưỡi chạm ngay sau răng trên.","right light|red led|road load|rock lock|rice lice|rain lane|read lead|row low|glass grass|fly fry"],
  ["v · w","Răng trên chạm môi dưới khi đọc v. Tròn môi khi đọc w.","vest west|vine wine|vet wet|veil whale|verse worse|vow wow|vent went|very wary|vary wary|van when"],
  ["Âm cuối","Nghe âm kết thúc, không thêm nguyên âm sau phụ âm cuối.","bee bead|see seed|play plate|lay late|my might|bow boat|car card|pay page|go goat|day date"],
  ["Cụm phụ âm","Giữ các phụ âm liền nhau trong cùng một âm tiết.","top stop|pin spin|pot spot|cool school|low slow|no snow|lip slip|pay play|ride pride|ray tray"]
];
const soundPairs=soundGroups.flatMap(([name,tip,rows])=>rows.split("|").map(pair=>({name,tip,keys:pair.split(" ")})));
let chosenWord, soundSide=0, speakingWords=[], speakingLines=[];
function practiceWord(w) {
  chosenWord=w;$("material").value="picked";go("speak");
}
function showSound(reset=false) {
  const mode=$("material").value, select=$("soundChoice");
  const list=mode==="pairs"?soundPairs.map(p=>p.keys.join(" / ")):mode==="words"?speakingWords:
    mode==="lines"?speakingLines.map(c=>c[0]):[chosenWord?.[0]||"keyboard"];
  const before=reset?0:Math.max(0,select.selectedIndex);
  select.replaceChildren();
  list.forEach((s,i)=>option("soundChoice",(i+1)+". "+s,i));
  select.selectedIndex=Math.min(before,list.length-1);
  renderSound(0);
}
function renderSound(side) {
  soundSide=side;
  const i=$("soundChoice").selectedIndex, mode=$("material").value, pair=soundPairs[i];
  const items=mode==="pairs"?pair.keys:mode==="words"?[speakingWords[i]]:
    mode==="lines"?[speakingLines[i][0]]:[chosenWord[0]];
  prepareVoice(items[side]);
  const box=$("soundOptions");
  box.replaceChildren();
  for (const [j,key] of items.entries()) {
    const w=index.get(key.toLowerCase());
    const b=button("",()=>{renderSound(j);modelSound();});
    b.setAttribute("aria-pressed",String(j===side));
    const accent=$("voiceLang").value==="en-US"?4:3;
    const ipa=mode==="pairs" && pairIPA[key]?.[accent-3] || w?.[accent];
    b.append(element("strong",key));
    if(ipa) b.append(element("span","/"+ipa+"/"));
    if (w || mode==="lines") b.append(element("small",w?w[2]:speakingLines[i][1]));
    box.append(b);
  }
  $("soundTip").textContent=mode==="pairs"?pair.name+" · "+pair.tip:"Nhấn mẫu để nghe. Dấu ˈ đứng trước âm tiết mang trọng âm chính.";
}
let turn=0, sequence=false, rest, startAB=null,endAB=null;
const activeScene=()=>dialogues[Number($("dialogue").value)];
function stopSequence() {
  sequence=false;
  clearTimeout(rest);
  $("sequence").textContent="▶ Luyện cả đoạn";
}
function highlightSpeech(pos) {
  if (page!=="shadow") return;
  for (const word of $("scriptLine").querySelectorAll("[data-offset]")) {
    const start=Number(word.dataset.offset);
    word.classList.toggle("spoken",start<=pos && pos<start+word.textContent.length);
  }
}
function lineAt(n) {
  return activeScene().cues[n];
}
function playScene(id,n=0) {
  $("dialogue").value=id;turn=n;startAB=endAB=null;
  showShadow();
}
function showShadow() {
  const [en,vi]=lineAt(turn), mode=$("strategy").value;
  prepareVoice(en);
  $("turn").textContent=(turn%2?"B":"A")+" · "+(turn+1)+" / "+activeScene().cues.length;
  const stage=$("scriptLine"), tiles=$("tiles"), key=$("dialogue").value+"-"+turn;
  const fav=state.training.favorites;
  $("bookmark").textContent=fav.includes(key)?"★ Đã lưu":"☆ Lưu câu";
  $("savedLines").replaceChildren(...fav.map(id=>{
    const [d,i]=id.split("-").map(Number);
    return button(dialogues[d].cues[i][0],()=>{stopSequence();playScene(d,i);});
  }));
  $("abState").textContent=startAB===null?"":endAB===null?"A · Câu "+(startAB+1):"↻ Câu "+(startAB+1)+" – "+(endAB+1);
  stage.replaceChildren();tiles.replaceChildren();
  function revealLine() {
    const original=element("h2","");
    for(const m of en.matchAll(/\S+|\s+/g)){
      const span=element("span",m[0]);span.dataset.offset=m.index;original.append(span);
    }
    stage.replaceChildren(original,element("p",vi));
  }
  if(mode==="blind") stage.append(button("Hiện lời thoại",revealLine));
  else if(mode==="build") {
    const parts=en.split(" "), answer=element("h2",""), order=[...parts].reverse();
    let k=0;
    stage.append(answer,element("p",vi));
    for (const token of order) {
      const b=button(token,()=>{
        if(token!==parts[k]) { $("abState").textContent="Thử lại · nghe mẫu để tìm từ tiếp theo.";return; }
        b.disabled=true;answer.textContent+=(k?" ":"")+token;k++;
        if(k===parts.length){revealLine();$("abState").textContent="Đúng cả câu!";progressTask("listen");markDay();save();}
      });
      tiles.append(b);
    }
  } else revealLine();
  $("sequence").hidden=mode==="build";
}
function advanceSequence() {
  if(!sequence) return;
  if(turn===endAB) turn=startAB;
  else if(turn+1<activeScene().cues.length) turn++;
  else {stopSequence();$("abState").textContent="Đã hết đoạn";return;}
  showShadow();runSequence();
}
function runSequence() {
  if (!sequence) return;
  $("sequence").textContent="■ Dừng";
  const mode=$("strategy").value;
  const pause=()=>{
    $("abState").textContent="Đến lượt bạn · "+$("wait").value+" giây";
    rest=setTimeout(advanceSequence,Number($("wait").value)*1000);
  };
  if (mode==="read" || mode==="role" && turn%2) pause();
  else if(mode==="shadow" || mode==="role") modelSound(advanceSequence);
  else modelSound(pause);
}
function setupShadow() {
  speakingWords=[...new Set(["development","architecture","authentication","deployment",...words.filter(w=>w[3]&&w[4]&&w[5]).map(w=>w[0])])].filter(k=>index.has(k)).slice(0,500);
  speakingLines=dialogues.filter((_,i)=>i%2===0).map((d,i)=>d.cues[i%d.cues.length]);
  $("material").onchange=()=>showSound(true);
  $("soundChoice").onchange=()=>renderSound(0);
  $("voiceLang").onchange=()=>{if(page==="speak") renderSound(soundSide);};
  for (const [id,dir] of [["prevSound",-1],["nextSound",1]]) $(id).onclick=()=>{
    const s=$("soundChoice");s.selectedIndex=(s.selectedIndex+dir+s.length)%s.length;renderSound(0);
  };
  dialogues.forEach((d,i)=>option("dialogue",(i+1)+". "+d.title+" · "+d.level,i));
  $("strategy").onchange=()=>{stopSequence();showShadow();};
  $("dialogue").onchange=()=>{stopSequence();playScene($("dialogue").value);};
  for (const [id,dir] of [["prior",-1],["later",1]]) $(id).onclick=()=>{
    stopSequence();
    const n=activeScene().cues.length;
    turn=(turn+dir+n)%n;showShadow();
  };
  $("sequence").onclick=()=>{
    if(sequence) {stopSequence();stopVoice();return;}
    if (phase!=="idle") return;
    if(endAB!==null) turn=startAB;
    showShadow();sequence=true;runSequence();
  };
  $("markA").onclick=()=>{stopSequence();startAB=turn;endAB=null;showShadow();};
  $("markB").onclick=()=>{stopSequence();startAB??=0;endAB=Math.max(turn,startAB);showShadow();};
  $("clearAB").onclick=()=>{stopSequence();startAB=endAB=null;showShadow();};
  $("bookmark").onclick=()=>{
    const key=$("dialogue").value+"-"+turn, fav=state.training.favorites;
    if (fav.includes(key)) fav.splice(fav.indexOf(key),1);else fav.unshift(key);
    state.training.favorites=fav.slice(0,80);
    save();stopSequence();showShadow();
  };
  $("dictate").onclick=()=>{
    const id=$("dialogue").value;
    $("kind").value="dialog";$("scope").value="line";$("subject").value="";$("level").value="";
    filterScenes();$("scene").value=id;go("listen");cursor=turn;cuePrompt();playPrompt();
  };
}

// Missing pair pronunciations from ipa-dict. See credits.txt.
const pairIPA={
  "Luke": [
    "",
    "ˈɫuk"
  ],
  "bad": [
    "bˈæd",
    "ˈbæd"
  ],
  "bow": [
    "",
    "ˈbaʊ"
  ],
  "cooed": [
    "kˈuːd",
    "ˈkud"
  ],
  "grass": [
    "ɡɹˈɑːs",
    "ˈɡɹæs"
  ],
  "lead": [
    "",
    "ˈɫɛd"
  ],
  "led": [
    "lˈɛd",
    "ˈɫɛd"
  ],
  "live": [
    "",
    "ˈɫaɪv"
  ],
  "no": [
    "",
    "ˈnoʊ"
  ],
  "page": [
    "pˈeɪdʒ",
    "ˈpeɪdʒ"
  ],
  "pan": [
    "",
    "ˈpæn"
  ],
  "path": [
    "",
    "ˈpæθ"
  ],
  "ran": [
    "ɹˈæn",
    "ˈɹæn"
  ],
  "row": [
    "",
    "ˈɹoʊ"
  ],
  "seed": [
    "sˈiːd",
    "ˈsid"
  ],
  "shoot": [
    "ʃˈuːt",
    "ˈʃut"
  ],
  "stewed": [
    "stjˈuːd",
    "ˈstud"
  ],
  "taught": [
    "tˈɔːt",
    "ˈtɔt"
  ],
  "thought": [
    "θˈɔːt",
    "ˈθɔt"
  ],
  "vet": [
    "vˈɛt",
    "ˈvɛt"
  ],
  "went": [
    "wˈɛnt",
    "ˈwɛnt"
  ],
  "wooed": [
    "wˈuːd",
    "ˈwud"
  ],
  "wow": [
    "wˈaʊ",
    "ˈwaʊ"
  ]
};
Object.assign(pairIPA,{
  Luke:["luːk","luk"],bow:["bəʊ","boʊ"],lead:["liːd","lid"],live:["lɪv","lɪv"],
  no:["nəʊ","noʊ"],pan:["pæn","pæn"],path:["pɑːθ","pæθ"],row:["rəʊ","roʊ"],read:["riːd","rid"]
});
