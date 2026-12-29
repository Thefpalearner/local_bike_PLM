select
    order_id,
    item_id,
    concat(order_id, '-', item_id) as order_item_id, 
    product_id, 
    quantity, 
    list_price,
    discount,
    quantity * list_price as gross_amount, 
    quantity * list_price * (1-discount) as net_amount
from 
        {{ source('local_bike', 'order_items') }} 