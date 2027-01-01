<div align="center">

# hemo

**A video engine with organs.**<br>
Code goes in, blood flows, MP4 comes out.

<img src="docs/anatomy.webp" width="800" alt="Anatomy of hemo: eye for the studio, skin for shapes and color, muscle for motion, bone for stickmen, voice for text and sound, lung for 2.5D worlds, heart for time, and vein for export">

*Every organ is a folder. hemo drew this picture too ([source](films/anatomi/film.blood)).*

</div>

## Medical record

| | |
|---|---|
| **Name** | hemo |
| **Blood type** | [Blood](https://github.com/anomalyco/blood) 0.0.30 |
| **Relatives** | Remotion |
| **Age** | 0.7.0, sitting, running and kicking up dust |
| **License** | [MIT](LICENSE), free to use and change |
| **Way of life** | Every frame is a function of its number |
| **Allergies** | Rendering through a browser or GPU; it draws every shape and letter itself |
| **Pulse** | A 15-second 720p video renders in about 3 seconds[^1] |

## Organs

| Organ | Job |
|---|---|
| [`heart`](engine/heart) | Keeps time: frames and scenes |
| [`muscle`](engine/muscle) | Moves: easing and springs |
| [`bone`](engine/bone) | Acts: stickmen that walk, run, sit, sleep, carry things, pull faces and talk, seen from any side |
| [`lung`](engine/lung) | Gives room: a 2.5D world of houses, rooms, cars, trees, smoke and rain, and a camera that circles it |
| [`skin`](engine/skin) | Draws: shapes, color, photos and video clips |
| [`voice`](engine/voice) | Speaks: text, subtitles and sound |
| [`eye`](engine/eye) | Sees: a studio with a timeline |
| [`vein`](engine/vein) | Carries: MP4, PNG and audio export, in any aspect ratio |

## First heartbeat

Install Blood 0.0.30, Clang 16+ and FFmpeg. On Windows, add Visual Studio Build Tools.

```powershell
# Open the eye: a studio that refreshes whenever you save
.\studio.ps1 dress_up

# Let it flow: export to MP4
blood build dress_up.main -o out/dress-up.exe
.\out\dress-up.exe -o out/dress-up.mp4
```

One film can come out [wide, square and tall](docs/guide.md#several-aspect-ratios) at once. Only have Docker? [Build it in a container](docs/guide.md#docker) instead.

## Recipe for a film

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

## Already born

<table>
<tr>
<td colspan="2" align="center"><a href="docs/small-talk.mp4"><img src="docs/small-talk.webp" width="300" alt="Small Talk: in a park, a stickwoman with blond hair walks up to a stickman in a yellow beanie and waves, they talk with one word of subtitle at a time, and the camera circles them"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>Small Talk</b>, two stickmen in a 2.5D park, whose mouths follow their voices while the camera walks all the way around them, framed for 9:16, 4:5, 1:1 and 16:9<br><a href="films/small-talk/film.blood">code</a> · <a href="docs/small-talk.mp4">MP4 with sound</a></td>
</tr>
<tr>
<td colspan="2"><a href="docs/side-street.mp4"><img src="docs/side-street.webp" alt="Side Street: the camera circles a street with a brick house, a wooden house, a stone tower and cliffs, while stickmen walk and a red car drives through"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>Side Street</b>, a 2.5D world of brick, wood and stone, seen from all sides<br><a href="films/side-street/film.blood">code</a> · <a href="docs/side-street.mp4">MP4</a></td>
</tr>
<tr>
<td colspan="2"><a href="docs/dollhouse.mp4"><img src="docs/dollhouse.webp" alt="Dollhouse: the camera circles a furnished room with striped walls, where one stickman sleeps and one reads on the sofa, then stands inside it while a third opens the door and brings a box"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>Dollhouse</b>, a furnished room where stickmen sleep, read and carry things, seen from outside and inside<br><a href="films/dollhouse/film.blood">code</a> · <a href="docs/dollhouse.mp4">MP4</a></td>
</tr>
<tr>
<td colspan="2"><a href="docs/cloud-burst.mp4"><img src="docs/cloud-burst.webp" alt="Cloud Burst: a sheriff runs and leaves dust and speed lines, an anvil lands and shakes the camera, a balloon bursts, and rain falls on a house with a smoking chimney"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>Cloud Burst</b>, every cartoon effect: dust, speed lines, a shaking camera, a bang, smoke and rain<br><a href="films/cloud-burst/film.blood">code</a> · <a href="docs/cloud-burst.mp4">MP4</a></td>
</tr>
<tr>
<td colspan="2"><a href="docs/dress-up.mp4"><img src="docs/dress-up.webp" alt="Dress Up: a stickman spins and becomes a boss, a chef, a builder, a doctor, a police officer, a gentleman, a sheriff and a king, then the camera circles all eight"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>Dress Up</b>, the costumes that stickmen can wear, seen from all sides<br><a href="films/dress-up/film.blood">code</a> · <a href="docs/dress-up.mp4">MP4</a></td>
</tr>
<tr>
<td colspan="2"><a href="docs/first-beat.mp4"><img src="docs/first-beat.webp" alt="First Beat: a heartbeat line, the hemo logo, four animated cards and a closing shot"></a></td>
</tr>
<tr>
<td colspan="2" align="center"><b>First Beat</b>, the first film hemo ever made<br><a href="films/first-beat/film.blood">code</a> · <a href="docs/first-beat.mp4">MP4</a></td>
</tr>
</table>

## Diagnosis

No emoji yet, and HDR video looks washed out. The [guide](docs/guide.md#current-limits) has the
full list, and the [changelog](CHANGELOG.md) shows what each version added or fixed.

## Become a donor

Bugs, ideas, example films, whole new organs: all welcome. Start with
[CONTRIBUTING.md](CONTRIBUTING.md). It shows how to set up, check your change, and put it in the right
organ.

**Read on:** [Guide](docs/guide.md) to the studio, export, pictures, subtitles and fonts ·
[API](docs/api.md) with every function next to its Remotion counterpart

[^1]: Measured with Dress Up on one Windows PC. Other films and computers will differ.
