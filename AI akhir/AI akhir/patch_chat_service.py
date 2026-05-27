import sys
import re

with open('ChatbotInfoInformatika/src/main/java/com/chatbot/informatika/service/ChatService.java', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update processCourseQuery to include the limits
old_elective_loop = '''            if (!electives.isEmpty()) {
                sb.append("✨ **Mata Kuliah Pilihan:**\\n");
                for (Course c : electives) {'''
                
new_elective_loop = '''            if (!electives.isEmpty()) {
                sb.append("✨ **Mata Kuliah Pilihan:**\\n");
                if (semester == 5) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 18 SKS)*\\n");
                if (semester == 6) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 15 SKS)*\\n");
                if (semester == 7) sb.append("   *(Batas maksimal pengambilan pilihan bebas: 15 SKS)*\\n");
                for (Course c : electives) {'''
                
content = content.replace(old_elective_loop, new_elective_loop)

# 2. Add extra source page hint to processCourseQuery
old_source_page = '''            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\\n");
            sb.append("📖 *Sumber: Buku Panduan Akademik Informatika UKDW (").append(sourcePage).append(")*\\n");
            sb.append("💡 *Tips: Pastikan Anda telah memenuhi mata kuliah prasyarat sebelum mengambil kelas tersebut.*");'''

new_source_page = '''            sb.append("━━━━━━━━━━━━━━━━━━━━━━━━━━━━\\n");
            sb.append("📖 *Sumber: Buku Panduan Akademik Informatika UKDW (").append(sourcePage).append(")*\\n");
            if (semester >= 5 && semester <= 7) sb.append("📖 *Ketentuan Elektif: Bab 2 Halaman 16*\\n");
            sb.append("💡 *Tips: Pastikan Anda telah memenuhi mata kuliah prasyarat sebelum mengambil kelas tersebut.*");'''

content = content.replace(old_source_page, new_source_page)

def patch_internal():
    lines = content.split('\n')
    start_idx = -1
    end_idx = -1
    for i, line in enumerate(lines):
        if '// --- INTERCEPT: Pertanyaan Akademis Informatika (AI-like Q&A) ---' in line:
            start_idx = i
        if 'if (!isPersonalEvaluation) {' in line and start_idx != -1:
            end_idx = i + 5
            break
            
    if start_idx == -1 or end_idx == -1:
        print("Failed to find academic QA block")
        return content
        
    academic_qa_block = lines[start_idx:end_idx]
    
    target_idx = -1
    for i, line in enumerate(lines):
        if 'if (extraction.getDetectedTopics().contains("matkul")) {' in line:
            target_idx = i + 3
            break
            
    if target_idx == -1:
        print("Failed to find matkul block")
        return content
        
    # Remove from original position
    new_lines = lines[:start_idx] + lines[end_idx:]
    
    # Recalculate target_idx
    target_idx = target_idx - (end_idx - start_idx)
    
    # Enhance the course query condition before moving
    for i, line in enumerate(new_lines):
        if 'if (extraction.getDetectedTopics().contains("matkul")) {' in line:
            new_lines[i] = '''        String semesterVal = extraction.getFacts().get("semester");
        if (semesterVal == null) semesterVal = findSemesterNumber(inputLower);
        boolean isCourseQuery = extraction.getDetectedTopics().contains("matkul") || 
            (semesterVal != null && (inputLower.contains("matkul") || inputLower.contains("mata kuliah") || inputLower.contains("kurikulum")));
        
        if (isCourseQuery) {
            String courseAnswer = processCourseQuery(extraction);
            if (courseAnswer != null && !courseAnswer.contains("PENCARIAN MATA KULIAH")) {
                return courseAnswer;
            }
        }'''
            # delete next two lines which were 'return processCourseQuery(extraction);' and '}'
            del new_lines[i+1:i+3]
            break
            
    # Now insert academic_qa_block after the course query block
    for i, line in enumerate(new_lines):
        if 'boolean hasFacts = extraction.hasFacts();' in line:
            target_idx = i
            break
            
    final_lines = new_lines[:target_idx] + academic_qa_block + new_lines[target_idx:]
    return '\n'.join(final_lines)

final_content = patch_internal()

with open('ChatbotInfoInformatika/src/main/java/com/chatbot/informatika/service/ChatService.java', 'w', encoding='utf-8') as f:
    f.write(final_content)
print('Successfully patched ChatService.java')
