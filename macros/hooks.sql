{% macro on_run_start() %}
    {# Resolve DB and Schema from current target #}
    {% set db = target.database %}
    {% set sch = target.schema %}

    {# Safety: ensure schema exists #}
    {% do run_query("create schema if not exists " ~ db ~ "." ~ sch) %}

    {# Audit table #}
    {% do run_query("create table if not exists " ~ db ~ "." ~ sch ~
                    ".audit_log(message string, ts timestamp)") %}

    {# Sequences (for PKs) #}
    {% do run_query("create sequence if not exists " ~ db ~ "." ~ sch ~ ".dim_customer_seq") %}
    {% do run_query("create sequence if not exists " ~ db ~ "." ~ sch ~ ".dim_supplier_seq") %}
    {% do run_query("create sequence if not exists " ~ db ~ "." ~ sch ~ ".fact_orders_seq") %}

    {# Start marker #}
    {% do run_query("insert into " ~ db ~ "." ~ sch ~ ".audit_log values('RUN START', current_timestamp)") %}
{% endmacro %}

{% macro on_run_end(results) %}
    {% set db = target.database %}
    {% set sch = target.schema %}
    {% do run_query("insert into " ~ db ~ "." ~ sch ~ ".audit_log values('RUN END', current_timestamp)") %}
{% endmacro %}
