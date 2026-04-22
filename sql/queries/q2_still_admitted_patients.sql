-- Question 2: Find all patients who are still admitted (no discharge date).
--             Show their name, diagnosis, doctor, and days since admitted.
--
-- ❌ Incorrect Version (only 1 mistake — wrong column name):
-- SELECT patient_id, name, last_name, diagnosis, doctor,
--        DATEDIFF(CURDATE(), admission_date) AS no_of_days_since_admitted
-- FROM hospital
-- WHERE discharge_date IS NULL;
--
-- Mistake:
-- Column 'name' does not exist → correct column is 'first_name'
-- Note: DATEDIFF() and CURDATE() are correct MySQL functions ✅

-- ✅ Correct Version (MySQL):
SELECT 
    patient_id,
    first_name,
    last_name,
    diagnosis,
    doctor,
    DATEDIFF(CURDATE(), admission_date) AS no_of_days_since_admitted
FROM hospital
WHERE discharge_date IS NULL;
