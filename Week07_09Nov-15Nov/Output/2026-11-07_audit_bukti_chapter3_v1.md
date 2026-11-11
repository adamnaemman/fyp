# Audit bukti untuk Chapter 3 — 2026-11-07 (v1)

Tujuan: rekod apa yang **benar-benar ada** dalam projek sebelum satu ayat Chapter 3 ditulis.
Dihasilkan oleh 3 subagent (researcher / builder / writer) + semakan leader. Seminar 4: Jumaat 13 Nov 2026.

Bukan dokumen untuk dihantar. Ini daftar bukti — Bab 4 nanti mesti boleh jejak setiap angka balik ke sini.

---

## 0. Semakan leader (bukan andaian subagent)

| Yang disemak | Kaedah | Hasil |
|---|---|---|
| Lalkota et al. (2018) dalam senarai rujukan? | `grep -c Lalkota 02_Proposal/References_IoT.md` | **0** — tiada |
| Lalkota dalam proposal? | unzip `document.xml`, regex | **2 kali** — dalam ayat §3 dan dalam senarai rujukan |
| Lokasi datasheet | `ls 00_Reference/Datasheets/` | **2 fail ADA** — ESP32-S3 TRM (15.2 MB), Impinj R420 (287 KB) |
| Bilangan PDF paper pada cakera | `ls 00_Reference/Papers/ \| wc -l` | **2** daripada 18 yang disitasi |

⚠ Pembetulan: subagent writer melapur "`00_Reference\Datasheets` kosong, fail ada di `00_Reference\` root".
Itu **salah**. Kesimpulannya (tiada datasheet YRM100 / e-paper) masih betul, tetapi path dalam laporan dia tidak boleh dipakai.

---

## 1. Pelanggaran gate 2 — keputusan diperlukan

Proposal menyitasi **Lalkota, M., Gupta, G., & Harish, A. (2018), "UHF reader antenna for near and far field
RFID operation", 2018 IEEE ...**, DOI `10.1109/RFID.2018.8376196`.

- Ia **tidak ada** dalam `02_Proposal/References_IoT.md`.
- Ia **tidak ada** dalam `00_Reference/Papers/`.
- Maka ia tidak boleh masuk Chapter 3 dalam apa keadaan sekarang.

Dua jalan, pilih satu:
1. **Buang** sitasi itu daripada proposal dan Chapter 3. Ada pengganti yang lebih kuat dalam senarai: A3 (Nikitin, Rao & Lazar 2007) untuk definisi near-field, D2 (Daiki 2014) untuk geometri wearable near-field.
2. **Tambah** entri beranotasi dalam `References_IoT.md` — tetapi DOI mesti disahkan Crossref dan PDF dimasukkan ke `00_Reference/Papers/`.

Nota tambahan: dalam docx, entri ini **bercantum** dengan entri sebelumnya —
`...12403Lalkota, M., Gupta...` — tiada pemisah. Even kalau dikekalkan, pemformatan senarai rujukan perlu dibetulkan.

---

## 2. Peta sitasi — 18 sumber, dan apa yang setiap satu benar-benar sokong

Ringkasan: 18 sumber, semua DOI ada dalam `References_IoT.md` dengan pemetaan bab. Yang paling penting untuk Chapter 3:

| Label | Sumber | Sokong apa dalam Ch3 |
|---|---|---|
| A2 | Nikitin & Rao (2006) | Had julat passive UHF → read zone mesti direka dan diukur, bukan diandaikan |
| A3 | Nikitin, Rao & Lazar (2007) | Near-field = coupling magnetik → **asas justifikasi loop dalam cavity**, dan sebab "near-field patch" ialah percanggahan |
| A4 | Nikitin & Rao (2008) | Link budget + orientasi tag → sebab pilot 5 tag × 3 posisi wajib |
| B1 | Klair, Chin & Raad (2010) | Keluarga protokol anti-collision, parameter Q → asas konfigurasi 15 tag / 1.5 s |
| B3 | Klair, Chin & Raad (2009) | Setiap slot ada kos tenaga → scan duty-cycled, bukan berterusan |
| C1 | Hellström & Wiberg (2010) | Ketepatan = soal pelaksanaan, bukan datasheet → recall mesti diukur |
| C2 | Andrenko & Kai (2013) | Antena near-field mengisi *volume* (smart shelf) → preseden topologi loop tertutup |
| C3 | Andrenko (2015) | Preseden metodologi: prototaip → ukur → lapor |
| C4 | Byondi & Chung (2019) | Logam men-detune tag → had struktural, kuasa reader tak boleh baiki |
| D2 | Daiki, Perret & Tedjini (2014) | Antena near-field dalam item dipakai → preseden geometri terdekat BagSense |
| E2 | Sabovic et al. (2022) | Kerja dijadualkan sekitar tenaga tersedia → rasional firmware event-driven |

