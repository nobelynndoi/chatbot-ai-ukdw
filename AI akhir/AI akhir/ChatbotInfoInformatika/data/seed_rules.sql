-- ============================================================
-- Chatbot Info-Informatika — Knowledge Base Schema & Seed Data
-- ============================================================
-- File ini akan dijalankan otomatis oleh DatabaseManager.java
-- saat pertama kali aplikasi dijalankan.
-- ============================================================

-- -----------------------------------------------------------
-- 1. TABEL KATEGORI ATURAN
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS rule_categories (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL UNIQUE,
    description TEXT
);

-- -----------------------------------------------------------
-- 2. TABEL UTAMA: PRODUCTION RULES
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS rules (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    rule_code       TEXT NOT NULL UNIQUE,
    rule_name       TEXT NOT NULL,
    category_id     INTEGER,
    conclusion      TEXT NOT NULL,
    priority        INTEGER DEFAULT 0,
    is_active       INTEGER DEFAULT 1,
    source_page     TEXT,
    keywords        TEXT DEFAULT '',
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES rule_categories(id)
);

-- -----------------------------------------------------------
-- 3. TABEL PREMIS (KONDISI)
--    Setiap rule bisa punya 1..N premis.
--    Semua premis harus terpenuhi (AND logic) agar rule fired.
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS rule_premises (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    rule_id     INTEGER NOT NULL,
    fact_name   TEXT NOT NULL,
    operator    TEXT NOT NULL CHECK(operator IN ('=','!=','>','<','>=','<=','CONTAINS')),
    fact_value  TEXT NOT NULL,
    FOREIGN KEY (rule_id) REFERENCES rules(id) ON DELETE CASCADE,
    UNIQUE (rule_id, fact_name, operator, fact_value)
);

-- -----------------------------------------------------------
-- 4. INDEX UNTUK PERFORMA QUERY FORWARD CHAINING
-- -----------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_premises_rule ON rule_premises(rule_id);
CREATE INDEX IF NOT EXISTS idx_premises_fact ON rule_premises(fact_name);
CREATE INDEX IF NOT EXISTS idx_rules_active ON rules(is_active);
CREATE INDEX IF NOT EXISTS idx_rules_code ON rules(rule_code);

-- ============================================================
-- SEED DATA: Contoh Aturan dari Buku Pedoman Akademik
-- ============================================================

-- Kategori
INSERT OR IGNORE INTO rule_categories (name, description) VALUES
    ('Akademik',   'Aturan terkait perkuliahan dan nilai'),
    ('Kelulusan',  'Aturan terkait syarat kelulusan dan skripsi'),
    ('Kehadiran',  'Aturan terkait absensi dan kehadiran'),
    ('Beasiswa',   'Aturan terkait kelayakan beasiswa'),
    ('Status',     'Aturan terkait status mahasiswa');

-- -----------------------------------------------------------
-- RULE R001: Syarat Mengambil Skripsi/Tugas Akhir
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R001', 'Syarat Mengambil Skripsi',
    (SELECT id FROM rule_categories WHERE name='Kelulusan'),
    'Anda MEMENUHI SYARAT untuk mengambil mata kuliah Skripsi/Tugas Akhir. Silakan konsultasi dengan dosen pembimbing akademik untuk pengajuan judul.',
    90, 'Bab 5 hal. 45',
    'skripsi tugas akhir ta syarat ambil daftar');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R001'), 'semester', '>=', '7'),
    ((SELECT id FROM rules WHERE rule_code='R001'), 'ipk', '>=', '2.00'),
    ((SELECT id FROM rules WHERE rule_code='R001'), 'sks_lulus', '>=', '120');

-- -----------------------------------------------------------
-- RULE R002: Belum Memenuhi Syarat Skripsi (Semester)
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R002', 'Belum Memenuhi Syarat Skripsi - Semester',
    (SELECT id FROM rule_categories WHERE name='Kelulusan'),
    'Anda BELUM memenuhi syarat mengambil Skripsi. Syarat minimum adalah semester 7. Fokus untuk menyelesaikan mata kuliah prasyarat terlebih dahulu.',
    85, 'Bab 5 hal. 45',
    'skripsi tugas akhir ta syarat belum bisa');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R002'), 'semester', '<', '7');

