-- Stock and sales are brought to the same grain (store x category) before the join.
with stock as (
    select
        s.store_name,
        c.category_name,
        sum(st.quantity) as stock_quantity
    from {{ ref('stg_local_bike__stocks') }} as st
    inner join {{ ref('stg_local_bike__stores') }} as s
        on st.store_id = s.store_id
    inner join {{ ref('stg_local_bike__products') }} as p
        on st.product_id = p.product_id
    inner join {{ ref('stg_local_bike__categories') }} as c
        on p.category_id = c.category_id
    group by store_name, category_name
),

last_month as (
    select max(revenue_month) as max_month
    from {{ ref('mrt_monthly_revenue') }}
),

sales_ltm as (
    select
        m.store_name,
        m.category_name,
        sum(m.total_quantity) as quantity_sold_ltm
    from {{ ref('mrt_monthly_revenue') }} as m
    cross join last_month as l
    where m.revenue_month > date_sub(l.max_month, interval 12 month)
    group by store_name, category_name
)

select
    stock.store_name,
    stock.category_name,
    stock.stock_quantity,
    coalesce(sales_ltm.quantity_sold_ltm, 0) as quantity_sold_ltm
from stock
left join sales_ltm
    on stock.store_name = sales_ltm.store_name
    and stock.category_name = sales_ltm.category_name