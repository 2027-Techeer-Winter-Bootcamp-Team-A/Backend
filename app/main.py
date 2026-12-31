from fastapi import FastAPI

app = FastAPI(title="AI Agent Security Gateway")


@app.get("/health")
def health() -> dict[str, str]:
    """서버가 살아 있는지 확인하는 주소. 도커와 배포 환경이 주기적으로 부른다."""
    return {"status": "ok"}
