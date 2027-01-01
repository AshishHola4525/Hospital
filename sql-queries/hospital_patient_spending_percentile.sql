/*Q8. Patient Billed Spending Percentile
Calculate each patient's total spending percentile across the entire hospital system:
•	Display patient_id, patient_name, total_billed_amount (treat patients with no bills as 0.00), and spending_percentile rounded to 2 decimal places.
Hint: Aggregate total billed amount per patient first (using COALESCE), then apply PERCENT_RANK() OVER (ORDER BY total_billed_amount ASC).*/


select x.patient_id,x.first_name,x.last_name,x.total_bill_amount,
ROUND(PERCENT_RANK() OVER ( order by x.total_bill_amount)::NUMERIC,2) as spending_percentile
from
(SELECT patients.patient_id,patients.first_name,patients.last_name,COALESCE(sum(billing.amount),0) as total_bill_amount
from patients
left join billing
on patients.patient_id=billing.patient_id
group by patients.patient_id,patients.first_name,patients.last_name)
x;



















