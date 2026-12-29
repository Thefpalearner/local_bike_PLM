select *
from {{ ref('stg_local_bike__order_items') }} 
where
    quantity <= 0
    or list_price < 0
    or discount not between 0 and 1