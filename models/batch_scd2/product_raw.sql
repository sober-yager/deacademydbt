{{
    config(
        materialized = "incremental",
        incremental_strategy = "append",
        pre_hook = "{{ copy_into_snowflake('PRODUCT_CP') }}",
        schema = "RAW"
    )
}}

WITH product_cp AS
(
    SELECT
        SOURCE_DATA:product_id AS PRODUCT_ID,
        SOURCE_DATA,
        SOURCE_FILENAME,
        CURRENT_TIMESTAMP(6) AS INSERT_DTS
    FROM {{ source('product', 'PRODUCT_CP') }}
)

SELECT
    CAST(PRODUCT_ID AS INT) AS PRODUCT_ID,
    CAST(SOURCE_DATA AS VARIANT) AS SOURCE_DATA,
    CAST(SOURCE_FILENAME AS STRING) AS SOURCE_FILENAME,
    CAST(INSERT_DTS AS TIMESTAMP(6)) AS INSERT_DTS
FROM product_cp

{% if is_incremental() %}
WHERE INSERT_DTS > (
    SELECT COALESCE(MAX(INSERT_DTS), '1900-01-01'::TIMESTAMP)
    FROM {{ this }}
)
{% endif %}