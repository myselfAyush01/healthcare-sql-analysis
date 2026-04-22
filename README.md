# 🏥 Healthcare SQL Data Analysis Project

![SQL](https://img.shields.io/badge/SQL-MySQL-blue?logo=mysql)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)
![Questions](https://img.shields.io/badge/Analysis%20Questions-6-orange)

## 📌 Project Overview

A end-to-end **SQL-based data analysis project** on a hospital patient dataset.
This project covers real-world data quality issues and business analytical queries
using **MySQL** — ideal for showcasing SQL skills in a data analyst portfolio.

---

## 📁 Project Structure

```
healthcare_sql_project/
├── data/
│   └── patients_raw.csv              # Raw hospital dataset (21 rows, 17 columns)
├── sql/
│   └── queries/
│       ├── q1_department_revenue.sql
│       ├── q2_still_admitted_patients.sql
│       ├── q3_doctor_satisfaction_rank.sql
│       ├── q4_top3_expensive_diagnoses.sql
│       ├── q5_high_out_of_pocket_patients.sql
│       └── q6_monthwise_revenue.sql
└── README.md
```

---

## 🗄️ Dataset Overview

| Column | Type | Description |
|---|---|---|
| `patient_id` | INT | Unique patient identifier |
| `first_name` / `last_name` | VARCHAR | Patient name |
| `dob` | DATE | Date of birth |
| `gender` | VARCHAR | Male / Female |
| `blood_type` | VARCHAR | A+, B-, O+, etc. |
| `phone` | VARCHAR | Contact number |
| `city` / `state` | VARCHAR | Location |
| `admission_date` | DATE | Hospital admission date |
| `discharge_date` | DATE | Discharge date (NULL = still admitted) |
| `diagnosis` | VARCHAR | Medical condition |
| `department` | VARCHAR | Hospital department |
| `doctor` | VARCHAR | Treating doctor |
| `bill_amount` | DECIMAL | Total bill in INR |
| `insurance_covered` | DECIMAL | Insurance paid amount |
| `satisfaction_score` | INT | Patient rating (1–5) |

### ⚠️ Data Quality Issues Present
| Issue | Count | 
|---|---|
| Duplicate patient records | 1 |
| Missing first name (NULL) | 1 |
| Missing phone number | 3 |
| Inconsistent gender values (male/M/female) | 3 |
| Negative bill amount | 1 |
| Missing discharge date (still admitted) | 2 |
| Missing satisfaction score | 1 |

---

## 📊 Analysis Questions & Queries

---

### ✅ Q1 — Department Revenue Analysis
**"Which department has the highest total revenue and how many patients does each serve?"**

**Concept:** `SUM()`, `COUNT()`, `GROUP BY`, `ORDER BY`, `WHERE` for data filtering

```sql
SELECT 
    department,
    SUM(bill_amount)   AS total_revenue,
    COUNT(patient_id)  AS total_patient
FROM hospital
WHERE bill_amount > 0
GROUP BY department
ORDER BY total_revenue DESC;
```

**Key Learning:** Always filter invalid/negative values with `WHERE` **before** aggregating with `GROUP BY`.

| Department | Total Revenue (₹) | Patients |
|---|---|---|
| Cardiology | 2,64,000 | 4 |
| Surgery | 1,59,000 | 2 |
| Pulmonology | 1,50,000 | 3 |

---

### ✅ Q2 — Still Admitted Patients
**"Find all patients with no discharge date and show how long they've been admitted."**

**Concept:** `IS NULL`, `DATEDIFF()`, `CURDATE()`

```sql
SELECT 
    patient_id,
    first_name,
    last_name,
    diagnosis,
    doctor,
    DATEDIFF(CURDATE(), admission_date) AS no_of_days_since_admitted
FROM hospital
WHERE discharge_date IS NULL;
```

**Key Learning:** `DATEDIFF(end_date, start_date)` and `CURDATE()` are MySQL-specific date functions.

---

### ✅ Q3 — Doctor Satisfaction Ranking
**"Rank doctors by average satisfaction score. Only include doctors with more than 1 patient."**

**Concept:** `CTE`, `AVG()`, `DENSE_RANK()`, Window Functions, `HAVING` via CTE filter

```sql
WITH cte1 AS (
    SELECT 
        doctor,
        AVG(satisfaction_score) AS avg_satisfaction,
        COUNT(patient_id)       AS total_patient
    FROM hospital
    GROUP BY doctor
)
SELECT 
    doctor,
    ROUND(avg_satisfaction, 2)                         AS avg_satisfaction,
    DENSE_RANK() OVER (ORDER BY avg_satisfaction DESC) AS rnk_doctor
FROM cte1
WHERE total_patient > 1;
```

**Key Learning:** Use `DENSE_RANK()` over `RANK()` when you don't want gaps in ranking for tied values.

| Doctor | Avg Satisfaction | Rank |
|---|---|---|
| Dr. Mehta | 5.00 | 1 |
| Dr. Gupta | 3.50 | 2 |
| Dr. Mishra | 2.50 | 5 |

---

### ✅ Q4 — Top 3 Most Expensive Diagnoses
**"Find top 3 diagnoses by average bill and show their insurance coverage %."**

**Concept:** `AVG()`, `ROUND()`, derived column with aggregation, `LIMIT`

```sql
SELECT 
    diagnosis,
    ROUND(AVG(bill_amount), 2)                            AS avg_bill,
    ROUND(AVG(insurance_covered / bill_amount) * 100, 2) AS insurance_coverage_percentage
FROM hospital
WHERE bill_amount > 0
GROUP BY diagnosis
ORDER BY avg_bill DESC
LIMIT 3;
```

**Key Learning:** For group-level ratios, wrap the formula inside `AVG()` — not outside — to get correct per-group averages.

| Diagnosis | Avg Bill (₹) | Insurance Coverage % |
|---|---|---|
| Coronary Artery Disease | 1,25,000 | 80% |
| Kidney Stones | 92,000 | 80% |
| Appendicitis | 79,500 | 80% |

---

### ✅ Q5 — High Out-of-Pocket Patients
**"Find patients whose out-of-pocket expense exceeds the overall average."**

**Concept:** `CTE`, Subquery, derived columns, correlated filtering

```sql
WITH out_of_pocket_bal AS (
    SELECT 
        patient_id,
        first_name,
        last_name,
        diagnosis,
        bill_amount,
        insurance_covered,
        (bill_amount - insurance_covered) AS out_of_pocket
    FROM hospital
    WHERE bill_amount > 0 AND insurance_covered IS NOT NULL
)
SELECT 
    patient_id,
    first_name,
    last_name,
    diagnosis,
    bill_amount,
    insurance_covered,
    out_of_pocket
FROM out_of_pocket_bal
WHERE out_of_pocket > (SELECT AVG(out_of_pocket) FROM out_of_pocket_bal)
ORDER BY out_of_pocket DESC;
```

**Key Learning:** CTEs can be referenced multiple times in the same query — ideal for subquery comparisons without repetition.

---

### ✅ Q6 — Month-wise Revenue & Admissions
**"Find month-wise total revenue and admissions. Which month had the highest admissions?"**

**Concept:** `MONTH()`, `MONTHNAME()`, date-based `GROUP BY`

```sql
SELECT 
    MONTH(admission_date)     AS month_num,
    MONTHNAME(admission_date) AS month_name,
    SUM(bill_amount)          AS total_revenue,
    COUNT(patient_id)         AS total_patient_admitted
FROM hospital
WHERE bill_amount > 0
GROUP BY month_num, month_name
ORDER BY total_patient_admitted DESC;
```

**Key Learning:** Always include `FROM` — SQL cannot execute a `SELECT` without knowing the source table.

| Month | Total Revenue (₹) | Patients |
|---|---|---|
| January 2024 | 8,87,500 | 19 |
| February 2024 | 56,000 | 1 |

---

## 🧠 Key SQL Concepts Used

| Concept | Used In |
|---|---|
| `GROUP BY` + Aggregations | Q1, Q3, Q4, Q6 |
| `WHERE` for data filtering | Q1, Q4, Q5, Q6 |
| `IS NULL` | Q2 |
| `DATEDIFF()` / `CURDATE()` | Q2 |
| CTE (`WITH` clause) | Q3, Q5 |
| Window Function `DENSE_RANK()` | Q3 |
| Subquery | Q5 |
| `MONTH()` / `MONTHNAME()` | Q6 |
| `LIMIT` | Q4 |
| `ROUND()` | Q3, Q4 |

---

## 💡 Common Mistakes & Learnings

| Mistake | Correction |
|---|---|
| Not filtering negative bills before aggregating | Add `WHERE bill_amount > 0` |
| Using wrong column name (`diagnoses` vs `diagnosis`) | Always verify column names from schema |
| Missing `FROM` clause | Every `SELECT` needs a `FROM` |
| Using `(insurance/bill)*100` outside `AVG()` | Use `AVG(insurance/bill)*100` for group ratios |
| Using `GROUP BY` without aggregation | Remove `GROUP BY` when no aggregation is used |
| MySQL vs SQLite date functions | `DATEDIFF()` & `CURDATE()` are MySQL-specific |

---

## 🛠️ How to Run

```sql
-- 1. Create the table
CREATE TABLE hospital (
    patient_id         INT,
    first_name         VARCHAR(50),
    last_name          VARCHAR(50),
    dob                DATE,
    gender             VARCHAR(10),
    blood_type         VARCHAR(5),
    phone              VARCHAR(15),
    city               VARCHAR(50),
    state              VARCHAR(5),
    admission_date     DATE,
    discharge_date     DATE,
    diagnosis          VARCHAR(100),
    department         VARCHAR(50),
    doctor             VARCHAR(50),
    bill_amount        DECIMAL(10,2),
    insurance_covered  DECIMAL(10,2),
    satisfaction_score INT
);

-- 2. Import the CSV using MySQL Workbench Table Data Import Wizard
--    or use LOAD DATA INFILE

-- 3. Run queries from sql/queries/ folder in order
```

---

## 👤 Author

**Your Name**
- 📧 your.email@example.com
- 🔗 [LinkedIn](https://linkedin.com/in/yourprofile)
- 🐙 [GitHub](https://github.com/yourusername)

---

> ⭐ If you found this project helpful, please give it a star!
