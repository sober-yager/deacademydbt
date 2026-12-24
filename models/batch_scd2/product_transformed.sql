{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='PRODUCT_ID',
        merge_exclude_columns=['INSERT_DTS'],
        database='DEA_BATCH_SCD2',
        schema='TRANSFORMED'
    )
}}

WITH product_raw AS (

    SELECT
        SOURCE_DATA:product_id::INT AS PRODUCT_ID,
        UPPER(SOURCE_DATA:product_name::STRING) AS PRODUCT_NAME,
        UPPER(SOURCE_DATA:category::STRING) AS PRODUCT_CATEGORY,
        SOURCE_DATA:unit_price::FLOAT AS PRODUCT_PRICE,
        SOURCE_DATA:quantity::INT AS PRODUCT_STOCK_QUANTITY,
        UPPER(SOURCE_DATA:supplier_name::STRING) AS PRODUCT_SUPPLIER_NAME,
        INSERT_DTS AS SOURCE_INSERT_DTS,
        CURRENT_TIMESTAMP(6) AS INSERT_DTS,
        CURRENT_TIMESTAMP(6) AS UPDATE_DTS

    FROM {{ ref('product_raw') }}

    {% if is_incremental() %}

    WHERE INSERT_DTS >= (
        SELECT COALESCE(
            MAX(SOURCE_INSERT_DTS),
            '1900-01-01'::TIMESTAMP_NTZ
        )
        FROM {{ this }}
    )

    {% endif %}

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY SOURCE_DATA:product_id::INT
        ORDER BY SOURCE_INSERT_DTS DESC, SOURCE_FILENAME DESC
    ) = 1

)

SELECT
    PRODUCT_ID,
    PRODUCT_NAME,
    PRODUCT_CATEGORY,
    PRODUCT_PRICE,
    PRODUCT_STOCK_QUANTITY,
    PRODUCT_SUPPLIER_NAME,
    SOURCE_INSERT_DTS,
    INSERT_DTS,
    UPDATE_DTS

FROM product_raw