"""
train_model.py — Melatih model Naive Bayes + TF-IDF untuk Intent Classification
Dijalankan SEKALI untuk menghasilkan file model yang dibaca oleh Java.

Cara jalankan:
    cd ChatbotInfoInformatika/ml
    python train_model.py

Output:
    model_output/vocabulary.json    → kosa kata TF-IDF
    model_output/tfidf_weights.json → bobot TF-IDF per kata per kelas
    model_output/model_info.json    → metadata model + akurasi
"""

import json
import math
import os
import re
from collections import defaultdict

import pandas as pd

# ============================================================
# STEP 1: LOAD DATASET
# ============================================================

DATASET_PATH = "../data/dataset_intent.csv"
OUTPUT_DIR = "model_output"
os.makedirs(OUTPUT_DIR, exist_ok=True)

print("=" * 50)
print("TRAINING INTENT CLASSIFIER")
print("=" * 50)

df = pd.read_csv(DATASET_PATH)
print(f"\n✅ Dataset dimuat: {len(df)} baris, {df['intent'].nunique()} intent")
print(f"   Intent: {sorted(df['intent'].unique())}")
print(f"\n   Distribusi intent:")
for intent, count in df['intent'].value_counts().items():
    print(f"   - {intent}: {count} contoh")

# ============================================================
# STEP 2: PREPROCESSING
# ============================================================

STOPWORDS_ID = {
    'yang', 'dan', 'di', 'ke', 'dari', 'ini', 'itu', 'dengan', 'untuk',
    'adalah', 'ada', 'apa', 'apakah', 'saya', 'kamu', 'kami', 'kita',
    'bisa', 'tidak', 'ya', 'atau', 'jika', 'maka', 'sudah',
    'akan', 'masih', 'lebih', 'sangat', 'punya', 'cara', 'bagaimana',
    'berapa', 'siapa', 'kapan', 'dimana', 'mengapa', 'kenapa', 'saat',
    'pada', 'dalam', 'oleh', 'agar', 'supaya', 'kalau', 'bila', 'juga',
    'pun', 'pula', 'mau', 'ingin', 'hendak', 'telah', 'belum',
    'saja', 'hanya', 'setiap', 'semua', 'para', 'nya', 'lah', 'kah',
    'nih', 'dong', 'deh', 'tuh', 'gitu', 'gini', 'gimana', 'emang',
    'banget', 'aja', 'dulu', 'udah', 'udahan', 'ga', 'gak', 'nggak'
}

def preprocess(text):
    """Tokenisasi + lowercase + hapus stopword + hapus angka pendek"""
    text = text.lower()
    text = re.sub(r'[^\w\s]', ' ', text)   # hapus tanda baca
    tokens = text.split()
    tokens = [t for t in tokens if t not in STOPWORDS_ID and len(t) > 2]
    return tokens

df['tokens'] = df['pertanyaan'].apply(preprocess)
print(f"\n✅ Preprocessing selesai")

# ============================================================
# STEP 3: BUAT VOCABULARY (TF-IDF)
# ============================================================

# Hitung Document Frequency
doc_freq = defaultdict(int)
all_docs = df['tokens'].tolist()
N = len(all_docs)

for tokens in all_docs:
    unique_tokens = set(tokens)
    for token in unique_tokens:
        doc_freq[token] += 1

# Buat vocabulary
vocabulary = {
    word: idx for idx, word in enumerate(
        sorted(w for w, f in doc_freq.items() if f >= 1)
    )
}
print(f"✅ Vocabulary: {len(vocabulary)} kata unik")

# Hitung IDF
idf = {}
for word, df_count in doc_freq.items():
    if word in vocabulary:
        idf[word] = math.log((N + 1) / (df_count + 1)) + 1  # smooth IDF

# ============================================================
# STEP 4: LATIH NAIVE BAYES (Multinomial)
# ============================================================

intents = sorted(df['intent'].unique())
intent_to_idx = {intent: i for i, intent in enumerate(intents)}

# Hitung prior probability setiap intent
intent_counts = df['intent'].value_counts()
prior = {}
for intent in intents:
    prior[intent] = math.log(intent_counts[intent] / N)

