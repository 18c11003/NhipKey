// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const $ = id => document.getElementById(id);
const lessons = [];
const intro = [
  ["Hàng cơ sở", "Đặt tay trái trên A S D F, tay phải trên J K L ;. Giữ cổ tay thoải mái.", "asdf jkl; asdf jkl;"],
  ["Đổi tay", "Giữ hai ngón trỏ ở F và J, vươn tới G và H.", "fj dk sl a; fg jh gh"],
  ["Hàng trên", "Vươn lên từ hàng cơ sở, sau đó trở về vị trí cũ.", "qwer uiop ty yt qwerty uiop"],
  ["Hàng dưới", "Đưa ngón trỏ tới V, B và N, M. Thử gõ mà không nhìn xuống.", "zxcv nm,. bn vb zxcv bnm"],
  ["Hàng số", "Hai ngón trỏ phụ trách 4, 5 và 6, 7.", "12345 67890 2026 135 790"],
  ["Shift & dấu câu", "Giữ Shift bằng tay đối diện khi viết hoa.", "Hello, Lan! How are you?"],
  ["Tiếng Anh", "Duy trì nhịp đều giữa các từ.", "The quick brown fox jumps over the lazy dog."],
  ["Telex · Dấu thanh", "Gõ phím gốc theo thứ tự để tạo á à ả ã ạ.", "as af ar ax aj"],
  ["Telex · Dấu chữ", "Gõ phím gốc để tạo â ă ê ô ơ ư đ.", "aa aw ee oo ow uw dd"],
  ["Telex · Câu", "Mục tiêu • tiếng Việt, đường phố, chào bạn", "tieengs Vieetj, dduowngf phoos, chaof banj"],
  ["VNI · Dấu thanh", "Các phím 1 đến 5 tương ứng sắc, huyền, hỏi, ngã, nặng.", "a1 a2 a3 a4 a5"],
  ["VNI · Dấu chữ", "Gõ phím gốc để tạo â ă ê ô ơ ư đ.", "a6 a8 e6 o6 o7 u7 d9"],
  ["VNI · Câu", "Mục tiêu • tiếng Việt, đường phố, chào bạn", "tie61ng Vie65t, d9u7o72ng pho61, cha2o ba5n"],
  ["Song ngữ", "Mục tiêu • mình review code, bạn fix bug nhé!", "minhf review code, banj fix bug nhes!"],
  ["Mã nguồn", "Dùng Shift để gõ dấu ngoặc và dấu cộng.", "let sum = (a, b) => a + b;"]
];
const races = {
  Telex: ["chaof banj", "tieengs Vieetj", "tooi yeeu Vieetj Nam", "hocj gox muowif ngons", "buwax truwa", "ddawng nhaapj"],
  VNI: ["cha2o ba5n", "tie61ng Vie65t", "to6i ye6u Vie65t Nam", "ho5c go4 mu7o72i ngo1n", "bu7a4 tru7a", "d9a8ng nha65p"],
  English: ["practice makes progress", "use a wireless keyboard", "time to write", "learn a new word", "keep a steady rhythm"],
  Code: ["let x = 42;", "print(value)", "if (ok) { return; }", "git status", "const sum = a + b;", "user_id = 1"]
};
const fingers = ["út trái","áp út trái","giữa trái","trỏ trái","cái trái","cái phải","trỏ phải","giữa phải","áp út phải","út phải"];
const groups = ["1qaz","2wsx","3edc","45rtfgvb","left","right","67yuhjnm","8ik,","9ol.","0p;/=-'[]"];
const shifted = {"<":",","@":"2","#":"3","$":"4","%":"5","^":"6","&":"7","*":"8",'"':"'","!":"1","?":"/","(":"9",")":"0","{":"[","}":"]","_":"-","+":"=",">":".",":":";"};
const baseKey = c => shifted[c] || c.toLowerCase();
const fingerOf = c => groups.findIndex((keys,i) => i !== 4 && i !== 5 && keys.includes(baseKey(c)));
let round = null, tick = null;
const entry = $("entry");
const buttons = new Map();
function makeKeyboard() {
  for (const row of ["1234567890-=", "qwertyuiop[]", "asdfghjkl;'", "zxcvbnm,./", " "]) {
    const line = document.createElement("div");
    line.className = "keyrow";
    const add = (id, label, finger, size = "") => {
      const b = document.createElement("button");
      b.textContent = label;
      b.className = "f" + finger + " " + size + (id === "f" || id === "j" ? " guide" : "");
      b.title = label + " · Ngón " + fingers[finger];
      b.tabIndex = -1;
      b.onclick = () => {
        if (!round || round.finished) return;
        const expected = round.text[round.pos];
        if (id.startsWith("shift")) {
          $("feedback").textContent = "Chạm trực tiếp ký tự trên phím sáng.";
          return;
        }
        press(size === "thumb" ? " " : baseKey(expected) === id ? expected : id);
      };
      buttons.set(id,b);
      line.append(b);
    };
    if (row === " ") {
      add("left","Cái trái",4,"thumb");
      add("right","Cái phải",5,"thumb");
    } else {
      if (row[0] === "z") add("shiftL","Shift",0,"wide");
      for (const c of row) add(c,c.toUpperCase(),fingerOf(c));
      if (row[0] === "z") add("shiftR","Shift",9,"wide");
    }
    $("keyboard").append(line);
  }
}

