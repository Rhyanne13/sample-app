#!/bin/bash
set -e  # Exit immediately if a command fails

# 1. Setup Build Context
echo "--- Preparing build directory ---"
mkdir -p tempdir/templates
mkdir -p tempdir/static

# Copy files with checks
cp sample_app.py tempdir/ 2>/dev/null || echo "Warning: sample_app.py not found"
[ -d "templates" ] && cp -r templates/* tempdir/templates/ 2>/dev/null || true
[ -d "static" ] && cp -r static/* tempdir/static/ 2>/dev/null || true

# 2. Create Dockerfile
cat > tempdir/Dockerfile <<'EOF'
FROM python:3.10-slim

# Set working directory early for cleaner COPY commands
WORKDIR /home/myapp

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir flask==3.1.3

# Copy contents into the WORKDIR
COPY ./static ./static/
COPY ./templates ./templates/
COPY sample_app.py .

EXPOSE 8080

# Use the -u flag for unbuffered output (better for docker logs)
CMD ["python3", "-u", "sample_app.py"]
EOF

# 3. Build Logic
cd tempdir || exit 1

echo "--- Cleaning up old containers ---"
docker stop samplerunning 2>/dev/null || true
docker rm samplerunning 2>/dev/null || true

echo "--- Building Image ---"
docker build -t sampleapp .

# 4. Execution
echo "--- Starting Container ---"
docker run -d -p 8080:8080 --name samplerunning sampleapp

echo "------------------------------------------------"
docker ps --filter "name=samplerunning"
echo "App available at: http://localhost:8080"