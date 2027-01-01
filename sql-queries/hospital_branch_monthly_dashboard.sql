/*Q4. Branch-Month Multi-Metric Dashboard
Build a monthly performance summary per hospital branch:
•	branch_name and year_month (e.g., '2024-03').
•	Total appointments, total unique patients seen, total treatment cost, and total billed amount.
•	Include branch-months that have appointments even if no treatments or bills were generated.
Technical Constraint: Aggregate appointments, treatments, and bills in separate CTEs grouped by (branch_id,
DATE_TRUNC('month', date)) before joining them together.*/

WITH app_monthl as(select doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date) as month, 
count(*) as total_app, count(distinct(appointment.patient_id)) as unique_patients
from doctors
join appointment
on doctors.doctor_id=appointment.doctor_id
group by doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date))
,
total_treat as (select doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date) as month, 
	sum(treatments.cost) as total_treatment_cost
	from doctors
	join appointment
	on doctors.doctor_id=appointment.doctor_id
	join treatments
	on treatments.appointment_id=appointment.appointment_id
	group by doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date))
,
total_amt as (select doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date) as month,
	sum(billing.amount) as ttl_amt
	from doctors
	join appointment
	on doctors.doctor_id=appointment.doctor_id
	join treatments
	on treatments.appointment_id=appointment.appointment_id
	join billing 
	on billing.treatment_id=treatments.treatment_id
	group by doctors.hospital_branch, DATE_TRUNC('month',appointment.appointment_date))


SELECT app_monthl.hospital_branch, app_monthl.month,app_monthl.total_app,app_monthl.unique_patients,COALESCE(total_treat.total_treatment_cost,0) as total_cost,
COALESCE(total_amt.ttl_amt,0) as billed_amount
from app_monthl
left join total_treat
on app_monthl.hospital_branch=total_treat.hospital_branch AND app_monthl.month=total_treat.month
left join total_amt
on total_amt.hospital_branch=app_monthl.hospital_branch AND total_amt.month=app_monthl.month;








