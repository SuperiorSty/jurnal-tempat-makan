# Design Guide: Jurnal Tempat Makan

Sumber kebenaran visual: file Figma `QpBrs5DedBbstLJBrdA5Qu`. Semua angka di dokumen ini diambil langsung dari properti node Figma lewat MCP pada 26 Desember 2026.

- Aplikasi: Android Flutter, light mode, bahasa Indonesia.
- Halaman `UI Screens - Android (360×800)` (node `0:1`): 5 frame layar, semuanya 360×800.
- Halaman `Design Tokens & Komponen` (node `2:2`): color variables, metrics, text styles, effect styles, dan komponen.
- Kode Flutter belum diubah ke dokumen ini. Lihat bagian 5.

Notasi: `14/19` artinya font size 14px dan line height 19px; `ls` artinya letter spacing dalam px; `weight` memakai angka (400 Regular, 500 Medium, 600 SemiBold, 700 Bold). Padding dan gap ditulis dalam dp dengan urutan atas kanan bawah kiri (T R B L) bila empat angka.

## 1. Page "Design Tokens & Komponen" (node 2:2)

Latar halaman `#F5F5F5`. Judul halaman (node `5:2`) memakai Heading/Page 20/26 `#18181B`.

Bagian `Section / Color Tokens` (node `5:3`): 910×278, vertikal, gap 16, padding 24 24 24 24, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside, clip. Judul "Color Tokens" memakai Heading/Section 15/20 `#18181B`. `Swatch Row` (node `5:5`): 860×192, horizontal wrap, gap 12. Tiap swatch 112×96, vertikal, gap 6: kotak 112×54 radius 12 border `#EBECEF` 1 inside, nama warna Caption/Meta 12/16 `#18181B`, hex Caption/Small 11/14 `#6B7280`.

### 1.1 Variable warna (collection "Color Tokens", 19 variabel)

| Variable | Hex | Label swatch | Pemakaian di file |
|---|---|---|---|
| `bg/canvas` | `#F6F7F9` | Canvas BG | Latar 5 frame, Input Box komentar |
| `bg/surface` | `#FFFFFF` | Surface | Kartu, header, bottom nav, input, tombol outlined, comment bar |
| `bg/subtle` | `#F3F4F6` | (tanpa swatch) | Back Button, Comment Pill, Ganti Foto Btn, Edit Btn |
| `bg/disabled` | `#F4F4F5` | (tanpa swatch) | Tombol Disabled |
| `border/card` | `#EBECEF` | Card Border | Border kartu, garis bawah header, garis atas bottom nav, divider, stroke avatar |
| `border/input` | `#E5E7EB` | Input Border | Border input/textarea, tombol outlined, dashed preview, progress track, bintang kosong |
| `pastel/blue` | `#EAF3FB` | Pastel Blue | Badge Kopi Tukies, Count Pill, GPS Status Card, Icon Circle, avatar N, Stat Total Postingan |
| `pastel/cream` | `#FDF6EC` | Pastel Cream | Badge Warung Nasi Campur Bali, Tips Card, avatar B |
| `pastel/peach` | `#FDEEEB` | Pastel Peach | Badge Sate Babi Bawah Pohon, Like Active Pill, Hapus Btn, Stat Total Like |
| `text/primary` | `#18181B` | Primary / CTA | Teks utama, ikon, judul, progress fill |
| `text/secondary` | `#6B7280` | Text Sec | Teks sekunder, meta, deskripsi, email, label statistik |
| `text/muted` | `#9CA3AF` | Text Muted | Placeholder input, label dan ikon nav nonaktif, teks tombol disabled |
| `text/inverse` | `#FFFFFF` | (tanpa swatch) | Teks dan ikon di atas `#18181B` |
| `action/primary` | `#18181B` | (pakai swatch Primary / CTA) | Fill tombol Primary, CTA, chip Maps, Send Button |
| `accent/rating` | `#F59E0B` | Rating Gold | Bintang rating |
| `accent/like` | `#EF4444` | Like Red | Ikon heart |
| `accent/danger` | `#DC2626` | Danger Red | Teks dan ikon Hapus, teks Like aktif |
| `accent/success` | `#16A34A` | (tanpa swatch) | Lingkaran ikon cek GPS |
| `nav/indicator` | `#E4E4E7` | (tanpa swatch) | Pill indikator tab aktif |

### 1.2 Metrics (collection "Metrics", 11 variabel)

| Variable | Nilai | Pemakaian di file |
|---|---|---|
| `spacing/xs` | 4 | Gap ikon dan teks Edit/Hapus, gap ikon dan teks Ganti |
| `spacing/sm` | 8 | Gap tab nav, gap tombol GPS, gap bintang, gap grid baris Profil |
| `spacing/md` | 12 | Padding horizontal kartu, gap grid Profil, gap antar section, gap Step 2 |
| `spacing/lg` | 16 | Padding horizontal layar |
| `spacing/xl` | 20 | Padding horizontal tombol Primary dan Disabled |
| `spacing/2xl` | 24 | Padding Section Color Tokens di halaman docs |
| `radius/xs` | 6 | Tidak dipakai di 5 frame maupun komponen |
| `radius/sm` | 8 | Photo Thumbnail Langkah 2, tombol Edit/Hapus |
| `radius/md` | 12 | Input, textarea, tombol, foto kartu, Info Card, Tips Card, GPS Status Card, Thumbnail Preview Card |
| `radius/lg` | 16 | Kartu, Hero Photo Detail, preview foto Langkah 1 |
| `radius/pill` | 999 | Badge, chip, pill, Back Button, indicator nav, input komentar, Send Button |

