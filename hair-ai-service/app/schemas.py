from typing import Literal, Optional

from pydantic import BaseModel

FaceShape = Literal["oval", "round", "square", "heart", "oblong", "diamond"]
HairTexture = Literal["straight", "wavy", "curly", "coily", "unclear"]


class FaceHints(BaseModel):
    length_to_width: float
    jaw_to_cheek: float


class FaceCheck(BaseModel):
    ok: bool
    reason: Optional[str] = None
    hints: Optional[FaceHints] = None


class Service(BaseModel):
    id: str
    name: str


class Suggestion(BaseModel):
    style: str
    reason: str
    serviceId: Optional[str] = None


class Analysis(BaseModel):
    faceShape: FaceShape
    hairTexture: HairTexture
    suggestions: list[Suggestion]
