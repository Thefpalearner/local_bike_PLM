-- The mart rounds each row to the cent, hence the 1 USD tolerance.
with mart as (
    select sum(total_net_revenue) as net_revenue
    from {{ ref('mrt_monthly_revenue') }}
),

intermediate as (
    select sum(net_amount) as net_revenue
    from {{ ref('int_local_bike__revenue_per_order_item') }}
)

select
    mart.net_revenue as mart_net,
    intermediate.net_revenue as intermediate_net
from mart
cross join intermediate
where abs(mart.net_revenue - intermediate.net_revenue) > 1