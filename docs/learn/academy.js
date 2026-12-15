// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
"use strict";
const oldLessonPositions=[0,1,15,16,30,31,60,45,46,47,48,49,50,90,75];
const tracks=[];
function track(name,speed,original,drills) {
  const first=lessons.length;
  lessons.push(...original.map(i=>intro[i]));
  for (const line of drills.trim().split("\n")) {
    const [title,text,goal]=line.split("|");
    lessons.push([title,goal || title+" · Giữ nhịp đều, ưu tiên gõ đúng trước khi tăng tốc.",text]);
  }
  tracks.push({name,speed,first,end:lessons.length});
}
track("Hàng cơ sở",20,[0,1],`
Hai ngón trỏ|fj jf ff jj fj jf jf fj
Hai ngón giữa|dk kd dd kk fd jk dk kd
Hai ngón áp út|sl ls ss ll ds kl ls sl
Hai ngón út|a; ;a aa ;; as ;l a; ;a
Về đúng vị trí|asdf fdsa jkl; ;lkj
Trỏ trái sang G|fg gf afg gfd gad sag
Trỏ phải sang H|jh hj hkl jhj hah hall
Phím cách|as df gh jk l; as df gh jk l;
Nhịp ba phím|asd sdf dfg hjk jkl kl;
Ghép vần|ask all lad fall ash glad
Luân phiên|flak salad flash glass dash
Tăng độ dài|half a flask ask a lad
Ôn hàng cơ sở|a glad lad asks dad
`);
track("Bảng chữ cái",30,[2,3],`
Góc trên trái|qa az aq za qaz aza
Góc trên phải|p; ;p op po loop pop
Ngón giữa|ed dc ik ki deck kick
Ngón áp út|ws sx ol lo slow wool
Bước dài|rt fg vb yu hj nm try buy
Góc dưới|za ax sc xd cv bv nz
Chuyển hàng|type your query at home
Tay trái|west great water after safe
Tay phải|join milk pool jump you
Nhịp ngắn|fox zip quiz jump wax box
Thăng bằng|quick brown fox lazy dog
Cụm khó|sphinx quartz jigsaw puzzle
Đủ bảng chữ cái|pack my box with five dozen liquor jugs
`);
track("Số và ký hiệu",40,[4,5],`
Cặp số|19 28 37 46 55 64 73 82 91 00
Ngón út và số|10 01 100 110 101 1001
Chữ hoa tay trái|Apple Water Red Cat Five
Chữ hoa tay phải|Keep Your Hands On Keys
Dấu ngắt|Ready, set, go. Stop! Again?
Dấu nháy|I'm here. It's time. Let's go!
Ngày tháng|2026-06-15 09:30 17:45 12/31
Số thập phân|0.25 1.50 12.75 100.00
Biểu thức|3 + 5 = 8; (6 - 2) * 3 = 12
Phần trăm|25% + 35% = 60%
Địa chỉ mẫu|learn@example.org
Tổ hợp Shift|! @ # $ % ^ & * ( ) _ +
Ôn ký hiệu|Order #42: 3 items, $12.50 each.
`);
track("Tiếng Việt",50,[7,8,9,10,11,12],`
Telex · Chào hỏi|Xin chaof, banj khoer khoong?|Xin chào, bạn khỏe không?
Telex · Bữa sáng|Tooi thichs uoongs caf phee.|Tôi thích uống cà phê.
Telex · Học tập|Mooxi ngayf tooi hocj mootj tuwf mowis.|Mỗi ngày tôi học một từ mới.
Telex · Bạn bè|Henj gawpj laij banj ngayf mai.|Hẹn gặp lại bạn ngày mai.
VNI · Chào hỏi|Xin cha2o, ba5n kho3e kho6ng?|Xin chào, bạn khỏe không?
VNI · Học tập|To6i ho5c tie61ng Anh.|Tôi học tiếng Anh.
VNI · Gia đình|Gia d9i2nh to6i ra61t vui.|Gia đình tôi rất vui.
VNI · Thiên nhiên|Tro72i ho6m nay d9e5p qua1!|Trời hôm nay đẹp quá!
Ôn hai kiểu|chaof banj / cha2o ba5n|Gõ hai cách viết “chào bạn” bằng Telex và VNI.
`);
track("Tiếng Anh",60,[6],`
Buổi sáng|I wake up early every morning.
Gặp gỡ|It is nice to meet you.
Gọi món|May I have a glass of water?
Du lịch|Where is the nearest train station?
Mua sắm|How much does this jacket cost?
Sở thích|She plays the piano after school.
Mời bạn|Would you like to join us for lunch?
Đi làm|Our team is working from home today.
Lịch hẹn|Can we meet at nine on Friday?
Học tập|Write down the words you hear.
Văn phòng|Please review the attached document.
Phỏng vấn|Tell me about a project you enjoyed.
Giao tiếp|Could you repeat that a little more slowly?
Đọc hiểu|Reading aloud improves both rhythm and pronunciation.
`);
track("Lập trình",70,[14],`
Swift · Hằng số|let total: Int = 42
Swift · Hàm|func add(_ x: Int) -> Int { return x + 1 }
Swift · Mảng|let names = ["An", "Lan"]
Java · Biến|int count = items.size();
Java · Điều kiện|if (ready) { return true; }
Java · Chuỗi|String name = "NhipKey";
JavaScript · Hàm|const twice = x => x * 2;
JavaScript · Mảng|values.map(x => x + 1);
JavaScript · Object|const user = { id: 42, active: true };
SQL · Truy vấn|SELECT name FROM users WHERE id = 42;
SQL · Tổng hợp|SELECT COUNT(*) FROM lessons;
Python · Vòng lặp|for item in items: print(item)
Python · Danh sách|squares = [x*x for x in range(10)]
Python · Hàm|def add(a, b): return a + b
`);
track("Tổng hợp",80,[13],`
Cuộc họp|Team meeting: Monday, 09:30. Bring your notes!
Song ngữ Telex|Camr own banj! See you tomorrow.|Cảm ơn bạn! See you tomorrow.
Song ngữ VNI|He5n ga85p la5i! Have a nice day.|Hẹn gặp lại! Have a nice day.
Ghi chú|TODO: Review pull request #128 before 17:00.
Tỷ lệ|Accuracy: 98%. Speed: 72 WPM. Keep going!
Báo cáo|We tested 5 versions, fixed 12 bugs and shipped on time.
Tập trung|Keep your eyes on the text, relax your hands and breathe.
Kỹ năng|A steady rhythm is more useful than a burst of speed.
Về đích|One last challenge: type each word carefully, then try again!
`);

