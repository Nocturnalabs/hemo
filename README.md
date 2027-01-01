# hemo

Engine video terprogram buatan sendiri, ditulis dengan [Blood](https://github.com/anomalyco/blood).
Idenya sama dengan Remotion: **setiap frame adalah fungsi dari nomornya**. Bedanya, hemo tidak
memakai browser. Bentuk, teks, dan anti-aliasing digambar oleh rasterizer hemo sendiri di CPU.

![Cuplikan First Beat](docs/first-beat.png)

## Struktur

```text
hemo/
├─ engine/         package `hemo`, mesinnya
│  ├─ heart/       waktu: Reel, Film, Frame, sequence
│  ├─ muscle/      gerak: interpolate, ease, spring, random
│  ├─ skin/        gambar: warna, path, rasterizer, canvas
│  ├─ voice/       teks: font, tata letak, animasi per huruf
│  ├─ eye/         studio: server lokal dan halaman pratinjau
│  └─ vein/        keluaran: PNG, MP4 lewat FFmpeg, CLI
├─ films/          satu folder per video
│  └─ first-beat/  film pertama, 10 detik
├─ docs/
├─ studio.ps1      studio yang membangun ulang saat kode disimpan
└─ out/            hasil render, tidak masuk Git
```

Tes tiap bagian ada di sebelah kodenya, dalam file `*_tests.blood`.

## Yang dibutuhkan

- Blood 0.0.30
- Clang (LLVM) 16+, dan di Windows juga Visual Studio Build Tools
- FFmpeg di `PATH`

Font bawaan memakai font sistem (Segoe UI di Windows). Ganti dengan file TrueType lain lewat
`HEMO_FONT` dan `HEMO_FONT_BOLD`. Hasil render hanya identik antar komputer jika font-nya sama.

## Studio

```powershell
.\studio.ps1 first_beat
.\studio.ps1 first_beat -Audio lagu.mp3 -Port 5000
```

Skrip ini membuka `http://127.0.0.1:4477` dan membangun ulang film setiap kali file `.blood`
disimpan. Halaman memperbarui diri tanpa kehilangan posisi. Jika build gagal, versi terakhir tetap
tampil. Tekan Ctrl+C untuk berhenti.

| Aksi | Cara |
|---|---|
| Putar atau jeda | Spasi |
| Pindah 1 atau 10 frame | Panah, atau Shift + panah |
| Ke awal atau akhir | Home, End |
| Putar satu adegan saja | Klik adegannya; Esc untuk kembali ke seluruh film |
| Nyalakan atau matikan ulangi | L |

Garis merah tipis di timeline menandai frame yang sudah siap. Untuk film yang berat, turunkan
**Resolusi**. Studio hanya bisa dibuka dari komputer ini.

Di luar Windows, jalankan `out/first-beat --studio` setelah build; build ulangnya manual.

## Pakai

```sh
blood build first_beat.main -o out/first-beat.exe

out/first-beat.exe -o out/first-beat.mp4              # seluruh film
out/first-beat.exe --still 100 -o out/frame.png       # satu frame
out/first-beat.exe -o out/halus.mp4 --blur 8          # dengan motion blur
out/first-beat.exe -o out/lagu.mp4 --audio lagu.mp3   # dengan audio
```

File keluaran yang sudah ada akan ditimpa.

## Membuat film

Buat folder di `films/`, lalu implementasikan `hemo.Film`:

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

Salin `package.blood` dari `films/first-beat/` dan ganti `name` serta `entry`-nya.
Padanan dengan Remotion ada di [docs/api.md](docs/api.md).

## Batasan saat ini

- Studio menampilkan film tanpa motion blur.
- Belum bisa memakai gambar atau klip video sebagai bahan.
- Opasitas grup diterapkan per bentuk, jadi bentuk yang bertumpuk terlihat tembus saat memudar.
- Teks satu baris, kiri ke kanan, tanpa ligatur atau emoji. Hanya font TrueType (`glyf`).
- Blood masih pre-alpha, jadi versi compiler dikunci di `workspace.blood`.
