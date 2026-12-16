// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Personal documents live in this view only. Do not put their contents into
// lesson IDs, shared challenges, history, the error notebook or review decks.
let readingLines=[], readingAt=0, readingAloud=false, repeatTimer, fileRevision=0;
const currentReading=()=>readingLines[readingAt];
function stopReading() {
  clearTimeout(repeatTimer);
  readingAloud=false;
  $("readVoice").textContent="▶ Nghe câu";
}
function playReading() {
  if (readingAloud) return stopVoice();
  if (!currentReading()) return;
  stopVoice();
  readingAloud=true;
  $("readVoice").textContent="Ⅱ Dừng";
  say(currentReading(),$("accent").value,Number($("rate").value));
}
function finishReading() {
  stopReading();
  if ($("repeatLine").getAttribute("aria-pressed")==="true")
    repeatTimer=setTimeout(()=>{if (page==="listen"&&$("readingRoom").open) playReading();},1100);
}
function learnDocumentLine(text,dictation,host=$("readerPractice")) {
  const inReader=host===$("readerPractice");
  const input=element("input",""),feedback=element("p","");
  input.autocomplete="off";input.spellcheck=false;input.maxLength=400;
  input.placeholder=dictation?"Gõ câu vừa nghe…":"Gõ lại câu đã chọn…";
  input.setAttribute("aria-label",input.placeholder);
  let began;
  input.oninput=()=>{began??=performance.now();};
  const check=()=>{
    if (!input.value.trim()) return;
    const {edits,score}=compareWords(text,input.value);
    const speed=Math.round(12000*edits.reduce((n,[a,b])=>n+(a===b?a.length:0),0)/Math.max(1000,performance.now()-(began||0)));
    feedback.textContent=score+"% từ đúng · "+speed+" WPM · "+text;
    if (inReader) maskReading(false);
    input.disabled=true;
    controls.replaceChildren(button("Thử lại",()=>learnDocumentLine(text,dictation,host)),
      button("Câu tiếp",()=>inReader?selectReading((readingAt+1)%readingLines.length):moveCue(1)));
  };
  const controls=element("div","","controls");
  controls.append(input,button("Kiểm tra",check));
  input.onkeydown=e=>{if(e.key==="Enter"&&!e.isComposing) check();};
  host.replaceChildren(controls,feedback);
  if (inReader) maskReading(dictation);
  input.focus();
  if (dictation) {stopVoice();playReading();}
}
function maskReading(on) {
  $("readingLines").classList.toggle("conceal",on);
  $("hideLine").setAttribute("aria-pressed",String(on));
  $("hideLine").textContent=on?"Hiện câu":"Ẩn câu";
}
function selectReading(i) {
  stopVoice();readingAt=i;
  $("readerPractice").replaceChildren();
  maskReading(false);
  const lines=$("readingLines");
  lines.replaceChildren();
  const nav=element("div","","row");
  nav.append(button("‹ Trước",()=>selectReading((i+readingLines.length-1)%readingLines.length)),
    element("strong",(i+1)+" / "+readingLines.length),button("Tiếp ›",()=>selectReading((i+1)%readingLines.length)));
  const text=element("p","");
  for (const token of currentReading().split(/([A-Za-z]+)/)) {
    if (/^[A-Za-z]+$/.test(token)) text.append(button(token,()=>{stopVoice();quickLookup(token);}));
    else text.append(token);
  }
  lines.append(nav,text);
}
function receiveDocument(text) {
  if (!text?.trim()) {
    $("readingStatus").textContent="Không đọc được lớp văn bản. Hãy dán nội dung hoặc chọn PDF khác.";
    return;
  }
  $("readingInput").value=text.slice(0,50000);
  $("readingStatus").textContent="Đã nhập. Bấm Bắt đầu đọc để chia câu.";
}
async function extractPDF(file) {
  const pdf=await import("../vendor/pdfjs/pdf.min.mjs");
  pdf.GlobalWorkerOptions.workerSrc=new URL("../vendor/pdfjs/pdf.worker.min.mjs",location.href).href;
  const task=pdf.getDocument({data:new Uint8Array(await file.arrayBuffer()),isEvalSupported:false,
    disableFontFace:true,useSystemFonts:false,useWasm:false});
  try {
    const doc=await task.promise;
    let text="";
    for (let i=1;i<=Math.min(50,doc.numPages)&&text.length<50000;i++) {
      const page=await doc.getPage(i);
      const {items}=await page.getTextContent();
      text+=items.map(item=>item.str).join(" ")+"\n";
      page.cleanup();
    }
    return text;
  } finally {await task.destroy();}
}
function setupReader() {
  if (native) {
    $("documentFile").accept=".txt,.md";
    $("openPDF").hidden=false;
    $("openPDF").onclick=()=>native.postMessage({action:"pdf",value:""});
  }
  $("documentFile").onchange=async()=>{
    const file=$("documentFile").files[0];
    if(!file)return;
    $("documentFile").value="";
    const revision=++fileRevision;
    $("readingStatus").textContent="Đang đọc tài liệu…";
    try {
      if (file.size>15000000||!/[.](txt|md|pdf)$/i.test(file.name)) throw Error();
      const text=/\.pdf$/i.test(file.name)?await extractPDF(file):await file.text();
      if (revision===fileRevision) receiveDocument(text);
    } catch {
      if (revision===fileRevision) $("readingStatus").textContent="Cần TXT, Markdown hoặc PDF có văn bản, tối đa 15 MB.";
    }
  };
  $("demoText").onclick=()=>receiveDocument("We develop new skills through practice. Choose a short article and read it aloud. Try to type each sentence without looking at your keyboard.");
  $("readNow").onclick=()=>{
    stopVoice();
    const text=$("readingInput").value.slice(0,50000).replace(/\[([^\]]+)\]\([^)]+\)/g,"$1")
      .replace(/[’‘]/g,"'").replace(/[^a-zA-Z.,?!' \n]/g," ").replace(/ +/g," ");
    readingLines=(text.match(/[^.?!\n]+[.?!]?/g)||[]).flatMap(line=>{
      const result=[];
      let part="";
      for (const word of line.trim().split(/\s+/)) {
        if (word.length>220) continue;
        if ((part+" "+word).length>230) {result.push(part);part="";}
        part=(part+" "+word).trim();
      }
      return [...result,part].filter(s=>tokens(s).length);
    });
    $("readingBody").hidden=!readingLines.length;
    $("readingStatus").textContent=readingLines.length?"Bấm vào từ để tra nhanh. Chỉ luyện phần chữ tiếng Anh.":"Chưa tìm thấy câu tiếng Anh.";
    if(readingLines.length) selectReading(0);
  };
  $("clearReading").onclick=()=>{
    fileRevision++;stopVoice();readingLines=[];
    $("readingInput").value="";$("readingBody").hidden=true;
    $("readingLines").replaceChildren();$("readerPractice").replaceChildren();
    $("readingStatus").textContent="";
  };
  $("readingRoom").ontoggle=()=>{if(!$("readingRoom").open)stopVoice();};
  $("readVoice").onclick=playReading;
  $("hideLine").onclick=()=>maskReading($("hideLine").getAttribute("aria-pressed")!=="true");
  $("repeatLine").onclick=()=>{
    clearTimeout(repeatTimer);
    const b=$("repeatLine");
    b.setAttribute("aria-pressed",String(b.getAttribute("aria-pressed")!=="true"));
  };
  $("readDictate").onclick=()=>learnDocumentLine(currentReading(),true);
  $("readType").onclick=()=>learnDocumentLine(currentReading(),false);
  $("readShadow").onclick=()=>{
    const host=$("readerPractice");
    host.replaceChildren(element("p","Đọc cùng giọng mẫu. Bật Lặp câu để nghe lại sau mỗi lượt."));
    stopVoice();playReading();
  };
  $("toggleVi").onclick=()=>{
    const b=$("toggleVi");
    b.setAttribute("aria-pressed",String(b.getAttribute("aria-pressed")!=="true"));
    $("subtitle").classList.toggle("noVi",b.getAttribute("aria-pressed")!=="true");
  };
  $("cueType").onclick=()=>{
    stopVoice();
    $("cc").setAttribute("aria-pressed","true");$("subtitle").hidden=false;
    learnDocumentLine(transcript,false,$("cuePractice"));
  };
  $("cueShadow").onclick=()=>{
    $("cc").setAttribute("aria-pressed","true");$("subtitle").hidden=false;
    $("loop").setAttribute("aria-pressed","true");$("scope").value="line";
    stopVoice();playCue();
  };
}