-- -----------------------------------------------------------
-- RULE R003: Peringatan Kehadiran Rendah
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R003', 'Peringatan Kehadiran Rendah',
    (SELECT id FROM rule_categories WHERE name='Kehadiran'),
    '⚠️ PERINGATAN: Persentase kehadiran Anda di bawah batas minimum 75%. Anda berisiko TIDAK DAPAT mengikuti UAS. Segera perbaiki kehadiran Anda!',
    95, 'Bab 3 hal. 22',
    'kehadiran absensi hadir bolos alpha tidak masuk uas');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R003'), 'persentase_kehadiran', '<', '75');

-- -----------------------------------------------------------
-- RULE R004: Kehadiran Aman
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R004', 'Kehadiran Memenuhi Syarat',
    (SELECT id FROM rule_categories WHERE name='Kehadiran'),
    '✅ Persentase kehadiran Anda memenuhi syarat minimum (≥75%). Pertahankan kehadiran Anda!',
    30, 'Bab 3 hal. 22',
    'kehadiran absensi hadir aman cukup');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R004'), 'persentase_kehadiran', '>=', '75');

-- -----------------------------------------------------------
-- RULE R005: Potensi Cum Laude
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R005', 'Potensi Predikat Cum Laude',
    (SELECT id FROM rule_categories WHERE name='Kelulusan'),
    '🎓 Selamat! Dengan IPK ≥ 3.50 dan masa studi ≤ 8 semester, Anda berpotensi lulus dengan predikat CUM LAUDE. Pertahankan prestasi Anda!',
    80, 'Bab 6 hal. 52',
    'cumlaude cum laude pujian lulus predikat wisuda terbaik');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R005'), 'ipk', '>=', '3.50'),
    ((SELECT id FROM rules WHERE rule_code='R005'), 'semester', '<=', '8');

-- -----------------------------------------------------------
-- RULE R006: IPK di Bawah Standar
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R006', 'Peringatan IPK Rendah',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    '⚠️ PERINGATAN: IPK Anda di bawah 2.00. Anda berstatus dalam PENGAWASAN AKADEMIK. Segera konsultasi dengan dosen pembimbing akademik dan manfaatkan layanan bimbingan belajar.',
    100, 'Bab 4 hal. 30',
    'ipk rendah bahaya pengawasan akademik do drop out');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R006'), 'ipk', '<', '2.00');

-- -----------------------------------------------------------
-- RULE R007: Kelayakan Beasiswa Prestasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R007', 'Kelayakan Beasiswa Prestasi',
    (SELECT id FROM rule_categories WHERE name='Beasiswa'),
    '🏆 Anda LAYAK untuk mendaftar Beasiswa Prestasi Akademik. Syarat: IPK ≥ 3.25, kehadiran ≥ 90%, dan status aktif. Segera siapkan berkas pendaftaran!',
    70, 'Bab 7 hal. 60',
    'beasiswa prestasi bantuan biaya kuliah gratis');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R007'), 'ipk', '>=', '3.25'),
    ((SELECT id FROM rules WHERE rule_code='R007'), 'persentase_kehadiran', '>=', '90'),
    ((SELECT id FROM rules WHERE rule_code='R007'), 'status_aktif', '=', 'true');

-- -----------------------------------------------------------
-- RULE R008: Rekomendasi Pengambilan SKS Maksimum
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R008', 'Boleh Mengambil SKS Maksimum (24 SKS)',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    '📚 Dengan IPK ≥ 3.00, Anda diperbolehkan mengambil beban studi MAKSIMUM 24 SKS pada semester berikutnya.',
    50, 'Bab 2 hal. 15',
    'sks maksimum maksimal berapa ambil beban studi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R008'), 'ipk', '>=', '3.00');

-- -----------------------------------------------------------
-- RULE R009: Pembatasan SKS (IPK Rendah)
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R009', 'Pembatasan Beban SKS',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    '📉 Karena IPK Anda di bawah 2.50, beban studi Anda DIBATASI maksimum 18 SKS pada semester berikutnya. Fokus pada mata kuliah yang paling penting.',
    60, 'Bab 2 hal. 15',
    'sks batas dibatasi limit beban studi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R009'), 'ipk', '<', '2.50');

