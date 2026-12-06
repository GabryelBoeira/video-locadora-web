# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**video-locadora-web** is a multi-project system for managing a video rental store. It consists of three Spring Boot applications and shared Docker infrastructure.

### Projects

| Directory | Description | Build Tool | Port |
|-----------|-------------|------------|------|
| `video-locadora/` | Main monolith — REST API, JPA, Keycloak resource server, Kafka producer | Maven | 8080 |
| `bff/` | Backend For Frontend — Keycloak login/session, proxies/orchestrates calls to video-locadora | Maven | 8083 |
| `notification-service/` | Microservice — Kafka consumer, email/SMS notifications | Gradle | 8082 |
| `docker/` | Infrastructure — Docker Compose for MySQL, Keycloak, Kafka, Kafka UI | — | — |

### Communication Flow

```
Browser  --[OAuth2 Authorization Code + session cookie]-->  bff  --[Bearer token via WebClient]-->  video-locadora
                                                                                                           |
video-locadora  --[Kafka: videolocadora.domain-events]-->  notification-service
                                                              |-> Email (JavaMail)
                                                              |-> SMS (WebClient)
```

## Running the Full Stack

```bash
# 1. Start infrastructure (MySQL, Keycloak, Kafka, Kafka UI)
cd docker && docker-compose -f docker-compose-infra.yml up -d

# 2. Start the main application
cd video-locadora && ./mvnw spring-boot:run

# 3. Start the BFF
cd bff && ./mvnw spring-boot:run

# 4. Start notification service
cd notification-service && ./gradlew bootRun
```

### Everything in Docker (single compose)

The whole stack is built and started from one compose file (`docker/docker-compose-full.yml`), which includes all three apps. The root `run.sh` is the entry point — it delegates to `docker/build-and-docker.sh` so paths and env files keep working:

```bash
./run.sh full     # from the project root: infra + all apps (build)
./run.sh          # rebuild only the apps (infra already up)
./run.sh bff      # rebuild a specific service

# Equivalent, run from docker/
cd docker && docker compose -f docker-compose-full.yml up -d --build
docker/build-and-docker.sh full
```

`docker/docker-compose-full.yml` starts the infrastructure plus video-locadora, bff and notification-service, each built from its own project `Dockerfile`. Infra variables come from `docker/.env`; each app reads its own env file: `docker/.env-video-locadora`, `docker/.env-bff`, `docker/.env-notification-service`.

> Always bring the apps up through the full compose (`./run.sh`), never per project — the compose uses fixed `container_name`s, so mixing a single-project run with the full compose causes `container name is already in use` conflicts.

### Infrastructure Services

| Service | URL | Credentials |
|---------|-----|-------------|
| MySQL | localhost:3306 | root / (env MYSQL_DB_PASSWORD) |
| Keycloak | http://localhost:8081 | admin / admin |
| Kafka | localhost:9092 | — |
| Kafka UI | http://localhost:8090 | — |

All infrastructure services share the `locadora-net` Docker network.

### Database Backup

```bash
docker/mysql/backup.sh    # dumps videolocadora + keycloak to docker/mysql/backup/locadora-backup.sql.gz
docker/mysql/restore.sh   # restores that dump into the running mysql container (overwrites data)
```

When the MySQL volume is created from scratch (e.g. new machine), `docker/mysql/init/02-restore-backup.sh` restores the backup automatically.

## Common Commands

```bash
# Build all
cd video-locadora && ./mvnw clean package
cd bff && ./mvnw clean package
cd notification-service && ./gradlew build

# Run all tests
cd video-locadora && ./mvnw test
cd bff && ./mvnw test
cd notification-service && ./gradlew test
```

## Tech Stack

- Java 25
- Spring Boot 4.x (4.0.7 main app and bff, 4.1.0 notification-service)
- MySQL 8 with Flyway migrations
- Keycloak for OAuth2/OIDC authentication (video-locadora as resource server, bff as OAuth2 client with Authorization Code flow)
- Apache Kafka for event-driven communication
- Spring WebFlux (notification-service, async HTTP; bff uses WebClient for outbound calls on top of Spring MVC)
- Spring MVC (main app and bff, REST API)
- Swagger/OpenAPI for API docs

## Conventions

- Language: Portuguese for business domain terms, English for technical code
- API documentation at http://localhost:8080/videolocadora/swagger-ui/index.html
- Environment variables for all external configuration (see each project's `application.yaml`)
