import json
import re

with open('parsed_courses_fixed.json', 'r', encoding='utf-8') as f:
    courses = json.load(f)

sql_statements = []

def generate_keywords(name, prereq):
    text = name + " " + prereq
    text = re.sub(r'[^a-zA-Z0-9\s]', ' ', text).lower()
    words = text.split()
    words = [w for w in set(words) if len(w) > 3 or w in ['lan', 'sks', 'ipk', 'ai']]
    words.append("prasyarat")
    words.append("ambil")
    words.append("mata")
    words.append("kuliah")
    return " ".join(set(words))

def generate_premises(prereq):
    premises = []
    
    # Common abbreviations in the doc mapped to full names
    abbrevs = {
        'AlPro': 'algoritma_pemrograman',
        'StrukDat': 'struktur_data',
        'JarKom': 'jaringan_komputer',
        'SBD': 'sistem_basis_data',
        'InLAN': 'infrastruktur_lan',
        'ProgWeb': 'pemrograman_web',
        'RPL': 'rekayasa_perangkat_lunak',
        'PBO': 'pemrograman_berorientasi_objek',
        'Stat': 'statistik',
        'IMK': 'interaksi_manusia_komputer',
        'TeKom': 'teknologi_komputer',
        'AI': 'kecerdasan_buatan',
        'JST': 'jaringan_syaraf_tiruan',
        'BhsInd': 'bahasa_indonesia',
        'KaKom': 'keamanan_komputer',
        'EN': 'enterprise_network',
        'RS': 'routing_switching',
        'SO': 'sistem_operasi',
        'PeKamJar': 'pengantar_keamanan_jaringan',
        'PrSBD': 'praktikum_sistem_basis_data'
    }
    
    for abbr, fact_name in abbrevs.items():
        if abbr in prereq or abbr.upper() in prereq.upper():
            # If it says 'Sedang ambil X', we should ideally support it, but for simplicity
            # we will set operator '=' and value 'lulus' OR 'CONTAINS'
            # The Chatbot Inference Engine checks if the fact matches.
            premises.append((fact_name, '=', 'lulus'))
            
    if 'sks tempuh' in prereq.lower() or 'sks lulus' in prereq.lower():
        match = re.search(r'sks\s+(?:tempuh|lulus).*?(?:>=|⩾)\s*(\d+)', prereq.lower())
        if match:
            premises.append(('sks_lulus', '>=', match.group(1)))
            
    return premises

# Start index for new rules (since R012 is the last manual one in seed_rules.sql)
rule_idx = 13

for c in courses:
    code = c['code']
    name = c['name'].strip()
    prereq = c['prereq'].strip()
    
    # Clean up mixed name and prereq
    prereq_keywords = ['Sedang ambil', 'SKS tempuh', 'SKS Tempuh', 'SKS lulus', 'AlPro', 'JarKom', 'StrukDat', 'InLAN', 'SBD', 'RPL', 'AI', 'PBO', 'IMK', 'KaKom', 'Stat', 'JST', 'EN', 'Lulus ICE']
    
    if not prereq:
        for kw in prereq_keywords:
            if kw in name:
                parts = name.split(kw, 1)
                name = parts[0].strip()
                prereq = kw + parts[1]
                break
                
    if name.endswith(' ⩾ C') or name.endswith(' ⩾ D'):
        parts = name.split(' ')
        prereq = parts[-3] + ' ' + parts[-2] + ' ' + parts[-1]
        name = " ".join(parts[:-3]).strip()
        
    # Replace weird unicode 
    prereq = prereq.replace('⩾', '>=').replace('⩽', '<=').replace('ﬁ', 'fi')
    name = name.replace('ﬁ', 'fi')

    if not name or not prereq: continue
    # Skip noise rows
    if code in ['EL1133', 'KE5012']: continue
    if name.startswith('Visualisasi Data'):
        name = 'Visualisasi Data'
        prereq = 'SKS Tempuh >= 70'
    
    if prereq == '-' or prereq == '':
        continue 
        
    rule_code = f"R{rule_idx:03d}"
    rule_idx += 1
    
    conclusion = f"Mata kuliah {name} memiliki prasyarat: {prereq}. Pastikan Anda telah memenuhi syarat tersebut sebelum mengambil mata kuliah ini."
    keywords = generate_keywords(name, prereq)
    
    sql = f"""
-- -----------------------------------------------------------
-- RULE {rule_code}: Prasyarat {name}
-- -----------------------------------------------------------
INSERT OR IGNORE INTO rules (rule_code, rule_name, category_id, conclusion, priority, source_page, keywords)
VALUES ('{rule_code}', 'Prasyarat {name}',
    (SELECT id FROM rule_categories WHERE name='Akademik'),
    '{conclusion}',
    70, 'Buku Panduan',
    '{keywords}');
"""
    sql_statements.append(sql)
    
    premises = generate_premises(prereq)
    if premises:
        sql_statements.append("INSERT OR IGNORE INTO rule_premises (rule_id, fact_name, operator, fact_value)\nVALUES")
        val_statements = []
        for fact_name, operator, fact_value in premises:
            val_statements.append(f"    ((SELECT id FROM rules WHERE rule_code='{rule_code}'), '{fact_name}', '{operator}', '{fact_value}')")
        # Ensure distinct premises to avoid SQLite UNIQUE constraint failures
        # Some prereq strings might trigger the same fact twice
        seen = set()
        unique_vals = []
        for v in val_statements:
            if v not in seen:
                seen.add(v)
                unique_vals.append(v)
        sql_statements.append(",\n".join(unique_vals) + ";\n")

with open('generated_courses_fixed.sql', 'w', encoding='utf-8') as f:
    f.write("\n".join(sql_statements))
    
print(f"Generated SQL for {rule_idx - 13} courses with prerequisites.")
