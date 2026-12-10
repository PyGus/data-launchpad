with products as (
    select * from {{ ref('stg_products') }}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

product_sales as (
    select
        oi.product_id,
        count(distinct oi.order_id) as total_completed_orders,
        sum(oi.quantity) as total_units_sold,
        sum(oi.line_total) as total_revenue
    from order_items as oi
    inner join orders as o
        on oi.order_id = o.order_id
    where o.order_status = 'completed'
    group by 1
),

final as (
    select
        p.product_id,
        p.sku,
        p.product_name,
        p.category,
        p.unit_price as current_unit_price,
        p.is_active,
        p.created_at,
        coalesce(ps.total_completed_orders, 0) as total_completed_orders,
        coalesce(ps.total_units_sold, 0) as total_units_sold,
        coalesce(ps.total_revenue, 0.0) as total_revenue
    from products as p
    left join product_sales as ps
        on p.product_id = ps.product_id
)

select * from final