function selectTrack(i) {
  const t=tracks.findIndex(x=>i>=x.first && i<x.end);
  $("track").selectedIndex=t;
  $("pace").textContent="Mục tiêu "+tracks[t].speed+" WPM";
  for (const opt of $("lesson").options) opt.hidden=opt.index<tracks[t].first || opt.index>=tracks[t].end;
}
function setupAcademy() {
  tracks.forEach((t,i)=>option("track",t.name,i));
  $("track").onchange=()=>{
    const t=tracks[$("track").selectedIndex];
    const next=lessons.findIndex((_,i)=>i>=t.first && i<t.end && !state.lessons.includes(i));
    $("lesson").selectedIndex=next<0?t.first:next;
    begin();
  };
  $("blind").onchange=()=>{$("trainer").classList.toggle("blind",$("blind").checked);entry.focus();};
  const shape=(tag,attrs)=>{
    const s=document.createElementNS("http://www.w3.org/2000/svg",tag);
    for (const [k,v] of Object.entries(attrs)) s.setAttribute(k,v);
    return s;
  };
  for (let side=0;side<2;side++) {
    const hand=shape("svg",{viewBox:"0 0 146 136","aria-hidden":"true"});
    const g=shape("g",{transform:side?"translate(146 0) scale(-1 1)":"translate(0 0)"});
    for (const [i,y] of [36,13,4,16,54].entries()) {
      const id=side?9-i:i;
      g.append(shape("rect",{x:5+i*24,y,width:21,height:i===4?56:94-y,rx:11,id:"digit"+id,
        transform:i===4?"rotate(32 111 82)":"",class:"digit"}));
    }
    g.append(shape("path",{d:"M5 72Q5 65 16 65H86Q98 65 98 82L116 91Q105 117 83 127V135H30V123Q5 109 5 72Z",class:"palm"}));
    hand.append(g);
    $("hands").append(hand);
  }
}
function lightHands(n,shift) {
  for (let i=0;i<10;i++) $("digit"+i).classList.toggle("lit",i===n || (shift && i===(n<5?9:0)));
}
