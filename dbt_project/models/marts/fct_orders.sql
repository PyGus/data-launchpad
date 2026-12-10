with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

order_items_agg as (
    select
        order_id,
        count(order_item_id) as item_count,
        sum(quantity) as total_units,
        sum(line_total) as items_total_amount
    from {{ ref('stg_order_items') }}
    group by 1
),

payments_agg as (
    select
        order_id,
        count(payment_id) as payment_attempt_count,
        sum(
            case when payment_status = 'succeeded' then payment_amount else 0 end
        ) as total_paid_amount,
        sum(
            case when payment_status = 'refunded' then payment_amount else 0 end
        ) as total_refunded_amount,
        sum(
            case
                when payment_status = 'succeeded' then payment_amount
                when payment_status = 'refunded' then -payment_amount
                else 0
            end
        ) as net_paid_amount,
        max(case when payment_status = 'failed' then 1 else 0 end) = 1 as has_failed_payment
    from {{ ref('stg_payments') }}
    group by 1
),

final as (
    select
        o.order_id,
        o.customer_id,
        c.customer_name,
        c.country as customer_country,
        c.segment as customer_segment,
        o.order_status,
        o.order_date,
        o.updated_at,
        o.total_amount,
        coalesce(oi.item_count, 0) as item_count,
        coalesce(oi.total_units, 0) as total_units,
        coalesce(oi.items_total_amount, 0.0) as items_total_amount,
        coalesce(p.payment_attempt_count, 0) as payment_attempt_count,
        coalesce(p.total_paid_amount, 0.0) as total_paid_amount,
        coalesce(p.total_refunded_amount, 0.0) as total_refunded_amount,
        coalesce(p.net_paid_amount, 0.0) as net_paid_amount,
        coalesce(p.has_failed_payment, false) as has_failed_payment,
        o.order_status = 'completed' as is_completed_order
    from orders as o
    left join customers as c
        on o.customer_id = c.customer_id
    left join order_items_agg as oi
        on o.order_id = oi.order_id
    left join payments_agg as p
        on o.order_id = p.order_id
)

select * from final
