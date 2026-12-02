with src as (
    select * from {{ ref('raw_claims') }}
)
select
    claim_id,
    member_id,
    provider_id,
    cast(service_date as date)   as service_date,
    cast(received_date as date)  as received_date,
    billed_amount,
    allowed_amount,
    paid_amount,
    upper(trim(claim_status))    as claim_status
from src
