# Ikut menghidupkan hemo

Semua ukuran bantuan diterima: laporan bug, perbaikan kalimat, film contoh, sampai organ baru.

## Mulai

1. Fork repo ini, lalu clone hasil fork-mu.
2. Pasang Blood 0.0.30, Clang 16+, dan FFmpeg. Di Windows, tambah Visual Studio Build Tools.
3. Buat branch, misalnya `git switch -c subtitle`.
4. Kerjakan, periksa, lalu buka pull request ke `main`.

Untuk perubahan besar, buka issue dulu supaya arahnya disepakati sebelum kamu menulis banyak kode.

## Periksa sebelum mengirim

```sh
blood check
blood lint
blood test --engine native
```

Tidak mau memasang apa pun? `docker build --target test .` menjalankan pemeriksaan yang sama dengan
yang dijalankan otomatis di setiap pull request, kecuali `blood lint`.

## Taruh di organ yang tepat

| Perubahan | Folder |
|---|---|
| Waktu, frame, adegan | `engine/heart` |
| Gerak dan easing | `engine/muscle` |
| Bentuk, warna, gambar | `engine/skin` |
| Teks dan font | `engine/voice` |
| Studio | `engine/eye` |
| Ekspor dan baris perintah | `engine/vein` |
| Film contoh | `films/<nama-film>` |

## Aturan tubuh

- `draw` hanya boleh bergantung pada nomor frame: tanpa jam, angka acak sungguhan, atau sisa frame
  sebelumnya. Frame digambar paralel dan tidak berurutan.
- Perbaikan bug dan kemampuan baru disertai tes di file `*_tests.blood` di folder yang sama.
- Engine tetap tanpa browser dan tanpa GPU. Dependensi baru dibicarakan dulu di issue.
- Film contoh hanya memakai gambar, font, dan suara yang memang boleh kamu bagikan.

## Merilis (pemelihara)

Naikkan `version` di `engine/package.blood`, commit, lalu kirim tag dengan angka yang sama:

```sh
git tag v0.1.0
git push origin v0.1.0
```

Image Docker dan halaman rilisnya terbit otomatis setelah semua pemeriksaan lolos.

Dengan mengirim kontribusi, kamu setuju karyamu dibagikan di bawah [lisensi MIT](LICENSE).
