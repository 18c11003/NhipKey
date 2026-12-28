// SPDX-License-Identifier: GPL-3.0-only
(() => {
  "use strict";
  const get = id => document.getElementById(id);
  const raw=get("raw"), group=get("group"), run=get("run"), copy=get("copy"), progress=document.querySelector("progress");
  const samples=[raw.value,'git commit -m "suwar looix"',"traix nghieemj gox tieengs Vieetj"];
  const tabs=[...document.querySelectorAll(".tabs button")];
  function preview() {
    get("plain").textContent=NhipKey.compose(raw.value).result;
    get("smart").textContent=SmartFlow.compose(raw.value,{developer:true}).result;
    tabs.forEach((tab,i)=>tab.setAttribute("aria-pressed",String(raw.value===samples[i])));
  }
  tabs.forEach((tab,i)=>tab.onclick=()=>{
    if (raw.value && !samples.includes(raw.value) && !confirm("Thay phần gõ thử bằng mẫu này?")) return;
    raw.value=samples[i]; preview();
  });
  raw.oninput=preview;
  preview();
  const fmt=n=>n.toLocaleString("vi-VN");
  const percent=(hits,n)=>n ? (100*hits/n).toLocaleString("vi-VN",{maximumFractionDigits:3})+"%" : "—";
  const rows=new Map();
  for (const [id,label,n] of Corpus.groups) {
    group.add(new Option(label,id));
    const row=document.querySelector("tbody").insertRow();
    for (const cell of [label,fmt(n),"—","—"]) row.insertCell().textContent=cell;
    rows.set(id,row);
  }
  let running=false,stop=false,words,report="";
  const pause=()=>new Promise(resolve=>setTimeout(resolve,0));
  function measure(engine,batch,options,errors) {
    let hits=0;
    for (const [raw,want,pos] of batch) {
      let input=raw;
      if (pos!==undefined) {
        engine.compose(raw,options);
        input=raw.slice(0,pos)+raw.slice(pos+2);
      }
      const got=engine.compose(input,options).result;
      if (got===want) hits++;
      else if (errors && errors.length<3) errors.push([input,want,got]);
    }
    return hits;
  }
  async function start() {
    if (running) { stop=true; return; }
    running=true; stop=false; group.disabled=copy.disabled=true;
    run.textContent="Dừng"; get("cases").replaceChildren();
    get("errors").hidden=get("summary").hidden=true;
    const selected=Corpus.groups.filter(([id])=>group.value==="all" || id===group.value);
    progress.max=selected.reduce((n,row)=>n+row[2],0);
    progress.value=0;
    let hits=0,base=0,last=0;
    const times=[];
    for (const [id,row] of rows) {
      row.hidden=!selected.some(item=>item[0]===id);
      row.cells[2].textContent=row.cells[3].textContent="—";
    }
    get("score").textContent=get("p95").textContent="—";
    get("total").textContent="0";
    try {
      for (const [id,label,n,make] of selected) {
        if (id==="en" && !words) {
          get("status").textContent="Đang tải từ điển…";
          words=await Corpus.headwords();
        }
        get("status").textContent="Đang đo nhóm "+label+"…";
        const cells=rows.get(id).cells, errors=[],options={developer:id==="code"};
        let ok=0,plain=0;
        for (let i=0;i<n;i+=100) {
          if (stop) { get("status").textContent="Đã dừng. Kết quả chưa đầy đủ."; return; }
          const batch=Array.from({length:100},(_,j)=>make(i+j,words));
          const old=measure(NhipKey,batch,options);
          const start=performance.now();
          const matched=measure(SmartFlow,batch,options,errors);
          times.push((performance.now()-start)/100);
          hits+=matched; ok+=matched; plain+=old; base+=old;
          progress.value+=100;
          if (performance.now()-last>32 || i+100===n) {
            cells[2].textContent=percent(plain,i+100);
            cells[3].textContent=percent(ok,i+100);
            get("total").textContent=fmt(progress.value);
            get("score").textContent=percent(hits,progress.value);
            last=performance.now();
            await pause();
          }
        }
        for (const [input,want,got] of errors) {
          const p=document.createElement("p");
          p.textContent=label+" · "+input+"\nMẫu → "+want+"\nNative Flow → "+got;
          get("cases").append(p); get("errors").hidden=false;
        }
      }
      times.sort((a,b)=>a-b);
      const p95=times[Math.ceil(times.length*0.95)-1].toFixed(3);
      get("p95").textContent=p95;
      get("status").textContent=fmt(hits)+" / "+fmt(progress.max)+" mẫu khớp với Native Flow.";
      report="NhipKey 0.31.0 · Web · "+group.selectedOptions[0].text+" · "+fmt(progress.max)+" mẫu · Native Flow "+percent(hits,progress.max)+" · Web SDK "+percent(base,progress.max)+" · P95 "+p95+" ms/mẫu theo lô · https://18c11003.github.io/NhipKey/benchmark/";
      copy.disabled=false;
    } catch (error) {
      get("status").textContent="Chưa đo xong. "+error.message;
    } finally {
      running=false; group.disabled=false; run.textContent="Đo lại";
    }
  }
  run.onclick=start;
  group.onchange=()=>{
    copy.disabled=true; get("summary").hidden=get("errors").hidden=true;
    get("status").textContent="Sẵn sàng đo nhóm đã chọn.";
    get("score").textContent=get("p95").textContent="—";
    get("total").textContent="0"; progress.value=0;
    for (const [id,row] of rows) {
      row.hidden=group.value!=="all" && id!==group.value;
      row.cells[2].textContent=row.cells[3].textContent="—";
    }
  };
  copy.onclick=async()=>{
    try { await navigator.clipboard.writeText(report); get("status").textContent="Đã sao chép kết quả."; }
    catch { get("summary").textContent=report; get("summary").hidden=false; }
  };
})();