function drawKeys(error) {
  const c = round.text[round.pos];
  const n = c === " " ? (fingerOf(round.text[round.pos-1] || "f") < 5 ? 5 : 4) : fingerOf(c);
  const shift = c !== baseKey(c);
  lightHands(n,shift);
  const key = c === " " ? groups[n] : baseKey(c);
  for (const [id,b] of buttons) {
    b.classList.toggle("on",id === key || (shift && id === (n < 5 ? "shiftR" : "shiftL")));
    b.classList.toggle("wrong",!!error && id === baseKey(error));
    if (id.length === 1) b.textContent = id === key ? c : id.toUpperCase();
  }
  const space = c === " ";
  $("finger").textContent = (space ? "Space" : c) + " · Ngón " + fingers[n] +
    (shift ? (n < 5 ? " + Shift phải" : " + Shift trái") : "");
  $("feedback").textContent = error ? "Chưa đúng. Thử lại phím sáng." : "";
  const done = document.createElement("span"), cursor = document.createElement("span");
  done.className = "done";
  done.textContent = round.text.slice(0,round.pos);
  cursor.className = "cursor" + (error ? " miss" : "");
  cursor.textContent = space ? "␣" : c;
  $("target").replaceChildren(done,cursor,round.text.slice(round.pos+1));
}

function startRound(text,label,seconds=0) {
  clearInterval(tick);
  round = {text,label,seconds,pos:0,hits:0,tries:0,began:null,errors:new Map(),finished:false};
  $("hands").hidden = false;
  $("exercise").hidden = false;
  $("complete").hidden = true;
  $("keyboard").hidden = false;
  $("hint").hidden = false;
  entry.value = "";
  initPace(round);
  if(page==="master") heatmap();
  drawKeys();
  metrics();
}

function elapsed() {
  return round.began === null ? 0 : (performance.now()-round.began)/1000;
}

function metrics() {
  const r = round;
  showGhost(r);
  const t = r.seconds ? Math.min(r.seconds,elapsed()) : elapsed();
  const accuracy = r.tries ? Math.round(100*r.hits/r.tries) : 100;
  const wpm = Math.round(12*r.hits/Math.max(t,1));
  $("step").textContent = r.seconds ? r.label + " · " + r.hits + " phím" : r.pos + " / " + r.text.length + " phím";
  $("accuracy").textContent = accuracy + "%";
  $("speed").textContent = wpm;
  $("time").textContent = (r.seconds ? Math.ceil(r.seconds-t) : Math.floor(t)) + " s";
  $("progress").value = r.seconds ? t/r.seconds : r.pos/r.text.length;
  return {wpm,accuracy,hits:r.hits,duration:Math.round(t),label:r.label,date:Date.now()};
}

function press(char) {
  const r = round;
  if (!r || r.finished) return;
  if (r.seconds && elapsed() >= r.seconds) return finish();
  if (r.began === null) {
    r.began = performance.now();
    tick = setInterval(() => {
      if (r.seconds && elapsed() >= r.seconds) finish();
      else metrics();
    },200);
  }
  r.tries++;
  const expected = r.text[r.pos];
  const correct = char === expected;
  paceKey(r,expected,correct);
  trackTransition(r,expected,correct);
  countKey(expected,correct);
  if(!correct&&page==="master") heatmap();
  if (correct) {
    r.hits++;
    if (++r.pos === r.text.length) {
      if (!r.seconds) return finish();
      r.text = raceText();
      r.pos = 0;
    }
  } else r.errors.set(expected,(r.errors.get(expected)||0)+1);
  metrics();
  drawKeys(correct ? null : char);
}

function finish() {
  const r = round;
  if (!r || r.finished) return;
  clearInterval(tick);
  r.finished = true;
  const result = metrics();
  $("hands").hidden = true;
  $("exercise").hidden = true;
  $("keyboard").hidden = true;
  $("hint").hidden = true;
  $("complete").hidden = false;
  $("finishLabel").textContent = result.label;
  $("summary").textContent = result.wpm + " WPM · " + result.accuracy + "% chính xác";
  const errors = [...r.errors.entries()].sort((a,b) => b[1]-a[1]).slice(0,5);
  const names = errors.map(([c,n]) => (c === " " ? "Space" : c)+" × "+n);
  $("detail").textContent = result.hits + " phím đúng · " + result.duration + " giây" +
      (errors.length ? " · Cần luyện " + names.join(", ") : " · Không mắc lỗi!");
  $("weak").hidden = !errors.length;
  $("weak").onclick = () => {
    const keys = errors.map(([c])=>c).join("");
    startRound(Array(5).fill(keys).join(" "), "Luyện phím hay sai");
    entry.focus();
  };
  record(result);
}

entry.addEventListener("keydown",e => {
  if (e.ctrlKey || e.metaKey || e.altKey || e.isComposing || e.key.length !== 1) return;
  e.preventDefault();
  if (!e.repeat) press(e.key);
});
// Software keyboards and input methods may deliver text without a keydown.
entry.addEventListener("input",e => {
  const value = entry.value;
  if (e.isComposing) return;
  entry.value = "";
  if (value.length === 1) press(value);
  else $("feedback").textContent = "Hãy chọn ABC hoặc EN và gõ từng phím.";
});
for (const event of ["drop","paste"]) entry.addEventListener(event,e => e.preventDefault());
