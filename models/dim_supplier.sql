{{
    config(
        materialized='incremental',
        unique_key=['c_custkey','c_nationkey'],

        pre_hook=[
            "create table if not exists {{ target.database }}.{{ target.schema }}.audit_log (message string, logged_at timestamp)",
            "create sequence if not exists {{ target.database }}.{{ target.schema }}.dim_customer_seq start = 1 increment = 1",
            "insert into {{ target.database }}.{{ target.schema }}.audit_log values('dim_customer START', current_timestamp)"
        ],

        post_hook=[
            "insert into {{ target.database }}.{{ target.schema }}.audit_log values('dim_customer END', current_timestamp)"
        ]
    )
}}

with base as (
    select * from {{ ref('stg_customer') }}
),

enriched as (
    select 
        {{ target.database }}.{{ target.schema }}.dim_customer_seq.nextval as customer_pk,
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
  where not exists (
      select 1 
      from {{ this }} t
      where t.c_custkey = enriched.c_custkey
  )
{% endif %}

