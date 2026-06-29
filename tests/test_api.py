from fastapi.testclient import TestClient

from low_resource_mt.api import app


def test_health_does_not_load_model() -> None:
    response = TestClient(app).get("/health")
    assert response.status_code == 200
    assert response.json()["model_loaded"] is False


def test_unsupported_language_pair() -> None:
    response = TestClient(app).post(
        "/translate", json={"text": "hello", "source_lang": "zh", "target_lang": "sw"}
    )
    assert response.status_code == 422
