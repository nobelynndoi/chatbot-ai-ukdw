import sqlite3

def query():
    conn = sqlite3.connect('ChatbotInfoInformatika/data/knowledge_base.db')
    cur = conn.cursor()
    cur.execute("SELECT rule_code, rule_name, keywords, conclusion FROM rules WHERE rule_code IN ('R033', 'R034', 'R035', 'R050') OR keywords LIKE '%rpl%' OR keywords LIKE '%pbo%'")
    for row in cur.fetchall():
        print(f"Code: {row[0]}")
        print(f"Name: {row[1]}")
        print(f"Keywords: {row[2]}")
        print(f"Conclusion: {row[3]}")
        print("-" * 50)
    conn.close()

if __name__ == '__main__':
    query()
