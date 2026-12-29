"""Photo quality and face checks. This is face DETECTION, never recognition."""
import math

import cv2
import mediapipe as mp
import numpy as np

from .config import Settings
from .schemas import FaceCheck, FaceHints

# MediaPipe Face Mesh landmark numbers
NOSE, FOREHEAD, CHIN = 1, 10, 152
CHEEK_L, CHEEK_R, JAW_L, JAW_R, EYE_L, EYE_R = 234, 454, 172, 397, 33, 263


def detect(image_bgr: np.ndarray) -> list:
    """Return up to 2 faces, each a list of 468 landmarks. The model ships with mediapipe."""
    rgb = cv2.cvtColor(image_bgr, cv2.COLOR_BGR2RGB)
    with mp.solutions.face_mesh.FaceMesh(
            static_image_mode=True, max_num_faces=2,
            min_detection_confidence=0.5) as mesh:
        found = mesh.process(rgb).multi_face_landmarks
    return [face.landmark for face in found or []]


def decode(data: bytes):
    if not data:
        return None
    return cv2.imdecode(np.frombuffer(data, np.uint8), cv2.IMREAD_COLOR)


def check(image: np.ndarray, s: Settings) -> FaceCheck:
    height, width = image.shape[:2]
    faces = detect(image)
    if not faces:
        return FaceCheck(ok=False, reason="No face found. Use a clear front photo.")
    if len(faces) > 1:
        return FaceCheck(ok=False, reason="Only one person should be in the photo.")

    pts = [(p.x * width, p.y * height) for p in faces[0]]

    def dist(a, b):
        return math.dist(pts[a], pts[b])

    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    x0, x1 = max(int(min(xs)), 0), min(int(max(xs)), width)
    y0, y1 = max(int(min(ys)), 0), min(int(max(ys)), height)
    if (x1 - x0) / width < s.min_face_width:
        return FaceCheck(ok=False, reason="Move closer to the camera.")

    # Judge light and sharpness on the face only, at a fixed size
    gray = cv2.cvtColor(image[y0:y1, x0:x1], cv2.COLOR_BGR2GRAY)
    gray = cv2.resize(gray, (256, 256))
    if not s.min_brightness <= gray.mean() <= s.max_brightness:
        return FaceCheck(ok=False, reason="Lighting is too dark or too bright.")
    if cv2.Laplacian(gray, cv2.CV_64F).var() < s.min_blur:
        return FaceCheck(ok=False, reason="Photo is blurry. Hold the phone still.")

    left, right = dist(NOSE, CHEEK_L), dist(NOSE, CHEEK_R)
    yaw = abs(left - right) / max(left + right, 1e-6)
    dx, dy = pts[EYE_R][0] - pts[EYE_L][0], pts[EYE_R][1] - pts[EYE_L][1]
    roll = abs(math.degrees(math.atan2(dy, dx)))
    if yaw > s.max_yaw or roll > s.max_roll_deg:
        return FaceCheck(ok=False, reason="Face the camera and keep your head straight.")

    cheek = max(dist(CHEEK_L, CHEEK_R), 1e-6)
    return FaceCheck(ok=True, hints=FaceHints(
        length_to_width=round(dist(FOREHEAD, CHIN) / cheek, 2),
        jaw_to_cheek=round(dist(JAW_L, JAW_R) / cheek, 2),
    ))
