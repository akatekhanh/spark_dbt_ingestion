{% materialization incremental_iceberg, adapter='spark' %}
  {%- set unique_key = config.get('unique_key') -%}
  {%- set iceberg_table = config.get('iceberg_table') -%}
  {%- set incremental_predicate = config.get('incremental_predicate') -%}

  {%- set target_relation = this -%}
  {%- set existing_relation = load_relation(this) -%}
  {%- set tmp_relation = make_temp_relation(this) -%}

  {{ run_hooks(pre_hooks) }}

  {%- if existing_relation is none -%}
    {# First run - full load #}
    {% call statement('main') %}
      INSERT OVERWRITE {{ iceberg_table }}
      {{ sql }}
    {% endcall %}
  {%- else -%}
    {# Incremental run - only new data #}
    {% call statement('main') %}
      INSERT INTO {{ iceberg_table }}
      {{ sql }}
    {% endcall %}
  {%- endif -%}

  {{ run_hooks(post_hooks) }}

  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}
