// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// New course IDs follow the original 500 lessons, preserving completion and Ghost data.
function extendAcademy() {
  const seen=new Set(lessons.map(row=>row[2]));
  function course(name,speed,items,goal) {
    const first=lessons.length;
    for(const text of items) {
      if (seen.has(text)) continue;
      seen.add(text);
      lessons.push([name+" "+(lessons.length-first+1),goal,text]);
      if (lessons.length===first+50) break;
    }
    tracks.push({name,speed,first,end:lessons.length});
  }
  const positions=["asdfjkl;","qweruiop","zxcvm,./","tgbyhn","1234567890"];
  const patterns=[];
  for (const keys of positions) for (let i=0;i<10;i++) {
    const at=n=>keys[n%keys.length];
    const pair=at(i)+at(keys.length-i%keys.length-1);
    const next=at(i+2)+at(i+4);
    patterns.push(pair+" "+next+" "+next+pair+" "+pair+next+" "+at(i).repeat(2)+at(i+1)+(i>=keys.length?at(i+3):""));
  }
  course("Phối hợp hai tay",24,patterns,"Gõ từng cặp, đưa ngón trỏ về F và J sau mỗi cụm.");
  const sets=[
    ["Phản xạ từ",words.slice(0,300).map(w=>w[0])],
    ["Ghép cụm",Array.from(collocationsBank.keys()).filter(p=>p.length<=18)],
    ["Động từ nhiều từ",Array.from(phrasesBank.keys()).filter(p=>p.length<=16)]
  ];
  for (const [name,keys] of sets) {
    const lines=[];
    for(let i=0;i<60;i++) lines.push(keys.slice(i*3,i*3+3).join(" "));
    course(name,40,lines,"Giữ cổ tay thẳng. Đọc trước một từ để duy trì tốc độ.");
  }
  const sentences=dialogues.flatMap(d=>d.cues.map(([en])=>en)).filter(s=>s.length>=25&&s.length<=66);
  course("Hội thoại hằng ngày",45,sentences,"Chú ý chữ hoa ở đầu câu và dấu câu.");
  course("Gõ câu học thuật",55,dialogues.filter(d=>d.topic===uni).flatMap(d=>d.cues.map(c=>c[0])),"Chọn Shift bằng tay đối diện.");
  const greetings=[
    ["Tooi thichs","To6i thi1ch"],["Banj neen","Ba5n ne6n"],["Tooi sex","To6i se4"],
    ["Chungs ta","Chu1ng ta"],["Minhf muoons","Mi2nh muo61n"],["Banj cos theer","Ba5n co1 the63"],
    ["Cungf nhau","Cu2ng nhau"],["Chungs minhf","Chu1ng mi2nh"],["Tooi ddang","To6i d9ang"],["Banj haxy","Ba5n ha4y"]
  ];
  const tails=[
    ["hojc tieengs Anh","ho5c tie61ng Anh"],["luyeenj gox","luye65n go4"],["ddocj sachs","d9o5c sa1ch"],
    ["nghe nhacj","nghe nha5c"],["vieets thuw","vie61t thu7"]
  ];
  for (const [i,layout] of ["Telex","VNI"].entries())
    course("Nhịp "+layout,38,greetings.flatMap(a=>tails.map(b=>a[i]+" "+b[i])),"Chọn ABC hoặc EN và gõ đúng chuỗi phím "+layout+" hiển thị.");
  const code=[],sprints=[];
  for (const noun of ["item","user","name","task","note","file","line","card","page","book"]) {
    code.push("const "+noun+"s = [];","let "+noun+"Count = 0;","print("+noun+".title)","return "+noun+".id;","if ("+noun+") save("+noun+");");
  }
  for (const [i,key] of stressWords.entries()) {
    const word=key.toLowerCase().replaceAll(".","");
    sprints.push(word+" "+words[i][0]+" "+word+" "+words[i+50][0]);
  }
  course("Mã nguồn",60,code,"Tập dấu ngoặc, dấu chấm, chữ hoa và chấm phẩy.");
  course("Tăng tốc",75,sprints,"Đua với Ghost và giữ độ chính xác trên 95%.");
}
extendAcademy();

function heatmap() {
  const active=$("keyHeat").getAttribute("aria-pressed")==="true";
  $("heatInfo").hidden=!active;
  for (const [k,b] of buttons) {
    const [n,bad]=state.coach.keys[k]||[0,0];
    b.classList.toggle("warm",active&&bad>0&&bad/n<.15);
    b.classList.toggle("hot",active&&bad>0&&bad/n>=.15);
    if(k.length===1) b.title=k.toUpperCase()+" · "+bad+" lỗi / "+n+" lượt";
  }
  if (!active) return;
  const pairs=hardPairs().slice(0,3).map(([pair,[n,,ms]])=>pair.replaceAll(" ","␣")+" "+Math.round(ms/n)+" ms");
  $("heatInfo").textContent="Cam · dưới 15% lỗi   /   Đỏ · từ 15% lỗi"+(pairs.length?"   /   Tổ hợp cần luyện · "+pairs.join(" · "):"");
}
function guidedKeys(list,label) {
  if (!list.length) {
    $("notice").textContent="Chưa có từ trong nhóm này. Hãy lưu từ hoặc đánh giá Flashcard trước.";
    return;
  }
  customTyping(list.slice(0,8).join(" "),label,"Gõ từng từ. Bấm vào từ sau khi hoàn thành để xem nghĩa.");
  round.vocabulary=list.slice(0,8);
}
function setupTypingPro() {
  $("keyHeat").onclick=()=>{
    const b=$("keyHeat");
    b.setAttribute("aria-pressed",String(b.getAttribute("aria-pressed")!=="true"));
    heatmap();entry.focus();
  };
  $("targetKeys").onclick=ownLesson;
  $("typeSaved").onclick=()=>guidedKeys(state.saved,"Gõ từ đã lưu");
  $("practiceDue").onclick=()=>guidedKeys(dueWords().map(w=>w[0]),"Gõ từ đến hạn");
}
