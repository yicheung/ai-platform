# AgentCore Runtime requires linux/arm64 images.
FROM --platform=linux/arm64 public.ecr.aws/docker/library/python:3.12-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY app.py .

RUN useradd -m -u 1000 agent
USER agent

# AgentCore Runtime calls the container on port 8080 (/invocations, /ping).
EXPOSE 8080

# opentelemetry-instrument ships traces/metrics to CloudWatch GenAI Observability.
CMD ["opentelemetry-instrument", "python", "app.py"]