-- -----------------------------------------------------------
-- RULE R010: Peringatan Drop Out
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R010', 'Peringatan Batas Masa Studi',
    (SELECT id FROM rule_categories WHERE name='Status'),
    '🚨 PERINGATAN KRITIS: Anda telah memasuki semester 13 atau lebih. Batas maksimum masa studi adalah 14 semester. Segera selesaikan seluruh kewajiban akademik atau ajukan perpanjangan ke bagian akademik!',
    100, 'Bab 1 hal. 8',
    'do drop out keluar dikeluarkan batas masa studi lama terlalu');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R010'), 'semester', '>=', '13');

-- -----------------------------------------------------------
-- RULE R011: Prasyarat Mata Kuliah Infrastruktur LAN
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R011', 'Prasyarat Infrastruktur LAN',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Infrastruktur LAN mewajibkan Anda untuk LULUS mata kuliah Jaringan Komputer terlebih dahulu. Jika belum lulus, Anda TIDAK BISA mengambil Infrastruktur LAN.',
    75, 'Bab 5 hal. 42',
    'infrastruktur lan jaringan komputer lulus prasyarat ambil mata kuliah');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R011'), 'jaringan_komputer', '=', 'lulus');

-- -----------------------------------------------------------
-- RULE R012: Prasyarat Mata Kuliah Struktur Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R012', 'Prasyarat Struktur Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Struktur Data mewajibkan Anda untuk LULUS mata kuliah Algoritma dan Pemrograman (Alpro) terlebih dahulu. Jika belum lulus, Anda TIDAK BISA mengambil Struktur Data.',
    75, 'Bab 5 hal. 43',
    'struktur data strukdat algoritma pemrograman alpro lulus prasyarat ambil mata kuliah');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R012'), 'algoritma_pemrograman', '=', 'lulus');

-- -----------------------------------------------------------


-- -----------------------------------------------------------
-- RULE R013: Prasyarat Praktikum Teknologi Komputer Sedang ambil TeKom-TI0012
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R013', 'Prasyarat Praktikum Teknologi Komputer Sedang ambil TeKom-TI0012',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Teknologi Komputer Sedang ambil TeKom-TI0012 memiliki prasyarat: OR TeKom >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah teknologi mata tekom sedang prasyarat ti0012 ambil komputer praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R013'), 'teknologi_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R014: Prasyarat Praktikum Jaringan Komputer Sedang ambil JarKom-TI0052
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R014', 'Prasyarat Praktikum Jaringan Komputer Sedang ambil JarKom-TI0052',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Jaringan Komputer Sedang ambil JarKom-TI0052 memiliki prasyarat: OR JarKom >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata jarkom jaringan sedang prasyarat ti0052 ambil komputer praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R014'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R015: Prasyarat Praktikum Algoritma dan Pemrograman
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R015', 'Prasyarat Praktikum Algoritma dan Pemrograman',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Algoritma dan Pemrograman memiliki prasyarat: Sedang ambil AlPro-TI0073 OR AlPro >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah alpro mata sedang algoritma ti0073 prasyarat ambil praktikum pemrograman');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R015'), 'algoritma_pemrograman', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R016: Prasyarat Struktur Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R016', 'Prasyarat Struktur Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Struktur Data memiliki prasyarat: AlPro >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah alpro struktur mata prasyarat data ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R016'), 'algoritma_pemrograman', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R017: Prasyarat Praktikum Struktur Data Sedang ambil StrukDat-TI0133
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R017', 'Prasyarat Praktikum Struktur Data Sedang ambil StrukDat-TI0133',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Struktur Data Sedang ambil StrukDat-TI0133 memiliki prasyarat: OR StrukDat >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah struktur mata strukdat sedang prasyarat data ambil ti0133 praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R017'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R018: Prasyarat Infrastruktur LAN JarKom-TI0052 ⩾ D & (Belum
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R018', 'Prasyarat Infrastruktur LAN JarKom-TI0052 ⩾ D & (Belum',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Infrastruktur LAN JarKom-TI0052 ⩾ D & (Belum memiliki prasyarat: pernah ambil RR-TIP093 OR RR-TIP093 <= E). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pernah infrastruktur tip093 kuliah belum mata jarkom lan prasyarat ti0052 ambil');


-- -----------------------------------------------------------
-- RULE R019: Prasyarat Praktikum Infrastruktur LAN Sedang ambil InLAN-TI0153 OR
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R019', 'Prasyarat Praktikum Infrastruktur LAN Sedang ambil InLAN-TI0153 OR',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Infrastruktur LAN Sedang ambil InLAN-TI0153 OR memiliki prasyarat: InLAN >= E OR RS-TI0153 >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'infrastruktur kuliah mata ti0153 lan inlan sedang prasyarat ambil praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R019'), 'infrastruktur_lan', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R019'), 'routing_switching', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R020: Prasyarat Sistem Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R020', 'Prasyarat Sistem Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Basis Data memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah basis mata sks prasyarat sistem data tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R020'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R021: Prasyarat Praktikum Sistem Basis Data Sedang ambil SBD-TI0173 OR
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R021', 'Prasyarat Praktikum Sistem Basis Data Sedang ambil SBD-TI0173 OR',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Sistem Basis Data Sedang ambil SBD-TI0173 OR memiliki prasyarat: SBD >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah basis ti0173 mata sedang prasyarat sistem data ambil praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R021'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R022: Prasyarat Riset Operasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R022', 'Prasyarat Riset Operasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Riset Operasi memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks operasi riset prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R022'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R023: Prasyarat Sistem Operasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R023', 'Prasyarat Sistem Operasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Operasi memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks operasi prasyarat sistem tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R023'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R024: Prasyarat Pendidikan Pancasila
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R024', 'Prasyarat Pendidikan Pancasila',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pendidikan Pancasila memiliki prasyarat: SKS Tempuh >= 40. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pancasila kuliah mata sks pendidikan prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R024'), 'sks_lulus', '>=', '40');


