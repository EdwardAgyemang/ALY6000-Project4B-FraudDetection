# 💳 Credit Card Fraud Detection — Exploratory Data Analysis

### ALY 6000 | Project 4B | Northeastern University, Vancouver Campus

**Author:** Edward Agyemang
**Program:** Master of Professional Studies — Data Analytics
**Tools:** R | RStudio | ggplot2 | tidyverse
**Dataset:** [Kaggle — Credit Card Fraud Detection](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud)

---

## 📌 Project Overview

This project performs an in-depth exploratory data analysis (EDA) on **284,807 credit card transactions** recorded over a 48-hour period. The goal is to uncover patterns that distinguish fraudulent transactions from legitimate ones — answering the kind of questions that a real bank fraud analytics team would investigate.

> **Why this matters:** Every major Canadian bank — TD, RBC, BMO, Scotiabank, CIBC — operates a dedicated fraud analytics team. Understanding fraud patterns through data is a core skill for any data analyst working in financial services.

---

## 📊 Dataset Summary

| Feature | Value |
|---|---|
| Total Transactions | 284,807 |
| Total Columns | 31 |
| Fraud Transactions | 492 (0.17%) |
| Legitimate Transactions | 284,315 (99.83%) |
| Missing Values | None |
| Time Period | 48 hours |
| Amount Range | $0.00 – $25,691.16 |

### Column Guide

| Column | Description |
|---|---|
| `Time` | Seconds elapsed since the first transaction |
| `V1 – V28` | Anonymized PCA features (privacy-protected mathematical summaries of transaction behaviour) |
| `Amount` | Transaction dollar value (USD) |
| `Class` | 0 = Legitimate, 1 = Fraud |

> **Note on V1–V28:** These columns are the result of Principal Component Analysis (PCA) — a mathematical privacy technique that converts real transaction details into anonymous numbers. Features **V12, V14, and V17** showed the strongest separation between fraud and legitimate transactions in this analysis.

---

## 🔍 Research Questions

1. How rare is fraud compared to legitimate transactions?
2. Are fraud transaction amounts larger or smaller than legitimate ones?
3. Does fraud follow a different time-of-day pattern than legitimate transactions?
4. Which combination of time and transaction size carries the highest dollar risk?
5. Can fraud be visually and mathematically separated from legitimate transactions?

---

## 🧹 Data Cleaning & Wrangling

The following steps were applied in R before analysis:

- Renamed `Class` values: `0` → `"Legitimate"`, `1` → `"Fraud"`
- Converted `Class` to a factor variable
- Created `Hour` column: `(Time / 3600) %% 24` — converts seconds to hour-of-day
- Created `AmountCategory` column: Small (< $50) / Medium ($50–$500) / Large (> $500)
- Sampled dataset to 5,492 rows: all 492 fraud cases + 5,000 random legitimate cases

---

## 📈 Visualizations

### Visualization 1 — Class Distribution
> Fraud represents only **0.17%** of all 284,807 transactions — an extreme class imbalance that makes detection challenging.

![Class Imbalance](visualizations/viz1_class_imbalance.png)

---

### Visualization 2 — Transaction Amount by Class
> Contrary to expectation, fraud transactions are often **very small** — fraudsters test stolen cards with tiny purchases ($1–$10) before making large ones.

![Amount by Class](visualizations/viz2_amount_by_class.png)

---

### Visualization 3 — Transaction Volume by Hour of Day
> Legitimate transactions drop sharply after midnight. Fraud remains relatively active overnight — making nighttime transactions statistically more suspicious.

![Fraud by Hour](visualizations/viz3_fraud_by_hour.png)

---

### Visualization 4 — Class Composition by Amount Category
> Large transactions (> $500) have the **highest fraud rate** of any amount category — approximately 14–16%.

![Amount Category](visualizations/viz4_fraud_by_amount_category.png)

---

### Visualization 5 — Fraud Exposure Heatmap
> The single highest-risk cell: **Large transactions between 4pm–8pm = $10,506 from just 10 cases.** This is where banks should deploy real-time human review.

![Heatmap](visualizations/viz5_fraud_exposure_heatmap.png)

---

### Visualization 6 — PCA Feature Profiles: Fraud vs. Legitimate
> Features V12, V14, and V17 show **dramatic distributional separation** between fraud and legitimate transactions — proving fraud has a detectable mathematical fingerprint.

