// SPDX-License-Identifier: GPL-3.0-only
// Browser preview. The native input method independently validates IMK ranges.
(() => {
  "use strict";
  const rides = new Set("gọi đặt đi bắt đón thuê chờ xe book".split(" "));
  const drinks = new Set("uống khui rót lon ly".split(" "));
  const design = new Set("đổi chọn chỉnh sửa dùng tải cài".split(" "));
  const adjectives = new Set("light dark custom color".split(" "));
  const bars = new Set("menu status search progress address navigation task title".split(" "));
  const headwords = new Set("queen car air theme us beer taxi bar tree rose door chair hair bus bear team arm toast".split(" "));
  const commands = /^(?:gh|helm|dotnet|rustc|make|cmake|pytest|terraform|codex|claude|git|brew|docker|npm|npx|pnpm|yarn|pip|kubectl|cargo|swiftc|curl|ssh|node|gradle|mvn)\b/i;
  const corrections = new Map([["trãi nghiệm","trải nghiệm"],["sữa lỗi","sửa lỗi"],["chia sẽ","chia sẻ"],
    ["sai xót","sai sót"],["suy nghỉ","suy nghĩ"],["chính tã","chính tả"],["bổ xung","bổ sung"],
    ["sắp sếp","sắp xếp"],["xữ lý","xử lý"],["nổ lực","nỗ lực"],["chắt chắn","chắc chắn"],
    ["hổ trợ","hỗ trợ"],["xắp xếp","sắp xếp"],["xử dụng","sử dụng"],["rãnh rỗi","rảnh rỗi"]]);
  const categories = new Map();
  for(const [cues,names] of [
    ["nhạc album band playlist concert","queen muse kiss rush ghost rose aerosmith coldplay genesis oasis abba wings adele sia"],
    ["phim movie series","cars up frozen coco soul dune saw jaws avatar titanic rush her moon us"],
    ["hãng máy laptop","apple asus acer dell sony canon huawei samsung lenovo razer honor bose"],
    ["api framework package plugin","react vue swift rust flask express rails spring core node go next tailwind cursor claude openai gemini"],
    ["thuốc vitamin","aspirin paracetamol insulin ibuprofen metformin"]
  ]) {
    const set=new Set(names.split(" "));
    for (const word of cues.split(" ")) categories.set(word,set);
  }
  const bridges=new Set("của nhóm ban bộ hoạt hình từ nổi tiếng nhất tên là bản rock ca sĩ dòng xưa mới".split(" "));
  function prose(input, options) {
    const base = NhipKey.compose(input,options).result;
    const split = /([\s,;:!?"()]+)/u;
    const parts = input.split(split), out = base.split(split);
    if (parts.length !== out.length) return base;
    let topic = "", age = 0, previous = "", before = "", names, distance=0;
    for (let i=0;i<parts.length;i+=2) {
      if (i && parts[i-1] !== " ") { topic = previous = before = ""; names=undefined; }
      const raw = parts[i], word = raw.toLowerCase(), next = (parts[i+2] || "").toLowerCase();
      const lookup = previous === "từ" && ["tra","dịch","nghĩa","âm","của"].includes(before);
      if (names?.has(word) ||
          (["file","tệp","filename"].includes(previous) && /^[a-z][a-z0-9_-]*\.[a-z0-9]/i.test(word)) ||
          lookup && headwords.has(word) ||
          (word === "theme" && (adjectives.has(previous) ||
            (design.has(previous) || previous==="một" && before==="thêm") && ["cho","mowis","trong","cuar","toosi","sangs","ddepj"].includes(next))) ||
          (word==="bar" && bars.has(previous)) ||
          (["taxi","bus"].includes(word) && topic==="ride") || (word==="beer" && topic==="drink") ||
          (word==="gif" && previous==="file" && !["thêm","cần","mở","xem","đọc","tìm","sửa","chọn"].includes(before)) ||
          (headwords.has(word) && next==="nghiax" && previous!=="anh")) {
        out[i] = raw;
      }
      if (word==="gif" && raw !== "GIF" && (previous==="file" && ["thêm","cần","mở","xem","đọc","tìm","sửa","chọn"].includes(before) || ["code","case","email","theme","bar","pdf","request","login","app"].includes(previous))
          && /[À-ỹ]/u.test(out.slice(Math.max(i-10,0),i).join(""))) out[i] = "gì";
      const corrected = corrections.get(previous+" "+out[i]);
      if (corrected && i>=2) [out[i-2],out[i]]=corrected.split(" ");
      before=previous; previous=out[i].toLowerCase();
      if(categories.has(previous)){ names=categories.get(previous); distance=0; }
      else if(++distance>4 || !bridges.has(previous)) names=undefined;
      if (rides.has(previous)) {topic="ride";age=0;}
      else if (drinks.has(previous)) {topic="drink";age=0;}
      else if (++age>3 || !["một","chiếc","chuyến","giúp","mình","ngay","cho","vài","hai","thử"].includes(previous)) topic="";
    }
    return out.join("");
  }
  function compose(text,options={}) {
    if (options.smart===false || options.vni) return NhipKey.compose(text,options);
    const result=text.split(/(\r?\n)/).map(line=>{
      if (options.developer && commands.test(line.trimStart())) {
        return line.replace(/"([^"]*)"/g,(_,comment)=>'"'+prose(comment,options)+'"');
      }
      if (options.developer && /^\s*(?:const|let|var|func|class|def|import|struct)\s+/.test(line)) {
        return line.replace(/"([^"]*)"/g,(_,s)=>'"'+prose(s,options)+'"').replace(/(\s\/\/\s)(.*)$/,(_,p,s)=>p+prose(s,options));
      }
      if(options.developer && line.includes("`")) {
        return line.split("`").map((part,i)=>i%2?part:prose(part,options)).join("`");
      }
      return prose(line,options);
    }).join("");
    const before=text.split(/\s+/);
    return {result,count:result.split(/\s+/).filter((v,i)=>v!==before[i]).length};
  }
  globalThis.SmartFlow = {compose};
})();
