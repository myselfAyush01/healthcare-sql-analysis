-- Question 3: Find the average satisfaction score per doctor and rank them
--             best to worst. Only include doctors with more than 1 patient.

-- ✅ Correct Version (MySQL) — using CTE + Window Function:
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
    ROUND(avg_satisfaction, 2)                            AS avg_satisfaction,
    DENSE_RANK() OVER (ORDER BY avg_satisfaction DESC)    AS rnk_doctor
FROM cte1
WHERE total_patient > 1;
