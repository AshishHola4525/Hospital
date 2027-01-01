/*Q15. Doctor Workload Growth Streak
Identify doctors whose appointment volume grew consistently over three consecutive active months:
•	Find doctor-months where: Count(Month 3) > Count(Month 2) AND Count(Month 2) > Count(Month 1).
•	Output doctor_id, doctor_name, and the 3-month date range representing the growth streak.*/

with monthly_count as (select doctors.doctor_id, date_trunc('month', appointment.appointment_date)as month, count(*) as monthly_count
						from doctors
						join appointment
						on doctors.doctor_id=appointment.doctor_id
						group by doctors.doctor_id, date_trunc('month', appointment.appointment_date))
,
previous_months as (
select doctor_id, month, monthly_count,
lag(monthly_count,1) over (partition by doctor_id order by month) as fir_prev_mon_count,
lag(monthly_count,2) over (partition by doctor_id order by month) as sec_prev_mon_count

from monthly_count
)


select doctor_id, month, monthly_count, fir_prev_mon_count,sec_prev_mon_count
from previous_months
where sec_prev_mon_count<fir_prev_mon_count AND fir_prev_mon_count<monthly_count;




















