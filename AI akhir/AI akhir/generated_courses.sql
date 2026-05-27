
-- -----------------------------------------------------------
-- RULE R013: Prasyarat Praktikum Teknologi Komputer
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R013', 'Prasyarat Praktikum Teknologi Komputer',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Teknologi Komputer memiliki prasyarat: Sedang ambil TeKom-TI0012 OR TeKom >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata ti0012 praktikum komputer tekom teknologi kuliah prasyarat sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R013'), 'teknologi_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R014: Prasyarat Praktikum Jaringan Komputer
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R014', 'Prasyarat Praktikum Jaringan Komputer',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Jaringan Komputer memiliki prasyarat: Sedang ambil JarKom-TI0052 OR JarKom >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata praktikum jarkom komputer ti0052 jaringan prasyarat kuliah sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R014'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R015: Prasyarat Praktikum Algoritma dan Pem-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R015', 'Prasyarat Praktikum Algoritma dan Pem-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Algoritma dan Pem- memiliki prasyarat: Sedang ambil AlPro-TI0073 OR rograman AlPro >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'alpro algoritma mata praktikum ti0073 rograman kuliah prasyarat sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R015'), 'algoritma_pemrograman', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R016: Prasyarat rograman
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R016', 'Prasyarat rograman',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah rograman memiliki prasyarat: Matematika Diskrit -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'matematika mata rograman diskrit kuliah prasyarat ambil');


-- -----------------------------------------------------------
-- RULE R017: Prasyarat Matematika Diskrit
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R017', 'Prasyarat Matematika Diskrit',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Matematika Diskrit memiliki prasyarat: Arsitektur dan Organisasi Kom- - puter 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'matematika ambil puter mata arsitektur organisasi kuliah prasyarat diskrit');


-- -----------------------------------------------------------
-- RULE R018: Prasyarat Struktur Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R018', 'Prasyarat Struktur Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Struktur Data memiliki prasyarat: AlPro >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'alpro mata data struktur kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R018'), 'algoritma_pemrograman', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R019: Prasyarat Praktikum Struktur Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R019', 'Prasyarat Praktikum Struktur Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Struktur Data memiliki prasyarat: Sedang ambil StrukDat-TI0133 OR StrukDat >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata praktikum data ti0133 struktur kuliah prasyarat strukdat sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R019'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R020: Prasyarat Infrastruktur LAN
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R020', 'Prasyarat Infrastruktur LAN',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Infrastruktur LAN memiliki prasyarat: JarKom-TI0052 >= D & (Belum pernah ambil RR-TIP093 OR RR-TIP093 <= E). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'tip093 mata infrastruktur jarkom lan belum ti0052 pernah kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R020'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R021: Prasyarat Praktikum Infrastruktur LAN
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R021', 'Prasyarat Praktikum Infrastruktur LAN',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Infrastruktur LAN memiliki prasyarat: SedangambilInLAN-TI0153OR InLAN >= E OR RS-TI0153 >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ti0153 sedangambilinlan praktikum mata infrastruktur lan prasyarat kuliah inlan ti0153or ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R021'), 'infrastruktur_lan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R022: Prasyarat Sistem Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R022', 'Prasyarat Sistem Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Basis Data memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'basis mata sks data tempuh sistem kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R022'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R023: Prasyarat Praktikum Sistem Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R023', 'Prasyarat Praktikum Sistem Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Sistem Basis Data memiliki prasyarat: Sedang ambil SBD-TI0173 OR SBD >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'basis mata praktikum data sistem ti0173 kuliah prasyarat sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R023'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R024: Prasyarat Riset Operasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R024', 'Prasyarat Riset Operasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Riset Operasi memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks tempuh kuliah prasyarat operasi riset ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R024'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R025: Prasyarat Sistem Operasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R025', 'Prasyarat Sistem Operasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Operasi memiliki prasyarat: SKS tempuh >= 30. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks tempuh sistem kuliah prasyarat operasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R025'), 'sks_lulus', '>=', '30');


-- -----------------------------------------------------------
-- RULE R026: Prasyarat Pendidikan Pancasila
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R026', 'Prasyarat Pendidikan Pancasila',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pendidikan Pancasila memiliki prasyarat: SKS Tempuh >= 40. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks tempuh pancasila prasyarat kuliah pendidikan ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R026'), 'sks_lulus', '>=', '40');


