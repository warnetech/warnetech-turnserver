# Multi-stage build: builder -> runtime
FROM python:3.11-slim as builder

WORKDIR /build

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Copy project files
COPY pyproject.toml .
COPY README.md .
COPY src/ /build/src/

# Build wheel
RUN pip install --upgrade pip setuptools wheel && \
    pip wheel --no-cache-dir --no-deps --wheel-dir /build/wheels .

# Runtime stage
FROM python:3.11-slim

WORKDIR /app

# Install runtime dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy wheels from builder
COPY --from=builder /build/wheels /wheels

# Install application and dependencies
RUN pip install --no-cache /wheels/* && \
    rm -rf /wheels

# Create app user
RUN useradd -m -u 1000 turnserver && \
    mkdir -p /app/data && \
    chown -R turnserver:turnserver /app

USER turnserver

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Expose TURN ports
EXPOSE 3478/udp 3478/tcp 5349/tcp

# Default environment
ENV LOG_LEVEL=info \
    WORKERS=1

# Run server
CMD ["python", "-m", "turnserver.server"]
