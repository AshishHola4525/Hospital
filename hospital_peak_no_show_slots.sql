/*Q18. Peak No-Show Time Slot Analysis
Identify each doctor's single worst appointment time slot for no-shows:
•	Group appointments by doctor_id, day_of_week (e.g., Monday–Sunday), and start_hour (e.g., 9 AM, 10 AM).
•	Calculate total appointments and total no-shows for each time slot.
•	Filter for time slots with at least 5 total appointments.
•	Return each doctor's #1 highest no-show rate time slot. Break ties using total_appointments DESC.*/


with appo as (
select doctor_id, TRIM(to_char(appointment_date,'day')) as day_of_week, extract(hour from appointment_time) as starting_hour,
count(*) as total_appo, count(*) filter (where lower(status)='no-show') as total_ns
from appointment
group by doctor_id, day_of_week,starting_hour
)
,
filteri as (select doctor_id, day_of_week, starting_hour, total_appo, total_ns 
			from appo
			where total_appo >=5)

select xx.doctor_id, xx.day_of_week, xx.starting_hour, xx.total_appo, xx.total_ns, xx.highest_ns_rate_doc
from
(select x.doctor_id, x.day_of_week, x.starting_hour, x.total_appo, x.total_ns, row_number() over (partition by x.doctor_id order by x.doc_rate desc, x.total_appo desc) as highest_ns_rate_doc
from
(select doctor_id, day_of_week, starting_hour, total_appo, total_ns, ((total_ns*100.0)/total_appo) as doc_rate
from filteri
)x)xx
where highest_ns_rate_doc=1;