### 1.3 Text styles (Plus Jakarta Sans, 11 local styles)

| Style | Weight | Size / line height | Letter spacing | Pemakaian di frame |
|---|---|---|---|---|
| Heading/Page | Bold 700 | 20/26 | -0.3 | Angka statistik Profil, judul halaman docs |
| Heading/Place | Bold 700 | 18/24 | -0.25 | Judul header Beranda, "Profil", "@dika.makan" |
| Heading/Section | Bold 700 | 15/20 | -0.15 | Semua judul section dan header layar selain Beranda/Profil |
| Title/Card | SemiBold 600 | 14/19 | -0.1 | Nama tempat kartu (master dan Beranda), "Belum ada foto dipilih" |
| Body/Regular | Regular 400 | 13/19 | 0 | Deskripsi Detail Post, isi input dan textarea |
| Body/Medium | Medium 500 | 13/19 | 0 | Tidak muncul di 5 frame |
| Caption/Meta | Medium 500 | 12/16 | 0 | Label input, meta, username, email, nilai rating, jumlah like, teks pill |
| Caption/Small | Medium 500 | 11/14 | 0 | Snippet kartu, username carousel, Ganti, teks Tips, teks komentar, penanda state |
| Label/Button | SemiBold 600 | 14/18 | 0 | Kamera, Galeri, Lanjut, Posting Rekomendasi, Ambil Lokasi GPS, Logout |
| Label/Pill | SemiBold 600 | 11/14 | 0 | Badge rating, Maps, Buka di Maps |
| Label/Nav | SemiBold 600 | 11/14 | +0.1 | Label tab aktif |

Font family: Plus Jakarta Sans, weight 400, 500, 600, 700. Font ini belum di-bundle di proyek Flutter saat ini.

### 1.4 Effect styles

| Style | Efek | Pemakaian |
|---|---|---|
| Elevation/Card | Drop shadow 0 2 blur 8, `#18181B` 4%, spread 0 | Card/Carousel Vertical, Card/Feed Horizontal, Profile Info Card, dan 5 frame layar |
| Elevation/Floating | Drop shadow 0 4 blur 14, `#18181B` 8%, spread 0 | Terdefinisi, tidak dipakai di frame maupun komponen |

Tidak ada gradient fill, layer blur, background blur, glassmorphism, blend mode, atau opacity layer di bawah 1 di seluruh file. Semua fill berupa solid atau image.

### 1.5 Komponen (page 2:2)

#### Android / Status Bar (node 5:58)

- 360×28, horizontal, space-between, center, gap 0, padding 0 18 0 18, fill `#FFFFFF`.
- Jam "13:36": Caption/Meta 12/16 `#18181B`.
- Grup ikon 56×18, horizontal, gap 6, center: Signal, Wifi, Battery 13×13 dan 18×18, warna `#18181B` (stroke 1.15 sampai 1.38).
- Chrome sistem Android, bukan komponen UI aplikasi.

#### Android / System Nav Bar (node 5:75)

- 360×34, horizontal, space-evenly, center, fill `#FFFFFF`.
- Tiga ikon 15×15 (Back, Home, Recents), stroke `#71717A` 1.35.
- Chrome sistem Android. Alternatifnya `Android / Gesture Bar` (node `5:82`): 360×22, fill `#FFFFFF`, handle 108×4 radius 999 `#18181B` di tengah.

#### Bottom Nav / Material 3 (component set node 5:138)

- Satu komponen 360×66, horizontal, space-around, center, gap 0, padding 8 12 8 12, fill `#FFFFFF`, garis atas `#EBECEF` 1 inside.
- Varian: `Active=Beranda`, `Active=Tambah`, `Active=Profil`. Hanya state aktif yang berubah; tab lain memakai gaya nonaktif.
- Tiap tab: vertikal, gap 4, center, lebar fill (111.33 pada frame 360).
- Indicator: 56×28, radius 999. Aktif fill `#E4E4E7`; nonaktif tanpa fill.
- Ikon: 20×20. Aktif filled `#18181B`; nonaktif outline `#9CA3AF` stroke 1.8.
- Label aktif: Label/Nav SemiBold 600 11/14 ls +0.1 `#18181B`. Label nonaktif: Caption/Small Medium 500 11/14 `#9CA3AF`.
- Label tab: "Beranda", "Tambah", "Profil". Ikon Tambah aktif berupa bidang plus `#18181B` dengan garis plus putih 2.
- Di 4 frame (01, 03, 04, 05) bottom nav berada di y=699, 358×66, dengan garis atas 1px `#EBECEF`.

#### Button (component set node 5:147)

| Varian | Ukuran | Layout | Radius | Fill / border | Teks |
|---|---|---|---|---|---|
| Primary | 220×48 (di frame: fill, 326×48) | Horizontal, center, gap 6, padding 0 20 0 20 | 12 | `#18181B` | `#FFFFFF`, Label/Button 14/18 |
| Outlined | 220×46 | Horizontal, center, gap 6, padding 0 16 0 16 | 12 | `#FFFFFF`, border `#E5E7EB` 1 inside | `#18181B`, Label/Button 14/18 |
| Disabled | 220×48 (di frame: fill, 326×48) | Horizontal, center, gap 6, padding 0 20 0 20 | 12 | `#F4F4F5`, border `#E5E7EB` 1 inside | `#9CA3AF`, Label/Button 14/18 |
| Pill Dark | HUG×28 (contoh 53×28) | Horizontal, center, gap 6, padding 0 12 0 12 | 999 | `#18181B` | `#FFFFFF`, Label/Pill 11/14; label contoh "Maps", tanpa ikon |

