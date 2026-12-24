{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'append',
        database = 'DEA_BATCH_SCD2',
        schema = 'RAW',
        pre_hook = [
            "DELETE FROM DEA_BATCH_SCD2.RAW.PRODUCT_CP",

            "COPY INTO DEA_BATCH_SCD2.RAW.PRODUCT_CP
            (SOURCE_DATA, SOURCE_FILENAME)
            FROM (
                SELECT
                    $1,
                    METADATA$FILENAME
                FROM @DEA_BATCH_SCD2.RAW.DEA_BATCH_SCD2_STAGE/data/product/
            )
            FILE_FORMAT = (TYPE = PARQUET)
            FORCE = TRUE"
        ]
    )
}}

WITH product_cp AS (

    SELECT DISTINCT
        SOURCE_DATA:product_id::INT AS PRODUCT_ID,
        SOURCE_DATA::VARIANT AS SOURCE_DATA,
        SOURCE_FILENAME::STRING AS SOURCE_FILENAME,
        CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS INSERT_DTS

    FROM {{ source('product', 'PRODUCT_CP') }}

)

SELECT
    cp.PRODUCT_ID,
    cp.SOURCE_DATA,
    cp.SOURCE_FILENAME,
    cp.INSERT_DTS
FROM product_cp cp

{% if is_incremental() %}

WHERE NOT EXISTS (
    SELECT 1
    FROM {{ this }} raw
    WHERE raw.PRODUCT_ID = cp.PRODUCT_ID
      AND raw.SOURCE_FILENAME = cp.SOURCE_FILENAME
      AND raw.SOURCE_DATA = cp.SOURCE_DATA
)

{% endif %}
