<div align="center">

# hemo

**Buat video dengan kode. Setiap frame adalah sebuah fungsi.**

<a href="docs/first-beat.mp4"><img src="docs/first-beat.webp" width="800" alt="First Beat: garis detak jantung, logo hemo, empat kartu beranimasi, dan penutup"></a>

*First Beat, film pertama hemo. Klik untuk membuka MP4-nya.*

</div>

hemo adalah engine video seperti Remotion, ditulis dengan
[Blood](https://github.com/anomalyco/blood). Semua bentuk dan teks digambar oleh rasterizer
buatan sendiri, tanpa browser dan tanpa GPU.

- **Animasi:** spring, easing, adegan, dan gerak per huruf
- **Studio:** pratinjau dengan timeline yang memperbarui diri saat kode disimpan
- **Ekspor:** MP4 dengan audio dan motion blur, atau PNG per frame

## Mulai

Butuh Blood 0.0.30, Clang 16+, dan FFmpeg. Di Windows, tambah Visual Studio Build Tools.

```powershell
# Buka studio
.\studio.ps1 first_beat

# Ekspor ke MP4
blood build first_beat.main -o out/first-beat.exe
.\out\first-beat.exe -o out/first-beat.mp4
```

## Contoh film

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
            g.text("Halo", 0.0, 0.0, hemo.Type { size: 120.0, align: .Center }, .Solid(hemo.hex(0xff2d46)))
        }
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, std.tasks.PoolTasks } { hemo.run(Hello {}) }
}
```

Simpan di `films/hello/main.blood`, lalu salin `package.blood` dari `films/first-beat/` dan ganti
`name` serta `entry`-nya.

## Buat film dengan Claude

Buka repo ini di Claude Code, lalu minta saja, misalnya "buatkan video intro 10 detik untuk toko
kopi". Skill [`hemo-film`](.claude/skills/hemo-film/SKILL.md) memandu Claude menulis film, memeriksa
gambarnya, dan mengekspor MP4.

<div align="center">

<a href="docs/kopi-senja.mp4"><img src="docs/kopi-senja.webp" width="800" alt="Kopi Senja: matahari terbenam di belakang gelas, kopi dituang, lalu nama toko muncul"></a>

*Kopi Senja, dibuat dengan skill ini. Klik untuk membuka MP4-nya, atau lihat [kodenya](films/kopi-senja/film.blood).*

</div>

## Struktur

```text
engine/
├─ heart/     waktu: frame dan adegan
├─ muscle/    gerak: easing dan spring
├─ skin/      gambar: bentuk, warna, canvas
├─ voice/     teks dan font
├─ eye/       studio
└─ vein/      ekspor dan CLI
films/        satu folder per video
```

## Dokumentasi

- [Panduan](docs/panduan.md): studio, ekspor, font, dan batasan
- [API](docs/api.md): semua fungsi dan padanannya di Remotion