-- -----------------------------------------------------------
-- RULE R027: Prasyarat Pemrograman Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R027', 'Prasyarat Pemrograman Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Web memiliki prasyarat: AlPro >= D & SBD >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'alpro mata pemrograman kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R027'), 'algoritma_pemrograman', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R027'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R028: Prasyarat Praktikum Pemrograman Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R028', 'Prasyarat Praktikum Pemrograman Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Pemrograman Web memiliki prasyarat: Sedang ambil ProgWeb-TI0243 OR ProgWeb-TI0243 >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata progweb praktikum pemrograman kuliah prasyarat ti0243 sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R028'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R029: Prasyarat Kecerdasan Buatan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R029', 'Prasyarat Kecerdasan Buatan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kecerdasan Buatan memiliki prasyarat: SKS Tempuh >= 47. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kecerdasan buatan sks mata tempuh kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R029'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R030: Prasyarat Keamanan Komputer
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R030', 'Prasyarat Keamanan Komputer',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Keamanan Komputer memiliki prasyarat: SKS Tempuh >= 47. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks komputer tempuh prasyarat kuliah keamanan ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R030'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R031: Prasyarat Etika Profesi Teknologi Informa-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R031', 'Prasyarat Etika Profesi Teknologi Informa-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Etika Profesi Teknologi Informa- memiliki prasyarat: SKS Tempuh >= 47 si. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'etika mata sks tempuh teknologi informa profesi kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R031'), 'sks_lulus', '>=', '47');


-- -----------------------------------------------------------
-- RULE R032: Prasyarat si
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R032', 'Prasyarat si',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah si memiliki prasyarat: Rekayasa Perangkat Lunak Ber- StrukDat >= D orienta Obyek. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'rekayasa mata lunak orienta perangkat strukdat kuliah prasyarat obyek ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R032'), 'struktur_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R033: Prasyarat Rekayasa Perangkat Lunak Ber-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R033', 'Prasyarat Rekayasa Perangkat Lunak Ber-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Rekayasa Perangkat Lunak Ber- memiliki prasyarat: Praktikum Rekayasa Perangkat Sedang ambil RPL-BO-TI0373 Lunak Berorientasi Obyek OR RPL-BO-TI0373 >= E OR (RPL & PBO >= E). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'rekayasa mata lunak praktikum berorientasi ti0373 perangkat kuliah prasyarat obyek sedang ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R033'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R033'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R034: Prasyarat orientasi Obyek
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R034', 'Prasyarat orientasi Obyek',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah orientasi Obyek memiliki prasyarat: ManajemenProyekTeknologiIn- SKS tempuh >= 73 formasi. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'manajemenproyekteknologiin mata sks formasi tempuh kuliah prasyarat obyek orientasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R034'), 'sks_lulus', '>=', '73');


-- -----------------------------------------------------------
-- RULE R035: Prasyarat Praktikum Rekayasa Perangkat
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R035', 'Prasyarat Praktikum Rekayasa Perangkat',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Rekayasa Perangkat memiliki prasyarat: Riset Teknologi Informasi SKS lulus >= 100 & BhsInd >= D 31. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'rekayasa mata sks praktikum teknologi perangkat riset kuliah prasyarat lulus informasi bhsind ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R035'), 'bahasa_indonesia', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R036: Prasyarat Kuliah Kerja Nyata
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R036', 'Prasyarat Kuliah Kerja Nyata',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kuliah Kerja Nyata memiliki prasyarat: SKS lulus >= 90 tanpa nilai E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil mata sks nilai nyata tanpa kerja prasyarat lulus kuliah');


-- -----------------------------------------------------------
-- RULE R037: Prasyarat Kerja Praktik
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R037', 'Prasyarat Kerja Praktik',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kerja Praktik memiliki prasyarat: SKS lulus >= 100. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks kuliah praktik kerja prasyarat lulus ambil');


-- -----------------------------------------------------------
-- RULE R038: Prasyarat Skripsi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R038', 'Prasyarat Skripsi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Skripsi memiliki prasyarat: SKS lulus >= 100 & RTI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks skripsi kuliah prasyarat lulus ambil');


