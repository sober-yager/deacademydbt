{% macro copy_into_snowflake(table_nm) %}

 

--Delete the data from the copy table before running the copy command

delete from {{var ('DEA_BATCH_SCD2') }}.{{var ('RAW')}}.{{ PRODUCT_CP }};

 

--Copy the data from the snowflake external stage to snowflake table

COPY INTO {{var ('DEA_BATCH_SCD2') }}.{{var ('RAW')}}.{{ PRODUCT_CP }}

FROM

(

SELECT

$1 AS SOURCE_DATA,

METADATA$FILENAME AS SOURCE_FILENAME,

CURRENT_TIMESTAMP AS INSERT_DTS

FROM @{{ var('DEA_BATCH_SCD2.RAW.DEA_BATCH_SCD2_STAGE') }}/data/product

)

FILE_FORMAT = (TYPE = PARQUET);

 

{% endmacro %}