-- -----------------------------------------------------------
-- RULE R025: Prasyarat Pemrograman Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R025', 'Prasyarat Pemrograman Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Web memiliki prasyarat: AlPro >= D & SBD >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah alpro mata prasyarat ambil pemrograman');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R025'), 'algoritma_pemrograman', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R025'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R026: Prasyarat Praktikum Pemrograman Web Sedang ambil ProgWeb-TI0243
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R026', 'Prasyarat Praktikum Pemrograman Web Sedang ambil ProgWeb-TI0243',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Pemrograman Web Sedang ambil ProgWeb-TI0243 memiliki prasyarat: OR ProgWeb-TI0243 >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sedang prasyarat ambil progweb pemrograman praktikum ti0243');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R026'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R027: Prasyarat Kecerdasan Buatan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R027', 'Prasyarat Kecerdasan Buatan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kecerdasan Buatan memiliki prasyarat: SKS Tempuh >= 47. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah kecerdasan mata sks prasyarat tempuh buatan ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R027'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R028: Prasyarat Keamanan Komputer
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R028', 'Prasyarat Keamanan Komputer',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Keamanan Komputer memiliki prasyarat: SKS Tempuh >= 47. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'keamanan kuliah mata sks prasyarat tempuh ambil komputer');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R028'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R029: Prasyarat Etika Profesi Teknologi Informasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R029', 'Prasyarat Etika Profesi Teknologi Informasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Etika Profesi Teknologi Informasi memiliki prasyarat: SKS Tempuh >= 47. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah teknologi mata sks profesi informasi prasyarat tempuh ambil etika');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R029'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R030: Prasyarat Rekayasa Perangkat Lunak Berorientasi Obyek
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R030', 'Prasyarat Rekayasa Perangkat Lunak Berorientasi Obyek',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Rekayasa Perangkat Lunak Berorientasi Obyek memiliki prasyarat: StrukDat >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata rekayasa perangkat strukdat prasyarat lunak berorientasi ambil obyek');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R030'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R031: Prasyarat Praktikum Rekayasa Perangkat Lunak Berorientasi Obyek
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R031', 'Prasyarat Praktikum Rekayasa Perangkat Lunak Berorientasi Obyek',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Rekayasa Perangkat Lunak Berorientasi Obyek memiliki prasyarat: Sedang ambil RPL-BO-TI0373 OR RPL-BO-TI0373 >= E OR (RPL & PBO >= E). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata rekayasa perangkat ti0373 sedang prasyarat lunak berorientasi ambil obyek praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R031'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R031'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R032: Prasyarat Manajemen Proyek Teknologi Informasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R032', 'Prasyarat Manajemen Proyek Teknologi Informasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Manajemen Proyek Teknologi Informasi memiliki prasyarat: SKS tempuh >= 73. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah teknologi mata sks informasi prasyarat proyek tempuh manajemen ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R032'), 'sks_lulus', '>=', '73');


