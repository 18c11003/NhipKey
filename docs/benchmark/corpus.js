// SPDX-License-Identifier: GPL-3.0-only
// Fixed, inspectable templates. Each column contains raw Telex and an independent reference.
(() => {
  "use strict";
  const pairs = text => text.split(";").map(row => row.split("|"));
  const who = pairs("minhf|mình;banj|bạn;tooi|tôi;anh|anh;chij|chị;em|em;boos|bố;mej|mẹ;chungs tooi|chúng tôi;nhoms minhf|nhóm mình");
  const when = pairs("ddax|đã;ddang|đang;sex|sẽ;muoons|muốn;caafn|cần;vuwaf|vừa;thuwowngf|thường;neen|nên;cos theer|có thể;ddijnh|định");
  const tail = pairs("hoom nay|hôm nay;ngay baay giowf|ngay bây giờ;owr nhaf|ở nhà;vaof buooir sangs|vào buổi sáng;sau giowf lafm|sau giờ làm;khi ranhr|khi rảnh;mooxi ngayf|mỗi ngày;vaof cuoosi tuaanf|vào cuối tuần;truowcs buooir hopj|trước buổi họp;lucs truwa|lúc trưa");
  const vi = pairs("hojc tieengs Vieetj|học tiếng Việt;vieets thuw|viết thư;goij ddieenj|gọi điện;ddocj sachs|đọc sách;theem thoong tin|thêm thông tin;nghe nhacj|nghe nhạc;gawjp banj|gặp bạn;suwar looix|sửa lỗi;queen maatj khaaur|quên mật khẩu;goij anh car|gọi anh cả");
  const mixed = pairs("goij taxi|gọi taxi;uoongs beer|uống beer;chonj theme cho app|chọn theme cho app;theme moojt theme mowis|thêm một theme mới;tra tuwf queen|tra từ queen;xem menu bar|xem menu bar;fix bug|fix bug;ddawtj moojt chuyeens taxi|đặt một chuyến taxi;ddooir theme cho website|đổi theme cho website;review pull request|review pull request");
  const spelling = pairs("traix nghieemj|trải nghiệm;suwax looix|sửa lỗi;chia sex|chia sẻ;sai xots|sai sót;suy nghir|suy nghĩ;chinhs tax|chính tả;boor xung|bổ sung;sawps seeps|sắp xếp;xuwx lys|xử lý;noor luwjc|nỗ lực");
  const code = ["git switch -c theme-", "npm install beer-", "let car = item", 'git commit -m "suwar looix #', 'const theme = "tieengs Vieetj '];
  const expected = ["git switch -c theme-", "npm install beer-", "let car = item", 'git commit -m "sửa lỗi #', 'const theme = "tiếng Việt '];
  function sentence(i, items, suffixes = tail) {
    const parts = [who[i%10],when[Math.floor(i/10)%10],items[Math.floor(i/100)%10],suffixes[Math.floor(i/1000)]];
    return [0,1].map(col=>parts.map(pair=>pair[col]).join(" "));
  }
  async function headwords() {
    const names = ["words","lexicon","extended","vocabulary","immersion-words","mastery-words"];
    const words = new Set();
    await Promise.all(names.map(async name => {
      const res = await fetch("../learn/"+name+".js");
      if (!res.ok) throw Error("Không tải được từ điển.");
      for (const match of (await res.text()).matchAll(/^\s*\["([a-z]+)",/gm)) words.add(match[1]);
    }));
    if (words.size !== 50000) throw Error("Số mục từ đã thay đổi. Cần kiểm tra lại bộ mẫu.");
    return [...words].sort();
  }
  const native = [
    ["artists","Âm nhạc","nghe nhacj|nghe nhạc","Queen Muse Kiss Rush Ghost Rose Coldplay Genesis Oasis Adele"],
    ["films","Tên phim","xem phim|xem phim","Cars Frozen Coco Soul Dune Saw Avatar Titanic Rush Moon"],
    ["animation","Phim hoạt hình","xem phim hoatj hinhf|xem phim hoạt hình","Cars Up Frozen Coco Soul Shrek Rio Brave Bolt Sing"],
    ["devices","Tên hãng","dungf laptop|dùng laptop","Apple Asus Acer Dell Sony Huawei Samsung Lenovo Razer Honor"],
    ["files","Tên tệp","guiwr file|gửi file","theme.json car.md user.service.ts queen.txt main.swift theme.css server.js styles.css core.ts index.html"],
    ["technical","Thuật ngữ","hojc framework|học framework","React Vue Spring Flask Rails Express Swift Rust Node Next"],
    ["albums","Ngữ cảnh xa","nghe nhacj cuar ban|nghe nhạc của ban","Queen Muse Kiss Rush Ghost Rose Coldplay Genesis Oasis Wings"]
  ].map(([id,label,verb,names])=>{
    const items=names.split(" ").map(name=>verb.split("|").map(part=>part+" "+name));
    return [id,label,10000,i=>sentence(i,items)];
  });
  const groups = [
    ...native,
    ["mixed","Gõ xen kẽ",10000,i=>sentence(i,mixed)],
    ["vi","Tiếng Việt",10000,i=>sentence(i,vi)],
    ["en","Tiếng Anh",50000,(i,words)=>[words[i],words[i]]],
    ["code","Lệnh và mã",5000,i=>{
      const j=i%5, end=Math.floor(i/5)+(j>=3?'"':"");
      return [code[j]+end,expected[j]+end];
    }],
    ["spelling","Chính tả",2000,i=>sentence(i,spelling)],
    ["edit","Sửa giữa câu",5000,i=>{
      const [raw,want]=sentence(i,vi);
      const pos=raw.indexOf(" ")+1;
      return [raw.slice(0,pos)+"xx"+raw.slice(pos),want,pos];
    }]
  ];
  globalThis.Corpus={groups,headwords};
})();
