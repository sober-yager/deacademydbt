{% snapshot product_snapshot %}

{{
    config(
        target_database='DEA_BATCH_SCD2',
        target_schema='SNAPSHOT',
        strategy='check',
        unique_key='PRODUCT_ID',
        check_cols=[
            'PRODUCT_NAME',
            'PRODUCT_CATEGORY',
            'PRODUCT_PRICE',
            'PRODUCT_STOCK_QUANTITY',
            'PRODUCT_SUPPLIER_NAME'
        ]
    )
}}

SELECT *
FROM {{ ref('product_transformed') }}

{% endsnapshot %}