-- -----------------------------------------------------------
-- RULE R033: Prasyarat Riset Teknologi Informasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R033', 'Prasyarat Riset Teknologi Informasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Riset Teknologi Informasi memiliki prasyarat: SKS lulus >= 100 & BhsInd >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah teknologi mata sks riset informasi prasyarat lulus ambil bhsind');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R033'), 'bahasa_indonesia', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R033'), 'sks_lulus', '>=', '100');


-- -----------------------------------------------------------
-- RULE R034: Prasyarat Kuliah Kerja Nyata
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R034', 'Prasyarat Kuliah Kerja Nyata',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kuliah Kerja Nyata memiliki prasyarat: SKS lulus >= 90 tanpa nilai E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata nilai sks kerja nyata prasyarat lulus tanpa ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R034'), 'kecerdasan_buatan', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R034'), 'sks_lulus', '>=', '90');


-- -----------------------------------------------------------
-- RULE R035: Prasyarat Kerja Praktik
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R035', 'Prasyarat Kerja Praktik',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kerja Praktik memiliki prasyarat: SKS lulus >= 100. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'praktik kuliah mata sks kerja prasyarat lulus ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R035'), 'sks_lulus', '>=', '100');


-- -----------------------------------------------------------
-- RULE R036: Prasyarat Skripsi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R036', 'Prasyarat Skripsi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Skripsi memiliki prasyarat: SKS lulus >= 100 & RTI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks skripsi prasyarat lulus ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R036'), 'sks_lulus', '>=', '100');


