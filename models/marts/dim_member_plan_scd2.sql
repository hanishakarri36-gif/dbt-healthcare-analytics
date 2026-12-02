-- Type 2 slowly changing dimension: one row per member per plan period.
with ordered as (
    select
        member_id,
        plan_code,
        changed_at,
        lag(plan_code) over (partition by member_id order by changed_at) as prev_plan
    from {{ ref('stg_member_plan_history') }}
),
changes as (  -- drop no-op rows where the plan did not actually change
    select * from ordered where prev_plan is null or prev_plan <> plan_code
)
select
    {{ dbt.hash("member_id || '|' || cast(changed_at as varchar)") }} as member_plan_sk,
    member_id,
    plan_code,
    changed_at                                                            as valid_from,
    lead(changed_at) over (partition by member_id order by changed_at)   as valid_to,
    lead(changed_at) over (partition by member_id order by changed_at) is null as is_current
from changes
