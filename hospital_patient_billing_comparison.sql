/*Q2. Patient Billed Total vs. Treatment Cost
Compare each patient’s total billed amount against the total cost of their treatments:
•	Display patient_id, patient_name, total_billed, total_treatment_cost, and difference (total_billed - total_treatment_cost).
•	Add a status flag:
o	'Overbilled' if billed > treatment cost
o	'Underbilled' if billed < treatment cost
o	'Balanced' if equal*/

WITH total_billed as(select patient_id, sum(amount) as tot_bil
	from billing
	group by patient_id)
,
treatement_cost as(select patients.patient_id, sum(cost) as treatm_cost
from patients
join appointment
on patients.patient_id=appointment.patient_id
join treatments
on treatments.appointment_id=appointment.appointment_id
group by patients.patient_id)


SELECT patients.patient_id,patients.first_name,patients.last_name,COALESCE(total_billed.tot_bil, 0),COALESCE(treatement_cost.treatm_cost, 0), 
(COALESCE(total_billed.tot_bil, 0)-COALESCE(treatement_cost.treatm_cost, 0)) as difference,
CASE 
	when COALESCE(total_billed.tot_bil, 0)>COALESCE(treatement_cost.treatm_cost, 0) THEN 'Overbilled'
	when COALESCE(total_billed.tot_bil, 0)<COALESCE(treatement_cost.treatm_cost, 0) THEN 'underbilled'
	when COALESCE(total_billed.tot_bil, 0)=COALESCE(treatement_cost.treatm_cost, 0) THEN 'balanced'
	END AS FLAG_
FROM patients
left join treatement_cost
on patients.patient_id=treatement_cost.patient_id
left join total_billed
on patients.patient_id=total_billed.patient_id
order by total_billed.patient_id;









