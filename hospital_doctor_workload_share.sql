/*Q10. Doctor Workload Share per Month
For every doctor active in a given month:
•	Calculate their appointment count for that month.
•	Calculate the total appointments across the entire hospital for that same month.
•	Compute the doctor's workload share percentage: (Doctor Appointments / Hospital Total Appointments) * 100.
•	Filter to display only the doctor(s) who held the #1 largest workload share in each respective month.
Hint: Combine an aggregate COUNT() with a window aggregate SUM(COUNT(*)) OVER (PARTITION BY month).*/

WITH appointment_count as (select doctor_id, DATE_TRUNC('month', appointment_date) as month, count(*) as total_app
							from appointment
							group by doctor_id,DATE_TRUNC('month', appointment_date))
,
ttl_app_month as (select doctor_id,month,total_app,sum(total_app) over (partition by month) as hospital_total
					from appointment_count)

select xx.doctor_id,xx.month,xx.total_app,xx.hospital_total,xx.share_percentage,xx.Ranking
from
(select x.doctor_id,x.month,x.total_app,x.hospital_total,x.share_percentage,
rank()over (partition by month order by share_percentage DESC) as Ranking
from
(select doctor_id,month,total_app,hospital_total,
ROUND((total_app*100.0)/hospital_total::NUMERIC,2) as share_percentage
from ttl_app_month
)x
)xx
where Ranking=1;












