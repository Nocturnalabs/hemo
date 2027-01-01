<div align="center">

# hemo

**Engine video yang punya organ.**<br>
Kode masuk, darah mengalir, MP4 keluar.

<img src="docs/anatomi.webp" width="800" alt="Anatomi hemo: eye untuk studio, skin untuk bentuk dan warna, muscle untuk gerak, voice untuk teks, heart untuk waktu, dan vein untuk ekspor">

*Setiap organ adalah satu folder. Gambar ini juga digambar oleh hemo ([kodenya](films/anatomi/film.blood)).*

</div>

## Rekam medis

| | |
|---|---|
| **Nama** | hemo |
| **Golongan darah** | [Blood](https://github.com/anomalyco/blood) 0.0.30 |
| **Kerabat** | Remotion |
| **Umur** | 0.1.0, masih bayi |
| **Izin** | [MIT](LICENSE), bebas dipakai dan diubah |
| **Cara hidup** | Setiap frame adalah fungsi dari nomornya |
| **Alergi** | Render lewat browser atau GPU; semua bentuk dan huruf digambar sendiri |
| **Denyut** | Video 10 detik 720p selesai dalam sekitar 2,5 detik[^1] |

## Organ

| Organ | Tugas |
|---|---|
| [`heart`](engine/heart) | Menjaga waktu: frame dan adegan |
| [`muscle`](engine/muscle) | Menggerakkan: easing dan pegas |
| [`skin`](engine/skin) | Menggambar: bentuk, warna, foto, dan logo |
| [`voice`](engine/voice) | Berbicara: teks, font, dan subtitle |
| [`eye`](engine/eye) | Melihat: studio dengan timeline |
| [`vein`](engine/vein) | Mengalirkan: ekspor MP4, PNG, dan audio |

## Detak pertama

### Tanpa memasang apa pun

Cukup Docker. Blood, Clang, dan FFmpeg sudah ada di dalam paketnya.

```powershell
docker run --rm -v "${PWD}/out:/hemo/out" ghcr.io/achmdfzn/hemo kopi-senja
```

Hasilnya muncul di `out/kopi-senja.mp4`. Untuk film sendiri, tambahkan
`-v "${PWD}/films:/hemo/films"` dan ganti nama filmnya.

### Dengan studio

Siapkan Blood 0.0.30, Clang 16+, dan FFmpeg. Di Windows, tambah Visual Studio Build Tools.

```powershell
# Buka mata: studio yang memperbarui diri saat kode disimpan
.\studio.ps1 first_beat

# Alirkan: ekspor ke MP4
blood build first_beat.main -o out/first-beat.exe
.\out\first-beat.exe -o out/first-beat.mp4
```

## Resep satu film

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

## Yang sudah lahir

<table>
<tr>
<td width="50%"><a href="docs/first-beat.mp4"><img src="docs/first-beat.webp" alt="First Beat: garis detak jantung, logo hemo, empat kartu beranimasi, dan penutup"></a></td>
<td width="50%"><a href="docs/kopi-senja.mp4"><img src="docs/kopi-senja.webp" alt="Kopi Senja: matahari terbenam di belakang gelas, kopi dituang, lalu nama toko muncul"></a></td>
</tr>
<tr>
<td align="center"><b>First Beat</b><br><a href="films/first-beat/film.blood">kode</a> · <a href="docs/first-beat.mp4">MP4</a></td>
<td align="center"><b>Kopi Senja</b><br><a href="films/kopi-senja/film.blood">kode</a> · <a href="docs/kopi-senja.mp4">MP4</a></td>
</tr>
</table>

## Diagnosis

Belum bisa memakai klip video, teks beberapa baris, atau emoji. Daftar lengkapnya ada di
[panduan](docs/panduan.md#batasan-saat-ini).

## Jadi donor

Bug, ide, film contoh, atau organ baru, semuanya diterima. Mulai dari
[CONTRIBUTING.md](CONTRIBUTING.md): di sana ada cara menyiapkan, memeriksa, dan menaruh perubahan di
organ yang tepat.

**Baca lanjut:** [Panduan](docs/panduan.md) untuk studio, ekspor, dan font ·
[API](docs/api.md) untuk semua fungsi dan padanannya di Remotion

[^1]: Diukur pada First Beat di satu PC Windows. Film lain dan komputer lain bisa berbeda.
