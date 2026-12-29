"""Runs the real MediaPipe model (no mocks) on a public sample photo."""
import cv2
import numpy as np
import pytest

from app import face_check
from app.config import Settings

data = pytest.importorskip("skimage.data")
SETTINGS = Settings(_env_file=None)


def selfie():
    photo = cv2.cvtColor(data.astronaut(), cv2.COLOR_RGB2BGR)
    return cv2.resize(photo[20:300, 80:360], (720, 720), interpolation=cv2.INTER_CUBIC)


def test_accepts_a_clear_face():
    result = face_check.check(selfie(), SETTINGS)
    assert result.ok, result.reason


def test_rejects_blank_photo():
    assert "No face" in face_check.check(np.full((600, 600, 3), 128, np.uint8), SETTINGS).reason


def test_rejects_two_people():
    assert "one person" in face_check.check(np.hstack([selfie(), selfie()]), SETTINGS).reason


def test_rejects_dark_or_blurry():
    assert not face_check.check((selfie() * 0.2).astype(np.uint8), SETTINGS).ok
    assert not face_check.check(cv2.GaussianBlur(selfie(), (0, 0), 8), SETTINGS).ok
