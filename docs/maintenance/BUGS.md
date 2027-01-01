# Bugs

Every bug found in a maintenance cycle. IDs are permanent, and entries are never removed; only their status changes.
Statuses: DUGAAN (suspected), TERBUKA (open), DIPERBAIKI (fixed), TERTAHAN (blocked), BUKAN BUG (not a bug).

### BUG-001: An export could overwrite the film's own clip
- Status: DIPERBAIKI
- Keparahan: P0
- Lokasi: `engine/vein/cli.blood` (`make_one`)
- Pemicu: `-o` names a file that the film uses, such as `-o films/promo/assets/shop.mp4`.
- Aktual / Diharapkan: The source video was replaced, with exit code 0 / The export refuses and leaves the file alone.
- Akar masalah: Nothing compared the output with the film's files. FFmpeg only notices this for its own inputs.
- Perbaikan dan bukti uji: `same_file` compares file identities, so other spellings and links count too. Covers listed files, `--audio` and `--data`. Test "an export never replaces one of the film's own files"; also tried by hand with a clip and a different letter case.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.6.1

### BUG-002: Clips with few pictures showed the wrong one or stopped the export
- Status: DIPERBAIKI
- Keparahan: P1
- Lokasi: `engine/skin/clip.blood` (`cut_args`, `cut_clips`, `load_shots`)
- Pemicu: A screen recording whose picture stays the same for over a second around a 10-second mark, or a file whose sound outlasts its pictures into another 10 seconds.
- Aktual / Diharapkan: A later picture showed too early, or the export failed with "cannot read the video" / The picture that is on screen at that time, then the last one.
- Akar masalah: Each block was read from one second before its start, which is too late to see an older picture. An empty block had nothing to fall back to. FFmpeg 7.1 also refuses some MKV files when told to start at 0 seconds.
- Perbaikan dan bukti uji: Reading starts at the key picture before the block, or simply at the start for the first one, and an empty block falls back to the one before it. Test "a clip whose picture rarely changes, or ends before its sound, shows the right picture" fails on 0.6.0. Blocks cut from steady MP4, WebM, TS and MOV files are byte-identical to before.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.6.1

### BUG-003: `--still` without `-o` replaced the film's MP4 with a PNG
- Status: DIPERBAIKI
- Keparahan: P2
- Lokasi: `engine/vein/cli.blood` (`Options`)
- Pemicu: Export a film without `-o`, then run it with `--still 10`.
- Aktual / Diharapkan: `out/film.mp4` became a PNG / The still goes to `out/film.png`.
- Akar masalah: One default name served both kinds of output.
- Perbaikan dan bukti uji: `out_file` picks the default by kind. Test "a still does not land on the film's MP4"; also tried by hand.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.6.1

### BUG-004: WebVTT word times, escaped signs and tabs were not understood
- Status: DIPERBAIKI
- Keparahan: P2
- Lokasi: `engine/voice/caption.blood` (`untag`, `read_cues`)
- Pemicu: Automatic captions with `<00:00:02.480>` or `&amp;` in the words, or a tab next to `-->`.
- Aktual / Diharapkan: The times and `&amp;` were shown as text, and a tab made the file unreadable / Clean words, and tabs accepted.
- Akar masalah: The reader knew only tags that start with a letter, and split timings at spaces only.
- Perbaikan dan bukti uji: Test "WebVTT with word times, escaped signs and tabs" fails on 0.6.0. SRT has no escapes and is left as it is.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.6.1

### BUG-005: The studio got stuck on scenes that begin before the film or between two frames
- Status: DIPERBAIKI
- Keparahan: P2
- Lokasi: `engine/eye/page.blood` (`range`)
- Pemicu: Click a scene that starts at frame -10 or 45.5 and let it loop.
- Aktual / Diharapkan: The page asked for frames `-10` and `45.5`, which do not exist, and playback stopped for good / The scene loops over its whole frames.
- Akar masalah: The scene's own start and length were used as frame numbers.
- Perbaikan dan bukti uji: `range` rounds to whole frames inside the film. Tried in a browser: the two scenes loop over 0 to 29 and 46 to 59. The page has no automatic tests.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.6.1

### BUG-006: A clip that starts a few hundred-thousandths of a second in stops the export
- Status: DIPERBAIKI
- Keparahan: P3
- Lokasi: `engine/voice/sound.blood:170`
- Pemicu: A sound or clip whose first needed sample is above 0 but below 0.0001 s.
- Aktual / Diharapkan: The time is written as `2.08e-5`, which FFmpeg refuses / The export continues.
- Akar masalah: Small numbers print in scientific notation.
- Perbaikan dan bukti uji: `plain_seconds` writes such times with all their digits. Test "a sound may skip a tiny moment" fails on 0.8.0 with a whole film.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.8.1

### BUG-007: The studio refuses every request on port 80
- Status: DIPERBAIKI
- Keparahan: P3
- Lokasi: `engine/eye/studio.blood:54`
- Pemicu: `--studio --port 80`
- Aktual / Diharapkan: "forbidden", because clients leave `:80` out of the host / The studio opens.
- Akar masalah: `is_local` always expects a port.
- Perbaikan dan bukti uji: `is_local` also takes the bare name on port 80, and only there. Test "only this computer's names are accepted as host" fails on 0.8.0. Also tried with a running studio: both local names answer, another host name is refused.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.8.1

