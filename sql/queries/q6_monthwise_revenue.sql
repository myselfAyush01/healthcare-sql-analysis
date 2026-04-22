-- Question 6: Find month-wise total revenue and total patients admitted.
--             Show which month had the highest admissions.
--
-- ❌ Incorrect Version (1 mistake):
-- SELECT MONTH(admission_date) AS month, SUM(bill_amount) AS total_revenue,
--        COUNT(patient_id) AS total_patient_admitted
-- GROUP BY month                     -- ❌ Missing FROM clause
-- ORDER BY total_patient_admitted DESC;
--
-- Mistake:
-- Missing FROM hospital — SQL cannot execute without knowing the source table

-- ✅ Correct Version (MySQL):
SELECT 
    MONTH(admission_date)     AS month_num,
    MONTHNAME(admission_date) AS month_name,
    SUM(bill_amount)          AS total_revenue,
    COUNT(patient_id)         AS total_patient_admitted
FROM hospital
WHERE bill_amount > 0
GROUP BY month_num, month_name
ORDER BY total_patient_admitted DESC;