#### Badge / Rating (node 5:148)

- HUG×22 (contoh 49×22), horizontal, center, gap 3, padding 4 8 4 8, radius 999, fill `#FDF6EC`.
- Bintang 12×12 `#F59E0B`; teks rating Label/Pill 11/14 `#18181B`.
- Instance di Beranda memakai fill berbeda: `#FDF6EC`, `#EAF3FB`, `#FDEEEB`.

#### Card / Carousel Vertical (node 5:152)

- 168×171, vertikal, gap 8, padding 8 8 10 8, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside, Elevation/Card (0 2 blur 8 `#18181B` 4%).
- Photo Container 150×108 (rasio 25:18), radius 12, image, clip. Rating Badge 49×22 di kanan atas (x=92, y=8 di dalam foto).
- Info: lebar fill, vertikal, gap 2, padding 0 2 0 2, clip.
- Place Name: SemiBold 600, master 14/19 ls -0.1, di instance Beranda 12.5/19 ls -0.1, `#18181B`, maksimal 1 baris, ellipsis.
- Username: Medium 500 11/14 `#6B7280`.

#### Card / Feed Horizontal (node 5:161)

- Master 328×101; di Beranda 326×101 (fill container).
- Horizontal, gap 12, padding 8 12 8 10, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside, Elevation/Card.
- Photo 78×78, radius 12, image.
- Content: fill, vertikal, gap 6, clip.
- Text Group: gap 2. Place Name SemiBold 600 14/19 ls -0.1 `#18181B`, maksimal 1 baris, ellipsis. Review Snippet Medium 500 11/14 `#6B7280`, maksimal 2 baris, ellipsis.
- Meta Row: horizontal, space-between, center, tinggi 28.
  - Stats: horizontal, gap 10, center.
  - Rating: horizontal, gap 3, center. Bintang 13×13 `#F59E0B`; angka Medium 500 12/16 `#18181B`.
  - Likes: horizontal, gap 3, center. Heart 13×13 `#EF4444`; angka Medium 500 12/16 `#6B7280`.
  - Maps Pill: instance Pill Dark, 53×28, radius 999, fill `#18181B`, teks "Maps" `#FFFFFF` Label/Pill 11/14. Tanpa ikon.

#### Card / Stat (node 5:179)

- Master 158×76, vertikal, gap 4, padding 14 12 14 12, center, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside. Nilai contoh "12" pada master: Heading/Page 20/26 ls -0.3 `#18181B`; label Caption/Meta 12/16 `#6B7280`.
- Di Profil menjadi 157×66, gap 2, padding 10 12 10 12, fill pastel: `#EAF3FB` untuk Total Postingan, `#FDEEEB` untuk Total Like. Tanpa shadow.

#### Card / Profile Post (node 5:182)

- Master 158×148; di Profil 157×148. Vertikal, gap 6, padding 6 6 8 6, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside. Tanpa shadow.
- Photo: master 144×80, di Profil 143×80, radius 12, image.
- Place Name: Medium 500 12/16 `#18181B`, maksimal 1 baris, ellipsis.
- Actions: horizontal, gap 6, tinggi 24, clip.
  - Edit Btn: fill, horizontal, center, gap 4, padding 5 6 5 6, radius 8, fill `#F3F4F6`. Ikon pensil 12×12 stroke `#18181B` 1.167; teks "Edit" Medium 500 11/14 `#18181B`.
  - Hapus Btn: fill, horizontal, center, gap 4, padding 5 6 5 6, radius 8, fill `#FDEEEB`. Ikon tempat sampah 12×12 stroke `#DC2626` 1.108; teks "Hapus" Medium 500 11/14 `#DC2626`.

#### Input / Field (node 5:195)

- 328×67 (di Langkah 2: fill, 326×67), vertikal, gap 6.
- Label: Caption/Meta 12/16 `#18181B`.
- Input Box: 328×45 (di Langkah 2: fill, 326×45), horizontal, center, gap 0, padding 12 14 12 14, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside, clip.
- Teks: Body/Regular 13/19. Placeholder `#9CA3AF` (contoh "Contoh: Kopi Tukies Ubud" di master); nilai terisi `#18181B` (contoh "Kopi Tukies Ubud" di Langkah 2).

### 1.6 Frame presentasi komponen di page tokens

- `Bottom Nav / Material 3` (node `5:138`): container 394×264, fill `#FFFFFF`, border dashed `#EBECEF` 1, dash 6/4, radius 12, padding 16 16 16 16, gap 16. Isi 3 komponen 360×66.
- `Button` (node `5:147`): container 254×240, fill `#FFFFFF`, border dashed `#EBECEF` 1, dash 6/4, radius 12, padding 16 16 16 16, gap 12. Isi 4 varian.
- Komponen lain diletakkan langsung di kanvas halaman: Status Bar, System Nav Bar, Gesture Bar, Badge/Rating, Card/Carousel Vertical, Card/Feed Horizontal, Card/Stat, Card/Profile Post, Input/Field.

## 2. Frame di page "UI Screens - Android (360×800)" (node 0:1)

Latar halaman `#E5E5E5`. Berlaku untuk kelima frame:

- Ukuran 360×800, radius 24, fill `#F6F7F9`, border `#EBECEF` 1 inside, Elevation/Card (0 2 blur 8 `#18181B` 4%), clip. Radius 24, border, dan shadow ini adalah gaya frame/artboard di Figma, bukan chrome aplikasi.
- Status Bar 358×28 di atas (y=1) dan System Nav Bar 358×34 di bawah (y=765). Di Flutter, area ini ditangani sistem; jangan digambar manual.
- Bottom Nav 358×66 di y=699 tampil di frame 01, 03, 04, 05. Frame 02 tidak memakai bottom nav dan memakai Comment Input Bar 358×62 di y=703.

### 2.1 01 Beranda (Feed) (node 6:3)

**Header** 358×56, horizontal, space-between, center, gap 10, padding 0 16 0 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside.

- Kiri: "Jurnal Tempat Makan", Bold 700 18/24 ls -0.25 `#18181B`.
- Kanan: Profile Avatar 34×34, ellipse, image, stroke `#EBECEF` 1.5 inside.

**Feed Content** 358×614, vertikal, gap 14, padding 12 0 12 0, clip.

- Section "Terbaru di Sekitar" 358×201, vertikal, gap 10.
  - Section Header 358×20, horizontal, space-between, center, padding 0 16 0 16. Kiri: Heading/Section "Terbaru di Sekitar" 15/20 ls -0.15 `#18181B`. Kanan: "Geser →" Medium 500 11/14 `#6B7280`.
  - Carousel Row 358×171, horizontal, gap 12, padding 0 16 0 16, clip. Tiga kartu `Card / Carousel Vertical` 168×171 di x=16, 196, 376 (scroll horizontal):
    1. Warung Nasi Campur Bali, rating 4.9, badge fill `#FDF6EC`, `@dika.makan`.
    2. Kopi Tukies, rating 4.8, badge fill `#EAF3FB`, `@nadia.sari`.
    3. Sate Babi Bawah Pohon, rating 4.8, badge fill `#FDEEEB`, `@bagas.kuliner`.
  - Nama tempat di ketiga instance: 12.5/19 ls -0.1 (lihat 4.1).
- Section "Semua Rekomendasi" 358×464, vertikal, gap 10, padding 0 16 0 16, clip.
  - Section Header 326×20, horizontal, space-between, center. Kiri: Heading/Section "Semua Rekomendasi". Kanan: Count Pill 64×20, horizontal, padding 3 8 3 8, radius 999, fill `#EAF3FB`, teks "4 tempat" Medium 500 11/14 `#18181B`.
  - Empat kartu `Card / Feed Horizontal` 326×101, disusun vertikal dengan gap 10 (y=30, 141, 252, 363):

| Nama | Rating | Like | Snippet |
|---|---|---|---|
| Bakmi GM Renon | 4.7 | 24 | Mie kenyal, pangsit gorengnya renyah banget buat makan siang. |
| Warung Nasi Campur Bali | 4.9 | 38 | Ayam suwir & sambal matahnya segar, sate lilitnya juara. |
| Sate Babi Bawah Pohon | 4.8 | 31 | Bumbu manis gurih meresap, paling pas dinikmati bareng lontong. |
| Kopi Tukies | 4.8 | 19 | Es kopi kelapa segar dengan scoop es krim kelapa asli. |

- Catatan frame: Feed Content hanya 614px dan clip, sehingga kartu ke-4 (mulai y=675 layar) tertutup bottom nav di frame 800px. Di aplikasi, feed harus dapat di-scroll agar semua kartu terlihat.
- Bottom Nav: `Active=Beranda`. System Nav Bar.

### 2.2 02 Detail Post (node 6:165)

**Header** 358×52, horizontal, align kiri/center, gap 10, padding 0 16 0 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside.

- Back Button 32×32, radius 999, fill `#F3F4F6`, ikon kembali 18×18 stroke `#18181B` 2.
- Judul "Detail Rekomendasi": Heading/Section 15/20 ls -0.15 `#18181B`.

**Detail Content** 358×622, vertikal, gap 12, padding 14 16 14 16, fill `#FFFFFF`, grow, clip (area scroll).

1. **Hero Photo** 326×246 (4:3), radius 16, image.
2. **Place Info Row** 326×41, horizontal, space-between, center, gap 14.
   - Meta Col: fill, vertikal, gap 4.
     - Nama "Warung Nasi Campur Bali": Bold 700 16/21 ls -0.25 `#18181B` (ukuran ini bukan local style; lihat 4.2).
     - Sub Meta: horizontal, gap 6, center. Bintang 14×14 `#F59E0B`; "4.9" Medium 500 12/16 `#18181B`; "•" Medium 500 12/16 `#9CA3AF`; "@dika.makan" Medium 500 12/16 `#6B7280`.
   - Buka di Maps Pill 112×30, horizontal, center, gap 5, padding 8 12 8 12, radius 999, fill `#18181B`, clip. Ikon pin 13×13 stroke `#FFFFFF` 1.167; teks "Buka di Maps" Label/Pill 11/14 `#FFFFFF`.
3. **Interaction Row** 209×28, horizontal, gap 8, clip.
   - Like Active Pill 91×28, horizontal, center, gap 6, padding 6 12 6 12, radius 999, fill `#FDEEEB`, clip. Heart 15×15 fill `#EF4444`; teks "38 Suka" Medium 500 12/16 `#DC2626`.
   - Comment Pill 110×28, horizontal, center, gap 6, padding 6 12 6 12, radius 999, fill `#F3F4F6`, clip. Ikon komentar 14×14 stroke `#18181B` 1.267; teks "2 Komentar" Medium 500 12/16 `#18181B`.
