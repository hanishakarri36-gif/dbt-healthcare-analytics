-- Every claim on or after enrollment must resolve to a plan period.
select f.claim_id
from {{ ref('fct_claims') }} f
join {{ ref('stg_members') }} m using (member_id)
where f.service_date >= m.enrolled_on and f.member_plan_sk is null
