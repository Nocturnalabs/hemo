# hemo guide

## Studio

```powershell
.\studio.ps1 dress_up
.\studio.ps1 dress_up -Audio song.mp3 -Port 5000
```

The script opens `http://127.0.0.1:4477` and rebuilds the film whenever you save code or a file it uses.
The page refreshes and keeps your place. If a build fails, the last working version stays on screen.
Press Ctrl+C to stop.

| Action | How |
|---|---|
| Play or pause | Space |
| Move 1 or 10 frames | Arrow keys, or Shift + arrow keys |
| Go to the start or end | Home, End |
| Play one scene only | Click the scene; Esc returns to the whole film |
| Turn looping on or off | L |

A thin red line on the timeline marks the frames that are ready. For a heavy film, lower the
**Resolution**. The **Ratio** menu shows the film in [other shapes](#several-aspect-ratios). Only this computer can open the studio.

Outside Windows, run `out/dress-up --studio` after building, and rebuild by hand.

## Export

```sh
blood build dress_up.main -o out/dress-up.exe

out/dress-up.exe -o out/dress-up.mp4              # the whole film
out/dress-up.exe --still 100 -o out/frame.png       # one frame
out/dress-up.exe --draft -o out/draft.mp4             # a quick look at half size
out/dress-up.exe --from 5 --to 8 -o out/part.mp4    # only these seconds
out/dress-up.exe -o out/smooth.mp4 --blur 8         # with motion blur
out/dress-up.exe -o out/song.mp4 --audio song.mp3   # with audio
```

The film decides the length: longer audio is cut, and shorter audio ends in silence.

`--draft` makes the same film with the same sound, at half the width and height and a lower quality. Side Street
exports about three times faster this way. Leave it out for the final video.

`--from` and `--to` are seconds of the film, and either can be left out. The part looks and sounds like the same
stretch of the whole film, also with `--audio`, so it is a quick way to check one scene with motion blur. Both work
with `--ratio`, `--data` and `--draft` too.

An existing output file is overwritten.

## Several aspect ratios

```sh
out/small-talk.exe --ratio 9:16,1:1,4:5,16:9 -o out/small-talk.mp4
```

This makes `out/small-talk-9x16.mp4`, `out/small-talk-1x1.mp4` and so on. Put `{ratio}` in the name to
choose the place yourself, as in `-o "out/{ratio}/promo.mp4"`. It also works with `--still` and `--data`.
Every size keeps the length of the film's shorter side: 1920x1080 becomes 1080x1920, 1080x1080 or
1080x1350. In the studio, pick one from the **Ratio** menu.

hemo draws the film anew for each size instead of cropping it, so `draw` has to fit them all:

- Place things by `f.w` and `f.h` rather than by fixed numbers.
- Choose between layouts with `f.shape()`, which is `.Wide`, `.Square` or `.Tall`. Small Talk [moves its camera and title](../films/small-talk/film.blood) this way.
- Or keep one fixed layout, and let `f.stage` fit it into the middle of any picture:

```rust
f.canvas.clear(hemo.hex(0x0b0710))        // fills the space around the stage
f.stage(1280.0, 720.0) { mut s => slides(mut s) }
```

Small Talk, Dress Up, Side Street, Dollhouse and Cloud Burst all adapt this way.

## Many videos from one film

Give the film's struct fields, and let JSON fill them in:

```rust
@derive(std.Json)
@std.Json(deny_unknown_fields)          // a misspelled name in the data is an error
pub struct Promo {
    pub name: str                       // the data must have this
    pub price: str
    pub color: u32 = 0xff8a3d           // the data may leave this out
}

impl hemo.Film for Promo {
    fn reel(film: Promo) -> hemo.Reel { hemo.Reel {} }
    fn draw(film: Promo, mut f: hemo.Frame) {
        f.canvas.clear(hemo.hex(film.color))
        f.text("${film.name}: ${film.price}", 80.0, 400.0, hemo.Type { size: 90.0 }, .Solid(hemo.hex(0x000000)))
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, std.tasks.PoolTasks } {
        hemo.run_data(Promo { name: "Sample", price: "$1" })    // used when there is no --data
    }
}
```

The data is one object, or a list with one object per video:

```json
[
  { "name": "Tea", "price": "$3" },
  { "name": "Cake", "price": "$5" }
]
```

```sh
out/promo.exe --data menu.json -o "out/{name}.mp4"              # Tea.mp4 and Cake.mp4
out/promo.exe --data menu.json -o out/promo.mp4                 # promo-1.mp4 and promo-2.mp4
out/promo.exe --data menu.json -o out/promo.png --still 60      # one picture of each, to check first
out/promo.exe --data menu.json -o out/tea.mp4 --pick 1          # only the first one
```

`{n}` in the name is the number. In names, anything but letters, digits and `_` becomes `-`. hemo checks the data and
looks for missing files before it renders the first video.

`pictures`, `clips` and `sounds` can use the fields too, such as `[film.photo]`.

Watch one entry in the studio with `.\studio.ps1 promo -Data menu.json -Pick 2`.

## Docker

Build the image once. It contains Blood, Clang and FFmpeg.

```powershell
docker build -t hemo .
docker run --rm -v "${PWD}/films:/hemo/films" -v "${PWD}/out:/hemo/out" hemo side-street --blur 8
```

The result is `out/side-street.mp4`, or a PNG with `--still N`. The font inside is DejaVu Sans, so text
looks different from a render on Windows. The studio is not available through Docker.

## Pictures

Save a logo, photo or screenshot in `films/<name>/assets/`, list it in `pictures`, and draw it with
`f.image`:

```rust
impl hemo.Film for Promo {
    fn pictures(film: Promo) -> Vec<str> { ["films/promo/assets/logo.png"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        f.image("films/promo/assets/logo.png", 540.0, 260.0, 200.0, 200.0, hemo.Look { fit: .Contain })
    }
}
```

PNG, JPEG, WebP, BMP and GIF work, up to 64 megapixels. Phone photos are turned upright for you. Run
the film from the root of the repo, because picture paths start there.

## Transitions

`f.enter` is a scene that takes over from the one drawn before it. Let the earlier scene run on for as
many frames as the transition takes:

```rust
f.scene("morning", 0.0, 105.0) { mut s => morning(mut s) }            // 90 frames, plus 15 to overlap
f.enter("evening", 90.0, 90.0, .Fade, 15.0) { mut s => evening(mut s) }
```

| Transition | What happens |
|---|---|
| `.Fade` | The old scene dissolves into the new one |
| `.Slide(.Left)` | The new scene pushes the old one out to the left |
| `.Wipe(.Left)` | A soft edge moves left and uncovers the new scene |

`.Right`, `.Up` and `.Down` work as well. Clips in both scenes crossfade their sound. Draw a background
that both scenes share before the first scene, and logos or subtitles that should stay still after the
last one.

A slide always moves the whole frame, even inside a group.

## Video clips

Save a video in `films/<name>/assets/`, list it in `clips`, and play it with `f.clip`:

```rust
impl hemo.Film for Promo {
    fn clips(film: Promo) -> Vec<str> { ["films/promo/assets/shop.mp4"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        f.clip("films/promo/assets/shop.mp4", 0.0, 0.0, f.w, f.h, hemo.Look {}, hemo.Cut { from: 2.5 })
    }
}
```

Any video that FFmpeg reads will do. A clip starts when its `scene` starts. `hemo.Cut` skips `from`
seconds, changes the `speed`, and starts over at the end with `loops`; otherwise the last picture stays.

The first run saves the parts your film uses as JPEG files in `out/.clips`, roughly 50 MB for 10 seconds
of detailed 1080p. Later runs reuse them. You can delete that folder at any time.

A clip brings its own sound, which follows every cut and keeps its pitch at other speeds. Set the
`volume` in `hemo.Cut`, with 0 for silence, or animate it to fade:

```rust
let fade = hemo.interpolate(s.now, 0.0, 15.0, 0.0, 1.0)
s.clip(SHOP, 0.0, 0.0, s.w, s.h, hemo.Look {}, hemo.Cut { volume: fade })
```

Fading or hiding the picture does not change the sound.

Git is not made for large videos. Keep clips in a repo short, or leave them out of it.

## Music and sound effects

Save a sound in `films/<name>/assets/`, list it in `sounds`, and play it with `f.sound`:

```rust
impl hemo.Film for Promo {
    fn sounds(film: Promo) -> Vec<str> { ["films/promo/assets/song.mp3", "films/promo/assets/ding.wav"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        let fade = hemo.interpolate(f.now, 270.0, 299.0, 1.0, 0.0)
        f.sound("films/promo/assets/song.mp3", hemo.Cut { loops: true, volume: 0.4 * fade })
        f.scene("price", 90.0, 60.0) { mut s => s.sound("films/promo/assets/ding.wav", hemo.Cut {}) }
    }
}
```

A sound starts when its scene starts and stops when the scene ends, so give an effect a scene that is long
enough for it. It takes the same `hemo.Cut` as a clip. Any format that FFmpeg reads will do; use WAV for
loops, because an MP3 can leave a tiny gap where it starts over.

Play music before the first scene. Between two scenes, a transition would take it for a part of the earlier
one and fade it out. If everything together gets too loud, the export says where.

`--audio` still adds one file under the whole film without touching its code.

## Characters

`f.actor` draws a stickman with their feet at a point: a big round head, a small body, and limbs of a
single line, all with volume, so they can turn all the way around. `Actor` is how they look, `Act` is what they do in
this frame:

```rust
fn voices(film: Promo) -> Vec<str> { ["films/promo/assets/ana.mp3"] }

fn draw(film: Promo, mut f: hemo.Frame) {
    f.canvas.clear(hemo.hex(0xf3e3c3))
    let mouth = f.say("films/promo/assets/ana.mp3", hemo.Cut {})
    let glad = hemo.spring(f.now, f.fps, 30.0, 0.3, 0.2)
    f.actor(hemo.Actor { hair: .Bob }, 360.0, 950.0, 470.0, hemo.Act {
        mouth
        face: hemo.Face.mix(hemo.Face.calm(), hemo.Face.happy(), glad)
        hands: hemo.Hands.mix(hemo.Hands.rest(), hemo.Hands.wave(f.seconds()), glad)
    })
}
```

- **Looks:** `hair` is `.Bald`, `.Tuft`, `.Curls` or `.Bob`. Set the colors `shirt`, `pants`, `hair_color`, `skin` (white unless you change it) and `ink` for the lines, and give each character another `seed`, so that they blink at different times.
- **Costumes:** start from `hemo.Actor.boss()`, `gentleman`, `chef`, `builder`, `police`, `doctor`, `king` or `sheriff`, and change what you like: `hemo.Actor { hair: .Curls, ..hemo.Actor.chef() }`.
- **Clothes:** `outfit` is `.Plain`, `.Suit`, `.Uniform`, `.Coat`, `.Dress`, `.Apron` or `.Vest`, in the colors `shirt` and `trim`. `hat` is `.Beanie`, `.Cap`, `.Top`, `.Hard`, `.Crown`, `.Chef`, `.Police` or `.Cowboy`, in `hat_color`. Add `glasses` (`.Round`, `.Shades`), a `beard` (`.Moustache`, `.Full`) in the color of the hair, and a `cape: .Some(color)`. [Dress Up](../films/dress-up/film.blood) shows them.
- **Faces:** `calm`, `happy`, `angry`, `sad`, `shocked`, `smug` and `bored`. `Face.mix` goes from one to another.
- **Hands:** `rest`, `hips`, `shrug`, `point`, `wave`, `think`, `watch` and `up`, with `Hands.mix`.
- **Holding:** `right: .Some(.Cup(color))` puts something into the right hand, and `left` into the left one. There are `.Phone`, `.Cup`, `.Bag`, `.Box`, `.Book`, `.Flower`, `.Umbrella`, `.Balloon` and `.Stick`. The hands `hold`, `sip`, `carry` (for boxes and books) and `raise` (for umbrellas and balloons) go with them.
- **Turning:** `turn` is in degrees: 0 faces us, 90 faces right, 180 faces away and -90 faces left. `head` turns the head on top of that, and `sun` says where the light comes from.
- **Body:** `look`, `lean`, `tilt`, `squash`, `jump`, and `flush` to color the face.
- **Walking:** move `x` yourself, and set `walked` to the pixels covered so far and `walking` to 1. The feet then stay put on the ground. `running: 1.0` makes it a run.
- **Sitting:** `sit: 1.0` with the height of the `seat`, where 0 is the ground. Animate `sit` from 0 to 1 to sit down.
- **Lying and falling:** `lie: 1.0` is flat on the back and `-1.0` on the face, with the feet where they stood. The way from 0 is a fall, which looks best when it speeds up.
- **Talking:** list recordings in `voices`. `f.say` plays one and returns its mouth. It listens to loudness and tone, so music in the recording moves the mouth too. Record each character in a file of their own.

## A world to walk around in

`f.world` puts characters and simple shapes into a space. A `View` is the camera; animate its `yaw` from 0
to 360 to walk all the way around:

```rust
let v = hemo.View { at: hemo.spot(0.0, 0.9, 0.0), yaw: 360.0 * f.progress(), pitch: 8.0, tall: 2.6 }
f.canvas.clear(hemo.hex(0x9fd0e6))
f.canvas.fill(hemo.Path.rect(0.0, f.horizon(v), f.w, f.h * 2.0, 0.0), .Solid(hemo.hex(0x6da36f)))
f.sheet(v, hemo.disc(0.0, 0.0, 2.0), .Solid(hemo.hex(0xe3c69b)))
f.world(v, [
    hemo.Thing.person(hemo.spot(0.0, 0.0, 0.0), 1.7, hemo.Actor {}, hemo.Act { turn: 0.0 })
    hemo.Thing.post(hemo.spot(1.5, 0.0, -1.0), 0.15, 0.1, 1.4, hemo.hex(0x8a5a3c))
    hemo.Thing.ball(hemo.spot(1.5, 2.0, -1.0), 0.8, hemo.hex(0x3c8a5b))
])
```

- **Space:** `x` goes right, `y` up and `z` toward the camera at `yaw` 0. Think in meters.
- **Camera:** it looks at `at` from `away` meters, tilted down by `pitch`, and shows `tall` meters from top to bottom. For several aspect ratios, make `tall` bigger when the picture is narrow.
- **Things:** `person`, `ball`, `block` and `post`, which is also a cone when its top is 0. Near ones cover far ones, and all cast a shadow away from `sun`. In `Act`, `turn` is now a direction in the world, and `walked`, `jump` and `seat` are in meters.
- **Bigger things:** `house`, `car` and `cliff`, whose sizes are in meters too. `hemo.tree(at, height, color)` returns a trunk and its leaves, so add it with `things.append_move(...)`. Give a car the meters it has driven as `rolled`, and its wheels turn. Leaves and cliffs get their shape from their place. For one that moves, set a seed, as in `hemo.Thing.cliff(...).seeded(3)` or `hemo.tree(at, height, color, .Some(3))`, and it keeps its shape.
- **Materials:** `hemo.Thing.block(...).of(.Brick)` makes a thing of `.Brick`, `.Stone`, `.Planks`, `.Tiles`, `.Bark`, `.Checks` or `.Stripes`, and `.Leaves` turns a ball into the crown of a tree.
- **Ground and sky:** `f.field(v, .Grass, color)` covers the ground up to the horizon. `f.floor` lays a path of `.Stone`, `.Planks` or `.Dirt`, and `f.sheet` lays plain flat shapes. `f.horizon`, `f.toward` and `f.bearing` place the sky and the hills, so that they pass by as the camera turns.

It is a drawing with depth, not a full 3D engine: things are sorted as a whole, so they must not stick
into each other, and there are no 3D models or photo textures. Keep the camera outside of things, too.
[Side Street](../films/side-street/film.blood) and [Small Talk](../films/small-talk/film.blood) show all
of this.

## Rooms

`f.room` draws a room and everything in and around it. You look into it like into a dollhouse: walls
between the camera and the room are left out, and the camera can also stand inside.

```rust
let v = hemo.View { at: hemo.spot(0.0, 1.1, 0.0), yaw: 30.0, pitch: 20.0, away: 12.0, tall: 4.6 }
f.canvas.clear(hemo.hex(0x9fd0e6))
f.field(v, .Grass, hemo.hex(0x6fae5c))
let things = hemo.table(hemo.spot(0.0, 0.0, 0.0), 1.2, 0.7, 0.0, hemo.hex(0xa9714a))
things.append_move(hemo.chair(hemo.spot(1.1, 0.0, 0.0), -90.0, hemo.hex(0xc08a52)))
things.push(hemo.Thing.person(hemo.spot(1.2, 0.0, -2.8), 1.7, hemo.Actor {}, hemo.Act {}))
f.room(v, hemo.Room { w: 5.0, d: 4.0, paper: .Stripes }, [
    hemo.Fixture.window(.Back, -1.0)
    hemo.Fixture.door(.Back, 1.2, f.progress(), hemo.hex(0xc8694f))
], things)
```

- **Room:** `w`, `d` and `h` in meters around `at`, the colors `wall`, `floor` and `trim`, and the materials `paper` for the walls and `boards` for the floor, such as `.Brick` and `.Checks`.
- **Walls:** `.Back`, `.Left`, `.Front` and `.Right`, as seen while `yaw` is 0. The number after one is how far something is to the right of its middle, for someone in the room who looks at it.
- **Fixtures:** `window`, `door`, `arch` and `picture`. Doors and windows are real holes, so draw the sky and the ground first. A door goes from shut at 0 to wide open at 1. `.sized(w, h)` changes the size.
- **Coming in:** pass everyone to `f.room`, also those outside. They are seen through the holes, and can walk in through a door that stands open.
- **Furniture:** `table`, `chair`, `sofa`, `bed`, `cupboard`, `bookcase`, `lamp`, `plant` and `television` return their parts, for `append_move`. Their front is toward `turn`: 0 is the camera at `yaw` 0. `hemo.Thing.rug` lies under everything. Blocks and posts make the rest, such as a cup at the height of a table, 0.75.
- **Using it:** whoever sits on a chair stands at the same place with the same `turn`, `sit: 1.0` and `seat: 0.46`. A sofa needs `seat: 0.45` and a place 0.2 in front of its middle. Whoever sleeps in a bed has their feet 0.85 in front of its middle and 0.49 high, its `turn`, and `lie: 1.0`.
- **Light:** the sun shines through windows that look toward `sun`, and leaves bright squares on the floor.

Keep furniture clear of the walls and of a door that opens. [Dollhouse](../films/dollhouse/film.blood) shows all of
this.

## Dust, smoke and rain

Cartoon effects for a world. Dust, smoke and stars are things like all others, so add them with
`append_move`, and they are behind and before people from every side:

```rust
let t = f.seconds()
let hit = t - 1.0                                          // something heavy lands after one second
let v = hemo.View { tall: 3.2 }.shake(hit, 0.15)
f.canvas.clear(hemo.hex(0x9fb4c0))
f.field(v, .Grass, hemo.hex(0x5f9458))
f.splashes(v, 1.0)
let things = hemo.dust(hemo.spot(0.0, 0.0, 0.0), 1.0, hit, hemo.hex(0xe9d3a4))
things.append_move(hemo.trail(t, 0.24, hemo.hex(0xe9d3a4), { s => hemo.spot(3.0 * s - 4.0, 0.0, 1.0) }))
f.world(v, things)
f.weather(v, .Rain, 1.0)
```

- **Dust:** `dust` goes around something that lands. `trail` stays behind something that moves: its last argument says where that is at any second, and nothing comes out while it stands still.
- **Smoke:** `smoke(at, size, seconds, color)` rises for as long as you draw it. `house.chimney()` is where it leaves a house.
- **Hits:** `bang` is a flash, a cloud and flying bits. `dizzy` lets stars circle a head.
- **Shaking:** `view.shake(t, strong)` shakes the camera in meters. `hemo.jolt(t, strong)` is the same in pixels for a flat picture, for the `x` and `y` of a `Pose`.
- **Speed:** `f.whoosh(v, at, tall, turn, much, color)` draws lines behind a runner; call it before `f.world`. `f.rush(x, y, much, color)` lets lines rush toward a place in the picture from all sides; call it last.
- **Weather:** `f.weather` is `.Rain` or `.Snow` in front of all you have drawn, and `f.splashes` the rings on the ground, which go before `f.world`. For people in a room, draw the weather before `f.room`, and it is seen through the windows.

The `t` of `dust`, `bang`, `shake` and `jolt` is the time in seconds since the hit. Before it, they do nothing, so there is
no need to ask. [Cloud Burst](../films/cloud-burst/film.blood) shows all of this.

## Subtitles

Save an SRT or WebVTT file (UTF-8) in `films/<name>/assets/`, list it in `captions`, and call
`f.captions` last, so nothing covers it:

```rust
impl hemo.Film for Promo {
    fn captions(film: Promo) -> Vec<str> { ["films/promo/assets/promo.srt"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        f.captions("films/promo/assets/promo.srt", hemo.Caption {})
    }
}
```

Times count from the start of the film, also inside a `scene`. Long lines wrap and balance by
themselves. The letters are white with a black outline. Set their size, position and colors with
`hemo.Caption`; give `back` a color for a box behind them.

To light up each word while it is spoken, give `spoken` a color, as in
`hemo.Caption { spoken: .Some(hemo.hex(0xffd23c)) }`, and put a time before each word in the file:

```
WEBVTT

00:00.000 --> 00:02.000
This <00:00.400>is <00:00.900>hemo
```

Many speech-to-text tools write such WebVTT files. Without word times, the subtitles stay in one color.

## Fonts

hemo uses a system font (Segoe UI on Windows). Choose other TrueType files with `HEMO_FONT` and
`HEMO_FONT_BOLD`. Two computers give identical renders only with the same font.

## Current limits

- Rain and snow fall in front of everything, also under a roof or an umbrella.
- The studio shows films without motion blur.
- Clips lose their transparency, and HDR clips look washed out.
- A clip whose `speed` changes from frame to frame jumps around and stays silent.
- A GIF shows only its first frame with `f.image`; play it with `f.clip` instead.
- HEIC photos from an iPhone must be converted to JPEG first.
- Text runs left to right and breaks at spaces, without ligatures or emoji. TrueType (`glyf`) fonts only.
- Subtitles ignore styles and positions from their file, such as italics or colors.
- Blood is pre-alpha, so `workspace.blood` pins the compiler version.
