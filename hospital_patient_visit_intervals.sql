/*Q6. Patient Appointment Intervals & Max Gap
For patients with at least two appointments:
1.	List each appointment with patient_id, appointment_date, previous_appointment_date, and days_since_last_visit.
2.	Using a CTE or subquery, find each patient's single largest gap (in days) between consecutive appointments.*/

WITH gap_pati as (select x.patient_id,x.appointment_date,x.previous_appointment, (x.appointment_date-x.previous_appointment) as gap
from
(SELECT patient_id, appointment_date, lag(appointment_date) over (partition by patient_id order by appointment_date) as previous_appointment
from appointment)
x
where x.previous_appointment IS NOT NULL)

select patient_id,max(gap) as max_gap
from gap_pati
group by patient_id
;

















