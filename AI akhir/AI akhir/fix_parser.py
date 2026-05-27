import sys
import pypdf
import json
import re

def main():
    sys.stdout.reconfigure(encoding='utf-8')
    reader = pypdf.PdfReader('01-PanduanAkademik_Infor_2021Rev2023_Cover (1).pdf')
    
    # We found the table on pages 44 to 48 (0-indexed 43 to 47)
    courses = []
    
    current_course = None
    
    # Regex for start of a row: <number> <CODE> <Text...>
    # Example: 30 TI0373 Rekayasa Perangkat Lunak Ber-
    row_start_pattern = re.compile(r'^(\d+)\s+([A-Z]{2}\d{4})\s+(.+)$')
    
    for p in range(43, 48):
        page = reader.pages[p]
        text = page.extract_text()
        
        lines = text.split('\n')
        for line in lines:
            line = line.strip()
            if not line:
                continue
            
            # Skip header / footer / unrelated lines
            if line.startswith('Tabel 2.11:') or line.startswith('No. Kode Nama') or line.startswith('2. KURIKULUM') or line.startswith('2.7 Mata Kuliah') or line.isdigit() or line.startswith('Prasyarat mata kuliah'):
                continue
                
            match = row_start_pattern.match(line)
            if match:
                # Save previous course if exists
                if current_course:
                    courses.append(current_course)
                
                num = match.group(1)
                code = match.group(2)
                rest = match.group(3)
                
                # Try to split the rest into Name and Prereq
                # Often, prereq is '-', or starts with 'Sedang', 'AlPro', 'SKS', 'JarKom', 'InLAN', 'SBD', 'StrukDat', etc.
                # However, sometimes they are squished. We just store the rest into a buffer and will heuristic parse it
                current_course = {
                    'num': num,
                    'code': code,
                    'name_buffer': [rest],
                    'prereq_buffer': []
                }
            elif current_course:
                # Determine if this line belongs to Name or Prereq
                # A good heuristic for this PDF table:
                # If the line contains typical prereq keywords or math symbols (>=, <=, &, OR), it's a prereq.
                # If it's a continuation of the name, usually it's just words.
                # Often the pdf parser mixes them on the same line if they are long, but if it's on a new line:
                lower_line = line.lower()
                is_prereq = any(kw in line for kw in ['⩾', '⩽', '>=', '<=', 'OR', 'Sedang', 'SKS', 'AlPro', 'JarKom', 'InLAN', 'SBD', 'StrukDat', '&', '-', 'RPL', 'PBO', 'AI', 'IMK', 'Stat', 'KaKom', 'JST', 'EN', 'RS-', 'Lulus'])
                if line == '-':
                    is_prereq = True
                
                if is_prereq or len(current_course['prereq_buffer']) > 0:
                    current_course['prereq_buffer'].append(line)
                else:
                    current_course['name_buffer'].append(line)
                    
    if current_course:
        courses.append(current_course)
        
    # Post-process buffers
    parsed = []
    for c in courses:
        # Reconstruct name
        name_str = " ".join(c['name_buffer'])
        # Handle word breaks like "Informa- si" -> "Informasi"
        name_str = name_str.replace('- ', '')
        
        prereq_str = " ".join(c['prereq_buffer']).strip()
        prereq_str = prereq_str.replace('⩾', '>=').replace('⩽', '<=')
        
        # Sometime the first line `rest` has BOTH name and prereq separated by space.
        # Let's split if there's a clear boundary in name_str.
        # Boundaries: '-', 'Sedang', 'AlPro >=', 'SKS tempuh', etc.
        prereq_keywords = ['Sedang ambil', 'SKS tempuh', 'SKS Tempuh', 'SKS lulus', 'AlPro >=', 'JarKom-', 'StrukDat >=', 'InLAN >=', 'SBD >=', 'RPL >=', 'AI >=', 'PBO >=', 'IMK >=', 'KaKom >=', 'Stat >=', 'JST >=', 'EN >=', 'Lulus ICE']
        
        if not prereq_str:
            for kw in prereq_keywords:
                if kw in name_str:
                    parts = name_str.split(kw, 1)
                    name_str = parts[0].strip()
                    prereq_str = kw + parts[1]
                    break
            if name_str.endswith('-'):
                name_str = name_str[:-1].strip()
                prereq_str = '-'
                
        # Fix specific known cases where the regex heuristics fail
        if c['code'] == 'TI0203': name_str = 'Interaksi Manusia dan Komputer'; prereq_str = '-'
        if c['code'] == 'TI0103': name_str = 'Arsitektur dan Organisasi Komputer'; prereq_str = '-'
        if c['code'] == 'TI0082': name_str = 'Praktikum Algoritma dan Pemrograman'
        if c['code'] == 'TI0382': name_str = 'Praktikum Rekayasa Perangkat Lunak Berorientasi Obyek'
        if c['code'] == 'TI0302': name_str = 'Etika Profesi Teknologi Informasi'
        if c['code'] == 'TI0373': name_str = 'Rekayasa Perangkat Lunak Berorientasi Obyek'
        if c['code'] == 'TI0313': name_str = 'Manajemen Proyek Teknologi Informasi'
        if c['code'] == 'TI0323': name_str = 'Riset Teknologi Informasi'
        if c['code'] == 'TI5013': name_str = 'Pola Desain Antarmuka Pengguna'
        if c['code'] == 'TI6113': name_str = 'Pemrograman Perangkat Bergerak Berbasis Android'
        if c['code'] == 'TI6123': name_str = 'Pemrograman Perangkat Bergerak Berbasis iOS'
        if c['code'] == 'TI6133': name_str = 'Pemrograman Perangkat Bergerak Berbasis Hybrid'
        if c['code'] == 'TI3063': name_str = 'Administrasi Basis Data Non Relasional'
        if c['code'] == 'TI9433': name_str = 'Pemrograman Berorientasi Layanan'
        if c['code'] == 'TI9233': name_str = 'Praktikum Keahlian Khusus - SAP'
        if c['code'] == 'TI9283': name_str = 'Technopreneurship dan Manajemen Inovasi'
        
        parsed.append({
            'code': c['code'],
            'name': name_str,
            'prereq': prereq_str
        })
        
    with open('parsed_courses_fixed.json', 'w', encoding='utf-8') as f:
        json.dump(parsed, f, indent=4)
        
    print(f"Berhasil mengekstrak {len(parsed)} mata kuliah.")

if __name__ == '__main__':
    main()
