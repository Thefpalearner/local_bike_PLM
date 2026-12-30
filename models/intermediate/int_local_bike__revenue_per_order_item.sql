with validated_orders as ( 
        select 
            order_id,
            order_status,
            order_status_description, 
            order_date,
            shipped_date,
            store_id
        from  {{ ref('stg_local_bike__orders') }}
        where order_status in (1,2,4)
    )
select
    oi.order_id,
    oi.order_item_id,
    p.product_name,
    c.category_name,
    oi.quantity,
    v.order_status_description,
    s.store_name,
    v.order_date,
    v.shipped_date,
    oi.gross_amount,
    oi.net_amount
from {{ ref('stg_local_bike__order_items') }} as oi 
inner join validated_orders as v 
on v.order_id = oi.order_id
inner join {{ ref('stg_local_bike__stores') }} as s
on v.store_id = s.store_id
inner join {{ ref('stg_local_bike__products') }} as p
on p.product_id = oi.product_id
inner join {{ ref('stg_local_bike__categories') }} as c
on p.category_id = c.category_id



