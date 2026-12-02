select
    c.*,
    p.specialty,
    p.is_in_network,
    date_diff('day', c.service_date, c.received_date) as days_to_receive,
    date_trunc('month', c.service_date)::date        as service_month
from {{ ref('stg_claims') }} c
left join {{ ref('stg_providers') }} p using (provider_id)
