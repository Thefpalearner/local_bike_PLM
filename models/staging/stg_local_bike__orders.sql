select 
    order_id, 
    customer_id, 
    order_status,
    -- order status description -- 
    case 
        when order_status = 1 then 'pending'
        when order_status = 2 then 'processing'
        when order_status = 3 then 'rejected'
        when order_status = 4 then 'completed'
        else 'unknown'
    end as order_status_description,
    order_date,
    required_date, 
    safe_cast(shipped_date as date) as shipped_date,
    store_id,
    staff_id    
from 
       {{ source('local_bike', 'orders') }}    