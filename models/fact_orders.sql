{{
    config(
        materialized='incremental',
        unique_key=['o_orderkey','l_linenumber'],
        pre_hook=[
            "create table if not exists {{ target.database }}.{{ target.schema }}.audit_log (message string, logged_at timestamp)",
            "create sequence if not exists {{ target.database }}.{{ target.schema }}.fact_orders_seq start = 1 increment = 1",
            "insert into {{ target.database }}.{{ target.schema }}.audit_log values('fact_orders START', current_timestamp)"
        ],
        post_hook=[
            "insert into {{ target.database }}.{{ target.schema }}.audit_log values('fact_orders END', current_timestamp)"
        ]
    )
}}

with orders_base as (
    select 
        o_orderkey,
        o_custkey,
        o_orderstatus,
        o_totalprice,
        o_orderdate
    from SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS
),
lineitems as (
    select 
        l_orderkey,
        l_linenumber,
        l_suppkey,
        l_quantity,
        l_extendedprice
    from SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM
),
dim_cust as (
    select customer_pk, c_custkey from {{ ref('dim_customer') }}
),
dim_supp as (
    select supplier_pk, s_suppkey from {{ ref('dim_supplier') }}
),
joined as (
    select 
        {{ target.database }}.{{ target.schema }}.fact_orders_seq.nextval as fact_order_pk,
        o.o_orderkey,
        o.o_orderstatus,
        o.o_totalprice,
        o.o_orderdate,
        l.l_linenumber,
        l.l_quantity,
        l.l_extendedprice,
        c.customer_pk,
        s.supplier_pk,
        current_timestamp as load_ts
    from orders_base o
    join lineitems l on o.o_orderkey = l.l_orderkey
    join dim_cust c on o.o_custkey = c.c_custkey
    join dim_supp s on l.l_suppkey = s.s_suppkey
)
select *
from joined
{% if is_incremental() %}
  where not exists (
    select 1 
    from {{ this }}
    where {{ this }}.o_orderkey = joined.o_orderkey
      and {{ this }}.l_linenumber = joined.l_linenumber
  )
{% endif %}
