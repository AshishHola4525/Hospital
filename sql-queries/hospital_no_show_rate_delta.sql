/*Q5. Doctor Month-over-Month No-Show Delta
For each doctor and calendar month:
•	Calculate total appointments, total no-show appointments, and no-show rate: (No-Shows / Total Appointments) * 100.
•	Display the current month's no_show_rate, the previous month's no_show_rate, and the percentage-point difference 
(current_rate - previous_rate).*/

WITH no_show AS (
    SELECT 
        doctor_id, 
        DATE_TRUNC('month', appointment_date) AS month, 
        COUNT(*) AS no_show
    FROM appointment
    WHERE LOWER(status) = 'no-show'
    GROUP BY doctor_id, DATE_TRUNC('month', appointment_date)
),
total_appointment AS (
    SELECT 
        doctor_id, 
        DATE_TRUNC('month', appointment_date) AS month, 
        COUNT(*) AS total_appo
    FROM appointment
    GROUP BY doctor_id, DATE_TRUNC('month', appointment_date)
)

SELECT 
    x.doctor_id,
    x.month,
    x.total_appo,
    x.no_show,
    x.no_show_rate AS current_no_show_rate,
    LAG(x.no_show_rate) OVER (
        PARTITION BY x.doctor_id 
        ORDER BY x.month
    ) AS previous_no_show_rate,
    x.no_show_rate - LAG(x.no_show_rate) OVER (
        PARTITION BY x.doctor_id 
        ORDER BY x.month
    ) AS no_show_rate_diff
FROM (
    SELECT 
        no_show.doctor_id,
        no_show.month,
        total_appointment.total_appo,
        no_show.no_show,
        ROUND((no_show.no_show * 100.0) / total_appointment.total_appo, 2) AS no_show_rate
    FROM no_show
    JOIN total_appointment
        ON no_show.doctor_id = total_appointment.doctor_id 
       AND no_show.month = total_appointment.month
) x;
