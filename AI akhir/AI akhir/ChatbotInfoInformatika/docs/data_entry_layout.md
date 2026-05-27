# Panduan Layout Data Entry — Chatbot Info-Informatika

Dokumen ini menjelaskan format kolom yang dibutuhkan untuk memasukkan aturan (rules)
dari Buku Pedoman Akademik ke dalam sistem chatbot.

## Workflow Tim

```
Buku Pedoman → Breakdown ke Google Sheets → Export CSV → Import ke SQLite
```

---

## Sheet 1: `rules` (Aturan Utama)

Setiap baris mewakili **satu aturan** dari buku pedoman.

| # | Nama Kolom    | Tipe Data | Wajib? | Contoh                                         | Keterangan                                        |
|---|---------------|-----------|--------|-------------------------------------------------|---------------------------------------------------|
| 1 | `rule_code`   | TEXT      | ✅ Ya  | `R001`                                          | Kode unik. Format: R + 3 digit angka.             |
| 2 | `rule_name`   | TEXT      | ✅ Ya  | `Syarat Mengambil Skripsi`                      | Nama deskriptif singkat untuk aturan ini.          |
| 3 | `category`    | TEXT      | ✅ Ya  | `Kelulusan`                                     | Kategori. Pilihan: Akademik, Kelulusan, Kehadiran, Beasiswa, Status |
| 4 | `conclusion`  | TEXT      | ✅ Ya  | `Anda memenuhi syarat mengambil Skripsi...`     | Jawaban/konklusi yang akan ditampilkan ke user jika aturan ini terpenuhi. Tulis dengan kalimat lengkap dan informatif. |
| 5 | `priority`    | INTEGER   | ❌     | `90`                                            | Prioritas tampil (0-100). Makin tinggi = makin penting. Default: 0 |
| 6 | `source_page` | TEXT      | ❌     | `Bab 5 hal. 45`                                 | Referensi halaman di buku pedoman. Berguna untuk traceability. |

### Catatan Penting:
- **`rule_code`** harus unik, tidak boleh ada duplikat.
- **`conclusion`** boleh menggunakan emoji untuk mempercantik output: ✅ ⚠️ 🎓 🏆 📚 🚨
- **`category`** harus konsisten. Tambah kategori baru jika perlu di tabel `rule_categories`.

---

## Sheet 2: `premises` (Kondisi/Premis)

Setiap baris mewakili **satu kondisi** dari satu aturan. Satu aturan bisa punya banyak kondisi (baris).

| # | Nama Kolom   | Tipe Data | Wajib? | Contoh       | Keterangan                                        |
|---|--------------|-----------|--------|--------------|---------------------------------------------------|
| 1 | `rule_code`  | TEXT      | ✅ Ya  | `R001`       | Referensi ke kolom `rule_code` di Sheet 1.        |
| 2 | `fact_name`  | TEXT      | ✅ Ya  | `semester`   | Nama atribut yang dicek. Lihat daftar di bawah.   |
| 3 | `operator`   | TEXT      | ✅ Ya  | `>=`         | Operator perbandingan. Pilihan: `=`, `!=`, `>`, `<`, `>=`, `<=`, `CONTAINS` |
| 4 | `fact_value`  | TEXT      | ✅ Ya  | `7`          | Nilai pembanding. Tulis angka tanpa satuan.       |

### Daftar `fact_name` Standar:

| fact_name               | Tipe   | Contoh Nilai | Deskripsi                                |
|-------------------------|--------|--------------|------------------------------------------|
| `semester`              | Angka  | `7`          | Semester saat ini                        |
| `ipk`                   | Desimal| `3.25`       | Indeks Prestasi Kumulatif                |
| `sks_lulus`             | Angka  | `120`        | Jumlah SKS yang sudah lulus              |
| `persentase_kehadiran`  | Angka  | `85`         | Persentase kehadiran (0-100)             |
| `status_aktif`          | Text   | `true`/`false`| Status mahasiswa aktif                  |
| `status_beasiswa`       | Text   | `aktif`      | Status beasiswa                          |
| `jumlah_mk_mengulang`   | Angka  | `2`          | Jumlah mata kuliah yang diulang          |
| `program_studi`         | Text   | `Informatika`| Nama program studi                       |
| `jenis_kelamin`         | Text   | `L`/`P`      | Jenis kelamin                            |

> **Tips:** Anda bisa menambah `fact_name` baru kapan saja! Pastikan nama konsisten (lowercase, underscore).

### Operator yang Tersedia:

| Operator   | Arti                   | Contoh Penggunaan                |
|------------|------------------------|----------------------------------|
| `=`        | Sama dengan            | `status_aktif = true`            |
| `!=`       | Tidak sama dengan      | `status_beasiswa != aktif`       |
| `>`        | Lebih besar dari       | `ipk > 3.0`                     |
| `<`        | Lebih kecil dari       | `persentase_kehadiran < 75`      |
| `>=`       | Lebih besar atau sama  | `semester >= 7`                  |
| `<=`       | Lebih kecil atau sama  | `sks_lulus <= 100`               |
| `CONTAINS` | Mengandung teks        | `program_studi CONTAINS Teknik`  |

---

## Contoh Lengkap

### Sheet 1 (rules):

| rule_code | rule_name                 | category   | conclusion                                      | priority | source_page     |
|-----------|---------------------------|------------|--------------------------------------------------|----------|-----------------|
| R001      | Syarat Mengambil Skripsi  | Kelulusan  | Anda MEMENUHI SYARAT untuk mengambil Skripsi...  | 90       | Bab 5 hal. 45   |
| R002      | Peringatan Kehadiran      | Kehadiran  | ⚠️ Kehadiran Anda di bawah 75%...               | 95       | Bab 3 hal. 22   |
| R003      | Potensi Cum Laude         | Kelulusan  | 🎓 Anda berpotensi Cum Laude!                   | 80       | Bab 6 hal. 52   |

### Sheet 2 (premises):

| rule_code | fact_name             | operator | fact_value |
|-----------|-----------------------|----------|------------|
| R001      | semester              | >=       | 7          |
| R001      | ipk                   | >=       | 2.00       |
| R001      | sks_lulus             | >=       | 120        |
| R002      | persentase_kehadiran  | <        | 75         |
| R003      | ipk                   | >=       | 3.50       |
| R003      | semester              | <=       | 8          |

---

## Cara Export & Import

1. **Isi data** di Google Sheets sesuai format di atas.
2. **Export** masing-masing sheet sebagai file CSV:
   - `rules.csv`
   - `premises.csv`
3. **Taruh file CSV** di folder `data/` proyek.
4. **Jalankan import** dari menu aplikasi atau langsung via kode:
   ```java
   KnowledgeBaseDAO dao = new KnowledgeBaseDAO();
   dao.importFromCSV("data/rules.csv", "data/premises.csv");
   ```

---

## Tips Breakdown Buku Pedoman

1. **Baca per-bab** buku pedoman.
2. **Identifikasi kalimat yang mengandung syarat/aturan**, misal:
   - _"Mahasiswa dapat mengambil skripsi jika telah menempuh minimal 120 SKS dan berada di semester 7."_
3. **Breakdown** menjadi:
   - **Rule:** R001 — Syarat Mengambil Skripsi
   - **Premis 1:** `sks_lulus >= 120`
   - **Premis 2:** `semester >= 7`
   - **Konklusi:** "Anda memenuhi syarat mengambil skripsi."
4. **Catat halaman sumber** untuk referensi.
