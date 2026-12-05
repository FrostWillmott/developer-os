import asyncio

from app.main import health_check


def test_health_returns_ok() -> None:
    assert asyncio.run(health_check()) == {"status": "ok"}
