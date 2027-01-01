# Writing film.blood

Coordinates are pixels from the top left, Y down. All numbers are `f32`: write `3.0`, and use
`i.to_f32()` on integers. Times are frames, not seconds.

## Time

| Call | Gives |
|---|---|
| `f.now`, `f.len`, `f.fps`, `f.w`, `f.h` | Current frame (restarts at 0 in each scene), scene length, speed, size |
| `f.seconds()`, `f.progress()` | `now / fps`; 0 to 1 through the scene |
| `f.scene("name", from, len) { mut s => ... }` | Runs only in that stretch; named in the studio |
| `f.sequence(from, len) { mut s => ... }` | The same without a name |

`f.enter("name", from, len, .Fade, 15.0) { mut s => ... }` is a scene that takes over from the one drawn
just before it, in 15 frames. Make the earlier scene 15 frames longer so that they overlap. Also
`.Slide(.Left)` and `.Wipe(.Left)`, with `.Right`, `.Up` and `.Down`. Use one or two kinds per film, and
plain cuts for the rest. Draw shared backgrounds before the first scene and overlays after the last.

Call every scene without an `if` around it. The studio lists the ones it meets on frame 0.

## Motion

| Call | Gives |
|---|---|
| `hemo.interpolate(t, t0, t1, a, b)` | Straight line from a to b, held outside the range |
| `hemo.ease(t, t0, t1, a, b, motion.Ease.glide())` | The same with a curve |
| `hemo.spring(now, fps, start, seconds, bounce)` | 0 to 1, overshooting when `bounce` > 0 (0.2 calm, 0.5 lively) |
| `hemo.random(seed)` | Fixed noise from 0 to 1; `seed` is a `u32` |
| `hemo.lerp(a, b, t)`, `hemo.clamp01(x)` | Helpers |

Curves: `motion.Ease.glide()`, `.snap()`, `.whip()`, `.crisp()`, `.exit()`, or a variant such as
`motion.Ease.CubicInOut`. Math: `std.f32.sin`, `cos`, `floor`, `abs`, `min`, `max`, `std.f32.TAU`.

## Drawing

Later shapes cover earlier ones.

```rust
f.canvas.clear(hemo.hex(0x0b0710))                                  // whole screen, first
f.canvas.fill(hemo.Path.rect(x, y, w, h, corner), paint)
f.canvas.fill(hemo.Path.circle(x, y, radius), paint)
f.canvas.stroke(path, width, paint)                                 // round ends
f.canvas.stroke(path, width, paint, 0.0, t)                         // draws the line on as t goes 0 to 1
f.glow { mut g => g.canvas.fill(path, paint) }                      // adds light

let p = hemo.Path.new()
p.move_to(x, y)                                                     // also line_to, quad_to, cubic_to, close
```

Paint: `.Solid(hemo.hex(0xff8a3d).fade(0.5))`,
`.Linear { from: hemo.pt(0.0, 0.0), to: hemo.pt(0.0, 300.0), a: color, b: color }`,
`.Radial { center: hemo.pt(x, y), radius: 400.0, a: color, b: color.fade(0.0) }`.
A soft glow is a `.Radial` that fades to 0. Gradient points use the same
coordinates as the path's points: a box from y 100 to 400 needs a gradient from 100 to 400.
Mix colors with `c.mix(other, t)`.

## Pictures

```rust
priv const LOGO: str = "films/rainy-day/assets/logo.png"           // path from the repo root

fn pictures(film: RainyDay) -> Vec<str> { [LOGO] }                 // in the Film impl, next to draw

f.image(LOGO, x, y, w, h, hemo.Look { fit: .Contain })              // all of it, centered in the box
f.image(PHOTO, 0.0, 0.0, f.w, f.h, hemo.Look { zoom: 1.0 + 0.1 * f.progress(), focus_y: 0.3 })
```

Every file `draw` uses must be listed in `pictures`; an unlisted one stops the export. PNG, JPEG,
WebP, BMP and GIF (first frame) work. The default fit, `.Cover`, fills the box and crops; `focus_x`
and `focus_y` (0 to 1) choose what stays, `corner` rounds the corners, `zoom` pushes in. To fade,
turn or scale a picture, put it in a group. `f.image_size(file)` gives `(width, height)`.