-- -----------------------------------------------------------
-- RULE R039: Prasyarat Keamanan Basis Data
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R039', 'Prasyarat Keamanan Basis Data',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Keamanan Basis Data memiliki prasyarat: SBD >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'basis mata data prasyarat kuliah keamanan ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R039'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R040: Prasyarat AdministrasiBasisDataNonRe-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R040', 'Prasyarat AdministrasiBasisDataNonRe-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah AdministrasiBasisDataNonRe- memiliki prasyarat: SBD >= C lasional. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata lasional administrasibasisdatanonre kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R040'), 'sistem_basis_data', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R041: Prasyarat lasional
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R041', 'Prasyarat lasional',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah lasional memiliki prasyarat: Enterprise Network InLAN >= C OR RS-TI0153 >= C & (belum pernah ambil BridgingSwitching-TIP463 OR BS-TIP463 <= D). Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'enterprise ti0153 lasional mata bridgingswitching network belum prasyarat pernah tip463 kuliah inlan ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R041'), 'infrastruktur_lan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R042: Prasyarat Enterprise Network
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R042', 'Prasyarat Enterprise Network',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Enterprise Network memiliki prasyarat: Cloud Infrastructure SKS lulus >= 51 & JarKom >= C & SO >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'enterprise mata sks jarkom network cloud kuliah prasyarat lulus infrastructure ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R042'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R043: Prasyarat Cloud Infrastructure
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R043', 'Prasyarat Cloud Infrastructure',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Cloud Infrastructure memiliki prasyarat: Pengantar Keamanan Jaringan JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata jarkom pengantar cloud prasyarat jaringan keamanan kuliah infrastructure ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R043'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R044: Prasyarat Pengantar Keamanan Jaringan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R044', 'Prasyarat Pengantar Keamanan Jaringan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pengantar Keamanan Jaringan memiliki prasyarat: Jaringan Nir Kabel InLAN >= D OR RS >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kabel mata keamanan pengantar prasyarat jaringan inlan kuliah ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R044'), 'infrastruktur_lan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R045: Prasyarat Jaringan Nir Kabel
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R045', 'Prasyarat Jaringan Nir Kabel',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Jaringan Nir Kabel memiliki prasyarat: Otomasi Jaringan JarKom >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'kabel mata kuliah jarkom jaringan prasyarat otomasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R045'), 'jaringan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R046: Prasyarat Otomasi Jaringan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R046', 'Prasyarat Otomasi Jaringan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Otomasi Jaringan memiliki prasyarat: Teknologi WAN EN >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata kuliah teknologi jaringan prasyarat otomasi ambil');


-- -----------------------------------------------------------
-- RULE R047: Prasyarat Teknologi WAN
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R047', 'Prasyarat Teknologi WAN',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Teknologi WAN memiliki prasyarat: Keamanan Jaringan PeKamJar >= E. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata kuliah teknologi prasyarat jaringan keamanan pekamjar ambil');


-- -----------------------------------------------------------
-- RULE R048: Prasyarat Kriptografi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R048', 'Prasyarat Kriptografi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Kriptografi memiliki prasyarat: KaKom >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata kakom kriptografi kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R048'), 'keamanan_komputer', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R049: Prasyarat Manajemen Konten Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R049', 'Prasyarat Manajemen Konten Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Manajemen Konten Web memiliki prasyarat: SKS tempuh >= 35. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks konten manajemen tempuh kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R049'), 'sks_lulus', '>=', '35');


-- -----------------------------------------------------------
-- RULE R050: Prasyarat Pemrograman Berorientasi La-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R050', 'Prasyarat Pemrograman Berorientasi La-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pemrograman Berorientasi La- memiliki prasyarat: PBO >= C OR RPL-BO >= C yanan. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata yanan pemrograman kuliah prasyarat berorientasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R050'), 'rekayasa_perangkat_lunak', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R050'), 'pemrograman_berorientasi_objek', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R051: Prasyarat yanan
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R051', 'Prasyarat yanan',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah yanan memiliki prasyarat: Pengembangan Pribadi -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pengembangan mata pribadi yanan kuliah prasyarat ambil');


-- -----------------------------------------------------------
-- RULE R052: Prasyarat Pengembangan Pribadi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R052', 'Prasyarat Pengembangan Pribadi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Pengembangan Pribadi memiliki prasyarat: Praktikum Keahlian Khusus - SKS tempuh >= 51 SAP. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'pengembangan mata sks praktikum khusus pribadi tempuh keahlian kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R052'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R053: Prasyarat Praktikum Keahlian Khusus -
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R053', 'Prasyarat Praktikum Keahlian Khusus -',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Praktikum Keahlian Khusus - memiliki prasyarat: Program Kreativitas mahasiswa -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata praktikum khusus mahasiswa program keahlian kreativitas kuliah prasyarat ambil');


