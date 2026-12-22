/* The rhythm section: writes a walking bass and a drum part for a chord grid.
   No sound here, only events, so that it can be tested on its own.

   An event is {beat, part, ...}: beat counts from the start of the chorus, on a
   straight grid of quarter notes with the swing already applied.
     bass:  {part: "bass", midi, length, gain}
     drums: {part: "drums", hit, layer, gain} */

const Band = (() => {
  const TONES = {
    "": [0, 4, 7], "7": [0, 4, 7, 10], "maj7": [0, 4, 7, 11], "m7": [0, 3, 7, 10],
    "m6": [0, 3, 7, 9], "dim7": [0, 3, 6, 9], "m7b5": [0, 3, 6, 10], "7b9": [0, 4, 7, 10],
  };
  const SCALES = {
    pentatonic: [0, 2, 4, 7, 9], ionian: [0, 2, 4, 5, 7, 9, 11], lydian: [0, 2, 4, 6, 7, 9, 11],
    mixolydian: [0, 2, 4, 5, 7, 9, 10], "lydian-dominant": [0, 2, 4, 6, 7, 9, 10],
    "phrygian-dominant": [0, 1, 4, 5, 7, 8, 10], altered: [0, 1, 3, 4, 6, 8, 10],
    dorian: [0, 2, 3, 5, 7, 9, 10], aeolian: [0, 2, 3, 5, 7, 8, 10],
    "melodic-minor": [0, 2, 3, 5, 7, 9, 11], phrygian: [0, 1, 3, 5, 7, 8, 10],
    locrian: [0, 1, 3, 5, 6, 8, 10], "locrian-nat2": [0, 2, 3, 5, 6, 8, 10],
    diminished: [0, 2, 3, 5, 6, 8, 9, 11],
  };
  // The double bass, from its low E to the E flat two octaves higher.
  const LOW = 28, HIGH = 51;
  const mod = (n) => ((n % 12) + 12) % 12;

  /* Small seeded generator, so that a chorus can be reproduced. */
  function random(seed) {
    let s = seed >>> 0;
    return () => {
      s = (s + 0x6d2b79f5) >>> 0;
      let t = Math.imul(s ^ (s >>> 15), 1 | s);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }

  /* Where the off-beat eighth falls: a full triplet when slow, straighter when fast. */
  const swingPoint = (tempo) => Math.min(0.667, Math.max(0.55, 0.667 - (tempo - 130) * 0.0009));

  /* The chords in a key, each with its start, tones and scale. */
  function chart(grid, key) {
    let beat = 0;
    return grid.chords.map(([root, quality, beats]) => {
      const i = grid.scaleChords.findIndex(([r, q]) => r === root && q === quality);
      const chord = {
        root: mod(root + key), quality, beats, beat,
        tones: TONES[quality], scale: SCALES[grid.scales[i]],
      };
      beat += beats;
      return chord;
    });
  }

  const pitches = (root, steps) => {
    const list = [];
    for (let p = LOW; p <= HIGH; p++) if (steps.includes(mod(p - root))) list.push(p);
    return list;
  };
  const nearest = (root, from) =>
    pitches(root, [0]).reduce((a, b) => (Math.abs(b - from) < Math.abs(a - from) ? b : a));

  /* Quarter notes: the root on the first beat of each chord, chord and scale
     notes between, and a step into the next root. The best of many short paths
     is kept, with a little chance. `last` is the previous note, `next` the first
     chord of what follows. */
  function walk(chords, last, next, rnd) {
    const line = [];
    let from = last ?? 38;
    let held = null;       // the root chosen while preparing it
    chords.forEach((chord, i) => {
      const following = chords[i + 1] || next;
      const same = i > 0 && chords[i - 1].root === chord.root && chords[i - 1].quality === chord.quality;
      let first = held ?? nearest(chord.root, from);
      // Second bar on the same chord: sometimes start on the 3rd or the 5th.
      if (same && chord.beats === 4 && rnd() < 0.35) {
        const other = pitches(chord.root, chord.tones.slice(1, 3))
          .filter((p) => Math.abs(p - from) <= 4 && p !== from);
        if (other.length) first = other[Math.floor(rnd() * other.length)];
      }
      const targets = pitches(following.root, [0]).filter((p) => Math.abs(p - first) <= 12);
      const tones = pitches(chord.root, chord.tones);
      const scale = pitches(chord.root, [...new Set([...chord.tones, ...chord.scale])]);
      let best = null;
      for (const target of targets) {
        const before = [target - 1, target + 1, target + 7, target - 5, target + 2, target - 2]
          .filter((p) => p >= LOW && p <= HIGH && p !== first);
        for (const approach of before) {
          const half = Math.abs(approach - target) === 1;
          if (!half && !scale.includes(approach)) continue;
          const paths = chord.beats === 2 ? [[first, approach]]
            : scale.flatMap((a) => tones.map((b) => [first, a, b, approach]));
          for (const path of paths) {
            let cost = half ? 0 : 1.2;
            const whole = [from, ...path, target];
            for (let k = 1; k < whole.length; k++) {
              const leap = Math.abs(whole[k] - whole[k - 1]);
              if (leap === 0) cost += 7;
              else if (leap > 7) cost += 5;
              else if (leap > 4) cost += 1.4;
              // Going back and forth between two notes is not walking.
              if (k > 1 && whole[k] === whole[k - 2]) cost += 2.5;
            }
            if (path.length === 4 && !tones.includes(path[1])) cost += 0.5;
            cost += Math.abs(target - 38) * 0.09 + rnd() * 2.6;
            if (!best || cost < best.cost) best = { cost, path, target };
          }
        }
      }
      line.push(...best.path);
      from = best.path[best.path.length - 1];
      held = best.target;
    });
    return line;
  }

  /* Root, 3rd, 5th, 6th: the shuffle pattern, up one bar and down the next. */
  function boogie(chords) {
    const line = [];
    let down = false;
    chords.forEach((chord) => {
      const root = nearest(chord.root, 34);
      const third = chord.tones[1];
      const up = [0, third, 7, 9].map((s) => root + s);
      const fall = [12, 9, 7, third].map((s) => root + s);
      const again = line.length && mod(line[line.length - 4] - chord.root) === 0;
      down = again ? !down : false;
      const bar = down ? fall : up;
      line.push(...(chord.beats === 4 ? bar : [root, root + third]));
    });
    return line;
  }

  /* One chorus. `state` carries the last bass note from chorus to chorus. */
  function chorus({ grid, key, tempo, feel, number = 0, seed = 1, state = {} }) {
    const rnd = random(seed * 7919 + number * 104729);
    const chords = chart(grid, key);
    const total = chords.reduce((n, c) => n + c.beats, 0);
    const off = feel === "swing" ? swingPoint(tempo) : 0.667;
    const events = [];

    const line = feel === "shuffle" ? boogie(chords)
      : walk(chords, state.last, chords[0], rnd);
    line.forEach((midi, beat) => {
      events.push({ beat, part: "bass", midi, length: 0.94, gain: 0.9 + rnd() * 0.12 + (beat % 2) * 0.05 });
      // A short pick-up note now and then.
      if (feel !== "shuffle" && beat % 4 === 3 && rnd() < 0.14)
        events.push({ beat: beat + off, part: "bass", midi, length: 0.25, gain: 0.55 });
    });
    state.last = line[line.length - 1];

    const hit = (beat, name, layer, gain = 1) =>
      events.push({ beat, part: "drums", hit: name, layer, gain: gain * (0.92 + rnd() * 0.16) });
    const bars = total / 4;
    for (let bar = 0; bar < bars; bar++) {
      const b = bar * 4;
      const fill = bar === bars - 1;
      if (feel === "shuffle") {
        for (let q = 0; q < 4; q++) {
          hit(b + q, "ride", q % 2 ? 2 : 1, q % 2 ? 0.8 : 1);
          hit(b + q + off, "ride", 1, 0.8);
          if (q % 2) hit(b + q, "snare", 2, 0.9);
          hit(b + q, "kick", q % 2 ? 0 : 1, 0.8);
        }
      } else if (feel === "slow") {
        for (let q = 0; q < 4; q++) {
          hit(b + q, "ride", 1, q % 2 ? 1.1 : 0.95);
          if (q % 2 || rnd() < 0.5) hit(b + q + 0.667, "ride", 1, 0.7);
          if (rnd() < 0.18) hit(b + q + 0.333, "ride", 0, 1);
          hit(b + q, "kick", 0, 0.8);
        }
        hit(b + 1, "stick", 0, 0.9);
        hit(b + 3, "stick", 0, 1);
      } else {
        // "Ding, ding-a, ding, ding-a", with small changes.
        for (let q = 0; q < 4; q++) {
          hit(b + q, "ride", q % 2 ? 2 : 1, q % 2 ? 0.75 : 1);
          const skip = q % 2 ? rnd() < 0.9 : rnd() < 0.08;
          if (skip) hit(b + q + off, "ride", 1, 0.75);
          hit(b + q, "kick", 0, 0.7);      // felt more than heard
        }
        // The left hand answers on the off-beats.
        if (!fill && rnd() < 0.55) {
          const q = [0, 1, 2, 3][Math.floor(rnd() * 4)];
          hit(b + q + off, "snare", rnd() < 0.7 ? 0 : 1, 0.9);
          if (rnd() < 0.2) hit(b + ((q + 2) % 4) + off, "kick", 1, 0.8);
        }
      }
      if (feel !== "shuffle" || bar % 2 === 0) hit(b + 1, "pedal", 1, 1);
      if (feel !== "shuffle" || bar % 2 === 0) hit(b + 3, "pedal", 1, 1);
      if (fill) {
        // Two beats of fill at the end of the form.
        const third = 1 / 3;
        const shapes = [
          [[2, "snare", 1], [2 + 2 * third, "snare", 1], [3, "hightom", 0], [3 + 2 * third, "lowtom", 0]],
          [[2 + 2 * third, "snare", 1], [3, "snare", 1], [3 + third, "snare", 0], [3 + 2 * third, "snare", 2]],
          [[3, "snare", 1], [3 + third, "hightom", 0], [3 + 2 * third, "lowtom", 0]],
        ];
        for (const [at, name, layer] of shapes[Math.floor(rnd() * shapes.length)])
          hit(b + at, name, layer, 0.9);
      }
    }
    if (number > 0 && number % 2 === 0) hit(0, "crash", 0, 0.9);
    events.sort((a, b) => a.beat - b.beat);
    return { events, beats: total, chords };
  }

  /* Two bars of count: 1 . 2 . | 1 2 3 4 */
  const countIn = () => [0, 2, 4, 5, 6, 7].map((beat) =>
    ({ beat, part: "drums", hit: "stick", layer: 1, gain: 0.9 }));

  return { chorus, chart, countIn, swingPoint, TONES, SCALES, LOW, HIGH };
})();
if (typeof module !== "undefined") module.exports = Band;