# Hitung likelihood dengan Laplace smoothing + TF-IDF
word_counts_per_class = defaultdict(lambda: defaultdict(float))
total_words_per_class = defaultdict(float)

for _, row in df.iterrows():
    intent = row['intent']
    for token in row['tokens']:
        if token in vocabulary:
            tf = row['tokens'].count(token)
            tfidf_score = tf * idf.get(token, 1)
            word_counts_per_class[intent][token] += tfidf_score
            total_words_per_class[intent] += tfidf_score

V = len(vocabulary)
log_likelihood = {}
for intent in intents:
    log_likelihood[intent] = {}
    total = total_words_per_class[intent]
    for word in vocabulary:
        count = word_counts_per_class[intent].get(word, 0)
        log_likelihood[intent][word] = math.log((count + 1) / (total + V))

print(f"✅ Model Naive Bayes terlatih untuk {len(intents)} intent")

# ============================================================
# STEP 5: EVALUASI
# ============================================================

def predict(tokens):
    """Prediksi intent untuk list token"""
    scores = {}
    for intent in intents:
        score = prior[intent]
        for token in tokens:
            if token in vocabulary and token in log_likelihood[intent]:
                score += log_likelihood[intent][token]
        scores[intent] = score
    best = max(scores, key=scores.get)
    return best, scores

correct = 0
wrong_predictions = []
for _, row in df.iterrows():
    predicted, _ = predict(row['tokens'])
    if predicted == row['intent']:
        correct += 1
    else:
        wrong_predictions.append({
            'pertanyaan': row['pertanyaan'],
            'expected': row['intent'],
            'predicted': predicted
        })

accuracy = correct / len(df) * 100
print(f"\n📊 AKURASI TRAINING: {accuracy:.1f}% ({correct}/{len(df)})")

if wrong_predictions:
    print(f"\n⚠️  Prediksi salah ({len(wrong_predictions)} kasus):")
    for wp in wrong_predictions[:5]:  # tampilkan max 5
        print(f"   \"{wp['pertanyaan']}\"")
        print(f"   → Expected: {wp['expected']}, Predicted: {wp['predicted']}")

# ============================================================
# STEP 6: SIMPAN MODEL KE JSON
# ============================================================

with open(f"{OUTPUT_DIR}/vocabulary.json", "w", encoding="utf-8") as f:
    json.dump({"vocabulary": list(vocabulary.keys()), "idf": idf}, f, ensure_ascii=False, indent=2)

with open(f"{OUTPUT_DIR}/tfidf_weights.json", "w", encoding="utf-8") as f:
    json.dump({"log_likelihood": log_likelihood, "prior": prior}, f, ensure_ascii=False, indent=2)

with open(f"{OUTPUT_DIR}/model_info.json", "w", encoding="utf-8") as f:
    json.dump({
        "intents": intents,
        "vocabulary_size": len(vocabulary),
        "training_samples": len(df),
        "accuracy_training": round(accuracy, 2),
        "stopwords": list(STOPWORDS_ID),
        "algorithm": "Multinomial Naive Bayes + TF-IDF",
        "language": "Indonesian"
    }, f, ensure_ascii=False, indent=2)

print(f"\n✅ Model disimpan ke folder '{OUTPUT_DIR}/'")
print(f"   - vocabulary.json    ({len(vocabulary)} kata)")
print(f"   - tfidf_weights.json ({len(intents)} intent)")
print(f"   - model_info.json")
print(f"\n🎉 TRAINING SELESAI!")
print(f"   Salin folder 'model_output/' ke:")
print(f"   ChatbotInfoInformatika/src/main/resources/com/chatbot/informatika/")
print(f"\n   Perintah copy:")
print(f"   cp -r model_output/ ../src/main/resources/com/chatbot/informatika/")

# ============ TEST INTERAKTIF ============
print("\n--- TEST MANUAL ---")
test_questions = [
    "apakah saya bisa cumlaude ipk 3.8",
    "syarat skripsi semester 7",
    "cara daftar beasiswa kip",
    "ipk saya 1.5 apakah do",
    "minimal kehadiran berapa persen"
]

for q in test_questions:
    tokens = preprocess(q)
    predicted, scores = predict(tokens)
    print(f"Q: \"{q}\"")
    print(f"   → Intent: {predicted}")
    print()