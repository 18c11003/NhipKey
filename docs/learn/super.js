// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Append only. Review links, lessons and challenges from earlier builds use the original order.
for (const [term,[vi,pos,gb,us]] of masteryWords)
  words.push([term,"",vi,gb,us,"","",pos[0].toUpperCase()+pos.slice(1)]);
for (const w of words) {
  const example=studyExamples.get(w[0]);
  if (example && !w[5]) [w[5],w[6]]=example;
}
const irregular=new Map();
for (const line of [
  "be am is are was were been being","go went gone goes","do does did done","have has had",
  "get got gotten","break broke broken","begin began begun","read reads","write wrote written",
  "speak spoke spoken","sell sold","ride rode ridden","take took taken","make made","give gave given",
  "eat ate eaten","drink drank drunk","swim swam swum","see saw seen","drive drove driven",
  "fly flew flown","buy bought","bring brought","think thought","sleep slept","feel felt","build built",
  "find found","keep kept","stand stood","understand understood","mean meant","hear heard","leave left",
  "forget forgot forgotten","choose chose chosen","meet met","fall fell fallen","learn learnt","teach taught",
  "catch caught","send sent","say said","tell told","lose lost","win won","sit sat","rise rose risen",
  "know knew known","come came","become became","run ran","wear wore worn","grow grew grown",
  "child children","person people","woman women","man men","foot feet","tooth teeth","mouse mice",
  "goose geese","leaf leaves","life lives","knife knives","good better best","bad worse worst","far farther farthest"
]) {
  const [base,...forms]=line.split(" ");
  for (const form of forms) irregular.set(form,base);
}
function baseForm(term) {
  if (!/^[a-z]{3,40}$/.test(term)) return;
  const root=irregular.get(term);
  if (root && index.has(root)) return root;
  const candidates=[];
  if (/ie[sd]$|i(er|est)$/.test(term)) candidates.push(term.replace(/i(es|ed|er|est)$/,"y"));
  if (/(ing|ed|er|est)$/.test(term)) {
    const short=term.replace(/(ing|ed|er|est)$/,"");
    if (/([bcdfghjklmnpqrstvwxyz])\1$/.test(short)) candidates.push(short.slice(0,-1));
    candidates.push(short+"e",short);
  }
  if (/(ch|sh|[sxzo])es$/.test(term)) candidates.push(term.slice(0,-2));
  if (/[^s]s$/.test(term)) candidates.push(term.slice(0,-1));
  return candidates.find(k=>k.length>1 && index.has(k));
}
function showRoot(q) {
  $("lemma").replaceChildren();
  if (index.has(q)&&!irregular.has(q)&&!/(ing|ed|ies)$/.test(q)) return;
  const root=baseForm(q);
  if (root) $("lemma").append(button("Có thể là dạng của “"+root+"” →",()=>findWord(root)));
  return root;
}
const wordBanks={verbs:phrasesBank,collocations:collocationsBank,idioms:idiomsBank};
const bankSearch=new Map(),byTerm=new Map();
let currentBank="words";
function prepareBanks() {
  for (const [id,bank] of Object.entries(wordBanks)) {
    bankSearch.set(id,[...bank].map(([en,vi])=>[en,vi,norm(vi)]));
    for (const phrase of bank.keys()) {
      for (const k of new Set(phrase.split(" "))) {
        if (k.length<3 || !index.has(k)) continue;
        if (!byTerm.has(k)) byTerm.set(k,[]);
        byTerm.get(k).push([id,phrase]);
      }
    }
  }
  for (const b of document.querySelectorAll("[data-bank]")) b.onclick=()=>{
    const was=$("search").value.trim().toLowerCase();
    currentBank=b.dataset.bank;
    if (currentBank==="words" && Object.values(wordBanks).some(bank=>bank.has(was))) $("search").value="";
    if (currentBank==="words") $("topic").value="";
    lookup();$("search").focus();
  };
}
function phraseRow(en,vi) {
  const row=element("div","","phraseLine");
  row.append(button("▶ "+en,()=>say(en,"en-GB")),element("span",vi),
    button("Gõ",()=>customTyping(en,"Luyện cụm từ",vi)));
  return row;
}
function searchBank() {
  const q=norm($("search").value.trim());
  const exact=Object.keys(wordBanks).find(id=>wordBanks[id].has(q));
  const bank=currentBank==="words" && !$("topic").value && exact?exact:currentBank;
  const single=bank==="words";
  $("phraseResults").hidden=single;
  $("wordResults").hidden=$("topic").hidden=$("essentials").hidden=$("recent").hidden=!single;
  for (const b of document.querySelectorAll("[data-bank]")) b.setAttribute("aria-pressed",String(b.dataset.bank===bank));
  if (single) return false;
  $("lemma").replaceChildren();$("setProgress").hidden=true;
  const rows=bankSearch.get(bank);
  const rank=([en])=>en===q?0:en.startsWith(q)?1:2;
  const hits=q?rows.filter(([en,,vi])=>en.includes(q)||vi.includes(q)).sort((a,b)=>rank(a)-rank(b)):rows;
  $("total").textContent=hits.length.toLocaleString("vi-VN")+" / "+rows.length.toLocaleString("vi-VN")+" cụm";
  const host=$("phraseResults");
  function slice(first) {
    host.replaceChildren(...hits.slice(first,first+20).map(([en,vi])=>phraseRow(en,vi)));
    if (!hits.length) host.append(element("p","Không thấy cụm phù hợp. Thử một từ ngắn hơn hoặc đổi nhóm."));
    const nav=element("div","","controls");
    if (first) nav.append(button("← Trước",()=>slice(first-20)));
    if (first+20<hits.length) nav.append(button("Tiếp →",()=>slice(first+20)));
    host.append(nav);
    if (first || document.activeElement!==$("search")) $("phrasesPanel").scrollIntoView({block:"nearest"});
  }
  slice(0);
  return true;
}
function sensePanel(w) {
  const host=element("div","","sensePanel"), term=w[0];
  const other=extraSenses.get(term), phrases=byTerm.get(term);
  if (other?.length) {
    const label=element("strong","Nghĩa tham khảo · "+other.length);
    const content=element("div","");
    for (const [pos,text,en,vi] of other) {
      const line=element("p","");
      line.append(element("small",pos),text);
      content.append(line);
      if (en) {
        const sample=element("div","","senseExample");
        sample.append(button("▶ "+en,()=>say(en,"en-GB")),element("small",vi));
        content.append(sample);
      }
    }
    host.append(label,content);
  }
  if (neighbours.has(term) && !contrasts.some(pair=>pair.slice(0,2).includes(term))) {
    const other=neighbours.get(term);
    host.append(button("Phân biệt · "+other,()=>quickLookup(other)));
  }
  if (phrases?.length) {
    let drawn=0;
    const more=button("Xem cụm từ · "+phrases.length,()=>{
      for (const [id,en] of phrases.slice(drawn,drawn+5))
        host.insertBefore(phraseRow(en,wordBanks[id].get(en)),more);
      drawn+=5;
      more.hidden=drawn>=phrases.length;
      more.textContent="Xem thêm cụm từ";
    });
    host.append(more);
  }
  return host;
}