-- -----------------------------------------------------------
-- RULE R037: Prasyarat Pola Desain Antarmuka Pengguna
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R037', 'Prasyarat Pola Desain Antarmuka Pengguna',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pola Desain Antarmuka Pengguna memiliki prasyarat: IMK >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah desain pola mata pengguna prasyarat antarmuka ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R037'), 'interaksi_manusia_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R038: Prasyarat Desain Eksperimental
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R038', 'Prasyarat Desain Eksperimental',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Desain Eksperimental memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah desain mata sks eksperimental prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R038'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R039: Prasyarat Desain dan Evaluasi Antarmuka
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R039', 'Prasyarat Desain dan Evaluasi Antarmuka',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Desain dan Evaluasi Antarmuka memiliki prasyarat: IMK >= D & Statistik >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah desain mata prasyarat antarmuka statistik ambil evaluasi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R039'), 'statistik', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R039'), 'interaksi_manusia_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R040: Prasyarat Pemodelan Proses Bisnis
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R040', 'Prasyarat Pemodelan Proses Bisnis',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemodelan Proses Bisnis memiliki prasyarat: RPL >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata pemodelan bisnis prasyarat ambil proses');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R040'), 'rekayasa_perangkat_lunak', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R041: Prasyarat Test Engineering
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R041', 'Prasyarat Test Engineering',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Test Engineering memiliki prasyarat: RPL >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata prasyarat test engineering ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R041'), 'rekayasa_perangkat_lunak', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R042: Prasyarat Internet of Things
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R042', 'Prasyarat Internet of Things',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Internet of Things memiliki prasyarat: AlPro >= C & JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'things kuliah alpro mata jarkom internet prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R042'), 'algoritma_pemrograman', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R042'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R043: Prasyarat Machine Learning
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R043', 'Prasyarat Machine Learning',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Machine Learning memiliki prasyarat: AI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil kuliah mata prasyarat machine learning ai');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R043'), 'kecerdasan_buatan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R044: Prasyarat Jaringan Syaraf Tiruan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R044', 'Prasyarat Jaringan Syaraf Tiruan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Jaringan Syaraf Tiruan memiliki prasyarat: AI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata tiruan syaraf jaringan prasyarat ambil ai');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R044'), 'kecerdasan_buatan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R045: Prasyarat Knowledge-Based System
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R045', 'Prasyarat Knowledge-Based System',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Knowledge-Based System memiliki prasyarat: AI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'knowledge kuliah mata based prasyarat system ambil ai');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R045'), 'kecerdasan_buatan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R046: Prasyarat Pemrosesan Bahasa Natural
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R046', 'Prasyarat Pemrosesan Bahasa Natural',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrosesan Bahasa Natural memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks natural pemrosesan bahasa prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R046'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R047: Prasyarat Pemrosesan Citra Digital
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R047', 'Prasyarat Pemrosesan Citra Digital',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrosesan Citra Digital memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil kuliah mata sks pemrosesan prasyarat tempuh digital citra');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R047'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R048: Prasyarat Pemrosesan Sinyal Digital
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R048', 'Prasyarat Pemrosesan Sinyal Digital',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrosesan Sinyal Digital memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sinyal sks pemrosesan prasyarat tempuh digital ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R048'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R049: Prasyarat Game Engine
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R049', 'Prasyarat Game Engine',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Game Engine memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah game mata sks engine prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R049'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R050: Prasyarat Pemrograman Perangkat Bergerak Berbasis Android
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R050', 'Prasyarat Pemrograman Perangkat Bergerak Berbasis Android',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Perangkat Bergerak Berbasis Android memiliki prasyarat: PBO >= C OR RPL-BO >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata perangkat prasyarat android ambil berbasis pemrograman bergerak');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R050'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R050'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R051: Prasyarat Pemrograman Perangkat Bergerak Berbasis iOS
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R051', 'Prasyarat Pemrograman Perangkat Bergerak Berbasis iOS',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Perangkat Bergerak Berbasis iOS memiliki prasyarat: PBO >= C OR RPL-BO >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata perangkat prasyarat ambil berbasis pemrograman bergerak');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R051'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R051'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R052: Prasyarat Pemrograman Perangkat Bergerak Berbasis Hybrid
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R052', 'Prasyarat Pemrograman Perangkat Bergerak Berbasis Hybrid',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Perangkat Bergerak Berbasis Hybrid memiliki prasyarat: PBO >= C OR RPL-BO >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata hybrid perangkat prasyarat ambil berbasis pemrograman bergerak');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R052'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R052'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R053: Prasyarat Pemrograman Desktop
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R053', 'Prasyarat Pemrograman Desktop',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Desktop memiliki prasyarat: StrukDat >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata desktop strukdat prasyarat ambil pemrograman');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R053'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R054: Prasyarat Pemrograman Web Lanjut
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R054', 'Prasyarat Pemrograman Web Lanjut',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Web Lanjut memiliki prasyarat: ProgWeb >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'lanjut kuliah mata prasyarat ambil progweb pemrograman');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R054'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R055: Prasyarat Administrasi Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R055', 'Prasyarat Administrasi Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Administrasi Basis Data memiliki prasyarat: SBD >= C & PrSBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil kuliah basis mata prasyarat data prsbd administrasi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R055'), 'sistem_basis_data', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R055'), 'routing_switching', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R055'), 'praktikum_sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R056: Prasyarat Data Warehouse
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R056', 'Prasyarat Data Warehouse',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Data Warehouse memiliki prasyarat: SBD >= C & PrSBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata prasyarat data prsbd ambil warehouse');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R056'), 'sistem_basis_data', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R056'), 'routing_switching', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R056'), 'praktikum_sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R057: Prasyarat Basis Data Terdistribusi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R057', 'Prasyarat Basis Data Terdistribusi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Basis Data Terdistribusi memiliki prasyarat: SBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah basis mata prasyarat data ambil terdistribusi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R057'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R058: Prasyarat Keamanan Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R058', 'Prasyarat Keamanan Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Keamanan Basis Data memiliki prasyarat: SBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'keamanan kuliah basis mata prasyarat data ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R058'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R059: Prasyarat Administrasi Basis Data Non Relasional
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R059', 'Prasyarat Administrasi Basis Data Non Relasional',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Administrasi Basis Data Non Relasional memiliki prasyarat: SBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil kuliah basis mata relasional prasyarat data administrasi');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R059'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R060: Prasyarat Enterprise Network InLAN ⩾ C OR RS-TI0153
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R060', 'Prasyarat Enterprise Network InLAN ⩾ C OR RS-TI0153',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Enterprise Network InLAN ⩾ C OR RS-TI0153 memiliki prasyarat: >= C & (belum pernah ambil BridgingSwitching-TIP463 OR BS-TIP463 <= D). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pernah kuliah belum mata ti0153 inlan prasyarat network enterprise ambil tip463 bridgingswitching');


