# Changelog

What each version of hemo added, changed or fixed.

## 0.10.0 - 2027-01-02

### New

- Subtitles can light up the word that is spoken: `hemo.Caption { spoken: .Some(color) }`, with a WebVTT file that has a time for each word (IDEA-003). Without the color, subtitles look the same as before.

### Changed

- The README is shorter and shows two films side by side.

## 0.9.0 - 2027-01-02

### New

- Trees, plants and cliffs can have a seed: `hemo.Thing.cliff(...).seeded(3)`, or a last argument for `hemo.tree` and `hemo.plant`. With one, they keep their shape while they move instead of flickering (BUG-012). Without one, they look the same as before.

### Fixed

- Grass, bricks and other patterns more than 100 km from the middle of the world no longer stop the export (BUG-014).

## 0.8.1 - 2027-01-02

### Fixed

- A character with a very large `seed` no longer stops the export (BUG-010).
- A sound or clip that skips less than a ten-thousandth of a second no longer stops the export (BUG-006).
- The studio works on port 80 (BUG-007).
- A bookcase wider than about 5 is full of books up to its right end (BUG-011).
- The message about a film that is too large names the size limit (BUG-008).

## 0.8.0 - 2027-01-02

### New

- Look at a film sooner with `--draft`: half the width and height, a lower quality, and the same timing and sound. Side Street exports about three times faster. Without `-o` it goes to `out/film-draft.mp4` (IDEA-002).

## 0.7.0 - 2027-01-02

### New

- Export only part of a film with `--from` and `--to`, in seconds. The part has the same pictures and sound as that stretch of the whole film. Without `-o` it goes to `out/film-part.mp4` (IDEA-001).

### Fixed

- The Docker package renders again with recent versions of Docker, where it stopped with "cannot inspect" (BUG-009).

## 0.6.1 - 2027-01-02

### Changed

- Films render in about two thirds of the time, and every picture stays exactly the same. Shapes are blended eight pixels at a time, empty space around them is skipped, frames are shared out evenly between threads, and the next frames are drawn while FFmpeg takes the last ones.

### Fixed

- An export no longer overwrites a picture, clip, sound or other file that the film itself uses. It stops and asks for another name (BUG-001).
- Screen recordings and other clips whose picture rarely changes show the right picture, and a clip whose sound is longer than its pictures no longer stops the export. Parts of clips in `out/.clips` are read again once (BUG-002).
- `--still` without `-o` writes `out/film.png` and no longer replaces `out/film.mp4` (BUG-003).
- WebVTT subtitles with word times, signs such as `&amp;`, or tabs are read correctly (BUG-004).
- The studio no longer gets stuck when it loops a scene that begins before the film or between two frames (BUG-005).

## 0.6.0 - 2027-01-02

### New

- Rooms, with `f.room`: walls, floors and ceilings that open up like a dollhouse, doors that swing, windows that let the sun in, and people who walk in from outside.
- Furniture for rooms: tables, chairs, sofas, beds, cupboards, bookcases, lamps, plants, televisions and rugs.
- Characters sit, lie down, fall and run, with `sit`, `lie` and `running` in `Act`, and look right from every side.
- Things to hold: phones, cups, bags, boxes, books, flowers, umbrellas, balloons and sticks, with new poses for the hands.
- Cartoon effects for a world: dust from a landing or behind a runner, smoke, bangs, and stars around a dizzy head, in the right order from every side.
- A camera that shakes, lines that rush toward a place or trail behind a runner, and rain and snow with splashes on the ground.
- Example film Cloud Burst, which shows every effect once.
- The materials `.Checks` and `.Stripes`, for tiles and wallpaper.
- Example film Dollhouse, in which a camera circles a room and then stands inside it.
- The film-making skill can now make stickman stories: a guide from joke to script, shots and acting, and a small story with two characters as the starting point for every new film.
- A tool in the skill that turns a script into placeholder voices, word-by-word subtitles and a list of times. It never overwrites a real recording.
- A sheet in the skill with one picture from every spoken line, to check faces, mouths and subtitles at a glance.

