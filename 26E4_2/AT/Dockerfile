FROM python:3.11-slim

LABEL maintainer="Marcus Evandro Galvao Boni" \
      description="Assessment (AT) 26E4_2 - Monte Carlo Pi paralelo com multiprocessing, logging continuo e asyncio"

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY src/monte_carlo_pi.py /app/monte_carlo_pi.py

RUN mkdir -p /logs

ENTRYPOINT ["python3", "-u", "/app/monte_carlo_pi.py"]

CMD ["--mode", "parallel", "--workers", "4", "--n-tasks", "80", "--chunk-size", "600000", "--async-tasks", "24", "--log-file", "/logs/montecarlo_docker.log"]
