select
    order_id,
    total_amount,
    items_total_amount
from {{ ref('fct_orders') }}
where total_amount <> items_total_amount
