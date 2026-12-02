select
    member_id,
    plan_code,
    state,
    birth_year,
    cast(enrolled_on as date) as enrolled_on
from {{ ref('raw_members') }}
