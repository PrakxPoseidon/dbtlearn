{{ config(materialized='ephemeral') }}

select 
    s_suppkey,
    s_name,
    s_nationkey,
    s_acctbal
from SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.SUPPLIER
where s_acctbal > 0