-- -----------------------------------------------------------
-- RULE R061: Prasyarat Cloud Infrastructure SKS lulus ⩾ 51 &
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R061', 'Prasyarat Cloud Infrastructure SKS lulus ⩾ 51 &',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Cloud Infrastructure SKS lulus ⩾ 51 & memiliki prasyarat: JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata infrastructure sks jarkom prasyarat lulus ambil cloud');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R061'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R062: Prasyarat Pengantar Keamanan Jaringan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R062', 'Prasyarat Pengantar Keamanan Jaringan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pengantar Keamanan Jaringan memiliki prasyarat: JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'keamanan pengantar kuliah mata jarkom jaringan prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R062'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R063: Prasyarat Jaringan Nir Kabel
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R063', 'Prasyarat Jaringan Nir Kabel',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Jaringan Nir Kabel memiliki prasyarat: InLAN >= D OR RS >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata kabel jaringan inlan prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R063'), 'infrastruktur_lan', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R063'), 'routing_switching', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R064: Prasyarat Otomasi Jaringan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R064', 'Prasyarat Otomasi Jaringan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Otomasi Jaringan memiliki prasyarat: JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata jarkom otomasi jaringan prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R064'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R065: Prasyarat Teknologi WAN
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R065', 'Prasyarat Teknologi WAN',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Teknologi WAN memiliki prasyarat: EN >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah teknologi mata prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R065'), 'enterprise_network', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R066: Prasyarat Algoritma Graf
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R066', 'Prasyarat Algoritma Graf',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Algoritma Graf memiliki prasyarat: SKS tempuh >= 35. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks prasyarat algoritma graf tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R066'), 'sks_lulus', '>=', '35');


-- -----------------------------------------------------------
-- RULE R067: Prasyarat Analisis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R067', 'Prasyarat Analisis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Analisis Data memiliki prasyarat: Statistik Stat >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah stat mata prasyarat data analisis statistik ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R067'), 'statistik', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R068: Prasyarat Bahasa Inggris Informatika
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R068', 'Prasyarat Bahasa Inggris Informatika',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Bahasa Inggris Informatika memiliki prasyarat: Lulus ICE. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata informatika bahasa prasyarat lulus ambil inggris');


