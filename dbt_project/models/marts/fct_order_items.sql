with order_items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

final as (
    select
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        oi.product_id,
        p.sku,
        p.product_name,
        p.category,
        o.order_status,
        o.order_date,
        oi.quantity,
        oi.unit_price,
        oi.line_total,
        p.unit_price as current_catalog_price
    from order_items as oi
    left join orders as o
        on oi.order_id = o.order_id
    left join products as p
        on oi.product_id = p.product_id
)

select * from final
