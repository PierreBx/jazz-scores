/* Checks the bass lines and drum parts of every grid in C, F and G.
   Run: node app/test_band.js (after app/build.py) */
const assert = require("node:assert");
const Band = require("./site/band.js");
const { grids } = require("./site/data.json");

const mod = (n) => ((n % 12) + 12) % 12;
let notes = 0, repeats = 0, leaps = 0, steps = 0, roots = 0, starts = 0;
for (const grid of grids) {
  assert.equal(grid.chords.reduce((n, c) => n + c[2], 0), 48, `${grid.id}: twelve bars`);
  for (const key of [0, 5, 7]) for (const feel of ["swing", "slow", "shuffle"]) {
    const state = {};
    let previous = null;
    const seen = new Set();
    for (let number = 0; number < 20; number++) {
      const where = `${grid.id} key ${key} ${feel} chorus ${number}`;
      const { events, chords } = Band.chorus({ grid, key, tempo: 120, feel, number, seed: 3, state });
      const bass = events.filter((e) => e.part === "bass" && Number.isInteger(e.beat));
      assert.equal(bass.length, 48, `${where}: one note per beat`);
      seen.add(bass.map((e) => e.midi).join());
      bass.forEach((e, beat) => {
        assert.equal(e.beat, beat);
        assert(e.midi >= Band.LOW && e.midi <= Band.HIGH, `${where}: range ${e.midi}`);
        const chord = chords.findLast((c) => c.beat <= beat);
        const up = mod(e.midi - chord.root);
        const next = chords[chords.indexOf(chord) + 1] || chords[0];
        const lastBeat = beat === chord.beat + chord.beats - 1;
        const half = [1, 11].includes(mod(e.midi - next.root));
        if (beat === chord.beat) {
          starts++;
          if (up === 0) roots++;
          assert(chord.tones.includes(up), `${where}: beat ${beat} starts on ${up}`);
        } else if (feel !== "shuffle") {
          assert(chord.tones.includes(up) || chord.scale.includes(up) || (lastBeat && half),
            `${where}: beat ${beat} is outside (${up})`);
        }
        if (previous !== null && feel !== "shuffle") {
          const leap = Math.abs(e.midi - previous);
          notes++; if (leap === 0) repeats++; if (leap > 7) leaps++; if (leap <= 2) steps++;
          assert(leap <= 12, `${where}: leap of ${leap}`);
        }
        previous = e.midi;
      });
      for (const e of events) assert(e.beat >= 0 && e.beat < 48 && e.gain > 0 && e.gain < 1.5);
      const pedal = events.filter((e) => e.hit === "pedal").map((e) => e.beat % 4);
      assert(pedal.every((b) => b === 1 || b === 3), `${where}: hi-hat on 2 and 4`);
    }
    if (feel !== "shuffle") assert(seen.size > 15, `${grid.id} ${feel}: choruses differ`);
  }
}
const pc = (n, d = notes) => `${((100 * n) / d).toFixed(1)}%`;
console.log(`ok: ${notes} walking notes; repeated ${pc(repeats)}, leaps over a 5th ${pc(leaps)}, ` +
  `steps ${pc(steps)}; chords starting on the root ${pc(roots, starts)}`);