-- -----------------------------------------------------------
-- RULE R069: Prasyarat Competitive Programming
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R069', 'Prasyarat Competitive Programming',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Competitive Programming memiliki prasyarat: Strukdat >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'programming kuliah competitive mata strukdat prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R069'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R070: Prasyarat Deep Learning
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R070', 'Prasyarat Deep Learning',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Deep Learning memiliki prasyarat: JST >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata deep prasyarat ambil learning');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R070'), 'jaringan_syaraf_tiruan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R071: Prasyarat Desain Game
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R071', 'Prasyarat Desain Game',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Desain Game memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah desain game mata sks prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R071'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R072: Prasyarat Digital Humanities
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R072', 'Prasyarat Digital Humanities',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Digital Humanities memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah humanities mata sks prasyarat tempuh digital ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R072'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R073: Prasyarat E-Commerce
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R073', 'Prasyarat E-Commerce',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah E-Commerce memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah commerce mata sks prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R073'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R074: Prasyarat E-Government
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R074', 'Prasyarat E-Government',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah E-Government memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks government prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R074'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R075: Prasyarat Game Audio
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R075', 'Prasyarat Game Audio',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Game Audio memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah game audio mata sks prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R075'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R076: Prasyarat Grafika Game
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R076', 'Prasyarat Grafika Game',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Grafika Game memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah game mata sks prasyarat tempuh ambil grafika');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R076'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R077: Prasyarat Kompresi Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R077', 'Prasyarat Kompresi Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kompresi Data memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah kompresi mata sks prasyarat data tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R077'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R078: Prasyarat Komunikasi Bisnis
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R078', 'Prasyarat Komunikasi Bisnis',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Komunikasi Bisnis memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks komunikasi bisnis prasyarat tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R078'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R079: Prasyarat Kriptografi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R079', 'Prasyarat Kriptografi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kriptografi memiliki prasyarat: KaKom >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kriptografi kuliah mata kakom prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R079'), 'keamanan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R080: Prasyarat Manajemen Konten Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R080', 'Prasyarat Manajemen Konten Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Manajemen Konten Web memiliki prasyarat: SKS tempuh >= 35. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks konten prasyarat tempuh manajemen ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R080'), 'sks_lulus', '>=', '35');


-- -----------------------------------------------------------
-- RULE R081: Prasyarat Pemrograman Berorientasi Layanan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R081', 'Prasyarat Pemrograman Berorientasi Layanan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Berorientasi Layanan memiliki prasyarat: PBO >= C OR RPL-BO >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata layanan prasyarat berorientasi ambil pemrograman');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R081'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R081'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R082: Prasyarat Praktikum Keahlian Khusus - SAP
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R082', 'Prasyarat Praktikum Keahlian Khusus - SAP',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Keahlian Khusus - SAP memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil kuliah khusus mata sks prasyarat tempuh keahlian praktikum');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R082'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R083: Prasyarat Semantic Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R083', 'Prasyarat Semantic Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Semantic Web memiliki prasyarat: ProgWeb >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata semantic prasyarat ambil progweb');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R083'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R084: Prasyarat Sistem Informasi Geografis
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R084', 'Prasyarat Sistem Informasi Geografis',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Informasi Geografis memiliki prasyarat: SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata sks informasi prasyarat sistem tempuh ambil geografis');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R084'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R085: Prasyarat Sistem Pakar
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R085', 'Prasyarat Sistem Pakar',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Pakar memiliki prasyarat: AI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pakar kuliah mata prasyarat sistem ambil ai');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R085'), 'kecerdasan_buatan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R086: Prasyarat Technopreneurship dan Manajemen Inovasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R086', 'Prasyarat Technopreneurship dan Manajemen Inovasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Technopreneurship dan Manajemen Inovasi memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah technopreneurship mata sks inovasi prasyarat tempuh manajemen ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R086'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R087: Prasyarat Teknik Animasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R087', 'Prasyarat Teknik Animasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Teknik Animasi memiliki prasyarat: ProgWeb >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata teknik prasyarat ambil animasi progweb');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R087'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R088: Prasyarat Forensic Text
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R088', 'Prasyarat Forensic Text',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Forensic Text memiliki prasyarat: SKS tempuh >= 51 & AI >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'text kuliah mata sks prasyarat forensic tempuh ambil ai');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R088'), 'kecerdasan_buatan', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R088'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R089: Prasyarat UX Writing dan Storytelling IMK ⩾ D &
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R089', 'Prasyarat UX Writing dan Storytelling IMK ⩾ D &',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah UX Writing dan Storytelling IMK ⩾ D & memiliki prasyarat: SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah mata storytelling sks prasyarat tempuh writing ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R089'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R090: Prasyarat Visualisasi Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R090', 'Prasyarat Visualisasi Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Visualisasi Data memiliki prasyarat: SKS Tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kuliah visualisasi mata sks prasyarat data tempuh ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R090'), 'sks_lulus', '>=', '70');
