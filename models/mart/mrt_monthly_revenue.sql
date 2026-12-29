select
    date_trunc(order_date, month) as revenue_month,
    order_status_description,
    store_name,
    category_name,
    round(sum(quantity),0) as total_quantity,
    round(sum(gross_amount),2) as total_gross_revenue,
    round(sum(net_amount),2) as total_net_revenue
from
    {{ ref('int_local_bike__revenue_per_order_item') }}
group by
    revenue_month,
    order_status_description,
    store_name,
    category_name