4. **Deskripsi** 326×95: Body/Regular 13/19 `#6B7280`. Contoh teks: "Sambal matahnya segar banget dengan aroma sereh dan jeruk limau yang pas. Ayam suwir bumbunya meresap, sate lilitnya juga lembut. Suasana warung bersih dan cocok buat makan siang santai bareng teman."
5. **Divider** 326×1, fill `#EBECEF`.
6. **Komentar Section** 326×104, vertikal, gap 10, clip.
   - Judul "Komentar": Heading/Section 15/20 ls -0.15 `#18181B`.
   - Dua item komentar 326×32, horizontal, gap 10, jarak antar item 10.
     - Initial Avatar 30×30, radius 999, center. Fill `#EAF3FB` (huruf "N") dan `#FDF6EC` (huruf "B"). Huruf awal Medium 500 12/16 `#18181B`.
     - Comment Text: fill, vertikal, gap 2. Username Medium 500 12/16 `#18181B`; isi Medium 500 11/14 `#6B7280`.
     - Contoh: `@nadia.sari` dengan "Setuju! Sate lilitnya wajib dicoba kalau mampir pagi."; `@bagas.kuliner` dengan "Antreannya lumayan jam 12, tapi worth it banget."

**Comment Input Bar** 358×62, horizontal, center, gap 8, padding 10 16 10 16, fill `#FFFFFF`, garis atas `#EBECEF` 1 inside, clip.

- Input Box: fill, tinggi 41, horizontal, center, padding 10 14 10 14, radius 999, fill `#F6F7F9`, border `#E5E7EB` 1 inside, clip. Placeholder "Tulis komentar..." Body/Regular 13/19 `#9CA3AF`.
- Send Button 38×38, radius 999, fill `#18181B`, center, clip. Ikon kirim 16×16 stroke `#FFFFFF` 1.5.

Tanpa Bottom Nav. System Nav Bar di bawah.

### 2.3 03 Tambah (Langkah 1: Pilih Foto) (node 6:244)

**Header** 358×52, horizontal, align kiri/center, gap 10, padding 0 16 0 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside. Judul "Tambah Rekomendasi" Heading/Section 15/20 ls -0.15 `#18181B`. Tanpa tombol kembali.

**Step Progress** 358×53, vertikal, gap 8, padding 12 16 12 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside, clip.

- Label Row 326×16, horizontal, space-between, center. Kiri: "Langkah 1 dari 2" Medium 500 12/16 `#18181B`. Kanan: "Pilih Foto Makanan" Medium 500 11/14 `#6B7280`.
- Progress Track 326×4, radius 999, fill `#E5E7EB`, clip. Progress Fill 164×4 (50%), radius 999, fill `#18181B`.

**Step 1 Content** 358×565, vertikal, gap 12, padding 14 16 14 16, clip.

1. **Empty Photo Preview** 326×226, vertikal, center, gap 8, radius 16, fill `#FFFFFF`, border dashed `#E5E7EB` 1.5 inside, dash 6/5, clip.
   - Icon Circle 54×54, radius 999, fill `#EAF3FB`, center. Ikon kamera 24×24 stroke `#18181B` 1.5.
   - "Belum ada foto dipilih": SemiBold 600 14/19 ls -0.1 `#18181B`.
   - "Ambil foto baru atau pilih dari galeri": Medium 500 11/14 `#6B7280`.
2. **Source Buttons** 326×46, horizontal, gap 12, clip. Dua tombol fill 157×46, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside, horizontal, center, gap 8: ikon 18×18 stroke `#18181B` 1.5 dan label Label/Button 14/18 `#18181B`.
   - Kamera: ikon kamera, label "Kamera".
   - Galeri: ikon galeri, label "Galeri".
3. **Tips Card** 326×48, horizontal, gap 8, padding 10 12 10 12, radius 12, fill `#FDF6EC`, clip. Teks Medium 500 11/14 `#18181B`: "Tips: Gunakan cahaya natural agar warna makanan terlihat lebih segar dan akurat."
4. **Lanjut States** 326×148, vertikal, gap 8. Blok ini adalah spesifikasi dua state dalam satu frame; aplikasi hanya menampilkan satu state.
   - Anotasi "State Disabled, belum ada foto": Medium 500 11/14 `#6B7280`.
   - Tombol Disabled 326×48, horizontal, center, gap 6, padding 0 20 0 20, radius 12, fill `#F4F4F5`, border `#E5E7EB` 1 inside, label "Lanjut" Label/Button 14/18 `#9CA3AF`.
   - Anotasi "State Aktif, foto sudah dipilih": Medium 500 11/14 `#6B7280`.
   - Tombol Aktif 326×48, horizontal, center, gap 6, padding 0 20 0 20, radius 12, fill `#18181B`, label "Lanjut" Label/Button 14/18 `#FFFFFF`.

Bottom Nav: `Active=Tambah`. System Nav Bar.

### 2.4 04 Tambah (Langkah 2: Detail & Lokasi) (node 6:326)

**Header** 358×52, horizontal, align kiri/center, gap 10, padding 0 16 0 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside.

- Back Button 32×32, radius 999, fill `#F3F4F6`, ikon kembali 18×18 stroke `#18181B` 2.
- Judul "Tambah Rekomendasi": Heading/Section 15/20 ls -0.15 `#18181B`.