## Video clips

```rust
priv const SHOP: str = "films/rainy-day/assets/shop.mp4"

fn clips(film: RainyDay) -> Vec<str> { [SHOP] }                    // in the Film impl, next to draw

s.clip(SHOP, 0.0, 0.0, s.w, s.h, hemo.Look {}, hemo.Cut { from: 2.5 })   // starts with its scene
s.clip(SHOP, x, y, w, h, hemo.Look { corner: 40.0 }, hemo.Cut { speed: 0.5, loops: true })
```

`from` is in seconds. Past its end a clip holds its last picture unless it `loops`. Clips sound by
themselves: set `volume` in `Cut` (0 is silent), animate it to fade, and use 0.0 for b-roll under speech
or music. Text over a clip needs a panel or gradient.

## Music and sound effects

```rust
priv const SONG: str = "films/rainy-day/assets/song.mp3"

fn sounds(film: RainyDay) -> Vec<str> { [SONG, DING] }             // in the Film impl, next to draw

f.sound(SONG, hemo.Cut { volume: 0.4 * fade })                      // before the first scene
s.sequence(20.0, 45.0) { mut g => g.sound(DING, hemo.Cut {}) }      // starts at frame 20 of the scene
```

A sound starts and stops with its scene or sequence; make that as long as the sound. Keep music near 0.3 to
0.5 under speech or clips, and fade it out over the last second. Fix any "too loud" message from the export.
Use only sounds the user gave you or that you made yourself with FFmpeg.

## Aspect ratios

`--ratio 9:16,1:1,16:9` redraws the film at each size; the shorter side keeps its length. Lay out by `f.w`
and `f.h`, and choose with `match f.shape() { .Wide => ..., .Square => ..., .Tall => ... }`. For a fixed
layout, clear the canvas, then `f.stage(1280.0, 720.0) { mut s => ... }`; inside it `s.w` is 1280.

## Characters

```rust
fn voices(film: X) -> Vec<str> { [ANA] }                            // one recording per character
let mouth = f.say(ANA, hemo.Cut {})                                 // plays it, returns its Mouth
f.actor(hemo.Actor { hair: .Curls, seed: 2 }, x, feet_y, height, hemo.Act {
    mouth, face: hemo.Face.mix(hemo.Face.calm(), hemo.Face.angry(), t), hands: hemo.Hands.hips()
    turn: -40.0, look: hemo.pt(0.0, -0.5), tilt: 4.0, walked: pixels, walking: 1.0, jump: 20.0
})
```

`f.actor` draws a stickman: a white ball head, a small colored body, black stick limbs. Hair: Bald (default), Tuft, Curls, Bob. Costumes: `hemo.Actor.boss()`, gentleman, chef, builder, police, doctor, king, sheriff; change parts with `hemo.Actor { seed: 2, ..hemo.Actor.chef() }`. Or set `outfit` (Plain, Suit, Uniform, Coat, Dress, Apron, Vest; colors `shirt`, `trim`), `hat` (Beanie, Cap, Top, Hard, Crown, Chef, Police, Cowboy; `hat_color`), `glasses` (Round, Shades), `beard` (Moustache, Full), `cape: .Some(color)`. Faces: calm, happy, angry, sad, shocked, smug, bored. Hands: rest,
hips, shrug, point(height), wave(seconds), think, watch, up, and with things: hold, sip, carry, raise. Blend with `hemo.Face.mix(a, b, t)` and
`hemo.Hands.mix(a, b, t)`. `head` turns the head on top of `turn`, and `look` moves the eyes. Call `f.say` before the scenes, so that cuts do
not restart the voice. `turn` is in degrees: 0 faces us, 90 right, 180 away.

