{{ 
    config(
        materialized='incremental',
        unique_key=['c_custkey','c_nationkey'],  -- fine for dbt v1.4+
        pre_hook=["insert into {{ target.database }}.{{ target.schema }}.audit_log values('dim_customer START', current_timestamp)"],
        post_hook=["insert into {{ target.database }}.{{ target.schema }}.audit_log values('dim_customer END', current_timestamp)"]
    ) 
}}

with base as (
    select * from {{ ref('stg_customer') }}   -- ephemeral if stg_customer is ephemeral
),
enriched as (
    select 
        NEXTVAL('{{ target.database }}.{{ target.schema }}.dim_customer_seq') as customer_pk,
        c_custkey,
        c_name,
        c_nationkey,
        c_acctbal,
        current_timestamp as load_ts
    from base
)
select *
from enriched
{% if is_incremental() %}
  where c_custkey not in (select c_custkey from {{ this }})
{% endif %}