-- -----------------------------------------------------------
-- RULE R054: Prasyarat SAP
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R054', 'Prasyarat SAP',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah SAP memiliki prasyarat: Program Studi Mandiri 1 -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata program studi mandiri kuliah prasyarat ambil');


-- -----------------------------------------------------------
-- RULE R055: Prasyarat Program Kreativitas mahasiswa
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R055', 'Prasyarat Program Kreativitas mahasiswa',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Program Kreativitas mahasiswa memiliki prasyarat: Program Studi Mandiri 2 -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil mata mahasiswa program studi kreativitas kuliah prasyarat mandiri');


-- -----------------------------------------------------------
-- RULE R056: Prasyarat Program Studi Mandiri 1
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R056', 'Prasyarat Program Studi Mandiri 1',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Program Studi Mandiri 1 memiliki prasyarat: Proyek Informatika Merdeka -. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil mata informatika merdeka proyek program studi kuliah prasyarat mandiri');


-- -----------------------------------------------------------
-- RULE R057: Prasyarat Program Studi Mandiri 2
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R057', 'Prasyarat Program Studi Mandiri 2',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Program Studi Mandiri 2 memiliki prasyarat: Semantic Web ProgWeb >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'ambil mata progweb program studi semantic kuliah prasyarat mandiri');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R057'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R058: Prasyarat Proyek Informatika Merdeka
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R058', 'Prasyarat Proyek Informatika Merdeka',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Proyek Informatika Merdeka memiliki prasyarat: Sistem Informasi Geografis SKS tempuh >= 51. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks informatika merdeka proyek geografis tempuh sistem kuliah prasyarat informasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R058'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R059: Prasyarat Semantic Web
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R059', 'Prasyarat Semantic Web',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Semantic Web memiliki prasyarat: Sistem Pakar AI >= C. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata pakar semantic sistem kuliah prasyarat ai ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R059'), 'kecerdasan_buatan', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R060: Prasyarat Sistem Informasi Geografis
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R060', 'Prasyarat Sistem Informasi Geografis',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Informasi Geografis memiliki prasyarat: Technopreneurship dan Manaje- SKS tempuh >= 70 men Inovasi. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks manaje geografis tempuh inovasi technopreneurship sistem kuliah prasyarat informasi ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R060'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R061: Prasyarat Sistem Pakar
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R061', 'Prasyarat Sistem Pakar',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Sistem Pakar memiliki prasyarat: Teknik Animasi ProgWeb >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata progweb pakar animasi sistem kuliah prasyarat teknik ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R061'), 'pemrograman_web', '=', 'lulus');


-- -----------------------------------------------------------
-- RULE R062: Prasyarat Technopreneurship dan Manaje-
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R062', 'Prasyarat Technopreneurship dan Manaje-',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Technopreneurship dan Manaje- memiliki prasyarat: Forensic Text SKS tempuh >= 51 & AI >= D. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata forensic sks manaje text tempuh technopreneurship kuliah prasyarat ai ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R062'), 'kecerdasan_buatan', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R062'), 'sks_lulus', '>=', '51');


-- -----------------------------------------------------------
-- RULE R063: Prasyarat men Inovasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R063', 'Prasyarat men Inovasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah men Inovasi memiliki prasyarat: UX Writing dan Storytelling IMK >= D & SKS tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata sks writing storytelling tempuh inovasi kuliah prasyarat ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R063'), 'interaksi_manusia_komputer', '=', 'lulus'),
    ((SELECT id FROM rules WHERE rule_code='R063'), 'sks_lulus', '>=', '70');


-- -----------------------------------------------------------
-- RULE R064: Prasyarat Teknik Animasi
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('R064', 'Prasyarat Teknik Animasi',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    'Mata kuliah Teknik Animasi memiliki prasyarat: Visualisasi Data SKS Tempuh >= 70. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini.',
    70, 'Buku Panduan',
    'mata visualisasi sks data tempuh animasi kuliah prasyarat teknik ambil');

INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)
VALUES
    ((SELECT id FROM rules WHERE rule_code='R064'), 'sks_lulus', '>=', '70');
