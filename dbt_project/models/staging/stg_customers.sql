with source as (
    select * from {{ source('pg_raw', 'customers') }}
),

renamed as (
    select
        id as customer_id,
        trim(name) as customer_name,
        lower(trim(email)) as email,
        country,
        segment,
        created_at,
        updated_at
    from source
)

select * from renamed
