// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";

// These nested study lists are computed from NhipKey's own lessons and lexicon.
// The source batches are alphabetical within frequency bands.
const essentialSizes=[3000,5000,10000];
const essentialName=size=>"Essential "+size;
const stressGuide=new Map(stressWords.map(s=>[s.replaceAll(".","").toLowerCase(),s]));
const wordGraph=new Map();
const pictureHints=new Map(Object.entries({
  develop:"🌱",development:"🌿",challenge:"🏔️",achieve:"🏆",success:"🏆",listen:"🎧",speak:"💬",
  conversation:"🗣️",decision:"🧭",memory:"🧠",study:"📚",vocabulary:"📖",university:"🎓",
  pronunciation:"🎙️",grow:"🌳",protect:"🛡️",improve:"📈",connect:"🔗",communication:"📡",
  idea:"💡",design:"🎨",solution:"🧩",engineer:"👷",energy:"⚡",arrive:"🛬",travel:"🧳",
  choose:"🔀",compare:"⚖️",build:"🏗️",think:"💭",time:"⏱️",deliver:"📦",agree:"🤝"
}));
function setupUltimate() {
  const counts=new Map();
  for (const {cues} of dialogues) {
    const sceneWords=new Set(cues.flatMap(([en])=>tokens(en)));
    for (const term of sceneWords) counts.set(term,(counts.get(term)||0)+1);
  }
  const ranked=words.map(([term,,,gb,us,example],i)=>{
    const band=i<300?90:i<5000?35:i<10000?24:i<20000?12:0;
    const level=levelOf(term);
    const rank=stages.findIndex(stage=>level.includes(stage));
    const score=band+(rank<0?0:10*(6-rank))+Math.min(30,(counts.get(term)||0)*3)
      +(gb&&us?6:0)+(example?8:0);
    return {term,score};
  }).sort((a,b)=>b.score-a.score || (a.term<b.term?-1:a.term>b.term?1:0));
  for (const size of essentialSizes) {
    vocabularySets.set(essentialName(size),ranked.slice(0,size).map(row=>row.term));
    const b=button(size.toLocaleString("vi-VN"),()=>chooseEssential(size));
    b.dataset.size=size;
    $("essentials").append(b);
  }
  buildWordGraph();
  $("studySet").onclick=()=>{
    $("deck").value=$("topic").value;queue=[];go("study");
  };
  $("reviewSet").onclick=()=>{
    $("pack").value=$("topic").value;go("cards");
  };
  const dialog=$("quickWord");
  dialog.onclose=()=>{if(!dialog.open) dialog.replaceChildren();};
  document.addEventListener("keydown",e=>{
    if (dialog.open) {
      if (e.key==="Escape"&&!e.isComposing) {
        e.preventDefault();dialog.close();
      }
      e.stopPropagation();
      return;
    }
    if ((e.metaKey||e.ctrlKey)&&!e.altKey&&!e.shiftKey&&e.key.toLowerCase()==="k"&&!e.isComposing) {
      e.preventDefault();
      const selected=window.getSelection()?.toString().trim();
      quickLookup(/^[a-z]{1,50}$/i.test(selected)?selected:"");
    }
  },true);
  $("quickOpen").onclick=()=>quickLookup("");
}
function chooseEssential(size) {
  $("search").value="";
  currentBank="words";$("topic").value=essentialName(size);
  activeWord=index.get(vocabularySets.get($("topic").value)[0]);
  if(page==="dict") lookup(); else go("dict");
}
function showEssentialProgress() {
  const name=$("topic").value;
  let selected=false;
  for (const b of $("essentials").querySelectorAll("button")) {
    const on=essentialName(b.dataset.size)===name;
    b.setAttribute("aria-pressed",String(on));
    selected ||= on;
  }
  $("setProgress").hidden=!selected;
  if (!selected) return;
  const set=new Set(vocabularySets.get(name));
  const count=items=>items.filter(item=>set.has(item)).length.toLocaleString("vi-VN");
  $("setCounts").textContent=count(state.learned)+" đã học · "+count(state.saved)+" đã lưu";
}