**Step Progress** 358×53, vertikal, gap 8, padding 12 16 12 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside, clip.

- Label Row 326×16, horizontal, space-between, center. Kiri: "Langkah 2 dari 2" Medium 500 12/16 `#18181B`. Kanan: "Detail & Lokasi" Medium 500 11/14 `#6B7280`.
- Progress Track 326×4, radius 999, fill `#E5E7EB`, clip. Progress Fill 328×4 (100%; di Figma 2px lebih lebar dari track), radius 999, fill `#18181B`.

**Step 2 Content** 358×565, vertikal, gap 11, padding 14 16 14 16, clip.

1. **Thumbnail Preview Card** 326×63, horizontal, center, gap 10, padding 8 12 8 8, radius 12, fill `#FFFFFF`, border `#EBECEF` 1 inside, clip.
   - Photo Thumbnail 60×45 (4:3), radius 8, image.
   - Thumb Info: fill, vertikal, gap 2, clip. "Foto makanan siap" Medium 500 12/16 `#18181B`; "Kopi Tukies · 4:3" Medium 500 11/14 `#6B7280`.
   - Ganti Foto Btn 65×26, horizontal, center, gap 4, padding 6 10 6 10, radius 999, fill `#F3F4F6`, clip. Ikon refresh 12×12 stroke `#18181B` 1.083; teks "Ganti" Medium 500 11/14 `#18181B`.
2. **Input Nama Tempat** (instance Input/Field) 326×67, vertikal, gap 6.
   - Label "Nama Tempat": Caption/Meta 12/16 `#18181B`.
   - Input Box 326×45, padding 12 14 12 14, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside. Nilai contoh "Kopi Tukies Ubud": Body/Regular 13/19 `#18181B`.
3. **Input Rating** 326×68, vertikal, gap 6, clip.
   - Label "Rating (1–5)": Caption/Meta 12/16 `#18181B`.
   - Star Picker 326×46, horizontal, space-between, center, padding 10 14 10 14, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside, clip.
   - Stars: horizontal, gap 8. Lima bintang 24×24 (glyph ±19.1×18.16 di x=2, y=2). Bintang 1 sampai 4 terisi `#F59E0B`; bintang 5 kosong `#E5E7EB`.
   - Teks bantuan di kanan: "4 / 5 · Enak banget" Medium 500 12/16 `#6B7280`.
4. **Input Review Singkat** 326×100, vertikal, gap 6, clip.
   - Label "Review Singkat": Caption/Meta 12/16 `#18181B`.
   - Textarea 326×78, vertikal, padding 12 14 12 14, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside, clip. Teks Body/Regular 13/19 `#18181B`, contoh: "Es kopi kelapa dingin dengan es krim kelapa asli, tempatnya teduh dan nyaman buat santai sore."
5. **GPS Section** (alur aplikasi, menggantikan tombol besar "Ambil Lokasi GPS" di Figma): satu GPS Status Card, horizontal, center, gap 8, padding 8 8 8 12, min tinggi 44, radius 12, fill `#EAF3FB`, clip.
   - Loading: spinner kecil 18×18 `#18181B` + "Mengambil lokasi GPS..." Medium 500 12/16 `#18181B`.
   - Berhasil: ikon cek 16×16 (lingkaran `#16A34A` dengan centang putih) + "Lokasi berhasil diambil" + baris koordinat `lat, lng` 11/14 `#6B7280` (tanpa nama daerah) + tombol teks "Perbarui" di kanan dengan area tap minimal 44dp.
   - Gagal: ikon error 16×16 `#DC2626` + "Lokasi belum didapat" + pesan singkat + tombol teks "Coba Lagi" di kanan dengan area tap minimal 44dp.
6. **CTA "Posting Rekomendasi"** (instance Button Primary) 326×48, horizontal, center, gap 6, padding 0 20 0 20, radius 12, fill `#18181B`, label `#FFFFFF` Label/Button 14/18. Tanpa ikon, tanpa gradasi.

Bottom Nav: `Active=Tambah`. System Nav Bar.

### 2.5 05 Profil (node 6:432)

**Header** 358×54, horizontal, align kiri/center, gap 10, padding 0 16 0 16, fill `#FFFFFF`, garis bawah `#EBECEF` 1 inside, clip. Judul "Profil": Bold 700 18/24 ls -0.25 `#18181B`.

**Profile Content** 358×616, vertikal, gap 12, padding 12 16 12 16, grow, clip.

1. **Profile Info Card** 326×70, horizontal, center, gap 14, padding 10 12 10 12, radius 16, fill `#FFFFFF`, border `#EBECEF` 1 inside, Elevation/Card, clip.
   - Avatar 48×48, ellipse, image, stroke `#EBECEF` 1.5 inside.
   - User Info: fill, vertikal, gap 2, clip. "@dika.makan" Bold 700 18/24 ls -0.25 `#18181B`; "dika.pratama@gmail.com" Medium 500 12/16 `#6B7280`.
2. **Stats Row** 326×66, horizontal, gap 12, clip. Dua instance `Card / Stat` fill (157×66), vertikal, gap 2, padding 10 12 10 12, center, radius 16, border `#EBECEF` 1 inside:
   - Total Postingan: fill `#EAF3FB`, nilai "12" Heading/Page 20/26 ls -0.3 `#18181B`, label "Total Postingan" Medium 500 12/16 `#6B7280`.
   - Total Like: fill `#FDEEEB`, nilai "112", label "Total Like".
