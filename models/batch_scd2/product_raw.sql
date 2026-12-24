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
