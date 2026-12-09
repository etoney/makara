# Makara: Drum Polish From The Deep

A Castle Danger Music Company insert effect (VST3 / AU, built with JUCE). Put it on the drum bus or on one drum track and set **Source** (Kit Bus, Kick, Snare, Toms, Overheads): it polishes the drums for the mix, and **The Oracle** tells you what to fix at the source (mics, drums, or the drum sampler).

![Makara](https://raw.githubusercontent.com/etoney/makara/screenshots/gui.png)

## The chain (in signal order)
| Stage | What it does |
|---|---|
| **Cleanup** | Low cut (24 dB/oct, 20-250 Hz) and a look-ahead **Gate** (threshold + **Range**) that turns bleed down between hits without chopping the attacks |
| **Ring** | Ring / resonance control (STFT, linked L/R). Compares a fine spectral envelope (**Focus**) with a broad one and ducks the overtones that hang on after a hit, easing off on the hit itself. **Depth** sets how hard, **Speed** how fast it lets go |
| **Transient** | **Attack** (fast vs slow attack envelopes) and **Sustain** (slow vs fast release envelopes), each +/-100% |
| **Harshness** | Dynamic bell at 3-8 kHz (**Freq**): cuts cymbal and stick spikes above the band's own recent level, plus a steady cut when the band sits too hot against the mids |
| **Sculpt** | Thump (65 Hz bell), Box (450 Hz cut), Crack (2.5 kHz bell), Air (10 kHz shelf) |
| **Glue** | Program-relative bus compressor (**Glue**) plus **Smash**, a crushed parallel copy blended underneath |
| **Polish** | Soft **Clip** (ceiling -1 dBFS), Input, Mix, Output, meters. **Hear Removed** plays only what Gate, Ring and Harshness take out |

Latency: 2048 samples at 44.1/48 kHz, 4096 at 88.2/96 kHz, 8192 above (reported to the host). With every stage off Makara is a clean delay (null test in `test/dsp_test.cpp`).

## The Oracle
It measures the raw input in 10 ms frames, splits onsets into main hits and quieter bleed hits, and lights nine lamps, each with what it heard and the usual fix at the source. The limits depend on **Source** (a kick may be boomy, a snare may not). When Makara's own control is already set to handle a finding, that lamp drops a level.

| Lamp | Measured from |
|---|---|
| **Room** | How far the 250 Hz-2 kHz band has fallen 300 ms after a clean hit |
| **Bleed** | Level of the quieter hits against the main hits (close mics only) |
| **Ring** | How much narrow peaks stick out of the broad spectrum, averaged over the take |
| **Box** | 500 Hz octave vs 1-2 kHz |
| **Harsh** | 4-8 kHz vs 1-2 kHz (also flags dull) |
| **Lows** | Kick / kit bus: low end (below 120 Hz) still up 250 ms after the hit. Other sources: 63 + 125 Hz vs 250-500 Hz |
| **Phase** | L/R correlation below 250 Hz (stereo only) |
| **Squash** | Punch: sample peak vs the average of the hit and its 40-80 ms body (also shown as the PUNCH gauge) |
| **Level** | Clipping and very low level |

**Auto-Set** listens for 8 s of playing, then sets Low Cut, Gate (close mics with bleed), Ring, Transient, Harshness, Sculpt, Glue, Smash and Clip for that source. Levels and Source are left alone.

The thresholds were set on simulated drums (`test/drum_sim.h`: a synthesised kit playing a groove with fills and stops, with switchable room, bleed, ringing, boxiness, brightness, kick decay, squash, flipped polarity and clipping) and should be checked on real drum recordings. Known sim limits: room on overheads is hard to tell from cymbal sustain, and squash isn't detected on toms.

## Building
```
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release --target Makara_VST3   # Makara_AU on macOS
cmake --build build --target makara_dsp_test && ./build/makara_dsp_test      # DSP + Oracle checks (no JUCE)
cmake --build build --target makara_oracle_probe && ./build/makara_oracle_probe  # Oracle readings per source / fault
cmake --build build --target MakaraSnapshot                                  # plugin checks + gui.png
```
CI (`.github/workflows/build.yml`) builds universal macOS VST3 + AU and Windows VST3, runs the tests, builds the signed + notarized `.pkg` (when the Apple secrets are set) and the Windows `.exe` installer, test-installs both, and on `main` publishes them to the `downloads-macos` / `downloads-windows` branches. No standalone app.

Castle Danger Music Company. We make music.
