"""One command start: python run.py  (needs Python 3.12)."""
import os
import secrets
import subprocess
import sys
from pathlib import Path

root = Path(__file__).parent
os.chdir(root)
if sys.version_info[:2] != (3, 12):
    sys.exit("Please use Python 3.12 (Windows: py -3.12 run.py)")

python = root / ".venv" / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
if not python.exists():
    subprocess.check_call([sys.executable, "-m", "venv", ".venv"])
subprocess.check_call([str(python), "-m", "pip", "install", "-q", "-r", "requirements.txt"])

env = root / ".env"
if not env.exists():
    key = secrets.token_urlsafe(24)
    text = (root / ".env.example").read_text()
    env.write_text(text.replace("SERVICE_API_KEY=", "SERVICE_API_KEY=" + key))
    print("Created .env. Add your GEMINI_API_KEY to it, then run this again.")
    sys.exit()

print("Open http://localhost:8000")
subprocess.call([str(python), "-m", "uvicorn", "app.main:app", "--port", "8000"])
