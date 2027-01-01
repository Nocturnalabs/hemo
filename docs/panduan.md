# Panduan hemo

## Studio

```powershell
.\studio.ps1 first_beat
.\studio.ps1 first_beat -Audio lagu.mp3 -Port 5000
```

Skrip ini membuka `http://127.0.0.1:4477` dan membangun ulang film setiap kali file
kode atau gambar disimpan. Halaman memperbarui diri tanpa kehilangan posisi. Jika build gagal, versi terakhir tetap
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

## Ekspor

```sh
blood build first_beat.main -o out/first-beat.exe

out/first-beat.exe -o out/first-beat.mp4              # seluruh film
out/first-beat.exe --still 100 -o out/frame.png       # satu frame
out/first-beat.exe -o out/halus.mp4 --blur 8          # dengan motion blur
out/first-beat.exe -o out/lagu.mp4 --audio lagu.mp3   # dengan audio
```

File keluaran yang sudah ada akan ditimpa.

## Docker

```powershell
docker run --rm -v "${PWD}/films:/hemo/films" -v "${PWD}/out:/hemo/out" ghcr.io/achmdfzn/hemo nama-film --blur 8
```

Hasilnya `out/nama-film.mp4`, atau PNG jika memakai `--still N`. Font di dalamnya DejaVu Sans, jadi
teks terlihat berbeda dari hasil di Windows. Studio tidak tersedia lewat Docker.

## Gambar

Simpan logo, foto, atau screenshot di `films/<nama>/assets/`, daftarkan di `pictures`, lalu gambar
dengan `f.image`:

```rust
impl hemo.Film for Promo {
    fn pictures(film: Promo) -> Vec<str> { ["films/promo/assets/logo.png"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        f.image("films/promo/assets/logo.png", 540.0, 260.0, 200.0, 200.0, hemo.Look { fit: .Contain })
    }
}
```

Format yang didukung: PNG, JPEG, WebP, BMP, dan GIF, sampai 64 megapiksel. Foto HP otomatis
ditegakkan. Jalankan film dari folder utama repo, karena alamat gambarnya dihitung dari sana.

## Subtitle

Simpan file SRT atau WebVTT (UTF-8) di `films/<nama>/assets/`, daftarkan di `captions`, lalu panggil
`f.captions` paling akhir supaya tidak tertutup:

```rust
impl hemo.Film for Promo {
    fn captions(film: Promo) -> Vec<str> { ["films/promo/assets/promo.srt"] }

    fn draw(film: Promo, mut f: hemo.Frame) {
        f.captions("films/promo/assets/promo.srt", hemo.Caption {})
    }
}
```

Waktunya dihitung dari awal film, juga di dalam `scene`. Baris panjang dipotong otomatis dan dibuat
seimbang. Ukuran, posisi, dan warnanya bisa diatur lewat `hemo.Caption`.

## Font

Font bawaan memakai font sistem (Segoe UI di Windows). Ganti dengan file TrueType lain lewat
`HEMO_FONT` dan `HEMO_FONT_BOLD`. Hasil render hanya identik antar komputer jika font-nya sama.

## Batasan saat ini

- Studio menampilkan film tanpa motion blur.
- Belum bisa memakai klip video sebagai bahan. GIF hanya tampil frame pertamanya.
- Foto HEIC dari iPhone harus diubah ke JPEG dulu.
- Opasitas grup diterapkan per bentuk, jadi bentuk yang bertumpuk terlihat tembus saat memudar.
- Teks hanya kiri ke kanan dan dipotong di spasi, tanpa ligatur atau emoji. Hanya font TrueType (`glyf`).
- Subtitle mengabaikan gaya dan posisi dari filenya, seperti miring atau warna.
- Blood masih pre-alpha, jadi versi compiler dikunci di `workspace.blood`.
