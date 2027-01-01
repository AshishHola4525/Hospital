/*Q20. Standardized Hospital Efficiency Score
Calculate a comprehensive composite score for every doctor with at least 20 appointments, using the following weighted formula:
•	Efficiency Score = (Paid Bill % × 0.40) + (Treatment Conversion % × 0.35) - (No-Show % × 0.25)
•	Paid Bill %: Percentage of bills linked to the doctor's appointments marked 'Paid'.
•	Treatment Conversion %: Percentage of doctor's appointments resulting in treatment.
•	No-Show %: Percentage of doctor's appointments marked 'No-show'.
Display doctor_id, doctor_name, individual metrics, final computed efficiency_score (rounded to 2 decimal places), and overall hospital_rank.*/



with paid_bill_percentage as (
select x.doctor_id,x.total,x.total_paid,((x.total_paid*100.0)/nullif(x.total,0)) as p_b_p
from
(select appointment.doctor_id,count(*) as total,count(*) filter (where lower(billing.payment_status)='paid') as total_paid
from treatments
join billing
on billing.treatment_id=treatments.treatment_id
join appointment
on appointment.appointment_id=treatments.appointment_id
group by appointment.doctor_id)x)
,

treatment_rate as (
select x.doctor_id,x.resulting_treat,x.total,((x.resulting_treat*100.0)/nullif(x.total,0)) as t_r
from
(select appointment.doctor_id,count(distinct(treatments.appointment_id)) as resulting_treat,count(distinct(appointment.appointment_id)) as total
from appointment
left join treatments
on appointment.appointment_id=treatments.appointment_id
group by appointment.doctor_id)x)
,

no_show as (
select x.doctor_id,x.total_app,x.total_ns,((x.total_ns*100.0)/nullif(x.total_app,0)) as ns_rate
from
(select doctor_id,count(*) as total_app,count(*) filter (where lower(status)='no-show') as total_ns
from appointment
group by doctor_id)x)
,

hospital_rank as (
select doctors.doctor_id,doctors.hospital_branch,rank() over(partition by doctors.hospital_branch order by count(appointment.appointment_id) desc) as branch_rank
from doctors
join appointment
on doctors.doctor_id=appointment.doctor_id
group by doctors.doctor_id,doctors.hospital_branch)
,

efficiency as (
select paid_bill_percentage.doctor_id,doctors.first_name,doctors.last_name,doctors.hospital_branch,paid_bill_percentage.p_b_p,treatment_rate.t_r,no_show.ns_rate,
round(((paid_bill_percentage.p_b_p*0.40)+(treatment_rate.t_r*0.35)-(no_show.ns_rate*0.25))::numeric,2) as efficiency_score
from paid_bill_percentage
join treatment_rate
on treatment_rate.doctor_id=paid_bill_percentage.doctor_id
join no_show
on no_show.doctor_id=treatment_rate.doctor_id
join doctors
on no_show.doctor_id=doctors.doctor_id
where no_show.total_app>=20)

select efficiency.*,hospital_rank.branch_rank
from efficiency
join hospital_rank
on efficiency.doctor_id=hospital_rank.doctor_id
order by efficiency.doctor_id;
