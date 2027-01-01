/*Q13. Consistently High No-Show Benchmark Comparison
Find doctors who consistently struggle with high no-show rates:
1.	Calculate the overall hospital-wide average no-show rate across all time.
2.	Find doctors who exceeded this overall benchmark in at least 3 distinct calendar months.
3.	Return doctor_id, doctor_name, qualifying_months_count, and their average no-show rate during those qualifying months.*/


with golb_ben as (
select (count(*) filter (where lower(status)='no-show')*100.0/count(*)) as ben_rate
from appointment
)
,
monthly_doc_ststs as (
select doctors.doctor_id, doctors.first_name, doctors.last_name,
date_trunc('month', appointment_date) as app_month,
(count(*) filter (where lower(status)='no-show')*100.0/count(*)) as mont_no_so_rate
from doctors
join appointment
on doctors.doctor_id=appointment.doctor_id
group by doctors.doctor_id, doctors.first_name, doctors.last_name,date_trunc('month', appointment_date)
)
,
qualifing_month as (
select d.doctor_id, d.first_name, d.last_name,d.mont_no_so_rate,g.ben_rate
from monthly_doc_ststs as d
cross join golb_ben as g
where d.mont_no_so_rate>g.ben_rate
)

select  doctor_id, first_name, last_name, 
count(*) as qualifying_months,
ROUND(avg(mont_no_so_rate),2) as avg_mont_no_so_rate
from qualifing_month
group by doctor_id, first_name,last_name
having count(*)>=3
order by qualifying_months desc, avg_mont_no_so_rate desc;