3. **Section / Postingan Saya** 326×332, vertikal, gap 8, clip.
   - Section Header 326×20, horizontal, space-between, center. Kiri: Heading/Section "Postingan Saya" 15/20 ls -0.15 `#18181B`. Kanan: "4 terbaru" Medium 500 11/14 `#6B7280`.
   - Dua baris grid 326×148, horizontal, gap 12, clip; jarak antar baris 8. Tiap baris berisi dua `Card / Profile Post` fill (157×148), gap 12.
   - Detail kartu di frame: Photo 143×80 radius 12; Place Name Medium 500 12/16 `#18181B` maksimal 1 baris ellipsis; Actions 143×24 horizontal gap 6: Edit 68.5×24 (padding 5 6 5 6, radius 8, fill `#F3F4F6`, ikon 12×12 stroke `#18181B` 1.167, teks "Edit" Medium 500 11/14 `#18181B`) dan Hapus 68.5×24 (padding 5 6 5 6, radius 8, fill `#FDEEEB`, ikon 12×12 stroke `#DC2626` 1.108, teks "Hapus" Medium 500 11/14 `#DC2626`).
   - Urutan contoh di Figma: baris 1 Warung Nasi Campur Bali, Kopi Tukies; baris 2 Bakmi GM Renon, Sate Babi Bawah Pohon.
4. **Spacer** fill, grow 1 (32px pada tinggi 800).
5. **Logout Button** 326×44, horizontal, center, gap 8, padding 0, radius 12, fill `#FFFFFF`, border `#E5E7EB` 1 inside, clip. Ikon logout 18×18 stroke `#18181B` 1.5; teks "Logout" Label/Button 14/18 `#18181B` (netral, bukan merah).

Bottom Nav: `Active=Profil`. System Nav Bar.

## 3. Aturan aplikasi yang disepakati (mengikat)

Aturan berikut berlaku di atas mock Figma. Jika contoh di Figma bertentangan, aturan ini yang dipakai.

1. **Target Android 360–412dp.** Frame 360×800 adalah acuan dasar. Semua elemen lebar memakai Fill Container (kartu feed, grid Profil, input, CTA, header); kartu carousel tetap 168×171; padding layar 16. Uji minimal di lebar 360dp dan 412dp.
2. **GPS otomatis di Langkah 2, tanpa geocoding nama daerah.** Saat menekan "Lanjut" di Langkah 1, aplikasi memeriksa layanan GPS dan izin lokasi. Jika GPS mati, tampil dialog "Aktifkan Lokasi" dengan tombol "Buka Pengaturan" (`Geolocator.openLocationSettings()`) dan "Batal"; jika izin ditolak permanen, tampil dialog yang membuka pengaturan aplikasi (`Geolocator.openAppSettings()`). Pengguna tetap di Langkah 1 sampai GPS aktif dan izin diberikan. Jika GPS aktif dan izin diberikan, aplikasi masuk ke Langkah 2 dan mengambil koordinat otomatis. Tidak ada tombol besar "Ambil Lokasi GPS". UI hanya menampilkan koordinat, contoh `-8.5069, 115.2625`; bagian "Ubud, Bali" pada contoh Figma tidak dipakai karena berasal dari geocoding. Tombol teks "Perbarui" dan "Coba Lagi" di kartu status dipakai untuk mengambil ulang lokasi.
3. **Tanpa Ask AI, tanpa harga, tanpa UUID.** Tidak ada fitur Ask AI, tidak ada informasi harga, dan UUID user tidak pernah ditampilkan di layar mana pun. Identitas yang tampil hanya `@username` dan email (sekali, di Profil).
4. **Data asli dari Supabase.** Semua angka dan teks di Figma ("4 tempat", "4.9", "38 Suka", "2 Komentar", "12", "112", "4 terbaru", daftar tempat) adalah contoh. Nilai nyata dihitung dari database: jumlah post, total like, jumlah komentar, rating, dan username.
5. **State wajib di setiap layar data.** Loading, kosong, dan error dengan aksi "Coba Lagi" tidak digambar di Figma tetapi wajib ada. Saat memuat, jangan menampilkan angka atau konten fiktif. Operasi simpan, edit, hapus, like, dan komentar menampilkan status proses serta pesan error yang jelas.
6. **Target sentuh minimal 44×44dp.** Beberapa visual di Figma lebih kecil: Back Button 32×32, Ganti 65×26, pill Like/Komentar 28, Edit/Hapus 24, Send 38×38, bintang 24×24. Area tap diperbesar sampai minimal 44 tanpa mengubah ukuran visual.
7. **Tooltip dan label aksesibilitas** untuk semua ikon aksi (kembali, ganti foto, kirim komentar, edit, hapus, like, komentar, logout) dan Semantics untuk rating serta angka statistik.
8. **Copy aplikasi:** bahasa Indonesia, light mode saja, tanpa em dash di teks aplikasi, tanpa klaim atau testimoni fiktif. Label tombol mengikuti Figma: "Lanjut", "Posting Rekomendasi", "Buka di Maps", "Ganti", "Logout", "Tambah Rekomendasi", "Detail Rekomendasi", "Tulis komentar..."; label tambahan alur GPS: "Perbarui", "Coba Lagi", "Buka Pengaturan", "Batal".
9. **Like dan komentar tersimpan di Supabase** per user (bukan lokal): like aktif memakai heart `#EF4444`, pill `#FDEEEB`, teks `#DC2626`; komentar wajib login. Frame 02 sudah mendesain ini; implementasi kodenya menyusul.

