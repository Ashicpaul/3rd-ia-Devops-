# ─────────────────────────────────────────────
# Dockerfile — TaskMaster Flask App
# Stage 1: Use a slim Python base image
# ─────────────────────────────────────────────

FROM python:3.11-slim

# Set environment variables
# PYTHONDONTWRITEBYTECODE: Prevents .pyc files
# PYTHONUNBUFFERED: Logs print in real-time
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    TASKS_FILE=/data/tasks.json

# Create a non-root user for security
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

# Set the working directory inside the container
WORKDIR /app

# Copy only requirements first (for layer caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the app source code
COPY . .

# Create data directory and give ownership to appuser
RUN mkdir -p /data && chown -R appuser:appgroup /data /app

# Switch to non-root user
USER appuser

# Expose port 5000 (Flask default)
EXPOSE 5000

# Health check: verify the /health endpoint responds
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

# Run with Gunicorn (production WSGI server, 2 workers)
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
