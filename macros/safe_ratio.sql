{% macro safe_ratio(numerator, denominator, precision=4) -%}
    round(cast({{ numerator }} as double) / nullif({{ denominator }}, 0), {{ precision }})
{%- endmacro %}
