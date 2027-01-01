/*Q12. Month-over-Month Activity Decline
Identify patients whose visit frequency declined between their two most recent active months:
1.	Find each patient's monthly appointment counts.
2.	Compare their appointment count in their most recent active month against their count in the immediately preceding active month.
3.	Return patient_id, latest_active_month, latest_count, prior_active_month, prior_count, and the decline_amount.*/


with monthly_count as (select patient_id, date_trunc('month', appointment_date) as month, count(*) as monthly_count
						from appointment
						group by patient_id, date_trunc('month', appointment_date)
						order by patient_id, date_trunc('month', appointment_date))
,
latest_2_month as (
select x.patient_id, x.month, x.monthly_count,x.previous_month_count,x.r_n
from
(select patient_id, month, monthly_count, lag(monthly_count) over (partition by patient_id order by month asc) as previous_month_count,
row_number() over (partition by patient_id order by month desc ) as r_n
from monthly_count)x
where x.r_n<=2
)
,
latest as (select patient_id,month as latest_active_month, monthly_count as latest_count
from latest_2_month
where r_n=1)
,
prior as (select patient_id,month as prior_active_month, monthly_count as prior_count
from latest_2_month
where r_n=2)

select xx.patient_id,xx.latest_active_month,xx.latest_count,xx.prior_active_month,xx.prior_count,xx.decline_count
from
(select x.patient_id,x.latest_active_month,x.latest_count,x.prior_active_month,x.prior_count,(x.prior_count-x.latest_count) as decline_count
from
(select latest.patient_id, latest.latest_active_month,latest.latest_count,prior.prior_active_month,prior.prior_count
from latest
join prior
on latest.patient_id=prior.patient_id
order by latest.patient_id)x
)xx
where decline_count>0;



















