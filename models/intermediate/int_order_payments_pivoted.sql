-- 1 ligne = 1 commande : les paiements sont ramenés au grain de la commande
-- (le cinquième type, not_defined, n'a que 3 lignes : il reste compté dans paid_total)
{% set types = ['credit_card', 'boleto', 'voucher', 'debit_card'] %}

select
    order_id,
    {% for t in types %}
    sum(case when payment_type = '{{ t }}'
        then payment_value else 0 end) as paid_{{ t }},
    {% endfor %}
    max(payment_installments) as max_installments,
    sum(payment_value) as paid_total
from {{ ref('stg_olist__order_payments') }}
group by 1
