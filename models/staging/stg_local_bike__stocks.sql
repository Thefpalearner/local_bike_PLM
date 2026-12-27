select 
    store_id,
    product_id,
    concat(store_id,'-',product_id) as stocks_id,
    quantity 
from 
      {{ source('local_bike', 'stocks') }}  