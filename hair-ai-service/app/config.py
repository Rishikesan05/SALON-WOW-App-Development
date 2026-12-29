from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    gemini_api_key: str = ""
    service_api_key: str = ""          # shared secret with NestJS
    analysis_model: str = "gemini-3.8-flash"
    image_model: str = "gemini-3.1-flash-image"
    max_upload_mb: int = 5

    # Face check thresholds: tune these with real test photos
    min_blur: float = 15.0
    min_brightness: float = 60.0
    max_brightness: float = 210.0
    min_face_width: float = 0.25       # share of image width
    max_yaw: float = 0.18              # 0 = facing the camera
    max_roll_deg: float = 15.0


@lru_cache
def get_settings() -> Settings:
    return Settings()
