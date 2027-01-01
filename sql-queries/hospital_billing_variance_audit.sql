/*Q3. Billing & Treatment Exception Reconciliation
Identify billing discrepancies across all treatments:
1.	Show bills where the billed_amount does not equal the corresponding treatment’s cost. Output bill_id, patient_id, 
treatment_id, billed_amount, treatment_cost, and variance.
2.	Include treatments that have no linked bill record at all (display NULL for bill fields).
Hint: Use a LEFT JOIN from treatments to bills and check for inequality or NULL bill IDs.*/

SELECT billing.bill_id, billing.patient_id, treatments.treatment_id, billing.amount , treatments.cost, 
(billing.amount - treatments.cost ) as variance
from treatments
left join billing
on treatments.treatment_id=billing.treatment_id
where billing.amount<>treatments.cost or billing.bill_id IS NULL;
