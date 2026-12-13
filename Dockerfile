FROM python:3.13-slim AS build
WORKDIR /app
COPY pyproject.toml uv.lock ./
COPY --from=ghcr.io/astral-sh/uv:0.9.17 /uv /bin/

RUN uv sync --locked --no-dev --no-install-project

FROM python:3.13-slim AS runtime
WORKDIR /app
COPY --from=build /app/.venv /app/.venv/
ENV PATH=/app/.venv/bin:$PATH
COPY app/ /app/app/
RUN useradd appuser --uid 10001 --create-home
USER appuser
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
