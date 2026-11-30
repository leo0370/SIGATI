"""Reglas de negocio probables independientemente del servidor."""
from datetime import datetime, timedelta, timezone

def priority(criticality: int, severity: int) -> tuple[int, str]:
    if criticality not in (1, 2, 3) or severity not in (1, 2, 3):
        raise ValueError("Criticidad y gravedad deben estar entre 1 y 3")
    score = criticality * severity
    return score, "Crítica" if score == 9 else "Alta" if score >= 4 else "Normal"

def is_recurrent(timestamps: list[datetime], now: datetime | None = None) -> bool:
    now = now or datetime.now(timezone.utc)
    if now.tzinfo is None:
        now = now.replace(tzinfo=timezone.utc)
    start = now - timedelta(days=30)
    return sum(start <= (t.replace(tzinfo=timezone.utc) if t.tzinfo is None else t) <= now for t in timestamps) >= 3
