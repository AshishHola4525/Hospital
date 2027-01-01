/*Q9. Rolling 3-Month Billed Revenue
Calculate monthly total revenue and its 3-month rolling average:
•	Group revenue by calendar_month.
•	Calculate rolling_3m_avg_revenue across the current month and the preceding two calendar months.
Edge Case Handling: If a month has no billed revenue, it must still exist in the time-series as $0.00 so 
the 3-month window frame looks back at true calendar months, not just active rows.*/


WITH billing_date as (select      DATE_TRUNC('month', MIN(bill_date)) AS first_bill,DATE_TRUNC('month', MAX(bill_date)) AS latest_bill
					  fro m billing)
,
monthly_series as (select generate_series(first_bill,latest_bill,INTERVAL '1 month') as calender_month
					from billing_date)
,
monthly_revenue as (select DATE_TRUNC('month', bill_date) as monthly_, sum(amount) as monthly_rev
					from billing
					group by DATE_TRUNC('month', bill_date) )
,
filled_months as(select monthly_series.calender_month, COALESCE(monthly_revenue.monthly_rev,0) as monthly_rev
				FROM monthly_series 
				left join monthly_revenue 
				on monthly_series .calender_month=monthly_revenue .monthly_)

SELECT calender_month,monthly_rev, sum(monthly_rev) over (order by calender_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as rolling_3_month_sum
from filled_months
order by calender_month;











