select
    provider_id,
    specialty,
    network_status = 'IN' as is_in_network
from {{ ref('raw_providers') }}
