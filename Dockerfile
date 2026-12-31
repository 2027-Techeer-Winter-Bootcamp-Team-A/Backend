# 게이트웨이 서버 이미지.
# 1단계에서 의존성을 설치하고, 2단계에는 실행에 필요한 것만 옮긴다.

# ---- 1단계: 의존성 설치 ----
FROM python:3.13-slim AS builder

# uv는 설치할 때만 쓴다. 버전을 고정해 둔다.
COPY --from=ghcr.io/astral-sh/uv:0.14.0 /uv /bin/uv

ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=0

WORKDIR /app

# 의존성 목록만 먼저 복사한다. 코드만 바뀌면 이 층은 캐시를 다시 쓴다.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

# ---- 2단계: 실행 ----
FROM python:3.13-slim

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /app

COPY --from=builder /app/.venv /app/.venv
COPY app ./app

# root가 아닌 계정으로 실행한다.
USER 10001:10001

EXPOSE 8000

HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2)"]

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
