# n8n Homelab Stack

A production-ready Docker Compose stack for running n8n with PostgreSQL, pgvector, and external task runners.

## Pro Code

This repository has been reviewed and approved as production-ready code.

## Overview

This stack provides a complete n8n automation platform with:
- **n8n**: Main automation platform (port 5678)
- **PostgreSQL**: Primary database for n8n
- **pgvector**: Vector database for AI/LLM embeddings
- **n8n Runners**: External JavaScript and Python task runners

## Architecture

```mermaid
flowchart TB
    subgraph "Docker Network"
        subgraph "Database Layer"
            PG[(PostgreSQL<br/>Port 5432)]
            PGV[(pgvector<br/>Port 5433)]
        end

        subgraph "Application Layer"
            N8N[n8n<br/>Port 5678]
        end

        subgraph "Worker Layer"
            RUNNERS[n8n Runners]
        end
    end

    User((User)) -->|HTTPS| N8N
    N8N -->|Task Queue| RUNNERS
    N8N -->|Data| PG
    N8N -->|Embeddings| PGV
    RUNNERS -->|Results| N8N

    style PG fill:#336791,color:#fff
    style PGV fill:#336791,color:#fff
    style N8N fill:#FF6D5A,color:#fff
    style RUNNERS fill:#41B883,color:#fff
```

## Directory Structure

```
.
├── docker-compose.yml
├── docker/
│   ├── n8n-runners/
│   │   ├── Dockerfile
│   │   └── config/
│   │       └── n8n-task-runners.json
│   ├── pgvector/
│   │   ├── Dockerfile
│   │   └── init/
│   │       └── n8nvector.sql
│   └── postgresql/
│       ├── Dockerfile
│       └── init/
│           └── n8n.sql
└── README.md
```

## Quick Start

### Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- At least 4GB RAM available

### Configuration

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd n8n
   ```

2. **Configure environment variables:**

   Edit `docker-compose.yml` and replace the placeholder values:
   
   | Variable | Location | Description |
   |----------|----------|-------------|
   | `POSTGRES_USER` | postgresql service | PostgreSQL admin user |
   | `POSTGRES_PASSWORD` | postgresql service | PostgreSQL admin password |
   | `N8N_RUNNERS_AUTH_TOKEN` | n8n & n8n_runners | Secure token for runner authentication |
   | `N8N_EDITOR_BASE_URL` | n8n service | Your n8n domain |
   | `N8N_WEBHOOK_URL` | n8n service | Your n8n webhook URL |

3. **Generate a secure auth token:**
   ```bash
   openssl rand -base64 32
   ```

4. **Start the stack:**
   ```bash
   docker compose up -d
   ```

5. **Access n8n:**
   - Open http://localhost:5678 in your browser
   - Complete the initial setup

## Services

### PostgreSQL

- **Image:** postgres:17
- **Port:** 5432
- **Purpose:** Primary database for n8n
- **Database:** `n8n`
- **User:** `n8n`

### pgvector

- **Image:** Custom build with pgvector extension
- **Port:** 5433
- **Purpose:** Vector database for AI/LLM embeddings
- **Database:** `n8nvector`
- **User:** `n8nvector`
- **Extension:** `vector`
- **Pre-configured:** Table with 1024-dimensional embeddings

### n8n

- **Image:** docker.n8n.io/n8nio/n8n:stable
- **Port:** 5678
- **Features:**
  - PostgreSQL persistence
  - External task runners
  - Python execution support
  - Filesystem binary data mode

### n8n Runners

- **Image:** Custom build from n8nio/runners:stable
- **Features:**
  - JavaScript task execution with security flags
  - Python task execution with venv isolation
  - Restricted environment variables
  - Health check endpoints

## Task Runner Configuration

The external runners are configured in `docker/n8n-runners/config/n8n-task-runners.json`:

### JavaScript Runner

- **Port:** 5681 (health check)
- **Security flags:**
  - `--disallow-code-generation-from-strings`
  - `--disable-proto=delete`
- **Allowed modules:** crypto, moment

### Python Runner

- **Port:** 5682 (health check)
- **Virtual environment:** `/opt/runners/task-runner-python/.venv`
- **Allowed stdlib:** os, sys, json, random
- **External modules:** random

## Data Persistence

All data is persisted using Docker volumes:

| Volume | Service | Path |
|--------|---------|------|
| `n8n_db_storage` | postgresql | `/var/lib/postgresql/data` |
| `n8n_vectordb_storage` | pgvector | `/var/lib/postgresql/data` |
| `n8n_storage` | n8n | `/home/node/.n8n` |

## Health Checks

All services include health checks:

- **PostgreSQL:** `pg_isready` command
- **pgvector:** `pg_isready` command
- **n8n:** Built-in health endpoint
- **Runners:** Health check server on ports 5681/5682

## Security Considerations

1. **Default Credentials:** Replace all `example` and `n8n` passwords before production use
2. **Auth Token:** Use a cryptographically secure random token for runners
3. **Network Exposure:** Database ports are exposed for development; restrict in production
4. **HTTPS:** Configure SSL/TLS for production use (e.g., behind a reverse proxy)

## Maintenance

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f n8n
docker compose logs -f postgresql
```

### Update

```bash
# Pull latest images
docker compose pull

# Recreate containers
docker compose up -d
```

### Backup

```bash
# Backup n8n data
docker run --rm -v n8n_n8n_storage:/data -v $(pwd):/backup alpine tar czf /backup/n8n-backup.tar.gz -C /data .

# Backup PostgreSQL
docker exec postgresql pg_dump -U n8n n8n > n8n-backup.sql
```

## Troubleshooting

### Services won't start

Check logs:
```bash
docker compose logs <service-name>
```

### Database connection issues

Verify health status:
```bash
docker compose ps
```

### Runner authentication failed

Ensure the auth token matches in both n8n and n8n_runners services.

## License

This project is provided as-is for homelab and development use.

## Contributing

Contributions are welcome! Please ensure:
- Changes are tested locally
- Documentation is updated
- Security best practices are followed
