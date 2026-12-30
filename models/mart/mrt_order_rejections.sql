select
    date_trunc(o.order_date, month) as order_month,
    s.store_name,
    count(*) as total_orders,
    countif(o.order_status = 3) as rejected_orders
from {{ ref('stg_local_bike__orders') }} as o
inner join {{ ref('stg_local_bike__stores') }} as s
    on o.store_id = s.store_id
group by
    order_month,
    store_name