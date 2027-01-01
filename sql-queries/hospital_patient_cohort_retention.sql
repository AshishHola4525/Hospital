/*Q11. Patient Registration Cohort Retention
Group patients into cohorts based on their registration month (registration_cohort):
•	For each cohort, count total registered patients.
•	Calculate how many distinct patients had at least one appointment within 30 days, 90 days, and 180 days of their registration date.
•	Output counts and conversion percentages for each timeframe window.*/


with reg_co as (select date_trunc('month', registration_date) as co_month, count(*) as monthly_count
				from patients
				group by date_trunc('month', registration_date)
				order by co_month)
,
dates as(select patients.patient_id, patients.registration_date, appointment.appointment_date,DATE_TRUNC('month', patients.registration_date) AS co_month
		from patients
		left join appointment
		on patients.patient_id=appointment.patient_id)
,
dist_pati as (select co_month, 
count(distinct patient_id) FILTER 
(WHERE appointment_date>=registration_date AND appointment_date<=registration_date+30) as patient_within_30days,
count(distinct patient_id) FILTER 
(WHERE appointment_date>=registration_date AND appointment_date<=registration_date+90) as patient_within_90days,
count(distinct patient_id) FILTER 
(WHERE appointment_date>=registration_date AND appointment_date<=registration_date+180) as patient_within_180days
from dates
group by co_month
)

select reg_co.co_month,reg_co.monthly_count, 
dist_pati.patient_within_30days, ROUND((dist_pati.patient_within_30days*100.0)/reg_co.monthly_count::NUMERIC,2) as percent_30_days,
dist_pati.patient_within_90days, ROUND((dist_pati.patient_within_90days*100.0)/reg_co.monthly_count::NUMERIC,2) as percent_90_days,
dist_pati.patient_within_180days, ROUND((dist_pati.patient_within_180days*100.0)/reg_co.monthly_count::NUMERIC,2) as percent_180_days
from reg_co
left join dist_pati
on reg_co.co_month=dist_pati.co_month
order by reg_co.co_month;



















