-- Business rule: a claim can never pay more than its allowed amount.
select claim_id, allowed_amount, paid_amount
from {{ ref('fct_claims') }}
where paid_amount > allowed_amount