// A topic symbol is a visual memory cue, separate from the picture quiz.
// Match Vietnamese phrases at word boundaries, with specific concepts first.
const topicCues=new Map();
const cueGroups=[
 ["🎹","Âm nhạc","âm nhạc|nhạc cụ|đàn piano|nhạc sĩ|bài hát|bản nhạc|nhạc|hát|ca sĩ|giai điệu"],
 ["🌊","Biển","đại dương|biển|bờ biển|sóng biển|thuỷ triều|hải cảng|san hô|đảo"],
 ["🐟","Thuỷ sinh","loài cá|con cá|cá nước|cá biển|cá hồi|cá voi|cá mập|cá chép|tôm|ốc|cua"],
 ["🌦️","Thời tiết","khí hậu|thời tiết|sấm|sét|mưa|sương|bão|mây|tuyết|gió|nắng"],
 ["🪴","Thực vật","thực vật|loài cây|cây|hoa|cỏ|hạt giống|rễ|mầm|thảo mộc|lúa|rừng"],
 ["🐾","Động vật","động vật|loài thú|gia súc|mèo|chó|bò|ngựa|chim|côn trùng|sâu bọ|ong|bướm|gà|vịt"],
 ["🍽️","Ẩm thực","thức ăn|thực phẩm|bữa ăn|món ăn|nấu|bánh|nhà hàng|thịt|cơm|gạo|sữa|trái cây|rau|trứng|gia vị|thịt bò"],
 ["☕","Đồ uống","đồ uống|trà|cà phê|nước uống|rượu|bia|nước trái cây"],
 ["🚲","Đi lại","xe đạp|xe máy|xe lửa|ô tô|xe hơi|xe tải|đường sắt|xe buýt|giao thông|đường bộ|tàu hoả|xe"],
 ["✈️","Du lịch","du lịch|máy bay|sân bay|hành khách|chuyến bay|chuyến đi|khách sạn|hành lý"],
 ["⚓","Hàng hải","tàu thuỷ|tàu|thuyền|buồm|thuỷ thủ|bến cảng|hàng hải"],
 ["🏡","Nhà ở","nhà ở|ngôi nhà|căn nhà|căn phòng|phòng ngủ|phòng khách|tủ|bàn ghế|nhà bếp|sàn nhà|giường|mái nhà|cửa sổ"],
 ["👕","Trang phục","quần áo|vải|áo|quần|giày|quần dài|mũ|váy|khăn|dệt|may mặc|quần đùi"],
 ["🎨","Nghệ thuật","nghệ thuật|hội hoạ|vẽ|bức tranh|màu|hình ảnh|trang trí|nhiếp ảnh|tác phẩm|hoạ sĩ"],
 ["🏅","Thể thao","thể thao|bóng đá|cuộc thi|vận động viên|bơi|cuộc đua|trận đấu|trò chơi|điền kinh|quần vợt"],
 ["🏫","Giáo dục","giáo dục|giáo viên|giảng dạy|nhà trường|học sinh|trường học|sinh viên|giáo sư|đại học|bài học|học tập|thi cử"],
 ["📖","Ngôn ngữ","ngôn ngữ|lời nói|chữ viết|từ điển|tiếng Anh|tiếng Pháp|tiếng nói|phát âm|ngữ pháp|câu văn|văn học|sách|in ấn|bài báo|bài viết|thơ"],
 ["💡","Tư duy","suy nghĩ|trí tuệ|tư duy|ý tưởng|hiểu biết|tưởng tượng|học hỏi|trí nhớ|sáng kiến|suy luận"],
 ["🏦","Kinh tế","kinh tế|ngân hàng|tiền|tài chính|kế toán|tín dụng|thuế|khoản nợ|lợi nhuận|đầu tư|tài sản|chi phí"],
 ["🛍️","Thương mại","mua|bán|thương mại|cửa hàng|hàng hoá|thị trường|khách hàng|kinh doanh|sản phẩm|quảng cáo"],
 ["💼","Công việc","công việc|việc làm|công ty|nhân viên|nghề|văn phòng|công nhân|người làm|công nghiệp|nhà máy|thợ|lao động|quản lý"],
 ["💻","Công nghệ","máy tính|dữ liệu|mạng|chương trình|điện thoại|thiết bị|kỹ thuật|phần mềm|mã số|thông tin|truyền hình|điện tử"],
 ["⚙️","Cơ khí","máy móc|động cơ|bánh xe|kim loại|dụng cụ|sắt|máy|ép|hàn|bộ phận|điện"],
 ["🧪","Khoa học","hoá học|phân tử|tế bào|nghiên cứu|khoa học|thí nghiệm|chất lỏng|chất khí|hợp chất|axit|hoá chất|nguyên tố|chất hoá học"],
 ["🩺","Sức khoẻ","bệnh|y học|bác sĩ|sức khoẻ|điều trị|y tế|chứng bệnh|bệnh viện|thuốc|triệu chứng|viêm|đau|phẫu thuật"],
 ["🫀","Cơ thể","cơ thể|bàn tay|ngón tay|bàn chân|mắt|đầu gối|răng|tim|xương|cánh tay|tóc|mặt người|tai|miệng|mũi|máu|cơ bắp"],
 ["🧭","Địa lý","núi|địa lý|thành phố|khu vực|ngọn núi|sông|thung lũng|thị trấn|nông thôn|làng|tỉnh|quốc gia|lãnh thổ|đất nước"],
 ["🗓️","Thời gian","thời gian|năm|tháng|ngày|giờ|buổi|tuần|mùa|thế kỷ|thời kỳ"],
 ["⚖️","Pháp luật","pháp luật|pháp lý|luật|toà án|luật pháp|luật sư|thẩm phán|hợp đồng|công lý|quyền lợi"],
 ["💬","Giao tiếp","nói chuyện|hỏi|trả lời|cuộc nói chuyện|lời|giao tiếp|thông báo|trò chuyện|thảo luận|bày tỏ|cuộc họp"],
 ["❤️","Cảm xúc","tình yêu|tình cảm|vui vẻ|buồn|yêu|giận|đau khổ|thất vọng|vui mừng|cảm xúc|sợ|lo lắng|hạnh phúc"]
];
function prepareCues() {
  const tags=new Map();
  for (const [emoji,label,terms] of cueGroups)
    for (const phrase of terms.split("|")) tags.set(phrase,[emoji,label]);
  for (const w of words) {
    if (w[1]||pictureHints.has(w[0])) continue;
    const parts=w[2].toLowerCase().split(/[ ,;-]+/);
    for (let width=3;width>=1&&!topicCues.has(w[0]);width--) {
      for (let i=0;i<=parts.length-width;i++) {
        const tag=tags.get(parts.slice(i,i+width).join(" "));
        if (tag) {topicCues.set(w[0],tag);break;}
      }
    }
  }
}
