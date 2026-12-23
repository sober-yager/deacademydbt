{% macro copy_into_snowflake(table_nm) %}

DELETE FROM
    {{ var('target_db') }}.{{ var('target_schema') }}.{{ table_nm }};

COPY INTO
    {{ var('target_db') }}.{{ var('target_schema') }}.{{ table_nm }}
    (SOURCE_DATA, SOURCE_FILENAME)
FROM (
    SELECT
        $1,
        METADATA$FILENAME
    FROM @{{ var('stage_name') }}/data/product/
)
FILE_FORMAT = (TYPE = PARQUET)
FORCE = TRUE;

{% endmacro %}