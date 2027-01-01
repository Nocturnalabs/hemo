---
name: hemo-film
description: Make or change an animated video (MP4) with hemo, this repo's own video engine - stickman cartoons with dialog in a 2.5D world, and motion graphics such as promos, intros and explainers. Use when the user asks for a video, film, cartoon, sketch, episode, intro or animation here ("buatkan video...", "bikin animasi stickman...", "buat cerita..."), wants a scene in films/ changed, or wants a film previewed or exported.
---

# hemo film

A film is a Blood struct whose `draw` paints one frame from its number. You write
`films/<name>/film.blood`, look at real frames, fix what looks wrong, then export.

**A story with characters?** Read [story.md](story.md) now and follow it; it replaces steps 1 to 3 below.
The rest of this page is for both.

Run the script with Bash from the repo root. `H=.claude/skills/hemo-film/scripts/hemo.sh`

| Command | Does |
|---|---|
| `bash $H new rainy-day` | Makes `films/rainy-day/` with a small stickman story that already works |
| `bash $H new rainy-day --plain` | The same with moving text instead, for promos, intros and explainers |
| `bash $H voices rainy-day` | Turns `assets/script.txt` into voices, subtitles and a list of times |
| `bash $H sheet rainy-day` | Checks, builds, writes `out/rainy-day.mp4` and a 12-frame contact sheet `out/rainy-day-sheet.png` |
| `bash $H lines rainy-day` | One picture from each spoken line in `out/rainy-day-lines.png` (after `sheet`) |
| `bash $H still rainy-day 45` | Writes frame 45 at full size to `out/rainy-day-45.png` (after `sheet`) |

Folder names use `-`; the package is the same name with `_`.

## Steps

1. **Settle the brief.** Take subject, length, shape and mood from the request and choose the rest
   yourself. Defaults: 10 seconds, 1280×720, 30 fps; 1080×1920 for Reels, TikTok or Shorts. Write
   on-screen text in the user's language. Do not invent facts about a real business (prices,
   address, claims); ask, or leave them out.
2. **Plan scenes** in frames: one idea each, 2 to 4 seconds, overlapping by 6 to 10 frames. An
   object that stays on screen across scenes must be drawn by one scene at a time, or by `draw`
   itself; drawn twice, its see-through parts flash.
3. **Gather pictures and clips**, if any: copy the user's logo, photos, screenshots or videos into
   `films/<name>/assets/`. Look at each one with Read before placing it; for a
   video, pull a few frames with FFmpeg first. Never redraw a real logo
   from memory; ask for the file.
4. **`new`** (with `--plain` if nobody acts), then write `film.blood`. Read [api.md](api.md) before the first line.
5. **`sheet`**, then open the PNG with Read. Look at it properly; compiling proves nothing about
   looks.
6. **Fix and repeat** until the checklist passes. Use `still` for frames with small text or
   fine detail, and for the middle of each transition.
7. **Deliver** `out/<name>.mp4`. Say how long it is and what happens in it. For live preview the
   user runs `.\studio.ps1 <package>`; it does not exit, so do not wait on it.

## Checklist

- Every frame on the sheet has something to look at; no blank gap between scenes.
- Text stays at least 5% from the edges, overlaps nothing, and is at least 28 px at 720p
  (48 px at 1080×1920).
- Nothing bright or the text's own color passes behind it, moving backgrounds included.
- Subtitles cover nothing important: keep the area above `bottom` clear, for four lines on vertical films.
- Photos are not stretched, heads and key details are not cropped, and text on a photo has a dark
  or light panel or gradient behind it.
- Each line stays fully visible long enough to read: 1 second plus 0.3 seconds per word.
- Things that enter also leave, or hold to the end. The last scene rests for about a second.
- Two or three colors plus neutrals, and one thing per scene that draws the eye.
- The look fits the subject. Do not reuse the colors and places of the example films by default.

## What hemo cannot do yet

No speech: voices are recordings from the user, or mumbles. No HDR video, no HEIC photos, no 3D models, no blur filter, no emoji, TrueType fonts only. Draw objects from paths, or use picture and video files the user gives you. Extending the engine is a separate job; ask first.

## Exporting with more

```sh
out/<name>.exe -o out/<name>.mp4 --audio lagu.mp3 --blur 8
out/<name>.exe --draft -o out/<name>-draft.mp4   # half size, about three times faster, for checking
out/<name>.exe --from 5 --to 8 -o out/<name>-part.mp4   # only these seconds, with their sound
```

`--blur` multiplies render time by its number. Outputs are overwritten. On macOS and Linux the
program has no `.exe`.
