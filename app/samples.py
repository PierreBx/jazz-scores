#!/usr/bin/env python3
"""Fetch the double bass and drum recordings (both CC0) and trim them to the
short MP3 files that the player uses. Needs git and ffmpeg.

  python3 app/samples.py

Bass:  https://github.com/sfzinstruments/karoryfer.meatbass
Drums: https://github.com/sfzinstruments/virtuosity_drums
"""
import json
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

OUT = Path(__file__).parent / "site" / "sounds"
BASS = "https://github.com/sfzinstruments/karoryfer.meatbass"
DRUMS = "https://github.com/sfzinstruments/virtuosity_drums"

# Sample name -> MIDI note; the low E flat was played a little flat.
BASS_NOTES = {"eb1": 26.8, "gb1": 30, "a1": 33, "c2": 36, "eb2": 39, "gb2": 42,
              "a2": 45, "c3": 48, "eb3": 51}

# The drums are recorded quietly, so they are all raised by the same amount.
DRUM_GAIN = 2.8

# Name -> (length in seconds, [(microphone, gain)], [one path per take]).
# Takes run from soft to loud; "/" separates takes of the same loudness.
OH = [("oh", 1)]
KIT = {
    "ride": (2.6, OH, "ride/{m}_ride_ride_vl1_rr1/ride/{m}_ride_ride_vl1_rr2"
             " ride/{m}_ride_ride_vl2_rr1/ride/{m}_ride_ride_vl2_rr2"
             " ride/{m}_ride_ride_vl3_rr1/ride/{m}_ride_ride_vl3_rr2"),
    "crash": (3.0, OH, "crash/{m}_crash_crash_vl1_rr1 crash/{m}_crash_crash_vl2_rr1"),
    "pedal": (0.5, OH, "hh/{m}_hh_pedal_vl1_rr1/hh/{m}_hh_pedal_vl1_rr2"
              " hh/{m}_hh_pedal_vl2_rr1/hh/{m}_hh_pedal_vl2_rr2"),
    "hat": (0.5, OH, "hh/{m}_hh_closed_vl2_rr1/hh/{m}_hh_closed_vl2_rr2"
            " hh/{m}_hh_closed_vl3_rr1/hh/{m}_hh_closed_vl3_rr2"),
    "kick": (0.7, [("oh", 1), ("kickmic", 1.5)],
             "kick/{m}_kick_snoff_vl1_rr1/kick/{m}_kick_snoff_vl1_rr2"
             " kick/{m}_kick_snoff_vl2_rr1/kick/{m}_kick_snoff_vl2_rr2"),
    "snare": (0.7, [("oh", 1), ("snaremic", 0.35)],
              "snare/{m}_snare_center_vl4/snare/{m}_snare_center_vl5"
              " snare/{m}_snare_center_vl11/snare/{m}_snare_center_vl12"
              " snare/{m}_snare_center_vl19/snare/{m}_snare_center_vl20"
              " snare/{m}_snare_center_vl27/snare/{m}_snare_center_vl28"),
    "stick": (0.5, [("oh", 1), ("snaremic", 0.35)],
              "snare/{m}_snare_crossstick_vl6 snare/{m}_snare_crossstick_vl11"),
    "hightom": (1.0, OH, "htom/{m}_htom_center_vl6 htom/{m}_htom_center_vl10"),
    "lowtom": (1.2, OH, "ltom/{m}_ltom_center_vl6 ltom/{m}_ltom_center_vl10"),
}


def takes(spec):
    """[[path, ...] for each loudness], from the compact notation above."""
    layers = []
    for layer in spec.split():
        parts = layer.split("/")
        layers.append(["/".join(parts[i:i + 2]) for i in range(0, len(parts), 2)])
    return layers


def clone(url, where, paths):
    subprocess.run(["git", "clone", "-q", "--depth", "1", "--filter=blob:none",
                    "--no-checkout", url, where], check=True)
    subprocess.run(["git", "-C", where, "checkout", "-q", "HEAD", "--", *paths],
                   check=True)


def encode(inputs, gains, seconds, channels, bitrate, target):
    """Mix the microphones, cut the silence before the attack, fade the end."""
    chain = ";".join(f"[{i}:a]volume={g}[m{i}]" for i, g in enumerate(gains))
    chain += ";" + "".join(f"[m{i}]" for i in range(len(gains)))
    chain += (f"amix=inputs={len(gains)}:normalize=0,"
              "silenceremove=start_periods=1:start_threshold=-50dB,"
              f"atrim=0:{seconds},afade=t=out:st={seconds * 0.6}:d={seconds * 0.4}")
    command = ["ffmpeg", "-loglevel", "error", "-y"]
    for path in inputs:
        command += ["-i", str(path)]
    subprocess.run(command + ["-filter_complex", chain, "-ac", str(channels),
                              "-ar", "44100", "-b:a", bitrate, str(target)], check=True)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    index = {"bass": [], "drums": {}}
    jobs = []
    with tempfile.TemporaryDirectory() as tmp:
        bass, drums = Path(tmp) / "bass", Path(tmp) / "drums"
        bass_paths = [f"Samples/pizz/{n}_vl3_rr{r}.wav" for n in BASS_NOTES for r in (1, 2)]
        drum_paths = [f"Samples/{mic}/{p.format(m=mic)}.flac"
                      for _, mics, spec in KIT.values() for mic, _ in mics
                      for layer in takes(spec) for p in layer]
        with ThreadPoolExecutor() as pool:
            list(pool.map(lambda a: clone(*a), [(BASS, bass, bass_paths),
                                                (DRUMS, drums, drum_paths)]))
        for name, midi in BASS_NOTES.items():
            files = []
            for r in (1, 2):
                files.append(f"bass-{name}-{r}.mp3")
                jobs.append(([bass / f"Samples/pizz/{name}_vl3_rr{r}.wav"], [1], 2.4, 1,
                             "96k", OUT / files[-1]))
            index["bass"].append({"midi": midi, "files": files})
        for name, (seconds, mics, spec) in KIT.items():
            layers = []
            for v, layer in enumerate(takes(spec), 1):
                files = []
                for r, path in enumerate(layer, 1):
                    files.append(f"{name}-{v}-{r}.mp3")
                    jobs.append(([drums / f"Samples/{m}/{path.format(m=m)}.flac" for m, _ in mics],
                                 [g * DRUM_GAIN for _, g in mics], seconds, 2, "112k", OUT / files[-1]))
                layers.append(files)
            index["drums"][name] = layers
        with ThreadPoolExecutor() as pool:
            list(pool.map(lambda j: encode(*j), jobs))
    (OUT / "index.json").write_text(json.dumps(index, indent=1) + "\n")


if __name__ == "__main__":
    main()
