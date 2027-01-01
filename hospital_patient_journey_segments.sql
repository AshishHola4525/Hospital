/*Q14. Strict Patient Journey Segmentation
Categorize every registered patient into exactly one of the following mutually exclusive categories using this strict priority hierarchy:
1.	'Active Paying' -> Has at least one paid bill.
2.	'Pending Payment'  -> Has bills, but 100% of them are pending.
3.	'Unbilled Service'  -> Received at least one treatment, but has zero bills generated.
4.	'Consulted Only'  -> Had at least one appointment, but received zero treatments.
5.	'Registered Inactive'  -> Registered, but never booked an appointment.*/


WITH active_paying AS (
    SELECT patient_id, 1 AS active    
    FROM patients
    WHERE EXISTS (
        SELECT 1 
        FROM billing 
        WHERE patients.patient_id = billing.patient_id
          AND LOWER(payment_status) = 'paid'
    )
),
pending_payment AS (
    SELECT x.patient_id, x.total_count, x.pending_count
    FROM (
        SELECT 
            patient_id,
            COUNT(*) AS total_count,
            COUNT(*) FILTER (WHERE LOWER(payment_status) = 'pending') AS pending_count
        FROM billing
        GROUP BY patient_id
    ) x
    WHERE x.total_count = x.pending_count
),
unbilled_services AS (
    SELECT appointment.patient_id 
    FROM appointment
    JOIN treatments ON treatments.appointment_id = appointment.appointment_id
    EXCEPT 
    SELECT patient_id FROM billing
),
consult_only AS (
    SELECT appointment.patient_id 
    FROM appointment
    EXCEPT 
    SELECT patient_id 
    FROM treatments
    JOIN appointment ON treatments.appointment_id = appointment.appointment_id
),
registered_only AS (
    SELECT patient_id 
    FROM patients
    EXCEPT
    SELECT patient_id FROM appointment
)

SELECT 
    patients.patient_id,
    active_paying.active, 
    pending_payment.pending_count, 
    unbilled_services.patient_id AS unbilled_patient_id,
    consult_only.patient_id AS consult_patient_id,
    registered_only.patient_id AS registered_patient_id
FROM patients 
LEFT JOIN active_paying ON patients.patient_id = active_paying.patient_id
LEFT JOIN pending_payment ON pending_payment.patient_id = patients.patient_id
LEFT JOIN unbilled_services ON unbilled_services.patient_id = patients.patient_id
LEFT JOIN consult_only ON consult_only.patient_id = patients.patient_id
LEFT JOIN registered_only ON registered_only.patient_id = patients.patient_id
ORDER BY patients.patient_id;





