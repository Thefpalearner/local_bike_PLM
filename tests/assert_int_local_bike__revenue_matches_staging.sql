-- Booked revenue in the intermediate model must equal the revenue
-- recomputed from staging for validated orders (statuses 1, 2 and 4).
-- The test fails if the totals differ by more than 1 USD.

with intermediate_total as (
    select
        sum(gross_amount) as gross_amount,
        sum(net_amount) as net_amount
    from {{ ref('int_local_bike__revenue_per_order_item') }}
),

staging_total as (
    select
        sum(oi.gross_amount) as gross_amount,
        sum(oi.net_amount) as net_amount
    from {{ ref('stg_local_bike__order_items') }} as oi
    inner join {{ ref('stg_local_bike__orders') }} as o
        on oi.order_id = o.order_id
    where o.order_status in (1, 2, 4)
)

select
    i.gross_amount as intermediate_gross,
    s.gross_amount as staging_gross,
    i.net_amount as intermediate_net,
    s.net_amount as staging_net
from intermediate_total as i
cross join staging_total as s
where
    abs(i.gross_amount - s.gross_amount) > 1
    or abs(i.net_amount - s.net_amount) > 1