FROM python:3.12-slim

WORKDIR /app

RUN groupadd -g 10001 appuser \
    && useradd -u 10001 -g appuser -m appuser \
    && mkdir -p /out \
    && chown appuser:appuser /out

COPY logsum.py .

USER appuser

ENTRYPOINT ["python", "/app/logsum.py"]

