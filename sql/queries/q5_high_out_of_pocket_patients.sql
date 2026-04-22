-- Question 5: Find patients whose out-of-pocket expense is greater
--             than the average out-of-pocket expense of all patients.
--
-- ❌ Incorrect Version (3 mistakes):
-- WITH out_of_pocket_bal AS (
--     SELECT patient_id, (bill_amount - insurance_covered) AS out_of_pocket
--     FROM hospitals                  -- ❌ Mistake 1: wrong table name 'hospitals'
--     GROUP BY tient_id               -- ❌ Mistake 2: typo 'tient_id' + unnecessary GROUP BY
-- )
-- SELECT patient_id                   -- ❌ Mistake 3: only selecting patient_id, not useful
-- FROM out_of_pocket_bal
-- WHERE out_of_pocket > (SELECT AVG(out_of_pocket) FROM out_of_pocket_bal);
--
-- Mistakes:
-- 1. Table name 'hospitals' → correct table is 'hospital'
-- 2. 'GROUP BY tient_id' → typo + GROUP BY not needed here, no aggregation used
-- 3. Only selecting patient_id → should include name, diagnosis, amounts for context

-- ✅ Correct Version (MySQL):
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
