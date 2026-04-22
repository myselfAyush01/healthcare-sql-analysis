-- Question 4: Find the top 3 most expensive diagnoses by average bill amount.
--             Also show insurance coverage percentage for each.
--
-- ❌ Incorrect Version (2 mistakes):
-- SELECT diagnoses, ROUND(AVG(bill_amount),2) AS avg_bill,
--        ROUND((insurance_covered / bill_amount)*100,2) AS insurance_coverage_percentage
-- FROM hospital
-- GROUP BY diagnoses
-- ORDER BY avg_bill DESC
-- LIMIT 3;
--
-- Mistakes:
-- 1. Column 'diagnoses' does not exist → correct column is 'diagnosis'
-- 2. (insurance_covered / bill_amount)*100 gives per-row ratio, not per-group average
--    → Correct: AVG(insurance_covered / bill_amount) * 100

-- ✅ Correct Version (MySQL):
SELECT 
    diagnosis,
    ROUND(AVG(bill_amount), 2)                            AS avg_bill,
    ROUND(AVG(insurance_covered / bill_amount) * 100, 2) AS insurance_coverage_percentage
FROM hospital
WHERE bill_amount > 0
GROUP BY diagnosis
ORDER BY avg_bill DESC
LIMIT 3;