Amaran pembacaan: B2 (Shih 2006) dan B3 (Klair 2009) **tiada abstrak** dalam fail rujukan.
Jangan petik sebarang nombor daripada mereka sebelum paper dibaca.

---

## 3. Claim Chapter 3 yang TIADA sokongan (5)

| Claim | Status | Kata kunci carian |
|---|---|---|
| Metodologi reka bentuk kajian (Agile prototyping 4 fasa, pilot sebelum evaluasi) | TIADA | "agile prototyping hardware development methodology"; "design science research artefact evaluation" |
| Sasaran 5 hari disahkan melalui kiraan duty-cycle | TIADA | "battery endurance estimation duty cycle wireless sensor node"; "ESP32 deep sleep current measurement power budget" |
| Ujian pengasingan medan (tag di luar beg 0.5 m / 1.0 m) | TIADA | "read zone confinement UHF RFID antenna"; "stray read outside interrogation zone" |
| Evaluasi kebolehgunaan SUS, 10 peserta | TIADA | "System Usability Scale sample size ten participants"; "SUS score acceptability" |
| Pematuhan 919–923 MHz, had 2 W ERP | TIADA dalam 18 paper | "MCMC SRSP 530 class assignment RFID"; "Malaysia UHF RFID ERP limit" |

Untuk yang terakhir: ia dokumen **regulasi**, bukan paper — sitasi sebagai piawaian (MCMC SRSP 530),
dan ia memang tiada dalam projek. Kena muat turun.

---

## 4. Angka: 30 ada bukti, 24 tiada

### Yang ada dan boleh dipetik
- **Spesifikasi terkunci (boleh dipetik sebagai reka bentuk, bukan ukuran):** jalur 919–923 MHz; YRM100 902–928 MHz; e-paper 2.9" 296×128; Li-Po 3.7 V 2500–3500 mAh; step-up 5 V ≥1 A; kapasitor 470–1000 µF; TP4056 1 A.
- **Kos / pembanding komersial (untuk Bab 2):** tag RM0.56/keping; AirTag RM129; Impinj R420 GBP1,410.79 → RM7,642 (FX 5.417); BAGTAG Flex EUR74 → RM336 (FX 4.539); AirTag 31.9 mm Ø, 8.0 mm, 11.8 g, IP67.
- **Dimensi model Blender 320×160×460 mm — TIDAK boleh dipetik.** `README.md` sendiri tulis ia ANDAIAN, bukan ukuran beg sebenar.

### Yang tiada langsung (senarai penuh dalam laporan subagent 1-B; ini yang menyekat Chapter 3)
Arus aktif/puncak/tidur MCU dan YRM100 · duty cycle per fasa · arus e-paper semasa refresh · arus quiescent MT3608 ·
hayat bateri · kapasiti sebenar pack · jarak baca · masa satu round inventori · kadar kejayaan baca · masa refresh e-paper ·
saiz payload BLE · MTU · latensi hujung-ke-hujung · baud UART YRM100 · peta pin · saiz firmware · dimensi sebenar beg · aras logik A3144.

### Datasheet
- **ADA (2):** ESP32-S3 TRM (bukan datasheet elektrik — tiada jadual arus), Impinj R420 (**bukan komponen projek** — jangan petik arusnya untuk YRM100).
- **TIADA (11):** ESP32-S3 Series Datasheet · ESP32-S3-WROOM-1 · YRM100 + antenanya · Waveshare 2.9" e-Paper · tag ISO 18000-6C · A3144 · TP4056 · MT3608 · spec pack Li-Po · dokumen MCMC.

---

## 5. Skeleton Chapter 3 — 11 seksyen, 3400 perkataan, 7 boleh / 4 tersekat