## 4. Ketidakcocokan kecil dan celah di Figma

1. **Nama tempat carousel:** master `Card / Carousel Vertical` memakai 14/19 ls -0.1, tetapi ketiga instance di frame 01 Beranda memakai override 12.5/19 ls -0.1. Untuk Beranda pakai 12.5/19.
2. **Judul tempat Detail Post:** 16/21 Bold ls -0.25, tidak sama dengan local style Heading/Place (18/24). Nilai frame yang dipakai.
3. **Progress Fill Langkah 2:** 328×4 di dalam track 326×4 (100%, lebih 2px). Di aplikasi cukup 100% track.
4. **Tombol aktif "Lanjut":** instance Button Primary di frame 03 memakai override teks "Lanjut"; master Button Primary berisi "Posting Rekomendasi".
5. **Kartu ke-4 Beranda:** Feed Content 614px clip membuat kartu ke-4 tertutup Bottom Nav pada frame 800px. Di aplikasi feed harus scroll.
6. **Card / Stat:** master 158×76 putih dengan padding 14 12; di Profil menjadi 157×66 pastel dengan padding 10 12 dan gap 2.
7. **Card / Feed Horizontal:** master 328×101, di Beranda 326×101.
8. **Card / Profile Post:** master 158×148 dengan foto 144×80 dan tombol 69×24; di Profil 157×148, foto 143×80, tombol 68.5×24.
9. **Dua gaya chip Maps:** di Beranda "Maps" 53×28 tanpa ikon; di Detail Post "Buka di Maps" 112×30 dengan ikon pin.
10. **Shadow:** hanya pada 5 frame, `Card / Carousel Vertical`, `Card / Feed Horizontal`, dan Profile Info Card. `Card / Stat`, `Card / Profile Post`, `Input / Field`, header, bottom nav, dan komponen lain tanpa shadow.
11. **Tidak digambar di Figma:** dialog login/daftar, state belum login di Beranda (header Beranda menampilkan avatar 34×34), state preview berisi foto di Langkah 1, state loading/empty/error, dan statistik/daftar kosong di Profil.
12. **Simpan Draf:** tidak ada di Figma; tetap backlog opsional di luar cakupan dokumen ini.

## 5. Status sinkronisasi kode

- Token warna, teks, radius, border, dan Elevation/Card sudah diterapkan di `lib/theme/app_theme.dart`; tidak ada gradient di kode.
- Font Plus Jakarta Sans (400, 500, 600, 700) dimuat lewat package `google_fonts` di `pubspec.yaml`. Tidak ada file font lokal.
- Kelima layar sudah diimplementasikan: Beranda (header, carousel, feed), Detail Post (like dan komentar nyata), Tambah Langkah 1 dan 2 (Step Progress, Tips Card, Auto GPS koordinat saja), Profil (statistik pastel, grid postingan, Edit/Hapus, Logout), serta Bottom Nav dengan indicator pill `#E4E4E7`.
- Join FK eksplisit dipertahankan: `profiles!posts_user_id_fkey(username)` untuk post dan `profiles!comments_user_id_fkey(username)` untuk komentar.
- State loading, kosong, dan error dengan aksi "Coba Lagi" tersedia di layar data; tombol ikon kecil memakai area tap minimal 44dp dan tooltip.
- Alur GPS Tambah: "Lanjut" memeriksa layanan dan izin lokasi lebih dulu (dialog "Aktifkan Lokasi" atau pengaturan aplikasi bila perlu), lalu Langkah 2 mengambil koordinat otomatis dan menampilkan kartu status loading/berhasil/gagal dengan aksi "Perbarui" atau "Coba Lagi" tanpa tombol besar "Ambil Lokasi GPS".

## 6. Catatan kontras (temuan untuk review, spesifikasi tetap mengikuti Figma)

| Pasangan | Rasio | Status |
|---|---|---|
| `#18181B` di `#FFFFFF` / `#F6F7F9` | 17.72 / 16.53 | Lolos AA |
| `#6B7280` di `#FFFFFF` | 4.83 | Lolos AA teks normal |
| `#6B7280` di `#F6F7F9` | 4.51 | Lolos AA teks normal (tipis) |
| `#6B7280` di `#EAF3FB` / `#FDEEEB` | 4.31 / 4.28 | Di bawah 4.5 untuk teks normal (label stat 12px di kartu pastel) |
| `#6B7280` di `#F3F4F6` | 4.39 | Di bawah 4.5 untuk teks normal |
| `#DC2626` di `#FDEEEB` | 4.28 | Di bawah 4.5 untuk teks normal ("38 Suka", "Hapus") |
| `#DC2626` di `#FFFFFF` | 4.83 | Lolos AA teks normal |
| `#EF4444` di `#FDEEEB` / `#FFFFFF` | 3.33 / 3.76 | Lolos 3:1 untuk ikon |
| `#9CA3AF` di `#FFFFFF` / `#F6F7F9` | 2.54 / 2.37 | Placeholder dan tombol disabled (bukan teks konten) |
| `#F59E0B` di `#FFFFFF` / `#FDF6EC` | 2.15 / 2.00 | Bintang selalu disertai angka rating |
| `#16A34A` di `#EAF3FB` | 2.94 | Ikon cek disertai teks "Lokasi berhasil diambil" |
