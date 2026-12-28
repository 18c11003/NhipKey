// SPDX-License-Identifier: GPL-3.0-only
const examples = {
  native: ["Nghe nhacj Queen, xem phim Cars, guiwr file theme.json.", "Nghe nha5c Queen, xem phim Cars."],
  chat: ["Minhf ddax fix bug, banj review giups nhes!", "Mi2nh d9a4 fix bug, ba5n review giu1p nhe1!"],
  code: ["user_id // chaof banj\nGitHub // suwar looxi", "user_id // cha2o ba5n\nGitHub // su7a3 lo64i"],
  tones: ["hoaf, khoer, thuyr, tieengs Vieetj", "hoa2, khoe3, thuy3, tie61ng Vie65t"],
  travel: ["Hejn gawjp banj owr DDaf Nawxng!", "He5n ga85p ba5n o73 D9a2 Na84ng!"]
};
const byId = id => document.getElementById(id);
const raw = byId("raw"), result = byId("result"), copy = byId("copy");
const samples = [...document.querySelectorAll("[data-id]")];
let vni = false, selected = "chat", revision = 0;
function render() {
  revision++;
  const {result: text,count} = SmartFlow.compose(raw.value,{vni,developer:true,smart:byId("smart").checked,modern:byId("modern").checked});
  result.textContent = text;
  byId("count").textContent = count ? "Đã đổi " + count + " từ" : text ? "Giữ nguyên" : "Kết quả sẽ hiện tại đây.";
  copy.disabled = !text;
  copy.querySelector("span").textContent = "Sao chép";
  byId("clear").disabled = !raw.value;
  samples.forEach(button => button.setAttribute("aria-pressed",String(selected === button.dataset.id)));
}
function layout(next) {
  vni = next;
  byId("telex").setAttribute("aria-pressed",String(!vni));
  byId("vni").setAttribute("aria-pressed",String(vni));
  byId("legend").textContent = vni ? "Phím VNI" : "Phím Telex";
  const keys = vni ? "1 2 3 4 5 a6 a8 o7 u7 d9" : "s f r x j aa aw ow uw dd";
  byId("keys").replaceChildren(...keys.split(" ").map((key,i) => {
    const pair = document.createElement("span"), cap = document.createElement("kbd");
    cap.textContent = key;
    pair.append(cap, "áàảãạâăơưđ"[i]);
    return pair;
  }));
  if (selected) raw.value = examples[selected][Number(vni)];
  render();
}
byId("telex").onclick = () => layout(false);
byId("vni").onclick = () => layout(true);
byId("smart").onchange = byId("modern").onchange = render;
raw.oninput = () => { selected = null; render(); };
byId("clear").onclick = () => { raw.value = ""; selected = null; render(); raw.focus(); };
samples.forEach(button => button.onclick = () => {
  if (raw.value && !selected && !confirm("Thay nội dung đang gõ bằng câu mẫu?")) return;
  selected = button.dataset.id;
  layout(vni);
});
copy.onclick = async () => {
  const ticket = revision;
  try {
    await navigator.clipboard.writeText(result.textContent);
    if (ticket === revision) copy.querySelector("span").textContent = "Đã sao chép";
  } catch {
    if (ticket !== revision) return;
    const range = document.createRange();
    range.selectNodeContents(result);
    window.getSelection().removeAllRanges();
    window.getSelection().addRange(range);
    byId("count").textContent = "Đã chọn kết quả. Hãy nhấn ⌘C hoặc Ctrl+C.";
  }
};
layout(false);
