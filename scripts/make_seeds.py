"""Create small synthetic seed CSVs (fake members, providers, claims)."""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

rng = random.Random(2026)
out = Path(__file__).resolve().parents[1] / "seeds"
plans = ["HMO-GOLD", "HMO-SILVER", "PPO-GOLD", "PPO-BRONZE"]
specialties = ["Primary Care", "Cardiology", "Orthopedics", "Pharmacy", "Radiology"]

members = [{"member_id": f"M{i:05d}", "plan_code": rng.choice(plans), "state": rng.choice(["WA", "CA", "TX", "GA"]),
            "birth_year": rng.randint(1945, 2005), "enrolled_on": str(date(2025, 1, 1) + timedelta(days=rng.randint(0, 300)))}
           for i in range(1, 121)]
providers = [{"provider_id": f"P{i:04d}", "specialty": rng.choice(specialties), "network_status": rng.choice(["IN", "IN", "OUT"])}
             for i in range(1, 31)]
claims = []
for i in range(1, 801):
    billed = round(rng.uniform(40, 6000), 2)
    status = rng.choices(["PAID", "DENIED", "PENDING"], [0.75, 0.18, 0.07])[0]
    svc = date(2026, 1, 1) + timedelta(days=rng.randint(0, 270))
    claims.append({"claim_id": f"C{i:06d}", "member_id": rng.choice(members)["member_id"],
                   "provider_id": rng.choice(providers)["provider_id"], "service_date": str(svc),
                   "received_date": str(svc + timedelta(days=rng.randint(1, 45))),
                   "billed_amount": billed, "allowed_amount": round(billed * rng.uniform(0.4, 0.9), 2),
                   "paid_amount": 0 if status != "PAID" else round(billed * rng.uniform(0.3, 0.4), 2),
                   "claim_status": status})
history = []
for m in members:
    history.append({"member_id": m["member_id"], "plan_code": m["plan_code"], "changed_at": m["enrolled_on"]})
    if rng.random() < 0.25:  # some members switch plans mid-year
        history.append({"member_id": m["member_id"], "plan_code": rng.choice(plans),
                        "changed_at": str(date(2026, 1, 1) + timedelta(days=rng.randint(0, 200)))})
for name, rows in [("raw_member_plan_history", history), ("raw_members", members), ("raw_providers", providers), ("raw_claims", claims)]:
    with open(out / f"{name}.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
print("seeds written")
