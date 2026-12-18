# Category and Sentiment Extractor
#
# Requirements:
#   pip install pandas numpy nltk
#
# Expected input files:
#   customer_reviews.csv
#   taxonomy.csv
#
# Expected columns:
#   customer_reviews.csv: slno, review text (second column)
#   taxonomy.csv: Subtopic, PrimaryKeywords, AdditionalKeywords, ExcludeKeywords
#
# Run:
#   python category_sentiment_extractor.py
#
# Output:
#   mapped_data.csv
#   sentiment_mapped_data.csv

from pathlib import Path
import re

import numpy as np
import pandas as pd
import nltk
from nltk.sentiment.vader import SentimentIntensityAnalyzer


# ------------------------------- Configuration -------------------------------

BASE_DIR = Path(__file__).resolve().parent
REVIEWS_FILE = BASE_DIR / "customer_reviews.csv"
TAXONOMY_FILE = BASE_DIR / "taxonomy.csv"
MAPPED_FILE = BASE_DIR / "mapped_data.csv"
SENTIMENT_FILE = BASE_DIR / "sentiment_mapped_data.csv"

# Download the VADER lexicon if it is not already installed.
try:
    SENTIMENT_ANALYZER = SentimentIntensityAnalyzer()
except LookupError:
    nltk.download("vader_lexicon", quiet=True)
    SENTIMENT_ANALYZER = SentimentIntensityAnalyzer()


# ------------------------------- Helper functions ----------------------------

def clean_text(value: object) -> str:
    """Remove punctuation while retaining letters, numbers, and whitespace."""
    if pd.isna(value):
        return ""
    return re.sub(r"[^\w\s]", " ", str(value)).strip()


def parse_keywords(value: object) -> list[str]:
    """Parse comma-separated taxonomy keywords, removing surrounding quotes."""
    if pd.isna(value):
        return []
    return [item.strip().strip('"').strip("'").lower()
            for item in str(value).split(",") if item.strip()]


def keyword_matches(keywords: list[str], words: set[str]) -> bool:
    """Match exact keywords or taxonomy entries ending in '*' as prefixes."""
    for keyword in keywords:
        if keyword.endswith("*"):
            prefix = keyword[:-1]
            if prefix and any(word.startswith(prefix) for word in words):
                return True
        elif keyword in words:
            return True
    return False


def classify_sentiment(text: str) -> int:
    """Return 1 (positive), 0 (neutral), or -1 (negative) using VADER."""
    compound = SENTIMENT_ANALYZER.polarity_scores(text)["compound"]
    if compound >= 0.1:
        return 1
    if compound <= -0.1:
        return -1
    return 0


# ------------------------------- Input validation ----------------------------

for input_file in (REVIEWS_FILE, TAXONOMY_FILE):
    if not input_file.exists():
        raise FileNotFoundError(
            f"Required input file not found: {input_file}\n"
            "Place both CSV files in the same folder as this script."
        )

reviews = pd.read_csv(REVIEWS_FILE)
taxonomy = pd.read_csv(TAXONOMY_FILE)

required_taxonomy_columns = [
    "Subtopic", "PrimaryKeywords", "AdditionalKeywords", "ExcludeKeywords"
]
missing = [col for col in required_taxonomy_columns if col not in taxonomy.columns]
if missing:
    raise ValueError(f"taxonomy.csv is missing required columns: {missing}")

if "slno" not in reviews.columns or len(reviews.columns) < 2:
    raise ValueError(
        "customer_reviews.csv must contain a 'slno' column and review text "
        "in its second column."
    )

text_column = reviews.columns[1]


# ------------------------------- Sentence splitting --------------------------

sentence_rows = []
for _, row in reviews.iterrows():
    review_text = "" if pd.isna(row[text_column]) else str(row[text_column])
    for sentence in review_text.split("."):
        sentence = sentence.strip()
        if sentence:
            sentence_rows.append({"slno": row["slno"], "text": sentence})

sentence_data = pd.DataFrame(sentence_rows, columns=["slno", "text"])


# ------------------------------- Category mapping ----------------------------

mapped_rows = []

for _, sentence_row in sentence_data.iterrows():
    sentence = sentence_row["text"]
    words = set(clean_text(sentence).lower().split())

    for _, taxonomy_row in taxonomy.iterrows():
        primary = parse_keywords(taxonomy_row["PrimaryKeywords"])
        additional = parse_keywords(taxonomy_row["AdditionalKeywords"])
        excluded = parse_keywords(taxonomy_row["ExcludeKeywords"])

        primary_match = keyword_matches(primary, words)
        additional_match = (
            not additional or keyword_matches(additional, words)
        )
        excluded_match = keyword_matches(excluded, words)

        if primary_match and additional_match and not excluded_match:
            mapped_rows.append({
                "slno": sentence_row["slno"],
                "text": sentence,
                "Category": taxonomy_row["Subtopic"]
            })

mapped_data = pd.DataFrame(
    mapped_rows, columns=["slno", "text", "Category"]
)
mapped_data.to_csv(MAPPED_FILE, index=False)


# ------------------------------- Sentiment mapping ---------------------------

sentiment_data = mapped_data.copy()
sentiment_data["sentiment"] = sentiment_data["text"].apply(
    lambda text: classify_sentiment(clean_text(text))
)
sentiment_data.to_csv(SENTIMENT_FILE, index=False)


print(f"Category-mapped data saved to: {MAPPED_FILE}")
print(f"Sentiment-mapped data saved to: {SENTIMENT_FILE}")
print(f"Sentences categorized: {len(mapped_data)}")
