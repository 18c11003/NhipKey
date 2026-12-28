// SPDX-License-Identifier: GPL-3.0-only
(() => {
  "use strict";
  const $ = id => document.getElementById(id);
  const topics = [
    "Mình muốn thêm một theme mới cho app. Bạn review giúp mình file theme.json và sửa lỗi đăng nhập nhé! Mình nghe nhạc Queen khi đang fix bug. Please check the new layout. ",
    "Gió nhẹ đưa hương cà phê qua khung cửa sổ. Mình quên mật khẩu nên phải đăng nhập lại. Cả nhà rủ nhau đi dạo quanh hồ sau bữa tối. ",
    "Please review the new theme for us. The red car is parked under the tree. Open the door and let the fresh air in. We can discuss the latest changes after lunch. ",
    'git switch -c feature/queen-theme && git status // kiểm tra nhánh mới. const theme = "Giao diện"; git commit -m "Sửa lỗi đăng nhập" ',
    "Anh cả mua car insurance. Mình quên tên ban nhạc Queen. Cô ấy chọn thêm một theme mới rồi xem phim Cars. Uống sữa, sửa lỗi, chia sẻ trải nghiệm. "
  ];
  const modes = [...$("modes").children], method=$("method"), entry=$("entry");
  const results = topics.map(()=>new Map());
  let group=0, target=[], start=null, timer=null, finished=false, score=null;
  function renderTable(){
    const table=document.querySelector("table"), body=table.tBodies[0];
    body.replaceChildren();
    for(const [name,s] of results[group]){
      const row=body.insertRow();
      for(const val of [name,s.rounds,s.wpm,s.rate+"%"]) row.insertCell().textContent=val;
    }
    table.hidden=!results[group].size;
    $("empty").hidden=!table.hidden;
    $("clear").disabled=table.hidden;
  }
  function draw(elapsed){
    const text=Array.from(entry.value.normalize("NFC"));
    let hits=0;
    const sample=$("sample"), fragment=document.createDocumentFragment();
    for(let i=0;i<text.length;i++){
      const ok=target[i]===text[i];
      if(ok)hits++;
      const run=document.createElement("span");
      run.className=ok?"ok":"bad";
      run.textContent=target[i];
      fragment.append(run);
    }
    const caret=document.createElement("span");
    caret.id="caret";
    caret.textContent=target[text.length];
    fragment.append(caret,target.slice(text.length+1,text.length+240).join(""));
    sample.replaceChildren(fragment);
    sample.scrollTop+=caret.getBoundingClientRect().top-sample.getBoundingClientRect().top-
      parseFloat(getComputedStyle(sample).lineHeight);
    const wpm=Math.round(hits*12/Math.max(1,elapsed));
    const rate=text.length?Math.round(hits*1000/text.length)/10:0;
    $("speed").textContent=wpm;
    $("rate").textContent=text.length?rate+"%":"—";
    return {wpm,rate,hits};
  }
  function tick(){
    if(start===null || finished)return;
    const elapsed=Math.min((performance.now()-start)/1000,60);
    $("timer").value=60-elapsed;
    $("clock").textContent=Math.ceil(60-elapsed)+" s";
    if(elapsed<60){
      $("speed").textContent=Math.round(score.hits*12/Math.max(1,elapsed));
      return;
    }
    clearInterval(timer);
    finished=true;
    entry.readOnly=true;
    score=draw(60);
    score.rounds=(results[group].get(method.value)?.rounds||0)+1;
    results[group].set(method.value,score);
    $("status").textContent="Hết giờ · "+method.value+" · "+score.hits+" ký tự đúng. Thử lại để đổi bộ gõ.";
    $("actions").hidden=false;
    renderTable();
  }
  function reset(next){
    clearInterval(timer);
    group=next;
    target=Array.from(topics[group].repeat(16));
    modes.forEach((b,i)=>b.setAttribute("aria-pressed",String(i===group)));
    start=null; finished=false; method.disabled=false;
    entry.value=""; entry.readOnly=false;
    $("actions").hidden=true; $("copied").textContent="";
    $("timer").value=60; $("clock").textContent="60 s";
    $("status").textContent="Chọn đúng nhãn bộ gõ để so sánh. Trang không tự đổi VI/EN.";
    draw(0);renderTable();
  }
  function restart(next){
    if(start!==null&&!finished&&!confirm("Bỏ lượt hiện tại và bắt đầu lại?"))return;
    reset(next);entry.focus();
  }
  modes.forEach((b,i)=>b.onclick=()=>restart(i));
  $("reset").onclick=()=>restart(group);
  $("clear").onclick=()=>{results[group].clear();renderTable()};
  entry.onpaste=entry.ondrop=e=>{e.preventDefault();$("status").textContent="Hãy tự gõ để tính điểm."};
  entry.onbeforeinput=e=>{if(start!==null&&performance.now()-start>=60000){e.preventDefault();tick()}};
  entry.oninput=()=>{
    if(finished || (!entry.value && start===null))return;
    if(start===null){
      start=performance.now();method.disabled=true;
      $("status").textContent="Đang đo · "+method.value;
      timer=setInterval(tick,100);
    }
    score=draw((performance.now()-start)/1000);
    tick();
  };
  $("copy").onclick=async()=>{
    const text=encodeURIComponent(method.value+" "+score.wpm+" WPM · "+score.rate+"%");
    const badge="![NhipKey Battle](https://img.shields.io/badge/NhipKey%20Battle-"+text+"-006959)";
    try{
      await navigator.clipboard.writeText("["+badge+"](https://18c11003.github.io/NhipKey/battle/#"+group+")");
      $("copied").textContent="Đã chép Markdown";
    }catch{ $("copied").textContent=badge }
  };
  $("image").onclick=()=>{
    const c=document.createElement("canvas");c.width=1200;c.height=630;
    const ctx=c.getContext("2d");
    ctx.fillStyle="#103e39";ctx.fillRect(0,0,1200,630);
    ctx.fillStyle="#9cddc9";ctx.font="600 40px sans-serif";
    ctx.fillText("NhipKey Battle    /    "+modes[group].textContent+"    /    60 s",70,110);
    ctx.fillStyle="white";ctx.font="700 132px sans-serif";ctx.fillText(score.wpm+" WPM",62,310);
    ctx.font="500 54px sans-serif";ctx.fillText(method.value+"    ·    "+score.rate+"% chính xác",70,420);
    ctx.font="36px sans-serif";ctx.fillText("18c11003.github.io/NhipKey/battle/",70,556);
    const a=document.createElement("a");a.download="NhipKey-Battle.png";a.href=c.toDataURL();a.click();
  };
  const fields=["raw","got","want"].map($);
  function validate(){
    $("preview").disabled=!fields.every(el=>el.value.trim());
    $("issue").hidden=true;
  }
  fields.forEach(el=>el.oninput=validate);
  $("preview").onclick=()=>{
    $("body").textContent=["Phím gõ","Kết quả","Mong muốn"].map((s,i)=>s+"\n    "+fields[i].value).join("\n\n");
    $("issue").hidden=false;
  };
  $("report").onclick=()=>{
    const url=new URL("https://github.com/18c11003/NhipKey/issues/new");
    url.searchParams.set("title","[Battle] Góp câu gõ sai");
    url.searchParams.set("body",$("body").textContent);
    window.open(url,"_blank","noopener,noreferrer");
  };
  validate();
  reset(/^#[0-4]$/.test(location.hash)?Number(location.hash[1]):0);
})();