Body: `sit: 1.0, seat: height` (0 is the ground), `lie: 1.0` on the back, `-1.0` on the face, in between is a fall;
`running: 1.0` with `walked`. Things in `right` or `left`: `.Some(.Phone(color))`, Cup, Bag, Box, Book (both with
`Hands.carry()`), Flower, Umbrella, Balloon (with `Hands.raise()`), Stick. In a world `seat` is in meters. On a chair: its
place and `turn`, `seat: 0.46`. On a sofa: 0.2 in front of its middle, `seat: 0.45`. In a bed: feet 0.85 in front of its
middle at y 0.49, `lie: 1.0`.

## A 2.5D world

```rust
let v = hemo.View { at: hemo.spot(0.0, 0.9, 0.0), yaw: degrees, pitch: 8.0, away: 4.4, tall: 2.6, sun: -50.0 }
// 1. sky; 2. ground; 3. flat shapes on it; 4. everything that stands, in one f.world
f.field(v, .Grass, color)
f.sheet(v, hemo.disc(0.0, 0.0, 2.0), paint)
f.world(v, [hemo.Thing.person(at, 1.7, who, act), hemo.Thing.ball(at, r, color),
            hemo.Thing.block(at, w, h, d, turn, color), hemo.Thing.post(at, bottom, top, h, color)])
```

More things: `hemo.Thing.house(at, w, h, d, turn, wall, roof)`, `hemo.Thing.car(at, h, turn, rolled, color)`,
`hemo.Thing.cliff(at, w, h, d, turn, rock, top)`, and `things.append_move(hemo.tree(at, h, color))`.
A tree, plant or cliff that moves flickers without a seed: `hemo.tree(at, h, color, .Some(3))`,
`hemo.plant(at, h, pot, leaves, .Some(3))`, `hemo.Thing.cliff(...).seeded(3)`. Materials:
`thing.of(.Brick)`, Stone, Planks, Tiles, Bark (posts), Leaves (balls). Ground: `f.field(v, .Grass, color)` up to
the horizon, `f.floor(v, corners, .Stone, color)` for paths (no dents in the shape). `films/side-street` uses all.

Indoors, `f.room` takes the place of `f.world`; draw sky and ground first, since holes in the walls are real:

```rust
f.room(v, hemo.Room { w: 5.0, d: 4.0, wall: color, paper: .Stripes, boards: .Planks }, [
    hemo.Fixture.window(.Back, -1.0), hemo.Fixture.door(.Back, 1.2, open, color),   // open: 0 to 1
    hemo.Fixture.picture(.Left, 0.0, color), hemo.Fixture.arch(.Right, 0.0)], things)
```

Walls between the camera and the room are left out, so film from anywhere. Furniture, for `things.append_move`:
`hemo.table(at, w, d, turn, color)`, `chair(at, turn, color)`, `sofa(at, w, turn, color)`, `bed(at, w, turn, blanket)`,
`cupboard(at, w, h, turn, color)`, `bookcase(at, w, h, turn, color)`, `lamp(at, h, shade)`, `plant(at, h, pot, leaves)`,
`television(at, w, turn, picture)`, and `things.push(hemo.Thing.rug(at, w, d, turn, color))`. Leave 1 meter free where a
door opens. Example: `films/dollhouse`.

Effects (`t` is seconds since the hit, and nothing shows before it). Things, for `append_move`: `hemo.dust(at, size, t, color)`,
`hemo.bang(at, size, t, color)`, `hemo.trail(seconds, 0.24, color, { s => place_at(s) })`, `hemo.smoke(house.chimney(), 0.34, seconds, color)`,
`hemo.dizzy(above_head, 0.42, seconds)`. Camera: `view.shake(t, 0.1)`. Before `f.world`: `f.whoosh(v, at, 1.7, turn, much, color)`,
`f.splashes(v, 1.0)`. After it: `f.weather(v, .Rain, 1.0)` or `.Snow` (before `f.room` instead), `f.rush(x, y, much, color)`.
Example: `films/cloud-burst`.

Meters; x right, y up, z toward the camera at yaw 0. Animate `yaw` to circle, and cut between views. Keep
things farther out than `away`, or low, so the camera does not pass through them, and do not let them
stick into each other. Place hills, clouds and the sun with `f.toward(v, direction)` or
`f.bearing(v, x)`. In a world, `Act.turn` is a world direction; `walked` and `jump` are in meters.
`films/small-talk` is a full example.