![Violin Plot](visualizations/viz6_vfeature_violin.png)

---

### Visualization 7 — Cumulative Fraud Dollar Loss Over 48 Hours
> Total fraud exposure: **$60,127.97** over 48 hours from only 492 transactions. Average loss per fraud transaction: **$122.21.**

![Cumulative Loss](visualizations/viz7_cumulative_fraud_loss.png)

---

### Visualization 8 — Fraud Fingerprint Scatter: V14 vs V17
> Fraud transactions (red) cluster in the lower-left quadrant — completely separate from the legitimate transaction cloud. This visual separation is the foundation of machine learning fraud detection.

![Fingerprint Scatter](visualizations/viz8_fraud_fingerprint_scatter.png)

---

## 🔑 Key Findings

| # | Finding | Business Implication |
|---|---|---|
| 1 | Fraud is 0.17% of all transactions | Standard models fail — specialized imbalance-handling required |
| 2 | 62% of fraud cases are small amounts (< $50) | Card-testing behaviour is the dominant fraud pattern |
| 3 | Fraud persists overnight while legitimate transactions drop | Overnight fraud scores should be elevated |
| 4 | Large afternoon transactions have highest dollar exposure | Real-time human review for Large transactions 4pm–8pm |
| 5 | Total 48-hour fraud loss: $60,127.97 | Even a 10% detection improvement saves ~$6,000 per 48h |
| 6 | V12, V14, V17 clearly separate fraud from legitimate | ML models using these features will achieve high precision |

---

## 💡 Business Recommendations

1. **Deploy tiered fraud alerts** — Small transactions trigger automated SMS verification; Large transactions trigger real-time human review
2. **Increase overnight fraud score thresholds** — Transactions between midnight and 6am should require additional authentication
3. **Monitor for card-testing patterns** — Flag any card that makes 3+ small transactions (< $10) within 10 minutes
4. **Prioritize the 4pm–8pm window** for large-transaction monitoring — this is when dollar exposure is highest
5. **Build a machine learning model** using V12, V14, V17 as primary features for real-time fraud scoring

---

## 📂 Repository Structure

```
ALY6000-Project4B-FraudDetection/
├── data/
│   └── creditcard.csv              # Source dataset (Kaggle)
├── scripts/
│   └── EdwardAgyemang_Project4B_Script.R
├── visualizations/
│   ├── viz1_class_imbalance.png
│   ├── viz2_amount_by_class.png
│   ├── viz3_fraud_by_hour.png
│   ├── viz4_fraud_by_amount_category.png
│   ├── viz5_fraud_exposure_heatmap.png
│   ├── viz6_vfeature_violin.png
│   ├── viz7_cumulative_fraud_loss.png
│   └── viz8_fraud_fingerprint_scatter.png
├── report/
│   └── EdwardAgyemang_Project4B_Report.pdf
└── README.md
```

---

## 🛠️ Tools & Libraries

```r
library(pacman)
p_load(tidyverse, janitor, ggplot2, scales, dplyr, corrplot)
```

| Library | Purpose |
|---|---|
| `tidyverse` | Data wrangling and piping |
| `ggplot2` | All visualizations |
| `scales` | Dollar formatting on charts |
| `dplyr` | Data filtering, grouping, summarising |

---

## 🎓 About This Project

This project is part of the **ALY 6000 — Introduction to Analytics** course at Northeastern University, Vancouver Campus. It represents one of five sub-projects within Project 4, each analysing a different real-world dataset using R and Python.

| Project | Dataset | Focus |
|---|---|---|
| 4A | Bank Customer Churn | Customer retention analytics |
| **4B** | **Credit Card Fraud** | **Fraud pattern detection** ← You are here |
| 4C | Canadian Housing | Real estate market analysis |
| 4D | Financial Inclusion | Global banking access |
| 4E | Global Health | Disease & healthcare analytics |

---

## 📬 Connect

**Edward Agyemang**
GitHub: [github.com/EdwardAgyemang](https://github.com/EdwardAgyemang)
Program: MPS Data Analytics — Northeastern University, Vancouver

---

*Dataset source: Kaggle — Credit Card Fraud Detection. Originally published by the Machine Learning Group at ULB (Université Libre de Bruxelles).*
