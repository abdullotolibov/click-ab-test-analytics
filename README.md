# Click Super App — A/B Test Analytics Dashboard

An end-to-end A/B test evaluation and conversion funnel dashboard comparing **Control (A)** vs. **Variant (B)** performance for the Click Super App using **PostgreSQL** and **Power BI (DAX)**.

---

## 🎯 Project Overview
- **Goal:** Evaluate whether Variant B improved user conversion, revenue per user, and payment frequency while reducing friction (steps to first payment).
- **Tools Used:** PostgreSQL (DBeaver), Power BI, DAX
- **Data Sources:** `ab_assignments`, `users`, `transactions`, `events` (filtered to exclude test accounts where `is_test_account = TRUE`)

---

## 📊 Key Results (Variant B vs. Control A)

| Metric | Control (A) | Variant (B) | Difference |
| :--- | :---: | :---: | :---: |
| **Conversion Rate** | 48.66% | **51.90%** | **+3.24 pp** |
| **ARPU** (Average Revenue Per User) | 413.85K | **453.72K** | **+9.63%** |
| **ATPU** (Avg. Transactions Per User) | 1.40 | **1.62** | **+15.32%** |
| **Steps to First Payment** | 5.37 | **5.15** | **-0.22 steps** |

**Conclusion:** Variant B outperformed Control A across all core monetization and funnel metrics, driving higher conversion, increased ARPU and payment frequency, and a slightly shorter path to first payment.

---

## 🛠 SQL & Power BI Highlights
- Modular **PostgreSQL CTEs** joining `ab_assignments`, `users`, `transactions`, and `events`
- Excluded internal/test traffic (`is_test_account = TRUE`) for clean test integrity
- Calculated distinct vs. total payment counts, conversion rates, ARPU, ATPU, and funnel steps using `COALESCE` and explicit numeric casting (`::numeric`)
- Built custom **DAX measures** in Power BI for cumulative conversion, variant deltas, and percentage changes

---

## 📁 Repository Contents
- `ab_test_queries.sql` — PostgreSQL queries used to prepare A/B test metrics
- `dashboard.png` — Power BI dashboard preview
- `README.md` — Project documentation and key findings

---

## 📸 Dashboard Preview
![Click Super App Dashboard](dashboard.png)
