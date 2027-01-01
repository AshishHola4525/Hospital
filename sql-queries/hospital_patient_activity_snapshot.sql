/*Q17. Most Recent Patient Activity Snapshot
Create a master status snapshot for every patient displaying:
•	Patient ID and full name.
•	Most recent appointment date and its status.
•	Most recent treatment date and type (if any).
•	Lifetime total billed amount and lifetime total pending bill amount*/

with patient_info as (select patient_id, first_name, last_name from patients)
,
recent_appo as (select x.patient_id,x.appointment_date,x.status, x.recent_appo_date
from
(select patient_id,appointment_date,status, row_number() over (partition by patient_id order by appointment_date desc,appointment_id desc) as recent_appo_date from appointment
)x
where x.recent_appo_date=1
)
,
recent_treat as (select x.patient_id, x.treatment_date, x.treatment_type,x.recent_treat_date
from
(select appointment.patient_id, treatments.treatment_date, treatments.treatment_type, 
row_number() over (partition by appointment.patient_id order by treatments.treatment_date desc, treatments.treatment_id desc) as recent_treat_date from appointment
join treatments
on treatments.appointment_id=appointment.appointment_id)x
where x.recent_treat_date=1
)
,
bill_count as (select patient_id, sum(amount) as total_billed,
				COALESCE(sum(amount) filter (where lower(payment_status)='pending'),0) as pending_count		
				from billing
				group by patient_id)

select patient_info.patient_id,patient_info.first_name,patient_info.last_name,
	recent_appo.appointment_date,recent_appo.status,recent_appo.recent_appo_date,
	recent_treat.treatment_date,recent_treat.treatment_type,recent_treat.recent_treat_date,
	bill_count.total_billed,bill_count.pending_count
	from patient_info
	left join recent_appo
	on recent_appo.patient_id=patient_info.patient_id
	left join recent_treat
	on patient_info.patient_id=recent_treat.patient_id
	left join bill_count
	on patient_info.patient_id=bill_count.patient_id
	order by patient_info.patient_id;



















