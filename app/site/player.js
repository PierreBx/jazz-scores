/* Plays what band.js writes, with the recordings in sounds/. Notes are handed to
   the audio clock a little ahead of time, so the beat does not depend on how
   busy the page is. */

const Player = (() => {
  const HIDDEN_AHEAD = 2.5, AHEAD = 0.25;    // seconds
  // Balance between the two instruments at equal slider positions.
  const LEVEL = { bass: 0.55, drums: 1.5 };

  let ctx, sounds, loading, gains, timer;
  let playing = false;
  let settings = {};                         // grid, key, tempo, feel, from, to
  let queue = [], anchor, frontier, number, state, seed, marks = [];
  const volume = { bass: 0.75, drums: 0.75 };

  /* Where the attack begins: MP3 adds a little silence before it. */
  function onset(buffer) {
    const data = buffer.getChannelData(0);
    let peak = 0;
    for (const x of data) peak = Math.max(peak, Math.abs(x));
    const first = data.findIndex((x) => Math.abs(x) > peak * 0.06);
    return Math.max(0, first / buffer.sampleRate - 0.003);
  }

  async function load(context, progress = () => {}) {
    const index = await (await fetch("sounds/index.json")).json();
    const files = [...index.bass.flatMap((b) => b.files), ...Object.values(index.drums).flat(2)];
    let done = 0;
    const entries = await Promise.all(files.map(async (file) => {
      const answer = await fetch(`sounds/${file}`);
      if (!answer.ok) throw new Error(`${file}: ${answer.status}`);
      const buffer = await context.decodeAudioData(await answer.arrayBuffer());
      progress(++done / files.length);
      return [file, { buffer, start: onset(buffer) }];
    }));
    return { index, files: Object.fromEntries(entries), turn: {} };
  }

  function mixer(context) {
    const out = context.createDynamicsCompressor();
    out.threshold.value = -8; out.ratio.value = 6; out.attack.value = 0.004; out.release.value = 0.15;
    const master = context.createGain();
    master.gain.value = 0.85;
    out.connect(master).connect(context.destination);
    const bass = context.createGain(), drums = context.createGain();
    // Stick attacks are much louder than the ring that follows: round them off.
    const soft = context.createWaveShaper();
    soft.curve = Float32Array.from({ length: 1025 }, (_, i) => Math.tanh((i / 512 - 1) * 1.8) / 1.8);
    bass.connect(out); drums.connect(soft).connect(out);
    return { bass, drums };
  }

  const setVolume = (g, part) => { g[part].gain.value = LEVEL[part] * (volume[part] / 0.75) ** 2; };

  /* Takes alternate, so that the same recording is not heard twice in a row. */
  function take(bank, name, files) {
    bank.turn[name] = ((bank.turn[name] ?? -1) + 1) % files.length;
    return bank.files[files[bank.turn[name]]];
  }

  function sound(context, bank, out, event, time, beat) {
    const source = context.createBufferSource(), gain = context.createGain();
    let clip, end;
    if (event.part === "bass") {
      const near = bank.index.bass.reduce((a, b) =>
        (Math.abs(b.midi - event.midi) < Math.abs(a.midi - event.midi) ? b : a));
      clip = take(bank, near.midi, near.files);
      source.playbackRate.value = 2 ** ((event.midi - near.midi) / 12);
      end = time + event.length * beat;
      gain.gain.setValueAtTime(event.gain, time);
      gain.gain.setValueAtTime(event.gain, end - 0.02);
      gain.gain.linearRampToValueAtTime(0, end + 0.05);
    } else {
      const layers = bank.index.drums[event.hit];
      const layer = Math.min(event.layer, layers.length - 1);
      clip = take(bank, event.hit + layer, layers[layer]);
      gain.gain.value = event.gain;
    }
    source.buffer = clip.buffer;
    source.connect(gain).connect(out[event.part]);
    source.start(time, clip.start);
    if (end) source.stop(end + 0.06);
    return source;
  }

  const beatLength = () => 60 / settings.tempo;
  const timeOf = (beat) => anchor.time + (beat - anchor.beat) * beatLength();

  /* Adds the next pass over the chosen bars to the queue. */
  function compose() {
    const { events } = Band.chorus({ ...settings, number, seed, state });
    const from = settings.from * 4, to = settings.to * 4;
    const base = queue.end;
    for (const e of events)
      if (e.beat >= from && e.beat < to) queue.push({ ...e, at: base + e.beat - from });
    for (let b = from; b < to; b++) queue.push({ part: "mark", bar: b >> 2, beat: b % 4, at: base + b - from });
    queue.sort((a, b) => a.at - b.at);
    queue.end = base + to - from;
    number++;
  }

  const live = new Set();
  function tick() {
    if (!playing) return;
    const limit = ctx.currentTime + (document.hidden ? HIDDEN_AHEAD : AHEAD);
    for (;;) {
      if (!queue.length) compose();
      const event = queue[0], time = timeOf(event.at);
      if (time > limit) break;
      queue.shift();
      frontier = event.at;
      if (event.part === "mark") marks.push({ ...event, time });
      else {
        const source = sound(ctx, sounds, gains, event, Math.max(time, ctx.currentTime), beatLength());
        live.add(source);
        source.onended = () => live.delete(source);
      }
    }
  }

  async function start(options, progress) {
    settings = { ...options };
    // Lets the sound through when an iPhone is on silent, where supported.
    try { navigator.audioSession.type = "playback"; } catch { /* not supported */ }
    ctx ??= new (window.AudioContext || window.webkitAudioContext)();
    ctx.resume();                             // must happen inside the tap
    gains ??= mixer(ctx);
    setVolume(gains, "bass"); setVolume(gains, "drums");
    loading ??= load(ctx, progress).catch((error) => { loading = null; throw error; });
    sounds = await loading;
    playing = true;
    number = 0; state = {}; seed = Math.floor(Math.random() * 1e6); marks = [];
    // Two bars of count, or one when it is slow.
    const count = settings.tempo < 90 ? Band.countIn().filter((e) => e.beat >= 4) : Band.countIn();
    const skip = settings.tempo < 90 ? 4 : 0;
    queue = count.map((e) => ({ ...e, at: e.beat - skip }));
    queue.end = 8 - skip;
    if (settings.start) {                     // begin inside the grid, then go round
      const keep = settings.from;
      settings.from = settings.start;
      compose();
      settings.from = keep;
    }
    anchor = { beat: 0, time: ctx.currentTime + 0.12 };
    frontier = 0;
    clearInterval(timer);
    timer = setInterval(tick, 60);
    tick();
  }

  function stop() {
    playing = false;
    clearInterval(timer);
    for (const source of live) { try { source.stop(); } catch { /* already over */ } }
    live.clear();
    queue = []; marks = [];
  }

  /* A new tempo applies from the last note already handed over. */
  function tempo(value) {
    if (playing) anchor = { beat: frontier, time: timeOf(frontier) };
    settings.tempo = value;
  }

  /* The bar and beat being heard now, or null during the count. */
  function position() {
    if (!playing) return null;
    const now = ctx.currentTime - (ctx.outputLatency || 0);
    while (marks.length > 1 && marks[1].time <= now) marks.shift();
    return marks.length && marks[0].time <= now ? marks[0] : null;
  }

  /* A few choruses rendered without playing, to check levels and timing. */
  async function render(options, choruses = 1) {
    const beat = 60 / options.tempo, seconds = choruses * 48 * beat + 2;
    const off = new OfflineAudioContext(2, Math.ceil(seconds * 44100), 44100);
    const bank = await load(off), out = mixer(off), carry = {};
    for (const part of ["bass", "drums"]) {
      setVolume(out, part);
      if (options.only && options.only !== part) out[part].gain.value = 0;
    }
    for (let n = 0; n < choruses; n++)
      for (const e of Band.chorus({ ...options, number: n, seed: 5, state: carry }).events)
        sound(off, bank, out, e, 0.05 + (n * 48 + e.beat) * beat, beat);
    return off.startRendering();
  }

  document.addEventListener("visibilitychange", tick);

  return {
    start, stop, tempo, position, render,
    volume(part, value) { volume[part] = value; if (gains) setVolume(gains, part); },
    get playing() { return playing; },
  };
})();
