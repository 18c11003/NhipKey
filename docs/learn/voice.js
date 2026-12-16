// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// A recording belongs only to the current prompt. Never add audio or the
// recognition transcript to the learning state.
let phase="idle", voiceURL, take, micStream, meter, media, recognizer, generation=0;
let deadline, sampleTimer, recordedAt, afterModel, targetSpeech="", takeSeconds=0;
let takeCounted=false, takeScored=false, selfReported=false;
const levels=[];
const practicing=()=>page==="speak"||page==="shadow";
const voiceNote=text=>$("voiceStatus").textContent=text;
const audioMessage=value=>native.postMessage({action:"microphone",value,seconds:$("limit").value,lang:$("voiceLang").value});
function voiceUI(next) {
  phase=next;
  const busy=next!=="idle";
  for (const id of ["testMic","limit","model","voiceLang","voiceRate","compare","speechCheck","downloadVoice"]) $(id).disabled=busy;
  $("micButton").textContent=busy?(next==="recording"?"■ Dừng ghi":"Huỷ"):"● Ghi âm";
  $("micButton").classList.toggle("hot",busy);
  $("compare").disabled=busy||!take;
  $("speechCheck").disabled=busy||!!native&&(!take||takeScored);
  $("audioTools").hidden=!take;
  $("solo").disabled=busy||!!take;
  const solo=$("solo").checked;
  $("micLabel").textContent=solo?"Tự luyện":next==="recording"?"Đang ghi âm":"Bản thu của bạn";
  for(const id of ["limit","wave","micButton","compare","speechCheck"]) $(id).hidden=solo;
  $("testMic").hidden=solo||!native;
  $("spoken").hidden=$("soloTip").hidden=!solo;
  $("spoken").disabled=selfReported;
  $("spoken").textContent=selfReported?"✓ Đã tính lượt":"Tôi đã đọc";
  $("privacy").textContent=solo?"Tự xác nhận được tính vào Lộ trình. Không ghi âm hoặc chấm điểm khớp lời.":
    "Bản thu tạm được xoá khi rời bài. "+(native?"Thử mic tự xoá sau 4 giây. Khớp lời dùng bản thu trên thiết bị.":"Khớp lời mở micrô cho một lượt nói mới khi trình duyệt hỗ trợ nhận diện cục bộ.");
}
function drawLevel(value) {
  if (Number.isFinite(value)) levels.push(Math.max(0,Math.min(1,Math.sqrt(value)*1.7)));
  const c=$("wave"), ctx=c.getContext("2d");
  ctx.clearRect(0,0,c.width,c.height);
  const bins=150, scale=Math.max(1,levels.length/bins);
  for(let i=0;i<bins;i++){
    const h=4+116*Math.max(0,...levels.slice(Math.floor(i*scale),Math.floor((i+1)*scale)));
    ctx.fillStyle=h>4?"#c6f7a1":"#629b92";
    ctx.fillRect(i*c.width/bins,65-h/2,5,h);
  }
}
function releaseMic() {
  clearTimeout(deadline); clearInterval(sampleTimer);
  if (media?.state==="recording") media.stop();
  micStream?.getTracks().forEach(t=>t.stop());
  meter?.close().catch(()=>{});
  media=micStream=meter=null;
  if (recognizer) { recognizer.onend=recognizer.onerror=recognizer.onresult=null;recognizer.abort();recognizer=null; }
}
function forgetTake() {
  generation++;
  afterModel=null;
  releaseMic();
  if (native) audioMessage("discard");
  const audio=$("myVoice");
  audio.pause();audio.removeAttribute("src");audio.load();
  if (voiceURL) URL.revokeObjectURL(voiceURL);
  voiceURL=take=null;levels.length=0;takeSeconds=0;
  takeCounted=takeScored=false;
  $("speechResult").replaceChildren();
  voiceUI("idle");drawLevel();voiceNote("");
}
function leaveBooth() {
  if (practicing()) { stopSequence();forgetTake();selfReported=false; }
  $("booth").hidden=true;
}
function prepareVoice(text) {
  if (text!==targetSpeech) selfReported=false;
  stopVoice();forgetTake();
  targetSpeech=text;
  $("booth").hidden=false;
}
function modelSound(done) {
  if (phase!=="idle" && phase!=="recording") return;
  $("myVoice").pause();
  stopVoice();
  afterModel=done||null;
  say(targetSpeech,$("voiceLang").value,Number($("voiceRate").value));
}
function boothFinished() {
  if (!practicing()) return false;
  highlightSpeech(-1);
  const next=afterModel;
  afterModel=null;
  next?.();
  return true;
}
function speechFailed() {
  stopReading();
  afterModel=null;
  if (practicing()) stopSequence();
}
function handleTake(blob) {
  releaseMic();
  if (!blob.size) return voiceEvent("failed","Không có dữ liệu thu.");
  take=blob;
  takeSeconds=Math.max(.1,(performance.now()-recordedAt)/1000);
  voiceURL=URL.createObjectURL(blob);
  $("myVoice").src=voiceURL;
  voiceUI("idle");
  voiceNote("Đã thu "+takeSeconds.toFixed(1)+" giây · Đổi bài hoặc rời thẻ để xoá.");
  if (levels.some(x=>x>.02)) {
    takeCounted=true;
    progressTask("speak");markDay();save();
  }
}
function reportWords(text) {
  // Studio reuses the take. The browser listens for a new utterance each time.
  if (native && (!take || takeScored)) return;
  const {edits,score}=compareWords(targetSpeech,text);
  const panel=$("speechResult");
  panel.replaceChildren(element("strong","Khớp từ "+score+"%"),element("p","Nghe được · "+text));
  const diff=element("div","","diff");
  for(const [want,got] of edits) {
    if (want===got) diff.append(element("span",want,"correct"));
    else {
      if(got) diff.append(element("del",got));
      if(want) diff.append(element("ins",want));
    }
  }
  suggestPronunciation(edits,panel);
  const t=state.training;
  t.matches.push(score);t.matches=t.matches.slice(-20);
  panel.append(diff,element("p","Trung bình "+t.matches.length+" lượt · "+Math.round(t.matches.reduce((a,b)=>a+b,0)/t.matches.length)+"%"));
  if (!native || !takeCounted) progressTask("speak");
  if (native) {
    takeScored=takeCounted=true;
    voiceUI("idle");
  }
  markDay();save();
  voiceNote("Độ khớp từ phụ thuộc vào nhận diện giọng nói, chưa đánh giá từng âm vị.");
}
window.voiceEvent=(event,value)=>{
  if (!practicing()) return;
  if (event==="recording" && phase==="opening") {
    recordedAt=performance.now();voiceUI("recording");
    if(value==="test") return voiceNote("Thử micrô trong 4 giây rồi tự xoá.");
    voiceNote("Đang thu · Tối đa "+$("limit").value+" giây.");
    if(page==="shadow" && $("strategy").value==="shadow") modelSound();
  } else if(event==="tested") {
    forgetTake();voiceNote("Đã thử micrô và xoá bản thu.");
  } else if(event==="level" && phase==="recording") drawLevel(Number(value));
  else if(event==="take" && phase==="recording") {
    handleTake(new Blob([Uint8Array.from(atob(value),c=>c.charCodeAt(0))],{type:"audio/mp4"}));
  } else if(event==="failed") {forgetTake();voiceNote(value);}
  else if(event==="unavailable" && phase==="matching") {voiceUI("idle");voiceNote(value);}
  else if(event==="text" && phase==="matching") {voiceUI("idle");reportWords(value);}
};
async function recordVoice() {
  if ($("solo").checked) return;
  if (phase==="recording") {
    if (native) audioMessage("finish");else releaseMic();
    return;
  }
  if (phase!=="idle") return forgetTake();
  stopSequence();stopVoice();forgetTake();voiceUI("opening");
  voiceNote("Đang chờ quyền micrô…");
  if (native) return audioMessage("record");
  const session=generation;
  try {
    if(!navigator.mediaDevices?.getUserMedia || !window.MediaRecorder) throw Error();
    const stream=await navigator.mediaDevices.getUserMedia({audio:true,video:false});
    if (session!==generation) {stream.getTracks().forEach(t=>t.stop());return;}
    micStream=stream;
    const recorder=media=new MediaRecorder(stream), chunks=[];
    recorder.ondataavailable=e=>chunks.push(e.data);
    recorder.onerror=()=>{if(session===generation)voiceEvent("failed","Ghi âm bị gián đoạn.");};
    recorder.onstop=()=>{if(session===generation)handleTake(new Blob(chunks,{type:recorder.mimeType}));};
    meter=new AudioContext();
    const analyser=meter.createAnalyser(), data=new Float32Array(1024);
    meter.createMediaStreamSource(stream).connect(analyser);
    sampleTimer=setInterval(()=>{
      analyser.getFloatTimeDomainData(data);
      drawLevel(Math.sqrt(data.reduce((s,x)=>s+x*x,0)/data.length));
    },80);
    recorder.start();
    deadline=setTimeout(releaseMic,Number($("limit").value)*1000);
    voiceEvent("recording");
  } catch {
    if (session===generation) voiceEvent("failed","Không thu được. Hãy kiểm tra quyền micrô và thiết bị đầu vào.");
  }
}
async function matchWords() {
  if ($("solo").checked || phase!=="idle" || (native && (!take || takeScored))) return;
  stopSequence();stopVoice();$("myVoice").pause();
  voiceUI("matching");
  voiceNote("Đang kiểm tra nhận diện ngoại tuyến…");
  if (native) return audioMessage("recognize");
  const Engine=window.SpeechRecognition||window.webkitSpeechRecognition;
  const session=generation,lang=$("voiceLang").value;
  const fail=()=>{if (session===generation) {
    releaseMic();voiceEvent("unavailable","Cần nhận diện ngoại tuyến và gói tiếng Anh tương ứng. Bạn vẫn có thể ghi âm và so sánh.");
  }};
  try {
    if(!Engine?.available || !("processLocally" in Engine.prototype)) return fail();
    const available=await Engine.available({langs:[lang],processLocally:true});
    if (session!==generation) return;
    if (available!=="available") return fail();
    const r=recognizer=new Engine();
    r.lang=lang;r.processLocally=true;
    if (r.processLocally!==true) return fail();
    r.onresult=e=>{ const result=e.results[0][0].transcript;releaseMic();voiceEvent("text",result); };
    r.onerror=r.onend=fail;
    r.start();
    voiceNote("Hãy nói lại vào micrô · Nhận diện cục bộ.");
    deadline=setTimeout(fail,Number($("limit").value)*1000);
  } catch {fail();}
}
function setupBooth() {
  $("solo").checked=false;
  $("solo").onchange=()=>{
    stopSequence();stopVoice();afterModel=null;
    $("speechResult").replaceChildren();voiceNote("");voiceUI("idle");
  };
  $("spoken").onclick=()=>{
    if (!practicing() || !$("solo").checked || selfReported || phase!=="idle") return;
    selfReported=true;
    progressTask("speak");markDay();save();voiceUI("idle");
    voiceNote("Đã tính một lượt nói. Chuyển sang từ hoặc câu tiếp theo để luyện tiếp.");
  };
  $("model").onclick=()=>{stopSequence();modelSound();};
  $("micButton").onclick=recordVoice;
  if (native) {
    $("testMic").onclick=()=>{
      if ($("solo").checked) return;
      stopSequence();stopVoice();forgetTake();voiceUI("opening");
      voiceNote("Đang chờ quyền micrô…");
      audioMessage("test");
    };
  }
  $("compare").onclick=()=>{stopSequence();modelSound(()=>{const a=$("myVoice");a.currentTime=0;a.play().catch(()=>voiceNote("Nhấn phát để nghe bản thu."));});};
  $("speechCheck").onclick=matchWords;
  $("deleteVoice").onclick=()=>{stopVoice();forgetTake();voiceNote("Đã xoá bản thu.");};
  $("downloadVoice").onclick=async()=>{
    if(!take) return;
    if(native) {
      const data=new Uint8Array(await take.arrayBuffer());
      let s="";
      for(const b of data) s+=String.fromCharCode(b);
      native.postMessage({action:"audio",value:btoa(s)});
    } else {
      const link=element("a","");
      link.download="NhipKey."+(take.type.includes("mp4")?"m4a":take.type.includes("ogg")?"ogg":"webm");
      link.href=voiceURL;link.click();
    }
  };
  window.addEventListener("pagehide",()=>{if(practicing()) leaveBooth();});
  document.addEventListener("visibilitychange",()=>{
    if (document.hidden && practicing()) {stopVoice();stopSequence();if(phase!=="idle") forgetTake();}
  });
}