### BUG-008: A film that is too large gets a misleading message
- Status: DIPERBAIKI
- Keparahan: P3
- Lokasi: `engine/vein/cli.blood` (the message for `BadReel`)
- Pemicu: `--ratio 10:1` for a 1920x1080 film, or any film over 7680 by 4320.
- Aktual / Diharapkan: "the reel needs even sides, at least one frame, and 1 to 240 fps" / A message that names the size limit.
- Akar masalah: `Reel.check` also limits the size, but the message does not say so.
- Perbaikan dan bukti uji: The message now says "even sides up to 7680 by 4320". Tried by hand with `--ratio 10:1`; there is no automatic test for messages.
- Ditemukan / Diperbaiki di versi: 0.6.0 / 0.8.1

### BUG-009: The Docker image could not render a film
- Status: DIPERBAIKI
- Keparahan: P1
- Lokasi: `Dockerfile` (last stage)
- Pemicu: `docker run hemo side-street` with Docker 29 and its containerd image store. It stopped the first try at releasing 0.7.0.
- Aktual / Diharapkan: `cannot inspect "/root/.cache/blood/v1/ws/..." (errno 18)` / The film renders.
- Akar masalah: The image came with a compile cache. Blood moves that folder, which fails for a folder that belongs to the image. 0.6.1 was released with the same Dockerfile 12 minutes earlier but fails the same way locally, so GitHub's Docker probably changed; that part is not confirmed.
- Perbaikan dan bukti uji: The image no longer compiles ahead. A build took 8 s without the cache and 11 s with a working copy of it, so nothing is lost. Repeated the release steps in Docker 29.10.1. The check on every push does not cover this yet.
- Ditemukan / Diperbaiki di versi: 0.6.1 / 0.7.0

### BUG-010: A large `seed` stopped the export
- Status: DIPERBAIKI
- Keparahan: P2
- Lokasi: `engine/bone/face.blood` (`blink`)
- Pemicu: An `Actor` with a `seed` above about 4.39 million, such as one made from a name or a date.
- Aktual / Diharapkan: The program ends with `integer_overflow` / Any seed works.
- Akar masalah: `seed * 977` was too big for its type. `random` wraps around on purpose, but `blink` did not.
- Perbaikan dan bukti uji: `blink` wraps around too. Smaller seeds blink as before. Test "any number will do as a seed" fails on 0.8.0.
- Ditemukan / Diperbaiki di versi: 0.8.0 / 0.8.1

### BUG-011: A wide bookcase was empty on the right
- Status: DIPERBAIKI
- Keparahan: P3
- Lokasi: `engine/lung/furniture.blood` (`bookcase`)
- Pemicu: A bookcase more than about 5 wide. In one 8 wide, the books ended 1.05 to the right of the middle instead of near 4.
- Aktual / Diharapkan: Bare shelves / Books up to the end.
- Akar masalah: A shelf held at most 40 books.
- Perbaikan dan bukti uji: The number follows from the width. Narrower ones look as before. Test "books fill a shelf of any width" fails on 0.8.0.
- Ditemukan / Diperbaiki di versi: 0.8.0 / 0.8.1

### BUG-012: Trees and cliffs change their shape while they move
- Status: DIPERBAIKI
- Keparahan: P2
- Lokasi: `engine/lung/world.blood` (`leaves`), `engine/lung/build.blood` (`cliff`)
- Pemicu: A tree, a plant or a cliff whose `at` changes from frame to frame, such as a plant that someone carries. A moving camera is fine.
- Aktual / Diharapkan: Another shape every few centimeters, which flickers / The same shape on the way.
- Akar masalah: The shape comes from the place. Moved by 0.03 together with the camera, a tree changed 3899 color values in a picture of 200 by 200, and a cliff 7953.
- Perbaikan dan bukti uji: `Thing.seeded`, and a `seed` for `tree` and `plant`, give a shape that stays. Without one, the shape still comes from the place, so old films look the same; a shape from size and color would have changed First Beat. Test "leaves and rocks with a seed keep their shape while they move" fails when the seed is ignored.
- Ditemukan / Diperbaiki di versi: 0.8.0 / 0.9.0

### BUG-013: The long shadow of someone who jumps stays at their feet
- Status: TERBUKA
- Keparahan: P3
- Lokasi: `engine/lung/world.blood` (`shadow_of`)
- Pemicu: `Act.jump` in a world.
- Aktual / Diharapkan: The shadow does not move / It moves away from the sun, as it does for a ball in the air.
- Akar masalah: `shadow_of` and `bulk_of` use `jump` only for someone who lies.
- Perbaikan dan bukti uji: - Needs a decision: it changes how Cloud Burst, Dress Up and Small Talk look.
- Ditemukan / Diperbaiki di versi: 0.8.0 / -

### BUG-014: Patterns stop the export very far from the middle of the world
- Status: DIPERBAIKI
- Keparahan: P3
- Lokasi: `engine/lung/stuff.blood:34` (`chance`)
- Pemicu: Grass, bricks or another material more than about 100 km to the right (`x` of 200000).
- Aktual / Diharapkan: The program ends with `integer_overflow` / The pattern goes on.
- Akar masalah: `(i + 4096) * 8191` is too big for its type.
- Perbaikan dan bukti uji: `chance` wraps around, like `random`. Nearer patterns are as before. Test "patterns go on very far from the middle of the world" fails on 0.8.1.
- Ditemukan / Diperbaiki di versi: 0.8.0 / 0.9.0
