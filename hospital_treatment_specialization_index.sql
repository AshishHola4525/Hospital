/*Q16. Treatment Specialization Index
Compare each doctor's treatment distribution against the hospital-wide distribution:
•	Calculate doctor_type_share: Percentage of Doctor A's total treatments belonging to Treatment Type X.
•	Calculate hospital_type_share: Percentage of all hospital treatments belonging to Treatment Type X.
•	Calculate specialization_index: doctor_type_share / hospital_type_share.
•	Filter for doctor-treatment combinations where the specialization_index is $\ge 2.0$ (meaning the doctor performs 
this treatment at twice the hospital average rate). Minimum total doctor treatments = 10.*/



WITH total_treatment AS (
    SELECT appointment.doctor_id, COUNT(*) AS ttl_treat
    FROM appointment
    JOIN treatments
        ON treatments.appointment_id = appointment.appointment_id
    GROUP BY appointment.doctor_id
),
treat_type AS (
    SELECT appointment.doctor_id,
           treatments.treatment_type,
           COUNT(*) AS type_count
    FROM appointment
    JOIN treatments
        ON treatments.appointment_id = appointment.appointment_id
    GROUP BY appointment.doctor_id, treatments.treatment_type
),
hspt_share AS (
    SELECT xx.treatment_type,
           xx.count_t_t,
           xx.total_treatment,
           (xx.count_t_t * 100.0 / xx.total_treatment) AS hospital_share
    FROM (
        SELECT x.treatment_type,
               x.count_t_t,
               SUM(x.count_t_t) OVER () AS total_treatment
        FROM (
            SELECT treatments.treatment_type,
                   COUNT(*) AS count_t_t
            FROM appointment
            JOIN treatments
                ON treatments.appointment_id = appointment.appointment_id
            GROUP BY treatments.treatment_type
        ) x
    ) xx
),
percentage AS (
    SELECT total_treatment.doctor_id,
           total_treatment.ttl_treat,
           treat_type.treatment_type,
           treat_type.type_count,
           hspt_share.hospital_share,
           (treat_type.type_count * 100.0 / total_treatment.ttl_treat) AS doc_share
    FROM total_treatment
    JOIN treat_type
        ON total_treatment.doctor_id = treat_type.doctor_id
    JOIN hspt_share
        ON hspt_share.treatment_type = treat_type.treatment_type
    WHERE total_treatment.ttl_treat >= 10
)


select x.doctor_id,x.ttl_treat,x.treatment_type,x.type_count,x.hospital_share,x.doc_share,x.index
from 
(select doctor_id,ttl_treat,treatment_type,type_count,hospital_share,doc_share,
(doc_share/hospital_share) as index
from percentage)x
where x.index>=2;
