## Groups

```rust
f.group(hemo.Pose { x: 640.0, y: 360.0, scale: pop, rotate: 8.0, alpha: 0.9 }) { mut g =>
    // (0, 0) is now the point (640, 360); rotate is in degrees and turns around it
}
```

Draw an object around (0, 0), then place it with a group. Every `Pose` field is optional. `alpha`
fades the group as one object.

## Text

```rust
f.text("Halo", x, y, hemo.Type { size: 90.0, weight: .Bold, align: .Center, tracking: 2.0 }, paint)
f.text_each("Halo", x, y, hemo.Type { size: 90.0 }, paint) { i =>   // i counts letters from 0
    let t = hemo.spring(now, fps, i.to_f32() * 3.0, 0.5, 0.4)
    hemo.Pose { y: (1.0 - t) * 60.0, alpha: t }
}
```

`y` is the baseline: to center text on a point, add about a third of its size. Widths:
`f.voice.measure(words, style)`. A line of Segoe UI Bold is roughly 0.56 × size × letters wide;
measure anything that might not fit.

Several lines: `y` is the first baseline, `x` is the left edge, center or right edge by `align`, and
`\n` starts a new line. It returns the line count, to place what comes below.

```rust
let n = f.text_block(words, x, y, width, hemo.Type { size: 52.0, leading: 1.3 }, paint)
let below = y + n.to_f32() * 52.0 * 1.3
```

## Subtitles

```rust
priv const SRT: str = "films/rainy-day/assets/words.srt"            // SRT or WebVTT, UTF-8

fn captions(film: RainyDay) -> Vec<str> { [SRT] }                  // in the Film impl, next to draw

f.captions(SRT, hemo.Caption {})                                    // last in draw, so nothing covers it
```

Cue times count from the start of the film, also inside a scene. `Caption` fields, all optional:
`size` (pixels), `bottom` and `width` (0 to 1 of the film), `weight`, `color`, `edge` (the black outline), `back` (a box, off by default). On Reels and
TikTok use `bottom: 0.8`, above the app's own buttons. Lines wrap and balance by themselves; tags
such as `<i>` are dropped. `spoken: .Some(color)` lights up the word
being said, for WebVTT files with word times: `This <00:00.400>is <00:00.900>hemo`. Write the SRT yourself from the script when the user has none, but never
guess the words of a recording.

## Data

When the user wants several versions (products, names, languages), make them fields instead of copying the film:

```rust
@derive(std.Json)
@std.Json(deny_unknown_fields)
pub struct Menu { pub drink: str, pub price: str, pub iced: bool = false }   // a default makes it optional
```

Start it in `main.blood` with `hemo.run_data(Menu { drink: "Sample", price: "$4" })`, put the list in
`films/<name>/assets/`, and export with `--data <file> -o "out/{drink}.mp4"`. Use `text_block` or
`f.voice.measure` for text from data, and check the longest entry with `--still 60 --pick <n>`. A struct
with text fields cannot derive `Copy`.

## Blood traps

- **Inside a closure, use its own frame.** In `f.group(...) { mut g => ... }` draw with `g`, never `f`.
- **Copy what `text_each` needs first**: `let now = g.now`, `let fps = g.fps`. Its closure cannot
  read the frame.
- **Call helpers with `mut`**: `cup(mut g, 1.0)` for `priv fn cup(mut f: hemo.Frame, size: f32)`.
- **Do not name arguments** in calls; only struct fields take names.
- **Enum shorthand needs a known type.** `.Solid(...)` works as an argument; in a `let`, write
  `let p: hemo.Paint = .Solid(...)`.
- **No `+=` on captured variables** in closures, and no clock or real randomness: frames render in
  parallel and out of order, so everything comes from `now`.
- Mark helpers and constants `priv`. Constants need a type: `priv const INK: u32 = 0x0b0710`.

Longer examples: `films/small-talk/film.blood` for acting and cuts, `films/side-street/film.blood` for places. For a compiler message you cannot place, search the
installed `~/.blood/share/blood/skill/` with grep instead of reading it whole.
