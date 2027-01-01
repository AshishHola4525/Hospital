/*Q7. Intra-Branch Doctor Workload Ranking
Within each hospital branch, rank doctors based on workload and reliability:
•	Primary Rank Metric: Total completed appointments (descending).
•	Tie-Breaker Metric: No-show rate percentage (ascending — lower no-show rate ranks better).
•	Display branch_name, doctor_name, total_appointments, no_show_rate, and branch_rank.
Use DENSE_RANK() OVER (PARTITION BY branch_id ORDER BY total_appointments DESC, no_show_rate ASC).*/

WITH total_appo_doctor AS (
    SELECT 
        doctors.doctor_id,
        doctors.hospital_branch, 
        COUNT(*) FILTER (WHERE LOWER(appointment.status) = 'completed') AS total_comp_app,
        COUNT(*) AS total_count,
        COUNT(*) FILTER (WHERE LOWER(appointment.status) = 'no-show') AS no_show
    FROM appointment
    JOIN doctors
        ON doctors.doctor_id = appointment.doctor_id
    GROUP BY doctors.doctor_id, doctors.hospital_branch
),
no_show_rate AS (
    SELECT 
        x.doctor_id,
        x.hospital_branch,
        x.total_comp_app,
        x.total_count,
        x.no_show,
        CASE 
            WHEN x.total_count = 0 THEN 0 
            ELSE ((x.no_show * 100.0) / x.total_count) 
        END AS no_so_rate
    FROM (
        SELECT doctor_id, hospital_branch, total_comp_app, total_count, no_show 
        FROM total_appo_doctor
    ) x
)
SELECT 
    doctor_id,
    hospital_branch,
    total_comp_app,
    no_show,
    no_so_rate,
    DENSE_RANK() OVER (PARTITION BY hospital_branch ORDER BY total_comp_app DESC, no_so_rate ASC) AS rank
FROM no_show_rate
ORDER BY hospital_branch;
