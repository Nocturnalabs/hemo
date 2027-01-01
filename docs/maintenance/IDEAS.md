# Ideas

Engine features only, never episodes or other content. Score = impact × 2 − effort − risk.
Statuses: USULAN (proposed), DISETUJUI (approved), DIKERJAKAN (in progress), SELESAI (done), DITOLAK (rejected).
Only approved ideas are built.

### IDEA-001: Export only part of a film
- Status: SELESAI
- Masalah: Checking one scene with its sound and motion blur means exporting the whole film. The studio has no motion blur.
- Solusi: `--from` and `--to` in seconds. `render_video` and `mix_sound` get a first frame; the film itself still sees its own frame numbers. Touches `cli.blood`, `render.blood` and `sound.blood`.
- Dampak / Usaha / Risiko / Skor: 4 / 2 / 1 / 5
- Kriteria selesai: Frames of a part equal the same frames of the full export before encoding; the sound lines up to within 10 ms; a range outside the film is refused with a clear message.
- Selesai di versi: 0.7.0

### IDEA-002: A quick draft export
- Status: SELESAI
- Masalah: Since 0.6.1 draws faster, much of an export is FFmpeg at `-preset medium`. Drafts do not need that quality.
- Solusi: `--draft` exports at half size with a fast preset. `draw_at` can already draw smaller. Touches `cli.blood` and `render.blood`.
- Dampak / Usaha / Risiko / Skor: 3 / 1 / 1 / 4
- Kriteria selesai: Side Street exports in under half the time; an export without `--draft` stays byte-identical.
- Selesai di versi: 0.8.0

### IDEA-003: Subtitles that light up word by word (recommended)
- Status: USULAN
- Masalah: Short vertical videos often highlight the spoken word. WebVTT files can carry a time for each word, which hemo reads past since 0.6.1.
- Solusi: Keep word times in `Cue`, and add a color for the current word to `Caption`, off by default. Touches `caption.blood`.
- Dampak / Usaha / Risiko / Skor: 4 / 3 / 2 / 3
- Kriteria selesai: The right word is colored at a given second; films without the new color stay byte-identical.
- Selesai di versi: -

### IDEA-004: Rain and snow that stop at roofs and umbrellas
- Status: USULAN
- Masalah: The guide lists this limit: weather falls in front of everything, also indoors.
- Solusi: Give drops a place in the world and leave out those below a roof or an umbrella. Touches `air.blood`, `build.blood` and `items.blood`.
- Dampak / Usaha / Risiko / Skor: 3 / 3 / 2 / 1
- Kriteria selesai: No drop shows under a roof or an umbrella from any of 12 camera angles; weather without either looks the same as before.
- Selesai di versi: -
