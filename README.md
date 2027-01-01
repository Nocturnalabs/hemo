<div align="center">

# hemo

**A video engine with organs.**<br>
Code goes in, blood flows, MP4 comes out.

<img src="docs/anatomy.webp" width="760" alt="Anatomy of hemo: eye for the studio, skin for shapes and color, muscle for motion, bone for stickmen, voice for text and sound, lung for 2.5D worlds, heart for time, and vein for export">

*Every organ is a folder. hemo drew this picture too ([source](films/anatomi/film.blood)).*

[Guide](docs/guide.md) · [API](docs/api.md) · [Changelog](CHANGELOG.md) · [Releases](https://github.com/Nocturnalabs/hemo/releases)

</div>

## Already born

<table>
<tr>
<td width="50%"><a href="docs/first-beat.mp4"><img src="docs/first-beat.webp" width="100%" alt="First Beat: a heartbeat line, the hemo logo, four animated cards and a closing shot"></a></td>
<td width="50%"><a href="docs/side-street.mp4"><img src="docs/side-street.webp" width="100%" alt="Side Street: the camera circles a street with a brick house, a wooden house, a stone tower and cliffs, while stickmen walk and a red car drives through"></a></td>
</tr>
<tr>
<td align="center"><b>First Beat</b>, the firstborn<br><a href="films/first-beat/film.blood">code</a> · <a href="docs/first-beat.mp4">MP4</a></td>
<td align="center"><b>Side Street</b>, all grown up in 2.5D<br><a href="films/side-street/film.blood">code</a> · <a href="docs/side-street.mp4">MP4</a></td>
</tr>
</table>

**Siblings:** [Small Talk](docs/small-talk.mp4) has voices, [Dollhouse](docs/dollhouse.mp4) has furniture, [Cloud Burst](docs/cloud-burst.mp4) has weather, and [Dress Up](docs/dress-up.mp4) has all the hats.

## Medical record

| | |
|---|---|
| **Age** | 0.10.0, sitting, running and kicking up dust |
| **Blood type** | [Blood](https://github.com/anomalyco/blood) 0.0.30 |
| **Relatives** | Remotion |
| **Way of life** | Every frame is a function of its number |
| **Allergies** | Browsers and GPUs; it draws every shape and letter itself |
| **Pulse** | A 15-second 720p video in about 3 seconds[^1] |

## Organs

| | |
|---|---|
| [`heart`](engine/heart) | keeps time: frames and scenes |
| [`muscle`](engine/muscle) | moves: easing and springs |
| [`bone`](engine/bone) | acts: stickmen that walk, sit, talk and pull faces |
| [`lung`](engine/lung) | gives room: houses, rooms, weather, and a camera that circles them |
| [`skin`](engine/skin) | draws: shapes, photos and video clips |
| [`voice`](engine/voice) | speaks: text, subtitles and sound |
| [`eye`](engine/eye) | sees: a studio with a timeline |
| [`vein`](engine/vein) | carries: MP4, PNG and sound, in any aspect ratio |

## First heartbeat

You need Blood 0.0.30, Clang 16+ and FFmpeg, plus Visual Studio Build Tools on Windows. Or just [Docker](docs/guide.md#docker).

```powershell
# Open the eye: a studio that refreshes whenever you save
.\studio.ps1 dress_up

# Let it flow: export to MP4
blood build dress_up.main -o out/dress-up.exe
.\out\dress-up.exe -o out/dress-up.mp4
```

## Grow your own

```rust
namespace hello

@derive(Copy)
pub struct Hello {}

impl hemo.Film for Hello {
    fn reel(film: Hello) -> hemo.Reel { hemo.Reel { w: 1280, h: 720, fps: 30, frames: 90 } }

    fn draw(film: Hello, mut f: hemo.Frame) {
        f.canvas.clear(hemo.hex(0x0b0710))
        let pop = hemo.spring(f.now, f.fps, 0.0, 0.5, 0.4)
        f.group(hemo.Pose { x: 640.0, y: 360.0, scale: pop }) { mut g =>
            g.text("Hello", 0.0, 0.0, hemo.Type { size: 120.0, align: .Center }, .Solid(hemo.hex(0xff2d46)))
        }
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, std.tasks.PoolTasks } { hemo.run(Hello {}) }
}
```

Save it as `films/hello/main.blood`, then copy `package.blood` from `films/dress-up/` and change its
`name` and `entry`.

## Become a donor

Bugs, ideas, example films, whole new organs: all welcome. [CONTRIBUTING.md](CONTRIBUTING.md) shows how.
Known weak spots are in the [guide](docs/guide.md#current-limits). hemo is free to use and change under the [MIT license](LICENSE).

[^1]: Measured with Dress Up on one Windows PC. Other films and computers will differ.
