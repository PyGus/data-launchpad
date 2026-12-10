with source as (
    select * from {{ source('pg_raw', 'products') }}
),

renamed as (
    select
        id as product_id,
        sku,
        trim(name) as product_name,
        category,
        unit_price,
        is_active,
        created_at
    from source
)

select * from renamed