// Explicit editorial relationships only. A related term may have another
// meaning, so never infer transitive synonyms or opposites.
const clusters=`accept|acceptance acceptable|receive|reject|accept an offer
agree|agreement|concur|disagree|agree on a price
allow|allowance|permit|forbid|allow access
appear|appearance|emerge|disappear|appear on screen
arrive|arrival|reach|depart|arrive on time
believe|belief|trust|doubt|believe in yourself
build|builder building|construct|destroy|build confidence
buy|buyer|purchase|sell|buy a ticket
care|careful careless carefully|concern||take care
change|changing unchanged|alter||change your mind
choose|choice|select||choose a topic
clean|cleaner cleaning|tidy|dirty|clean the kitchen
code|coding coder|program||write code
communicate|communication|convey||communicate clearly
compare|comparison comparable|||compare prices
complete|completion completely|finish|incomplete|complete a task
connect|connection connected|link|disconnect|connect to the internet
continue|continuous continually|proceed|stop|continue working
correct|correction correctly|right|wrong|correct a mistake
decide|decision decisive|choose||decide what to do
describe|description descriptive|explain||describe the problem
design|designer|plan||design a website
different|difference differently|distinct|similar|a different approach
difficult|difficulty|hard|easy|a difficult question
discover|discovery|find||discover a new place
easy|easily ease|simple|hard|an easy task
educate|education educational|teach||educate children
employ|employee employer employment|hire|dismiss|employ staff
enjoy|enjoyment enjoyable|like|dislike|enjoy the weekend
explain|explanation|clarify||explain the rules
fail|failure|lose|succeed|fail a test
finish|finished|complete|start|finish a project
forget|forgetful unforgettable||remember|forget a password
free|freedom freely|available|busy|free time
friend|friendly friendship|companion|enemy|make a friend
give|gift giving|offer|take|give advice
grow|growth growing|increase|shrink|grow a business
help|helpful helpless|assist|hinder|ask for help
important|importance importantly|significant|minor|an important decision
increase|increasing increasingly|rise|decrease|increase sales
know|knowledge known unknown|understand||know the answer
large|largely|big|small|a large amount
love|lovely lover|adore|hate|fall in love
make|maker making|create||make progress
move|movement moving|shift|stay|move forward
open|opening openly|unlock|close|open an account
organize|organization organized|arrange||organize a meeting
pay|payment paid|compensate||pay attention
plan|planner planning|prepare||make a plan
prepare|preparation prepared|||prepare a meal
protect|protection protective|defend|harm|protect your privacy
quick|quickly|rapid|slow|a quick reply
reduce|reduction reduced|decrease|increase|reduce costs
remember|memory|recall|forget|remember a name
safe|safety safely|secure|dangerous|a safe place
save|saving savings|keep|waste|save time
send|sender|deliver|receive|send a message
share|sharing|divide||share an idea
solve|solution|resolve||solve a problem
study|student studies|learn||study abroad
support|supporter supportive|help|oppose|support a team
teach|teacher teaching|instruct||teach English
think|thought thinking thoughtful|consider||think carefully
travel|traveller traveler|journey||travel by train
understand|understanding misunderstand|grasp|misunderstand|understand the difference
use|useful useless user|employ||use a dictionary
wait|waiting|stay||wait for a bus
win|winner winning|succeed|lose|win a prize`;
const morePhrases={
  ask:"ask for · yêu cầu",cut:"cut down on · cắt giảm",fill:"fill in · điền vào",
  hold:"hold on · chờ một chút",keep:"keep up with · theo kịp",leave:"leave out · bỏ sót",
  let:"let down · làm thất vọng",make:"make up · bịa ra",move:"move on · chuyển sang việc khác",
  pass:"pass on · truyền lại",pay:"pay back · trả lại tiền",point:"point out · chỉ ra",
  read:"read through · đọc kỹ từ đầu đến cuối",send:"send back · gửi trả",sit:"sit down · ngồi xuống",
  speak:"speak up · nói to hơn",stand:"stand out · nổi bật",think:"think over · cân nhắc",
  try:"try on · mặc thử",wake:"wake up · thức dậy",write:"write down · ghi lại"
};
function buildWordGraph() {
  const edges=term=>{
    if (!wordGraph.has(term)) wordGraph.set(term,[new Set(),new Set(),new Set()]);
    return wordGraph.get(term);
  };
  for (const line of clusters.split("\n")) {
    const [term,...row]=line.split("|");
    relations[term]=row;
  }
  Object.assign(phrases,morePhrases);
  for (const [term,row] of Object.entries(relations)) {
    if (!index.has(term)) continue;
    row.slice(0,3).forEach((group,i)=>{
      for (const other of group.split(" ")) {
        if (!index.has(other)) continue;
        edges(term)[i].add(other);
        edges(other)[i].add(term);
      }
    });
  }
}
function vocabularyMap(info,term) {
  const map=element("div","","wordMap");
  const label=text=>element("span",text,"small");
  const row=(title,...items)=>{
    const line=element("div","","controls");
    line.append(label(title),...items);
    map.append(line);
  };
  wordGraph.get(term)?.forEach((group,i)=>{
    if (group.size) row(["Họ từ","Gần nghĩa","Trái nghĩa"][i],
      ...[...group].map(key=>button(key,()=>findWord(key))));
  });
  const hear=text=>button("▶ "+text,()=>say(text,"en-GB"));
  if (Object.hasOwn(relations,term)) row("Cụm từ",hear(relations[term][3]));
  if (Object.hasOwn(phrases,term)) {
    const [phrase,meaning]=phrases[term].split(" · ");
    row("Cụm động từ",hear(phrase),label(meaning));
  }
  if (!map.childElementCount) {
    const sentence=index.get(term)[5];
    if (!sentence) return;
    const others=[...new Set(tokens(sentence))].filter(t=>t!==term && t.length>=4 && index.has(t));
    if (others.length) row("Trong ví dụ",...others.slice(0,4).map(t=>button(t,()=>findWord(t))));
  }
  if (map.childElementCount) {
    map.prepend(element("strong","Bản đồ từ vựng"));
    info.append(map);
  }
}
function pronunciation(w) {
  const group=element("div","","controls audio");
  const stress=stressGuide.get(w[0]);
  if (stress) {
    const hint=element("span","Trọng âm · ","stressHint");
    for (const [i,part] of stress.split(".").entries()) {
      if (i) hint.append("·");
      hint.append(element(part===part.toUpperCase()?"strong":"span",part));
    }
    group.append(hint);
  }
  for (const [accent,ipa] of [["GB",w[3]],["US",w[4]]]) {
    group.append(button("▶ "+(accent==="GB"?"UK":"US")+(ipa?" /"+ipa+"/":""),()=>say(w[0],"en-"+accent)));
  }
  const estimate=masteryWords.get(w[0])?.[4];
  if (estimate) group.append(element("small","IPA ước tính bằng eSpeak NG · "+["","UK","US","UK và US"][estimate],"small"));
  return group;
}
const referenceSites={
  oxford:"https://www.oxfordlearnersdictionaries.com/definition/english/",
  cambridge:"https://dictionary.cambridge.org/dictionary/english/"
};
function referenceLinks(term) {
  const links=element("div","","controls referenceLinks");
  if (!/^[a-z]{1,50}$/.test(term)) return links;
  links.append(element("span","Tra trên web","small"));
  for (const [provider,label] of [["oxford","Oxford"],["cambridge","Cambridge"]]) {
    links.append(button(label+" ↗",()=>{
      if (native) native.postMessage({action:"reference",value:term,provider});
      else window.open(referenceSites[provider]+term,"_blank","noopener,noreferrer");
    }));
  }
  return links;
}

