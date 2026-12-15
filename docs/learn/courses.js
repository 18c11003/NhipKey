// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Append to preserve the first 100 lesson identifiers and v0.15 progress.
for (const [level,pace] of Object.entries({A1:25,A2:35,B1:45,B2:55,C1:65,C2:75})) {
  const pool=dialogues.slice(0,200).filter(d=>d.level===level);
  const first=lessons.length;
  for (let i=0;i<20;i++) {
    const scene=pool[i%pool.length], n=i<10?i%5:i%4;
    const lines=scene.cues.slice(n,n+(i<10?1:2));
    lessons.push([scene.title+" · "+(i+1),lines.map(c=>c[1]).join(" "),lines.map(c=>c[0]).join(" ")]);
  }
  tracks.push({name:"English · "+level,speed:pace,first,end:lessons.length});
}
const snippets={
  Swift:["let count = 10","var name = \"Lan\"","let names = [\"An\", \"Ha\"]","print(names.first)","let scores = [1, 2, 3]","let total = scores.reduce(0, +)","for i in 1...5 { print(i) }","struct Point { let x: Int }","let twice = scores.map { $0 * 2 }","func square(_ n: Int) -> Int { n * n }"],
  Java:["int size = 10;","String name = \"Lan\";","boolean ready = true;","var list = List.of(1, 2);","System.out.println(size);","int[] data = {1, 2, 3};","if (ready) { run(); }","for (int n : data) { add(n); }","record Point(int x, int y) {}","public int sum(int a, int b) { return a + b; }"],
  JavaScript:["const size = 10;","let ready = false;","const list = [1, 2];","console.log(list);","list.map(x => x + 1);","const user = { id: 1 };","const names = new Set();","if (list.length) render();","for (const item of list) add(item);","const even = list.filter(n => n % 2 === 0);"],
  Python:["name = 'Lan'","print('Hello')","items = [1, 2, 3]","size = len(items)","for i in range(5): print(i)","total = sum(items)","data = {'id': 42}","def double(n): return n * 2","with open('note.txt') as f: print(f.read())","squares = [x ** 2 for x in range(12)]"],
  SQL:["SELECT 42;","SELECT COUNT(*) FROM books;","SELECT name FROM users;","SELECT DISTINCT city FROM stores;","SELECT MAX(score) FROM results;","SELECT * FROM books LIMIT 5;","SELECT id FROM tasks WHERE done = 1;","SELECT price FROM orders ORDER BY price;","SELECT author, COUNT(*) FROM books GROUP BY author;","SELECT title FROM books WHERE title LIKE 'A%';"],
  PHP:["$name = 'Lan';","echo $name;","$items = [1, 2, 3];","$size = count($items);","$sum = array_sum($items);","$ready = true;","if ($ready) { echo 'OK'; }","foreach ($items as $i) { echo $i; }","$user = ['name' => 'An'];","function add($a, $b) { return $a + $b; }"],
  Git:["git status -s","git log -3","git branch --list","git show HEAD","git diff --stat","git tag --list","git log --oneline","git diff --cached","git rev-parse HEAD","git log --oneline --graph --all"],
  Terminal:["pwd","date","whoami","ls -la","echo hello","du -sh .","wc -l notes.txt","head -n 5 file.txt","sort names.txt","find . -name '*.swift'"]
};
for (const [lang,lines] of Object.entries(snippets))
  track(lang,60,[],lines.map((s,i)=>lang+" "+(i+1)+"|"+s).join("\n"));
let soundContext;
function trackTransition(r,c,correct) {
  const now=performance.now(), delay=now-r.previousTime;
  if (r.pos && delay>0 && delay<3000) {
    const pair=r.text[r.pos-1]+c;
    const stats=state.review.pairs[pair]??=[0,0,0];
    stats[0]++;
    stats[1]+=correct?0:1;
    stats[2]+=Math.round(delay);
  }
  if (correct) r.previousTime=now;
  else {
    const start=r.text.slice(0,r.pos).match(/[a-z]*$/i)[0];
    const end=r.text.slice(r.pos).match(/^[a-z]*/i)[0];
    const word=headword((start+end).toLowerCase());
    if (end && word && word.length>1) miss(word,"Gõ");
  }
  if ($("clicks").checked && soundContext) {
    const ctx=soundContext, osc=ctx.createOscillator(), gain=ctx.createGain();
    gain.gain.value=.035;
    gain.gain.exponentialRampToValueAtTime(.0001,ctx.currentTime+.045);
    osc.frequency.value=correct?640:220;
    osc.connect(gain).connect(ctx.destination);osc.start();osc.stop(ctx.currentTime+.05);
  }
}
function hardPairs() {
  const weight=([n,bad,ms])=>(1000*bad+ms)/n;
  return Object.entries(state.review.pairs).sort((a,b)=>weight(b[1])-weight(a[1])).slice(0,5);
}
function drillPairs() {
  const text=hardPairs().map(([pair])=>pair.repeat(3)).join(" ");
  go("master");
  $("objective").textContent="Nhịp chuyển phím · Ưu tiên gõ đều và đúng";
  startRound(text,"Luyện chuyển phím");round.custom=true;entry.focus();
}
function showTransitions() {
  const pairs=hardPairs();
  $("transitions").replaceChildren(...pairs.map(([pair,[n,bad,ms]])=>
    element("span",pair.replaceAll(" ","␣")+" · "+Math.round(ms/n)+" ms · "+bad+"/"+n+" lỗi","small")));
  if (pairs.length) $("transitions").append(button("Luyện tổ hợp",drillPairs));
}
function finishCourse(result) {
  if (round.placement) {
    const target=result.accuracy<90?0:tracks.findIndex(t=>t.speed>=result.wpm);
    const id=tracks[target<0?6:target].first;
    $("detail").append(button("Đề xuất · "+lessons[id][0],()=>{
      $("lesson").selectedIndex=id;begin();entry.focus();
    }));
  }
  if (page==="race" && round.cup) finishSpeed(result);
}
function focusMode(on) {
  document.body.classList.toggle("zen",on);
  $("zen").textContent=on?"Thoát tập trung":"Tập trung";
  if (!on && document.fullscreenElement) document.exitFullscreen().catch(()=>{});
}
function setupCourses() {
  $("place").onclick=()=>{
    go("master");
    $("objective").textContent="Đo trình độ · Gõ đoạn văn để nhận bài đề xuất.";
    startRound("A quiet morning is a good time to learn. Put your hands on the keyboard and type each word at a steady pace.","Đo trình độ");
    round.custom=round.placement=true;entry.focus();
  };
  $("zen").onclick=()=>{
    const on=!document.body.classList.contains("zen");
    focusMode(on);
    if (on && document.fullscreenEnabled) document.documentElement.requestFullscreen().catch(()=>{});
    entry.focus();
  };
  document.addEventListener("fullscreenchange",()=>{if (!document.fullscreenElement) focusMode(false);});
  document.addEventListener("keydown",e=>{if (e.key==="Escape") focusMode(false);});
  $("face").onchange=()=>{$("target").className=$("face").value;entry.focus();};
  $("clicks").onchange=()=>{
    if ($("clicks").checked && window.AudioContext) {soundContext??=new AudioContext();soundContext.resume();}
    entry.focus();
  };
}