Template IIUM ada **dua** versi Chapter 3. BagSense ialah *System Development Project* (proposal tanda ☒),
jadi versi itu yang dipakai: 3.1 Introduction, 3.2 Development Approach, 3.3 Requirements Specification,
3.4 Logical Design, 3.5 Database Design (if applicable), Prototype or Wireframes, Summary.

Template itu **tiada** seksyen reka bentuk ujian dan **tiada** seksyen etika. Tambahan 3.9 dan 3.10 ialah
cadangan subagent, **bukan kehendak template** — kena sahkan dengan SV sebelum 13 Nov.

| Seksyen | Kata | Status |
|---|---|---|
| 3.1 Introduction | 150 | BOLEH |
| 3.2 Development Approach | 350 | BOLEH |
| 3.3 Requirements Specification | 400 | BOLEH |
| 3.4 System Architecture | 350 | BOLEH |
| 3.5 Hardware Design and Component Selection | 450 | **TERSEKAT** — dimensi andaian, tiada datasheet YRM100 |
| 3.6 Firmware Design and Operating Sequence | 400 | BOLEH |
| 3.7 Application and Interface Design | 300 | BOLEH (kemas kini: app Flutter sudah wujud dalam repo) |
| 3.8 Enclosure and Mechanical Design | 250 | **TERSEKAT** — belum cetak, belum test-fit |
| 3.9 Test and Evaluation Design | 450 | **TERSEKAT** — tiada instrumen, tiada satu CSV |
| 3.10 Ethical Considerations | 150 | **TERSEKAT** — tiada borang keizinan, belum tanya SV |
| 3.11 Summary | 150 | BOLEH |
| **Jumlah** | **3400** | 7 boleh / 4 tersekat |

**Realitinya:** kalau 3.5, 3.8, 3.9, 3.10 kekal tersekat pada 13 Nov, yang boleh dihantar ialah
**1200–2200 perkataan**, di bawah sasaran. Itu kena beritahu SV **minggu ini**, bukan pada hari seminar.

Figure: Fig 1 (`fig1_architecture.png`) → 3.4 · Fig 2 (`fig2_sequence.png`) → 3.6 · Fig 3 (`fig3_wireframes.png`) → 3.7.
`figure_blueprint_v1.png`, `figure_layout_labelled_v1.png`, `render_iso_v10.png` bawa dimensi ANDAIAN — masuk Appendix, bukan badan bab.

---

## 6. Percanggahan dalam fail sumber (kena betulkan, jangan warisi ke laporan)

| # | Percanggahan | Fail |
|---|---|---|
| 1 | BOM **RM557** vs **RM571** (beza RM14, 2.5%) | `senarai_beli_komponen_v1.md` L47 vs `Commercial_Comparison.xlsx` `01_Comparison!E4` |
| 2 | Panel e-paper **86×48 mm** (nisbah 1.79) vs modul **296×128 px** (nisbah 2.31) — tak konsisten | `build_bagsense_model_v10.py` L28 |
| 3 | Arus YRM100 **~0.9–1 A** ditulis tanpa datasheet | `make_figures_v1.py` L241 |
| 4 | Entri rujukan Lalkota bercantum dengan entri sebelumnya | proposal docx, senarai rujukan |

---

## 7. Urutan kerja yang disyorkan

1. **Ukur beg sebenar** → ganti DIM dalam `v10/build_bagsense_model_v10.py` L23–33 dan `figures/make_figures_v1.py` L19–30 → jana semula imej. Ini membuka 3.5 dan 3.8.
2. **Dapatkan datasheet YRM100** (set arahan UART, pinout, arus puncak) → membuka peta pin dan power budget.
3. **Pilih dan namakan instrumen arus** (INA219/INA226 atau meter USB berlog) → tanpa ini 3.9 tak boleh ditulis.
4. **Jalankan ujian bacaan pertama** (100 cubaan, 1 tag) → CSV pertama. Itu yang menukar 3.9 daripada "rancangan" kepada "protokol yang telah dijalankan sebahagiannya".
5. **Tanya SV**: (a) terima 3.9 + 3.10 sebagai tambahan struktur? (b) keperluan etika IIUM untuk 10 peserta? (c) sign-off Chapter 3 bila?
6. **Putuskan Lalkota** — buang atau tambah dengan DOI disahkan.
