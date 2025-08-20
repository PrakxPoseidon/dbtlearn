{{ config(materialized='ephemeral') }}

select 
    c_custkey,
    c_name,
    c_nationkey,
    c_acctbal
from SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER
where c_acctbal > 0
