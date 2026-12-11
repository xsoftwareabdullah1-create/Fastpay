"""Offline analytics for synthetic FastPay demo activity only."""
from collections import defaultdict

SAMPLE_ACTIVITY = [
    {"amount_minor": 18000, "direction": "out", "status": "Completed"},
    {"amount_minor": 120000, "direction": "in", "status": "Completed"},
    {"amount_minor": 34900, "direction": "out", "status": "Completed"},
    {"amount_minor": 2500, "direction": "in", "status": "Pending"},
]

def summarize(records: list[dict]) -> dict:
    totals = defaultdict(int)
    counts = defaultdict(int)
    for record in records:
        if record["status"] != "Completed":
            continue
        direction = record["direction"]
        totals[direction] += int(record["amount_minor"])
        counts[direction] += 1
    return {
        "completed_in_minor": totals["in"],
        "completed_out_minor": totals["out"],
        "completed_count_by_direction": dict(counts),
        "currency": "INR",
        "dataset": "synthetic-demo-only",
    }

if __name__ == "__main__":
    print(summarize(SAMPLE_ACTIVITY))
