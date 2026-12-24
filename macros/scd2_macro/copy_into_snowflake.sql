{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'append',
        pre_hook = "{{ copy_into_snowflake('PRODUCT_CP') }}",
        schema = 'RAW'
    )
}}

WITH product_cp AS (

    SELECT
        SOURCE_DATA:product_id::INT AS PRODUCT_ID,
        SOURCE_DATA::VARIANT AS SOURCE_DATA,
        SOURCE_FILENAME::STRING AS SOURCE_FILENAME,
        CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS INSERT_DTS

    FROM {{ source('product', 'PRODUCT_CP') }}

)

SELECT
    PRODUCT_ID,
    SOURCE_DATA,
    SOURCE_FILENAME,
    INSERT_DTS
FROM product_cp

{% if is_incremental() %}

WHERE INSERT_DTS > (
    SELECT COALESCE(
        MAX(INSERT_DTS),
        '1900-01-01'::TIMESTAMP_NTZ
    )
    FROM {{ this }}
)

{% endif %}