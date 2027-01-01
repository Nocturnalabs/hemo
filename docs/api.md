# hemo API

| Remotion | hemo |
|---|---|
| `<Composition>` | `impl hemo.Film` and `hemo.Reel { w, h, fps, frames }` |
| `useCurrentFrame()` | `f.now` (restarts at 0 in every sequence) |
| `<Sequence from durationInFrames>` | `f.sequence(from, len) { mut s => ... }` |
| `<Sequence name="...">` | `f.scene("name", from, len) { mut s => ... }` |
| `interpolate()` with clamp | `hemo.interpolate(t, t0, t1, a, b)` |
| `interpolate()` with easing | `hemo.ease(t, t0, t1, a, b, motion.Ease.glide())` |
| `spring()` | `hemo.spring(now, fps, start, seconds, bounce)` |
| `random(seed)` | `hemo.random(seed)` |
| `<Img src>` | `f.image(file, x, y, w, h, hemo.Look { ... })`, with the file listed in `pictures` |
| `defaultProps`, `--props` | Fields of the film's struct, `hemo.run_data(Promo { ... })` and `--data file.json` |
| no counterpart | `f.shape()`, which is `.Wide`, `.Square` or `.Tall`, for `--ratio` |
| no counterpart | `f.stage(w, h) { mut s => ... }`, a fixed layout that fits into any ratio |
| no counterpart | `f.actor(hemo.Actor {}, x, y, height, hemo.Act {})`, a character |
| no counterpart | `hemo.Act { sit, seat, lie, running, right: .Some(.Cup(color)) }`, what a character does with body and hands |
| `<ThreeCanvas>`, in part | `f.world(hemo.View { yaw }, things)`, people and simple shapes that a camera can circle |
| no counterpart | `f.room(view, hemo.Room {}, fixtures, things)`, a room with doors, windows and furniture |
| no counterpart | `hemo.dust`, `trail`, `smoke`, `bang` and `dizzy` for a world, `view.shake(t, 0.1)`, `f.rush`, `f.whoosh`, `f.weather(v, .Rain, 1.0)` |
| no counterpart | `f.say(file, hemo.Cut {})`, which plays a voice listed in `voices` and returns the mouth for it |
| `<Audio>` | `f.sound(file, hemo.Cut { from, speed, loops, volume })`, with the file listed in `sounds` |
| `<OffthreadVideo>` | `f.clip(file, x, y, w, h, hemo.Look { ... }, hemo.Cut { ... })`, with the file listed in `clips` |
| `parseSrt()` and a caption component | `f.captions(file, hemo.Caption { ... })`, with the file listed in `captions` |
| `<TransitionSeries.Transition>` | `f.enter("name", from, len, .Fade, 15.0) { mut s => ... }`, with `.Slide(.Left)` and `.Wipe(.Left)` too |
| CSS `transform` and `opacity` | `f.group(hemo.Pose { x, y, scale, rotate, alpha }) { mut g => ... }` |
| SVG `stroke-dashoffset` | `f.canvas.stroke(path, width, paint, from, to)` |
| `npx remotion still` | `--still N` |
| `npx remotion render --frames=150-239` | `--from 5 --to 8`, in seconds |
| `npx remotion render --scale=0.5` | `--draft`, which also encodes faster |
| `npx remotion studio` | `.\studio.ps1 film_name` or `--studio` |

The studio's timeline shows the outermost `sequence` and `scene` calls made while drawing frame 0. Call
them all without an `if`, so none goes missing from the timeline.

## Drawing

- `f.canvas.clear(color)` fills the whole frame.
- `f.canvas.fill(path, paint)` fills a shape. Use `Path.rect`, `Path.circle`, or build your own with
  `move_to`, `line_to`, `quad_to`, `cubic_to` and `close`.
- `f.image(file, x, y, w, h, look)` draws a photo or logo into a box. `hemo.Look` has `fit` (`.Cover`
  fills the box, `.Contain` shows everything), `corner`, `zoom`, `focus_x` and `focus_y`.
  `f.image_size(file)` gives the original size.
- `f.clip(file, x, y, w, h, look, cut)` plays a video in a box, framed by the same `hemo.Look`. `hemo.Cut`
  has `from` (seconds to skip), `speed`, `loops` and `volume`.
- `f.glow { mut g => ... }` draws with additive light.
- `Paint` is `.Solid(color)`, `.Linear { from, to, a, b }` or `.Radial { center, radius, a, b }`.
- `f.text(words, x, y, type, paint)` puts the text's baseline at `y`.
- `f.text_block(words, x, y, width, type, paint)` wraps text at `width` and returns the number of
  lines. Set the line spacing with `leading` in `hemo.Type`.
- `f.captions(file, look)` shows SRT or WebVTT subtitles in time with the film. `hemo.Caption` has
  `size`, `bottom`, `width`, `weight`, `color`, `back`, and `spoken` for the color of the word being said.
- `f.text_each(words, x, y, type, paint) { i => Pose { ... } }` moves every letter.

## The one rule

`draw` must not depend on a clock, real randomness, or an earlier frame. Frames render in parallel and
out of order, so compute all motion from `f.now`.
