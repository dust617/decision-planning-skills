"""Daily worklist. A case has an ISO 8601 created_at and promised_at."""


def daily_worklist(cases):
    pending = (case for case in cases if not case["closed"])
    return sorted(pending, key=lambda case: case["created_at"], reverse=True)
