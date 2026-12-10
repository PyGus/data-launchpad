select
    order_id,
    total_amount,
    net_paid_amount
from {{ ref('fct_orders') }}
where
    order_status = 'completed'
    and
    net_paid_amount <> total_amount
