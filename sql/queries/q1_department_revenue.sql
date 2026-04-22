-- Question 1: Which department has the highest total revenue,
--             and how many patients does each department serve?
--
-- ⚠️  Common Mistake: Not filtering negative/invalid bill amounts.
--     Always use WHERE bill_amount > 0 before aggregating.

-- ❌ Incorrect Version (includes bad data):
-- SELECT department, SUM(bill_amount) AS total_revenue, COUNT(patient_id) AS total_patient
-- FROM hospital
-- GROUP BY department
-- ORDER BY total_revenue DESC;

-- ✅ Correct Version (MySQL):
SELECT 
    department,
    SUM(bill_amount)   AS total_revenue,
    COUNT(patient_id)  AS total_patient
FROM hospital
WHERE bill_amount > 0
GROUP BY department
ORDER BY total_revenue DESC;
