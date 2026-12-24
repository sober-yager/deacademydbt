{{
    config(
        materialized = 'incremental',
<<<<<<< HEAD
incremental_strategy = 'append',
database = 'DEA_BATCH_SCD2',
schema = 'RAW',
=======
        incremental_strategy = 'append',
        database = 'DEA_BATCH_SCD2',
        schema = 'RAW',
>>>>>>> 609ee5273722b7e3cf78dc77df5110501f41e56f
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

<<<<<<< HEAD
    SELECT
=======
    SELECT DISTINCT
>>>>>>> 609ee5273722b7e3cf78dc77df5110501f41e56f
        SOURCE_DATA:product_id::INT AS PRODUCT_ID,
        SOURCE_DATA::VARIANT AS SOURCE_DATA,
        SOURCE_FILENAME::STRING AS SOURCE_FILENAME,
        CURRENT_TIMESTAMP()::TIMESTAMP_NTZ AS INSERT_DTS

    FROM {{ source('product', 'PRODUCT_CP') }}

)

SELECT
<<<<<<< HEAD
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
=======
    cp.PRODUCT_ID,
    cp.SOURCE_DATA,
    cp.SOURCE_FILENAME,
    cp.INSERT_DTS
FROM product_cp cp

{% if is_incremental() %}

WHERE NOT EXISTS (
    SELECT 1
    FROM {{ this }} raw
    WHERE raw.PRODUCT_ID = product_cp.PRODUCT_ID
      AND raw.SOURCE_FILENAME = product_cp.SOURCE_FILENAME
      AND raw.SOURCE_DATA = product_cp.SOURCE_DATA
)

{% endif %}
>>>>>>> 609ee5273722b7e3cf78dc77df5110501f41e56f
