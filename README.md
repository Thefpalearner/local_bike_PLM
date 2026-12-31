# Local Bike: sales analysis with dbt and BigQuery

Final case of the Analytics Engineering training (Databird).

The goal is to help Local Bike's operations team see where sales come from, what slows them down and where to act first.

## Questions I started from

I first drew the dashboard on paper, then worked backwards to the tables I needed.

- Are sales growing, and where does the growth come from?
- Which stores and categories matter most?
- How much do discounts cost?
- How many orders are rejected or not shipped yet?
- Is the stock in the right store?

## Project structure

- **Staging**: 9 models, one per source table. Cleaning and typing only, no joins.
- **Intermediate**: one model, `int_local_bike__revenue_per_order_item`. One row = one item of a validated order, with its store and category.
- **Mart**: 3 tables read by Power BI.
  - `mrt_monthly_revenue`: revenue by month, status, store and category
  - `mrt_order_rejections`: orders and rejections by month and store
  - `mrt_inventory_coverage`: stock compared with the last 12 months of sales

## My assumptions

**Order status.** The brief does not define the codes. I used the ones from the public BikeStores dataset: 1 = pending, 2 = processing, 3 = rejected, 4 = completed. I checked them against the data: only status 4 orders always have a shipping date.

**Revenue.** My finance reflex was to keep shipped orders only. But to steer sales, the order is what matters. So I use **booked revenue**: statuses 1, 2 and 4, at order date, after discount. Accounting revenue would be status 4 only, at shipping date.

**Ratios.** Discount rate, rejection rate and stock cover are computed in Power BI. The marts only hold amounts and quantities, because you cannot add up rates.

## What I found in the data

- 1,267 customers out of 1,445 have the word "NULL" written as their phone number. I missed it on my first check, because I was looking for real `NULL` values.
- `shipped_date` and `manager_id` are loaded as text for the same reason.
- Several products share the same name, so I never group by product name.
- 125 orders from April 2018 are not shipped. I keep them, but their status makes them visible.

## Tests

59 tests. The one that matters most to me is the revenue reconciliation: the total must be the same in staging, intermediate and mart. It works like a month-end closing check.

Control total: **$7,480,537** for 1,570 orders.

## Analysis

- **Growth comes from road bikes.** Over the 12 months to March 2018, revenue is up 26%. Road Bikes go from $0.26M to $1.07M, while Mountain Bikes go down.
- **The stock is not in the right place.** Each store holds about 4,500 bikes, but Baldwin makes 69% of revenue. It has 24 months of stock, against 170 in Rowlett.
- **Rejections are not the issue**: 45 orders out of 1,615.

If I had to keep three actions: bet on road bikes, move stock to Baldwin, stop restocking Rowlett.

## Limits

- Sales stop in April 2018, so I never compare 2018 with a full year.
- April 2018 looks odd: $818k of orders, none of them shipped. To be checked with the business before drawing any conclusion.
- The stock has no date. I assume it matches the end of the sales data.
- There are no purchase costs, so I talk about revenue, not margin.

I also chose to aggregate `mrt_monthly_revenue` by month. The dbt docs would rather keep the detail and let the BI tool do the sums. I preferred to keep this step in dbt, where it is tested.


## Main findings 


- FY17 revenue is up 41%, entirely thanks to Road Bikes: no sales in FY16, $1.0M in FY17. Without them, revenue is down 1%.
- Rowlett holds 170 months of stock, against 24 in Baldwin.
- April 2018 is not confirmed growth: $818k booked, nothing shipped yet

- The Power BI report breaks down FY17 growth into price, volume and mix effects, a classic analysis in my job, FP&A. 
- Mix explains 55% of the increase, volume 40% and price 5%. It is measured by category, so the price effect also contains discounts and model changes.

[local_bike_dashboard.pdf](https://github.com/user-attachments/files/37058101/local_bike_dashboard.pdf)


