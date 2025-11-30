#!/bin/bash

set -e

echo "=== Evolution API Installer ==="

# 1) Create folder
echo "[1/5] Creating /evolution directory..."
mkdir -p /evolution
cd /evolution

# 2) Create .env file
echo "[2/5] Writing .env file..."
cat <<EOF > .env
DATABASE_PROVIDER=postgresql
DATABASE_HOST=evolution-db
DATABASE_PORT=5432
DATABASE_USER=evolution
DATABASE_PASSWORD=evolution
DATABASE_NAME=evolution

REDIS_URI=redis://evolution-redis:6379

SERVER_PORT=8080
SERVER_URL=http://localhost:8080
EOF

# 3) Create docker-compose.yml
echo "[3/5] Writing docker-compose.yml..."
cat <<EOF > docker-compose.yml
version: "3.9"

services:
  evolution-db:
    image: postgres:15
    container_name: evolution-db
    environment:
      POSTGRES_DB: evolution
      POSTGRES_USER: evolution
      POSTGRES_PASSWORD: evolution
    ports:
      - "5433:5432"
    volumes:
      - evolution-db-data:/var/lib/postgresql/data
    networks:
      - evolution-net

  evolution-redis:
    image: redis:7
    container_name: evolution-redis
    ports:
      - "6380:6379"
    networks:
      - evolution-net

  evolution-api:
    image: evoapicloud/evolution-api:v2.3.0
    container_name: evolution-api
    depends_on:
      - evolution-db
      - evolution-redis
    env_file:
      - .env
    ports:
      - "8080:8080"
    networks:
      - evolution-net
    restart: always

volumes:
  evolution-db-data:

networks:
  evolution-net:
EOF

# 4) Start containers
echo "[4/5] Starting Evolution API..."
docker compose up -d

# 5) Show logs
echo "[5/5] Showing logs..."
docker logs -f evolution-api
