with source as (
    select * from {{ source('pg_raw', 'payments') }}
),

renamed as (
    select
        id as payment_id,
        order_id,
        payment_method,
        status as payment_status,
        amount as payment_amount,
        paid_at
    from source
)

select * from renamed
