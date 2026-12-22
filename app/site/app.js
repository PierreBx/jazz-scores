/* The pages: grid, scales, voicings and advice for each blues, all read from
   data.json and music/, which app/build.py makes from the sheets. */
{
const $ = (id) => document.getElementById(id);
const KEYS = ["C", "F", "G"], HALF_STEPS = [0, 5, 7];
const SUFFIX = { "": "", "7": "7", maj7: "Maj7", m7: "–7", m6: "–6", dim7: "°7",
  m7b5: "–7<small>(♭5)</small>", "7b9": "7<small>(♭9)</small>" };
// Starting feel and tempo of each grid.
const START = {
  "major-1": ["slow", 72], "major-2": ["shuffle", 108], "major-3": ["swing", 120],
  "major-4": ["swing", 140], "major-5": ["swing", 132], "minor-1": ["slow", 66],
  "minor-2": ["swing", 126], "minor-3": ["swing", 132], "minor-4": ["swing", 132],
  "minor-5": ["swing", 112],
};
const BLUES_KEYS = ["C", "F", "B♭", "E♭", "A♭", "C♯", "F♯", "B", "E", "A", "D", "G"];

let data, page, grid, turn = 0;
let saved = {};
try { saved = JSON.parse(localStorage.getItem("blues-book") || "{}"); } catch { /* private mode */ }
saved = { key: 0, bluesKey: 0, tempo: {}, feel: {}, bass: 75, drums: 75, ...saved };
const save = () => { try { localStorage.setItem("blues-book", JSON.stringify(saved)); } catch { /* private mode */ } };

const escape = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const capital = (s) => s[0].toUpperCase() + s.slice(1).toLowerCase();
const title = (s) => s.split(" ").map((w) => (/^[IVX–]+$/.test(w) ? w
  : w.split("-").map((x, i) => (i ? x.toLowerCase() : capital(x))).join("-"))).join(" ");
const chordName = (c) => escape(c[3][saved.key]) + SUFFIX[c[1]];
const chordText = (c) => chordName(c).replace(/<[^>]+>/g, "");

/* The grid as twelve bars of one or two chords. */
const bars = () => {
  const list = [];
  let beat = 0;
  for (const c of grid.chords) {
    (list[beat >> 2] ??= []).push(c);
    beat += c[2];
  }
  return list;
};

/* Engraved music, one image per piece. */
const cache = {};
const pieces = (name) => (cache[name] ??= fetch(`music/${name}.json`).then((r) => {
  if (!r.ok) throw new Error(`${name}: ${r.status}`);
  return r.json();
}).then((list) => list.map((svg) => URL.createObjectURL(new Blob([svg], { type: "image/svg+xml" }))))
  .catch((error) => { delete cache[name]; throw error; }));

async function show(id, name, alt, pick = (list) => list) {
  const mine = turn, box = $(id);
  try {
    const list = pick(await pieces(name));
    if (mine !== turn) return;
    box.innerHTML = list.map((url, i) => `<img src="${url}" alt="${escape(alt(i))}">`).join("");
    mark(null);
  } catch {
    if (mine === turn) box.textContent = "This music did not load. Reload the page to try again.";
  }
}

const advice = (notes) => `<div class="advice">${notes.map(([label, ...texts]) =>
  `<div><h3>${escape(capital(label))}</h3>${texts.map((t) => `<p>${escape(t)}</p>`).join("")}</div>`).join("")}</div>`;
const BLUE = '<i style="color:light-dark(#1a49c8,#8fb0ff)">Blue</i>', RED = '<i style="color:light-dark(#c4161b,#ff8a8a)">Red</i>',
  PURPLE = '<i style="color:light-dark(#8c1aa6,#dd9bf0)">Purple</i>';

function drawGrid() {
  $("grid").innerHTML = bars().map((bar, i) =>
    `<button type="button" data-bar="${i}" class="${bar.length > 1 ? "two" : ""}" aria-label="Bar ${i + 1}: ${bar.map(chordText).join(", ")}">${
      bar.map((c) => `<b>${chordName(c)}</b>`).join("")}</button>`).join("");
  $("keys").innerHTML = KEYS.map((k, i) =>
    `<button type="button" data-key="${i}" aria-pressed="${i === saved.key}">${k}</button>`).join("");
  shade();
}

function gridPage() {
  const key = KEYS[saved.key].toLowerCase();
  $("body").innerHTML = `
    <h2>Scales</h2>
    <p class="legend">Solid: chord tones. Hollow: other scale notes. Boxed: 3rd and 7th, the notes to aim for. ${BLUE}: blue notes of the key, small when added. ${RED}: avoid notes, do not hold them.</p>
    <div id="scales" class="sheet paper scales"></div>
    <h2>Left hand</h2>
    <p class="legend">Top staff: four-note voicings, for playing with the bass. Bottom staff: two-note shells, for playing alone.</p>
    <div id="voicings" class="sheet paper bars"></div>
    ${grid.id === "major-3" ? '<p>Ready to surprise? See <a href="#outside">Playing outside</a>, on this same grid.</p>' : ""}
    <h2>Advice</h2>${advice(grid.notes)}`;
  const twelve = bars();
  show("scales", `${grid.id}-${key}`, (i) =>
    `${chordText(grid.scaleChords[i])}: ${grid.scales[i].replace(/-/g, " ")} scale`, (l) => l.slice(0, -12));
  show("voicings", `${grid.id}-${key}`, (i) =>
    `Left hand, bar ${i + 1}: ${twelve[i].map(chordText).join(", ")}`, (l) => l.slice(-12));
}

function outsidePage() {
  const key = KEYS[saved.key].toLowerCase();
  $("body").innerHTML = `
    <h2>Four ways out of ${KEYS[saved.key]}7</h2>
    <p class="legend">${PURPLE}: outside the plain scale of the chord.</p>
    <div id="ways" class="sheet paper scales"></div>
    <h2>Six licks, out and back</h2>
    <p class="legend">Boxed: the landing note. Swing the eighth notes. Each lick has its bar in the grid above.</p>
    <div id="licks" class="sheet paper wide"></div>
    <h2>Advice</h2>${advice(data.outside)}`;
  const names = ["half-whole diminished", "whole tone", "altered", "minor pentatonic a half step up"];
  show("ways", `outside-${key}`, (i) => `${KEYS[saved.key]}7: ${names[i]}`, (l) => l.slice(0, 4));
  show("licks", `outside-${key}`, (i) => `Lick ${i + 1}`, (l) => l.slice(4));
}

function bluesPage() {
  const tips = Object.fromEntries(data.blues.map(([h, ...t]) => [h, t]));
  const text = (h) => `<h3>${escape(capital(h))}</h3>${tips[h].map((t) => `<p>${escape(t)}</p>`).join("")}`;
  $("body").innerHTML = `
    <h2>The scale and a lick</h2>
    <div class="keys" id="blueskeys" role="group" aria-label="Key">${BLUES_KEYS.map((k, i) =>
      `<button type="button" data-blues="${i}" aria-pressed="${i === saved.bluesKey}">${k}</button>`).join("")}</div>
    <div id="scale" class="sheet paper one"></div>
    <div class="advice"><div>${text("SIX NOTES, ONE SOUND")}</div>
    <div>${text("ONLY THREE FINGERINGS TO LEARN")}
      <table><tr><th>Keys</th><th>Right hand, up</th><th>Left hand, up</th></tr>
      <tr><td>C F G D A E</td><td>1234–123</td><td>54321–21</td></tr>
      <tr><td>B♭ E♭ A♭ C♯ F♯</td><td>234–1234</td><td>4321–432</td></tr>
      <tr><td>B</td><td>123–1234</td><td>4321–432</td></tr></table></div>
    <div>${text("HOW TO PRACTISE")}</div></div>
    <h2>Six-note blues, a study in F</h2>
    <p>Play it with the band: open <a href="#major-2">Quick-change blues</a> in F. Only bar 12 differs: the study plays F7 before the C7.</p>
    <div id="study" class="sheet paper one"></div>
    <div class="advice"><div>${text("WHAT TO NOTICE")}</div><div>${text("NEXT STEPS")}</div></div>`;
  show("scale", "blues-keys", () => `Blues scale and lick in ${BLUES_KEYS[saved.bluesKey]}`, (l) => [l[saved.bluesKey]]);
  show("study", "blues-study", () => "Six-note blues, twelve bars in F");
}

/* The page named in the address, Swing blues if none. */
function route() {
  const wanted = location.hash.slice(1);
  const next = wanted === "blues-scale" || wanted === "outside" || data.grids.some((g) => g.id === wanted)
    ? wanted : "major-3";
  const before = grid;
  page = next;
  grid = data.grids.find((g) => g.id === page) || (page === "outside" ? data.grids.find((g) => g.id === "major-3") : grid || data.grids[2]);
  if (Player.playing && before !== grid) halt();
  draw();
  scrollTo(0, 0);
}

function draw() {
  turn++;
  const blues = page === "blues-scale";
  $("title").textContent = blues ? "The Blues Scale" : page === "outside" ? "Playing Outside" : title(grid.title);
  $("level").textContent = blues ? "Six notes, in all twelve keys" : page === "outside" ? "On Swing Blues, advanced"
    : `${capital(grid.mode)} blues, ${grid.level.toLowerCase()}`;
  for (const id of ["grid", "keys", "hint"]) $(id).hidden = blues;
  $("grid").style.display = $("keys").style.display = blues ? "none" : "";
  $("player").hidden = blues;
  for (const a of $("nav").querySelectorAll("a")) {
    if (a.hash === `#${page}`) { a.setAttribute("aria-current", "page"); a.scrollIntoView({ block: "nearest", inline: "center" }); }
    else a.removeAttribute("aria-current");
  }
  const [feel, tempo] = START[grid.id];
  $("feel").value = saved.feel[grid.id] || feel;
  setTempo(saved.tempo[grid.id] || tempo, false);
  if (blues) return bluesPage();
  drawGrid();
  if (page === "outside") outsidePage(); else gridPage();
}

/* ---- Player ---- */
const range = () => $("loop").value.split("-").map(Number);
const shade = () => {
  const [from, to] = range();
  for (const b of $("grid").children) b.classList.toggle("off", b.dataset.bar < from || b.dataset.bar >= to);
};
function setTempo(value, keep = true) {
  value = Math.min(260, Math.max(40, value));
  $("speed").value = $("bpm").value = value;
  Player.tempo(value);
  if (keep) { saved.tempo[grid.id] = value; save(); }
}

let frame, shown;
function mark(at) {
  if (at) shown = at;
  const now = Player.playing ? shown : null;
  const twelve = bars();
  const chord = now && (twelve[now.bar][now.beat >= 2 ? 1 : 0] || twelve[now.bar][0]);
  [...$("grid").children].forEach((b, i) => {
    b.classList.toggle("on", !!now && now.bar === i);
    [...b.children].forEach((c, j) => c.classList.toggle("quiet", twelve[i][j] !== chord));
  });
  [...($("voicings")?.children || [])].forEach((img, i) => img.classList.toggle("on", !!now && now.bar === i));
  [...($("scales")?.children || [])].forEach((img, i) => img.classList.toggle("on",
    !!chord && grid.scaleChords[i]?.[0] === chord[0] && grid.scaleChords[i]?.[1] === chord[1]));
  if (now) {
    const all = grid.chords, [from, to] = range();
    const last = now.bar === to - 1 && chord === twelve[now.bar].at(-1);
    const next = last ? twelve[from][0] : all[(all.indexOf(chord) + 1) % all.length];
    $("chord").innerHTML = chordName(chord);
    $("next").innerHTML = `Bar ${now.bar + 1}, then ${chordName(next)}`;
  }
}
function follow() {
  if (!Player.playing) return;
  const at = Player.position();
  if (at && (!shown || at.bar !== shown.bar || at.beat !== shown.beat)) mark(at);
  frame = requestAnimationFrame(follow);
}

function idle(text = "Ready") {
  $("chord").textContent = "Bass and drums";
  $("next").textContent = text;
  $("icon").setAttribute("d", "M7 4l13 8-13 8z");
  $("play").setAttribute("aria-label", "Play");
}
function halt() {
  Player.stop();
  cancelAnimationFrame(frame);
  shown = null;
  idle();
  mark(null);
}
let starting = false;
async function begin(start = 0) {
  if (starting) return;
  starting = true;
  if (Player.playing) halt();
  let [from, to] = range();
  if (start && (start < from || start >= to)) { $("loop").value = "0-12"; [from, to] = [0, 12]; shade(); }
  $("next").textContent = "Loading the instruments";
  try {
    await Player.start({ grid, key: HALF_STEPS[saved.key], tempo: +$("speed").value, feel: $("feel").value, from, to,
      start: start > from ? start : 0 },
      (part) => { $("next").textContent = `Loading the instruments, ${Math.round(part * 100)}%`; });
    $("icon").setAttribute("d", "M5 5h14v14H5z");
    $("play").setAttribute("aria-label", "Stop");
    $("next").textContent = "Count in";
    follow();
  } catch (error) {
    console.error(error);
    idle("The sound did not load. Tap play to try again.");
  }
  starting = false;
}
// A change of key, feel or bars restarts the band.
const again = () => { if (Player.playing) begin(); };

$("play").onclick = () => (Player.playing ? halt() : begin());
$("grid").onclick = (e) => { const b = e.target.closest("button"); if (b) begin(+b.dataset.bar); };
$("keys").onclick = (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  saved.key = +b.dataset.key; save();
  const was = Player.playing;
  if (was) halt();
  draw();
  if (was) begin();
};
$("body").onclick = (e) => {
  const b = e.target.closest("[data-blues]");
  if (!b) return;
  saved.bluesKey = +b.dataset.blues; save(); draw();
};
$("speed").oninput = () => setTempo(+$("speed").value);
$("slower").onclick = () => setTempo(+$("speed").value - 5);
$("faster").onclick = () => setTempo(+$("speed").value + 5);
$("feel").onchange = () => { saved.feel[grid.id] = $("feel").value; save(); again(); };
$("loop").onchange = () => { shade(); again(); };
for (const part of ["bass", "drums"]) {
  $(part).value = saved[part];
  Player.volume(part, saved[part] / 100);
  $(part).oninput = () => { saved[part] = +$(part).value; Player.volume(part, saved[part] / 100); save(); };
}
$("more").onclick = () => {
  const open = $("mixer").hidden;
  $("mixer").hidden = !open;
  $("more").setAttribute("aria-expanded", open);
};
addEventListener("keydown", (e) => {
  if (e.code === "Space" && !$("player").hidden && !e.target.closest("button, select, input, a")) { e.preventDefault(); $("play").click(); }
});

fetch("data.json").then((r) => r.json()).then((d) => {
  data = d;
  const link = (id, text) => `<a href="#${id}">${escape(text)}</a>`;
  const group = (mode) => data.grids.filter((g) => g.mode === mode)
    .map((g) => link(g.id, title(g.title).replace(/ (Minor )?Blues$/, ""))).join("");
  $("nav").innerHTML = link("blues-scale", "Blues scale") + "<span>Major</span>" + group("major")
    + link("outside", "Playing outside") + "<span>Minor</span>" + group("minor");
  addEventListener("hashchange", route);
  route();
}).catch((error) => { console.error(error); $("title").textContent = "The book did not load. Reload the page."; });
}
