// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
// Shared by the Playground, the browser script and the npm package.
(function () {
"use strict";

const rows = "aáàảãạ ăắằẳẵặ âấầẩẫậ eéèẻẽẹ êếềểễệ iíìỉĩị oóòỏõọ ôốồổỗộ ơớờởỡợ uúùủũụ ưứừửữự yýỳỷỹỵ".split(" ");
const vowels = new Map(rows.map(row => [row[0], row]));
const hats = {a:"â", e:"ê", o:"ô"}, horns = {a:"ă", o:"ơ", u:"ư"};
const undo = {â:"a", ê:"e", ô:"o", ă:"a", ơ:"o", ư:"u"};
const english = new Set(`
  a an ux os aws the this that these those was were for how why work world she he they are we what
  where would have with can you your from into his her our about must but will after before fix bug
  github commit branch git push pull merge request build tests test user users id app code post get
  put reset release review send message hello thank thanks please team meeting file files docs
  document key keys text login open check save copy paste pass fail start stop true false null class
  const let var func swift npm python java scripts next latest error status server client host api
  tools mac windows chrome google apple word go if else try new email address source update data foo
  baz task tasks job jobs to do done good great best first last time now today free fast see help sign
  log in out on yes no not need want access process issues support book boot function return write web
  site website design system format image video call home name my it all every use mode smart
  smarttyping bilingual english developer coffee too love software typing version features keyboard
  online cool chatgpt slack sleep add changes deploy response day week year news project feature
  object option read nice very am and editor meet food i me mine being by at using won win wing
  working wrong warm warn worst writing basic during person music ghost freeze delete express degree
  sentence chess mess kiss past term turn trust resume cheese perform swim twist
`.trim().split(/\s+/));
const clusters = new Set("ai ao au ay âu ây eo êu ia iê iu iêu oa oă oe oi oo ôi ơi oai oao oay oeo ua uâ uê ui uô uơ uy ưa ưi ưu ươ uai uây uôi uya uyê uyu ươi ươu yê yêu uêu uay".split(" "));
const onsets = new Set(" b c ch d đ g gh gi h k kh l m n ng ngh nh p ph q qu r s t th tr v x".split(" "));

function shape(key, letters, telex) {
  // 1 consumes the modifier, -1 escapes it, 0 leaves it literal.
  if (key === (telex ? "d" : "9") && ["d","đ"].includes(letters[0])) {
    letters[0] = letters[0] === "d" ? "đ" : "d";
    return letters[0] === "đ" ? 1 : -1;
  }
  const hat = telex ? hats[key] : key === "6";
  const eligible = hat ? (telex ? key + hat : "aeoâêô") :
    telex && key === "w" ? "aăouơư" : !telex && key === "8" ? "aă" : !telex && key === "7" ? "ouơư" : "";
  let i = letters.length - 1;
  while (i >= 0 && !eligible.includes(letters[i])) i--;
  if (i < 0) return 0;
  const c = letters[i], prev = letters[i-1];
  if (hat) {
    if (telex && !vowels.has(letters[i+1]) && letters.slice(i+1).some(v => vowels.has(v))) return 0;
    letters[i] = hats[c] || undo[c];
    return hats[c] ? 1 : -1;
  }
  if (c === "u" && prev === "u") letters[i-1] = "ư";
  else if (c === "u" && prev === "o" && "uư".includes(letters[i-2])) {
    letters[i-2] = "ư"; letters[i-1] = "ơ";
  } else if ("oơ".includes(c) && "uư".includes(prev) && !(i === 2 && letters[0] === "q")) {
    const escape = c === "ơ" && prev === "ư";
    letters[i-1] = escape ? "u" : "ư"; letters[i] = escape ? "o" : "ơ";
    return escape ? -1 : 1;
  } else if (c === "a" && prev === "u" && !(i === 2 && letters[0] === "q")) letters[i-1] = "ư";
  else {
    letters[i] = horns[c] || undo[c];
    if (!horns[c]) return -1;
  }
  return 1;
}

const usPrompts = new Set(`
  about among ask between by call contact email find follow for from give help join let like meet
  message of on pay save see send show support tell to visit watch with reach welcome remind teach
  allow told gave showed sent asked called helped joined invited found paid
`.trim().split(/\s+/));
const ambiguous = new Set("as is or of has own".split(" "));
const contextual = new Set(`
  gas tax bar car bus far caps saw hours ours his pass boss loss air sir dear ass arm barn beer bee
  boom boost born burn cast chair chef chest core cow dawn deer door dust hair law moon nose pair
  queen rose tree mix rest six town seen theme seem roof poor sense refer lose
`.trim().split(/\s+/));
const borrowed = new Set(`
  an app api bug build branch chat check code commit config data deploy design error feature fix
  function git issue link log mail meeting merge message patch project pull push release report
  request review server task team test testing tool update use version web website
`.trim().split(/\s+/));
const vietnamese = new Set("anh em ta nay mai cho khi xem xin nam hay vui sao ai trong ra mong tin toi ban dang lam hom hai xe".split(" "));
const determiners = new Set("a an the my your our this save open export import".split(" "));

function word(raw, {vni, smart, modern}, previous, language) {
  if (raw.length > 32 || !(vni ? /^[a-z][a-z0-9]*$/i : /^[a-z]+$/i).test(raw)) return raw;
  const lower = raw.toLowerCase(), telex = !vni;
  // A second s cancels the accent and leaves one literal s, as in the IME.
  if (telex && lower === "uss") return raw[0] + raw[2];
  if (smart && /[a-z][A-Z]./.test(raw)) return raw;
  if (smart && telex && (english.has(lower) || borrowed.has(lower) ||
      (language !== "vi" && ambiguous.has(lower)) ||
      (language === "en" && contextual.has(lower)) ||
      (lower === "bus" && (previous === "xe" || previous === "đi")) ||
      (lower === "cos" && determiners.has(previous)) ||
      (lower === "us" && (raw === "US" || usPrompts.has(previous))) ||
      (lower === "gif" && (language === "en" || (raw === "GIF" && language !== "vi"))))) return raw;
  const letters = [], caps = [], positions = [];
  let tone = 0, horn = false;
  for (const original of raw) {
    let key = original.toLowerCase();
    const next = (telex ? "sfrxj" : "12345").indexOf(key) + 1;
    if (next && positions.length) {
      if (tone !== next) { tone = next; continue; }
      tone = 0;
    } else if (tone && key === (telex ? "z" : "0")) { tone = 0; continue; }
    else if (shape(key,letters,telex) === 1) {
      if (key === "w" || key === "7") horn = true;
      continue;
    } else if (telex && key === "w" && !positions.length) { key = "ư"; horn = true; }
    if (vowels.has(key)) positions.push(letters.length);
    letters.push(key);
    caps.push(original !== original.toLowerCase());
  }
  if (smart && telex && tone === 1 && letters.join("") === "giưp") letters[2] = "u";
  if (horn) {
    const i = letters.findIndex((v,k) => v === "o" && letters[k-1] === "ư");
    if (i > 0) letters[i] = "ơ";
    if (["thươ","hươ"].includes(letters.join(""))) letters[letters.length-2] = "u";
  }
  if (positions.length > 1 && positions[0] === 1 && ["qu","gi"].includes(letters.slice(0,2).join(""))) positions.shift();
  if (!positions.length) return letters.join("") === "đ" ? (caps[0] ? "Đ" : "đ") : raw;
  const first = positions[0], last = positions[positions.length-1];
  const middle = letters.slice(first,last+1).join(""), end = letters.slice(last+1).join("");
  if (!onsets.has(letters.slice(0,first).join("")) || (middle.length > 1 && !clusters.has(middle)) ||
      (!/^([mn]|ng|nh)?$/.test(end) && !(/^(c|ch|p|t)$/.test(end) && [1,5].includes(tone)))) return raw;
  let target = first;
  if (positions.length >= 3) target = positions[1];
  else if (end || (modern && ["oa","oe","uy"].includes(middle))) target = last;
  for (const i of positions) if ("êơ".includes(letters[i])) target = i;
  letters[target] = vowels.get(letters[target])[tone];
  return letters.map((letter,i) => caps[i] ? letter.toUpperCase() : letter).join("");
}

function compose(text, {vni = false, smart = true, modern = false} = {}) {
  if (typeof text !== "string") throw new TypeError("Expected a string of keystrokes");
  const options = {vni, smart, modern};
  let previous = "", language = "", gap = 0, count = 0;
  function reset() { previous = language = ""; gap = 0; }
  const result = text.replace(/[`][^`]*[`]?|\s+|[^\s`]+/gu, token => {
    if (/\s/.test(token[0])) {
      if (/[^ ]/.test(token)) reset();
      return token;
    }
    if (token.startsWith("`") || /[@_/#=\\]|[a-z0-9]\.[a-z]{2}/i.test(token)) {
      reset(); return token;
    }
    return token.replace(/[\p{L}\p{N}\p{M}]+|[^\p{L}\p{N}\p{M}]+/gu, raw => {
      if (!/^[\p{L}\p{N}]/u.test(raw)) { reset(); return raw; }
      const output = word(raw, options, previous, language);
      previous = output.toLowerCase();
      if (output !== raw || /[^\x00-\x7f]/.test(output) || vietnamese.has(previous)) {
        language = "vi"; gap = 0;
      } else if (language === "vi" && borrowed.has(previous) && gap < 2) {
        gap++;
      } else if (english.has(previous) || borrowed.has(previous) || ambiguous.has(previous) ||
                 determiners.has(previous) || usPrompts.has(previous) ||
                 (language === "en" && contextual.has(previous))) {
        language = "en"; gap = 0;
      } else if (++gap > 2) language = "";
      if (output !== raw) count++;
      return output;
    });
  });
  return {result,count};
}
// Leave the source, caret and browser undo stack alone. Never render user text as HTML.
function bindPreview(input, output, options) {
  if (input === output || output.contains(input) || input.type === "password") {
    throw new TypeError("Use a separate preview and a non-password input");
  }
  function update() {
    output.textContent = compose(input.value, options).result;
  }
  update();
  input.addEventListener("input", update);
  return () => input.removeEventListener("input", update);
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = compose;
  module.exports.compose = compose;
  module.exports.bindPreview = bindPreview;
} else {
  globalThis.NhipKey = Object.assign(compose, {compose, bindPreview});
}
})();
