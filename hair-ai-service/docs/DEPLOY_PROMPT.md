# Prompt for an AI coding agent

Deploy this repository (FastAPI, Dockerfile, render.yaml) to Render as a Docker web service.
1. Run `python -m pytest` and `docker build .`; fix failures without weakening tests.
2. Create the service from render.yaml. Ask me to type GEMINI_API_KEY and SERVICE_API_KEY
   into Render myself; never print or commit them.
3. Check GET /health returns 200, and POST /validate-face returns 401 without a key.
4. Send one test photo I provide with the key and report the result and response time.
5. Check the logs for memory errors. If the plan is too small, tell me before changing
   anything that costs money.
6. Report the service URL and the environment variables NestJS needs. Do not edit the
   NestJS repository without asking.
