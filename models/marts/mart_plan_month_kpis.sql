select
    coalesce(plan_code_at_service, 'UNASSIGNED')                         as plan_code,
    service_month,
    count(*)                                                             as claims,
    count(distinct member_id)                                            as utilizing_members,
    sum(paid_amount)                                                     as paid_amount,
    {{ safe_ratio("sum(case when claim_status = 'DENIED' then 1 else 0 end)", "count(*)") }} as denial_rate,
    {{ safe_ratio("sum(case when is_in_network then 1 else 0 end)", "count(*)") }}          as in_network_rate,
    round(avg(days_to_receive), 1)                                       as avg_days_to_receive
from {{ ref('fct_claims') }}
group by 1, 2
