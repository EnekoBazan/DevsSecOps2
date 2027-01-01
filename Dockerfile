# La base se puede fijar por digest: --build-arg BASE_IMAGE=ros@sha256:...
ARG BASE_IMAGE=ros:jazzy-ros-base

# Etapa 1: descarga las dependencias de Python (Jazzy usa Python 3.12)
FROM python:3.12-slim AS deps
COPY requirements.txt .
RUN pip install --no-cache-dir --target /deps -r requirements.txt

# Etapa 2: imagen final, sin pip
FROM ${BASE_IMAGE}
RUN apt-get update \
    && apt-get install -y --only-upgrade login passwd \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=deps /deps /app/deps
COPY robot_node.py .
ENV PYTHONPATH=/app/deps
RUN useradd --create-home robot
USER robot
CMD ["python3", "robot_node.py"]
