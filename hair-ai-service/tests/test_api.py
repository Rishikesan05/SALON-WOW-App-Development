import json
from types import SimpleNamespace

import cv2
import numpy as np
import pytest
from fastapi.testclient import TestClient

from app import face_check, gemini
from app.config import Settings, get_settings
from app.main import app

SETTINGS = Settings(_env_file=None, service_api_key="k", gemini_api_key="g")
app.dependency_overrides[get_settings] = lambda: SETTINGS
client = TestClient(app)
KEY = {"X-API-Key": "k"}


def jpeg(value=None):
    rng = np.random.default_rng(1)
    image = rng.integers(40, 220, (600, 600, 3), np.uint8) if value is None \
        else np.full((600, 600, 3), value, np.uint8)
    return {"photo": ("a.jpg", cv2.imencode(".jpg", image)[1].tobytes(), "image/jpeg")}


def fake_face(nose_x=0.5):
    points = [SimpleNamespace(x=0.5, y=0.5) for _ in range(478)]
    for index, (x, y) in {1: (nose_x, .52), 10: (.5, .2), 152: (.5, .8), 234: (.3, .5),
                          454: (.7, .5), 172: (.35, .65), 397: (.65, .65),
                          33: (.4, .42), 263: (.6, .42)}.items():
        points[index] = SimpleNamespace(x=x, y=y)
    return points


@pytest.fixture
def faces(monkeypatch):
    def use(*found):
        monkeypatch.setattr(face_check, "detect", lambda *_: list(found))
    return use


def validate(files):
    return client.post("/validate-face", files=files, headers=KEY).json()


def test_needs_key():
    assert client.post("/validate-face", files=jpeg()).status_code == 401


def test_rejects_non_image():
    files = {"photo": ("a.jpg", b"hello", "image/jpeg")}
    assert client.post("/validate-face", files=files, headers=KEY).status_code == 400


@pytest.mark.parametrize("found,value,word", [
    ([], None, "No face"), ([fake_face(), fake_face()], None, "one person"),
    ([fake_face()], 10, "Lighting"), ([fake_face()], 128, "blurry"),
    ([fake_face(nose_x=0.65)], None, "straight")])
def test_rejections(faces, found, value, word):
    faces(*found)
    assert word in validate(jpeg(value))["reason"]


def test_good_photo(faces):
    faces(fake_face())
    assert validate(jpeg())["ok"]


def test_analyze_drops_unknown_service(faces, monkeypatch):
    faces(fake_face())
    reply = {"faceShape": "oval", "hairTexture": "wavy", "suggestions": [
        {"style": "Crop", "reason": "r", "serviceId": "1"},
        {"style": "Bob", "reason": "r", "serviceId": "made-up"}]}
    create = lambda **_: SimpleNamespace(output_text=json.dumps(reply))
    monkeypatch.setattr(gemini.genai, "Client", lambda **_: SimpleNamespace(
        interactions=SimpleNamespace(create=create)))
    result = client.post("/analyze", files=jpeg(), headers=KEY,
                         data={"services": '[{"id":"1","name":"Cut"}]'})
    assert [x["serviceId"] for x in result.json()["suggestions"]] == ["1", None]


def test_ai_failure_is_502(faces, monkeypatch):
    faces(fake_face())
    def boom(*_):
        raise RuntimeError
    monkeypatch.setattr(gemini, "try_on", boom)
    result = client.post("/try-on", files=jpeg(), headers=KEY, data={"style": "Crop"})
    assert result.status_code == 502


def test_home_page():
    assert "Hairstyle AI" in client.get("/").text


def test_missing_gemini_key_is_503(faces):
    faces(fake_face())
    SETTINGS.gemini_api_key = ""
    try:
        result = client.post("/analyze", files=jpeg(), headers=KEY)
    finally:
        SETTINGS.gemini_api_key = "g"
    assert result.status_code == 503
