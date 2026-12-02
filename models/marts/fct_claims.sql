-- Claims fact with the member's plan *as of the service date* (point-in-time join to SCD2).
select
    e.claim_id,
    e.member_id,
    d.member_plan_sk,
    d.plan_code                as plan_code_at_service,
    e.provider_id,
    e.specialty,
    e.is_in_network,
    e.service_date,
    e.service_month,
    e.received_date,
    e.days_to_receive,
    e.billed_amount,
    e.allowed_amount,
    e.paid_amount,
    e.claim_status
from {{ ref('int_claims_enriched') }} e
left join {{ ref('dim_member_plan_scd2') }} d
    on  e.member_id = d.member_id
    and e.service_date >= d.valid_from
    and (e.service_date < d.valid_to or d.valid_to is null)
