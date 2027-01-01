/*Q19. Monthly Patient Retention Rate
Calculate month-to-month patient retention:
•	For each calendar month $M$, count distinct patients who had an appointment.
•	Count how many of those same distinct patients returned for another appointment in month $M+1$.
•	Compute retention rate percentage: (Patients Returning in Month M+1 / Distinct Patients in Month M) * 100.
Hint: Build distinct (patient_id, DATE_TRUNC('month', appointment_date)) pairs and self-join where M2.month = M1.month + INTERVAL '1 month'.*/


WITH infor AS (
    SELECT
        patient_id,
        DATE_TRUNC('month', appointment_date) AS month
    FROM appointment
    GROUP BY patient_id, DATE_TRUNC('month', appointment_date)
),
inforr AS (
    SELECT
        m1.patient_id,
        m1.month AS month_m,
        m2.patient_id AS return_patient
    FROM infor AS m1
    LEFT JOIN infor AS m2
        ON m1.patient_id = m2.patient_id
       AND m2.month = m1.month + INTERVAL '1 month'
),
return_count AS (
    SELECT
        month_m,
        COUNT(DISTINCT patient_id) AS total_patients,
        COUNT(DISTINCT return_patient) AS returning_patients
    FROM inforr
    GROUP BY month_m
)
SELECT
    month_m,
    total_patients,
    returning_patients,
    ROUND(
        returning_patients * 100.0 / total_patients,
        2
    ) AS retention_rate
FROM return_count
ORDER BY month_m;