// No background clipboard access or history. Keep the current exercise intact.
function quickLookup(value) {
  const dialog=$("quickWord");
  const input=element("input","");
  input.type="search";input.placeholder="Nhập một từ tiếng Anh";input.maxLength=50;
  input.setAttribute("aria-label","Tra nhanh");input.autocomplete="off";input.spellcheck=false;
  const bar=element("div","","controls"),body=element("div","");
  bar.append(input,button("Đóng",()=>dialog.close()));
  dialog.replaceChildren(bar,body);
  function refresh() {
    body.replaceChildren();
    const term=input.value.trim().toLowerCase();
    if (!term) return;
    if (!/^[a-z]{1,50}$/.test(term)) {
      body.append(element("p","Hãy nhập một từ tiếng Anh."));
      return;
    }
    const w=index.get(headword(term));
    if (w && term!==w[0]) body.append(element("p","Từ gốc · "+w[0],"small"));
    if (w) {
      body.append(wordHead(w),pronunciation(w));
      if (w[5]) body.append(usage(w));
      const controls=element("div","","controls");
      const saveWord=button(state.saved.includes(w[0])?"★ Đã lưu":"☆ Lưu từ",()=>{
        if (!state.saved.includes(w[0])) {
          state.saved.unshift(w[0]);queue=[];save();
          saveWord.textContent="★ Đã lưu";saveWord.disabled=true;
          if (page==="dict") lookup(activeWord);
        }
      });
      saveWord.disabled=state.saved.includes(w[0]);
      controls.append(saveWord,button("Flashcard",()=>{dialog.close();openCard(w);}),
        button("Mở từ điển",()=>{dialog.close();findWord(w[0]);},"primary"));
      body.append(controls);
    } else body.append(element("p","Chưa có từ này trong từ điển ngoại tuyến."));
    body.append(referenceLinks(term));
  }
  input.value=value.slice(0,50);
  input.oninput=refresh;
  refresh();
  if (!dialog.open) dialog.showModal();
  input.select();input.focus();
}