### Changed

- The example film First Beat is back.
- Thin things such as posts and table legs have finer outlines.

### Fixed

- Things that stand beside each other no longer confuse the order of drawing, which could show far things in front of near ones.

## 0.5.0 - 2027-01-02

### New

- Stickmen with volume, with `f.actor`: they have big round heads and limbs of a single line, and they turn all the way around, walk without sliding, blink, pull faces, gesture and jump. Choose their hair and colors.
- Costumes that turn with the body: seven outfits, eight hats, glasses, beards and capes, and eight ready-made characters such as `hemo.Actor.chef()` and `hemo.Actor.king()`.
- A 2.5D world, with `f.world` and `hemo.View`: a camera that circles people, trees and blocks through 360 degrees, with sunlight and shadows, and without a GPU.
- Materials that follow the surface they lie on: brick, stone, planks, tiles, bark, leaves, grass and dirt, with `.of(...)`, `f.floor` and `f.field`.
- Houses, cars with turning wheels, cliffs and trees for the 2.5D world.
- Outlined text, with `f.text_edge`.
- Mouths that follow a recording in any language, with `f.say`.
- Several aspect ratios from one film: `--ratio 9:16,1:1,16:9` exports them all, and the studio has a menu to switch between them.
- Layouts that adapt: `f.shape()` tells wide, square and tall pictures apart, and `f.stage` fits a fixed layout into any of them.
- Example film Small Talk, in which two characters find out that they can speak while the camera walks around them.
- Example film Side Street, in which a camera circles a street of houses, a tower, cars and cliffs.
- Example film Dress Up, in which a stickman spins through eight costumes.

### Changed

- Subtitles are now white letters with a black outline instead of white letters in a box. For the old look, use `hemo.Caption { edge: 0.0, back: hemo.hex(0x000000).fade(0.65) }`.

### Removed

- Example films First Beat, Kopi Senja, Daily Menu, Night Shift and Lighthouse. They are still in [version 0.4.0](https://github.com/Nocturnalabs/hemo/tree/v0.4.0/films), and everything they used still works.

## 0.4.0 - 2027-01-01

### New

- Transitions between scenes, with `f.enter`: fade, slide and wipe, in any direction. Clips crossfade their sound.
- Music and sound effects at any moment, with `f.sound`: trim, loop, speed up, and fade them.
- Many videos from one film: `hemo.run_data` fills the film's fields from a JSON file given with `--data`.
- Example film Daily Menu, which makes a vertical ad for every drink in a JSON file.
- Example film Night Shift, which cuts one video clip four ways with music and subtitles.

### Fixed

- A group now fades as one object. Shapes that overlap in it no longer show through each other.

## 0.3.0 - 2027-01-01

### New

- Video clips, with `f.clip`: trim them, change their speed, loop them, and draw over them.
- Clips bring their own sound, in time with every cut. Set or animate its `volume`, and add music with `--audio`.

### Changed

- hemo now lives at [Nocturnalabs/hemo](https://github.com/Nocturnalabs/hemo). Old links still lead there.

### Fixed

- Audio that is shorter than the film no longer cuts the film short.

## 0.2.0 - 2027-01-01

### New

- Text that wraps over several lines, with `f.text_block`.
- Subtitles from SRT and WebVTT files, with `f.captions`.

### Changed

- The studio, README, guides and contribution pages are in English.
- hemo is no longer published as a Docker image. The `Dockerfile` stays, so you can build it yourself.

### Fixed

- Saving a broken picture or subtitle file no longer closes the studio on Windows. It keeps the last
  working version until the file is fixed.

## 0.1.0 - 2027-01-01

The first release.

### New

- Films as code: scenes, easing, springs, shapes, gradients, glow and text, drawn without a browser or GPU.
- Logos, photos and screenshots, with `f.image`.
- Export to MP4 with audio and motion blur, or to a single PNG.
- A studio with a live timeline that refreshes when you save.
- Example films: First Beat and Kopi Senja.
