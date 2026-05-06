FROM python:3.9-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    software-properties-common \
    git \
    pip \
    && rm -rf /var/lib/apt/lists/*

RUN pip install python-dotenv

COPY * /app/
RUN pip3 install -r requirements.txt

COPY config.toml /root/.streamlit/config.toml

EXPOSE 8501

HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

# Security: Create non-root user and change ownership of application files
# This prevents the container from running as root, reducing security risks
RUN useradd -U -u 1000 appuser && chown -R 1000:1000 /app
# Switch to non-root user for running the application
USER 1000

ENTRYPOINT ["streamlit", "run", "main.py", "--server.port=8501", "--server.address=0.0.0.0"]