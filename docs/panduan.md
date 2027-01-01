# Panduan hemo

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

## Ekspor

```sh
blood build first_beat.main -o out/first-beat.exe

out/first-beat.exe -o out/first-beat.mp4              # seluruh film
out/first-beat.exe --still 100 -o out/frame.png       # satu frame
out/first-beat.exe -o out/halus.mp4 --blur 8          # dengan motion blur
out/first-beat.exe -o out/lagu.mp4 --audio lagu.mp3   # dengan audio
```

File keluaran yang sudah ada akan ditimpa.

## Font

Font bawaan memakai font sistem (Segoe UI di Windows). Ganti dengan file TrueType lain lewat
`HEMO_FONT` dan `HEMO_FONT_BOLD`. Hasil render hanya identik antar komputer jika font-nya sama.

## Batasan saat ini

- Studio menampilkan film tanpa motion blur.
- Belum bisa memakai gambar atau klip video sebagai bahan.
- Opasitas grup diterapkan per bentuk, jadi bentuk yang bertumpuk terlihat tembus saat memudar.
- Teks satu baris, kiri ke kanan, tanpa ligatur atau emoji. Hanya font TrueType (`glyf`).
- Blood masih pre-alpha, jadi versi compiler dikunci di `workspace.blood`.
