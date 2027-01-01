
/*Calculate each doctor’s appointment volume and treatment conversion performance:
•	Total appointments.
•	Count of distinct appointments that resulted in at least one treatment.
•	Conversion rate percentage: (Converted Appointments / Total Appointments) * 100, rounded to 2 decimal places.*/


WITH total_appointment as(
	SELECT appointment.doctor_id,count(*) as total_appo
	from doctors
	join appointment
	on doctors.doctor_id=appointment.doctor_id
	group by appointment.doctor_id)
,
converted_appointment as(
	select appointment.doctor_id,count(DISTINCT(appointment.appointment_id)) as converted_appo
	from appointment
	join doctors
	on doctors.doctor_id=appointment.doctor_id
	join treatments
	on treatments.appointment_id=appointment.appointment_id
	group by appointment.doctor_id)

SELECT total_appointment.total_appo,converted_appointment.converted_appo,
ROUND((converted_appo*100.0)/total_appo,2) as conversion_rate
from total_appointment
join converted_appointment
on converted_appointment.doctor_id= total_appointment.doctor_id
order by total_appointment.doctor_id;
