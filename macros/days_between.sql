{% macro days_between(start_col, end_col) %}
    date_diff('day', {{ start_col }}, {{ end_col }})
{% endmacro %}
