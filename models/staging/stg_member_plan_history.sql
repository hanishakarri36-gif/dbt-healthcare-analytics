select
    member_id,
    plan_code,
    cast(changed_at as date) as changed_at
from {{ ref('raw_member_plan_history') }}
