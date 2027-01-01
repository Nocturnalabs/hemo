# API hemo

| Remotion | hemo |
|---|---|
| `<Composition>` | `impl hemo.Film` dan `hemo.Reel { w, h, fps, frames }` |
| `useCurrentFrame()` | `f.now` (dimulai lagi dari 0 di tiap sequence) |
| `<Sequence from durationInFrames>` | `f.sequence(from, len) { mut s => ... }` |
| `<Sequence name="...">` | `f.scene("nama", from, len) { mut s => ... }` |
| `interpolate()` dengan clamp | `hemo.interpolate(t, t0, t1, a, b)` |
| `interpolate()` dengan easing | `hemo.ease(t, t0, t1, a, b, motion.Ease.glide())` |
| `spring()` | `hemo.spring(now, fps, start, seconds, bounce)` |
| `random(seed)` | `hemo.random(seed)` |
| `<Img src>` | `f.image(file, x, y, w, h, hemo.Look { ... })`, dengan file terdaftar di `pictures` |
| `parseSrt()` dan komponen caption | `f.captions(file, hemo.Caption { ... })`, dengan file terdaftar di `captions` |
| CSS `transform` dan `opacity` | `f.group(hemo.Pose { x, y, scale, rotate, alpha }) { mut g => ... }` |
| SVG `stroke-dashoffset` | `f.canvas.stroke(path, width, paint, from, to)` |
| `npx remotion still` | `--still N` |
| `npx remotion studio` | `.\studio.ps1 nama_film` atau `--studio` |

Timeline studio menampilkan `sequence` dan `scene` terluar yang dipanggil saat frame 0 digambar.
Panggil semuanya tanpa syarat `if`, supaya tidak ada yang hilang dari timeline.

## Menggambar

- `f.canvas.clear(color)` mengisi seluruh layar.
- `f.canvas.fill(path, paint)` mengisi bentuk. `Path.rect`, `Path.circle`, atau rangkai sendiri
  dengan `move_to`, `line_to`, `quad_to`, `cubic_to`, dan `close`.
- `f.image(file, x, y, w, h, look)` menggambar foto atau logo ke dalam kotak. `hemo.Look` berisi
  `fit` (`.Cover` memenuhi kotak, `.Contain` menampilkan semuanya), `corner`, `zoom`, `focus_x`, dan
  `focus_y`. `f.image_size(file)` memberi ukuran aslinya.
- `f.glow { mut g => ... }` menggambar dengan cahaya aditif.
- `Paint` bisa `.Solid(color)`, `.Linear { from, to, a, b }`, atau `.Radial { center, radius, a, b }`.
- `f.text(words, x, y, type, paint)` menaruh garis dasar teks di `y`.
- `f.text_block(words, x, y, width, type, paint)` memotong teks otomatis selebar `width` dan memberi
  jumlah barisnya. Jarak baris diatur lewat `leading` di `hemo.Type`.
- `f.captions(file, look)` menampilkan subtitle SRT atau WebVTT sesuai waktu film. `hemo.Caption`
  berisi `size`, `bottom`, `width`, `weight`, `color`, dan `back`.
- `f.text_each(words, x, y, type, paint) { i => Pose { ... } }` menggerakkan tiap huruf.

## Aturan penting

`draw` tidak boleh bergantung pada jam, angka acak sungguhan, atau frame sebelumnya. Frame dirender
paralel dan tidak berurutan, jadi semua gerak harus dihitung dari `f.now`.
