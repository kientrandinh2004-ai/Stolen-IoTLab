---
description: AI best practices for IoT Lab WebApp microservices project
version: 1.0
applies_to_files: 
  - IoTLab-WebApp-PTIT-BE/**/*.java
  - IoTLab-WebApp-PTIT-BE/**/*.yml
  - IoTLab-WebApp-PTIT-FE/src/**/*.tsx
  - IoTLab-WebApp-PTIT-FE/src/**/*.ts
---

# Copilot Instructions - IoT Lab WebApp PTIT

## Project Overview

**IoT Lab WebApp** is a full-stack microservices application for managing IoT devices and practice exercises:
- **Backend**: 8 Spring Boot microservices (Java) deployed on Docker
- **Frontend**: React + TypeScript UI with Vite bundler
- **Architecture**: Service discovery (Eureka), API Gateway, MQTT streaming, WebSocket realtime, PostgreSQL + RabbitMQ

**Key Repos**:
- Backend root: [IoTLab-WebApp-PTIT-BE/](IoTLab-WebApp-PTIT-BE/)
- Frontend root: [IoTLab-WebApp-PTIT-FE/](IoTLab-WebApp-PTIT-FE/)
- Docs: [IoTLab-WebApp-PTIT-BE/docs/USE_CASES.md](IoTLab-WebApp-PTIT-BE/docs/USE_CASES.md)

---

## Build, Test & Run Commands

### Backend (Maven Multi-Module)

```bash
# Full build
mvn -f e:/IoT/IoTLab-WebApp-PTIT-BE/pom.xml clean install

# Individual service (e.g., user-service)
cd e:/IoT/IoTLab-WebApp-PTIT-BE/user-service && mvn spring-boot:run

# Package all services
mvn -f e:/IoT/IoTLab-WebApp-PTIT-BE/pom.xml clean package -DskipTests

# Skip tests for faster builds (use with caution)
mvn -f e:/IoT/IoTLab-WebApp-PTIT-BE/pom.xml clean install -DskipTests
```

### Frontend (Node.js + TypeScript)

```bash
# Install deps
cd e:/IoT/IoTLab-WebApp-PTIT-FE && npm ci

# Development server (http://localhost:4000)
npm run dev

# Production build
npm run build

# Linting
npm run lint
```

### Full Stack (Docker Compose)

```bash
# Start all services with orchestration
cd e:/IoT/IoTLab-WebApp-PTIT-BE && ./start.sh

# Stop all services
./stop.sh

# Full deployment pipeline (Maven → Docker → DockerHub → Compose)
./deploy-all.sh
```

**⚠️ Environment Setup**: Before starting services, load environment variables:
```powershell
# PowerShell
.\IoTLab-WebApp-PTIT-BE\load-env.ps1

# Or manually set: EUREKA_URI, VALID_TOKEN_URL, MQTT_BROKER_URL, DB_URL, etc.
```

---

## Architecture & Design Patterns

### Service Topology

| Service | Port | Role | Key Dependencies |
|---------|------|------|------------------|
| **eureka-service** | 8761 | Service Registry | Spring Cloud Netflix Eureka |
| **api-gateway** | 8088 | API Router + JWT | Spring Cloud Gateway, JWT validation |
| **user-service** | 8081 | Auth & Users | Spring Security, JWT, PostgreSQL |
| **device-service** | 8082 | Device CRUD + Borrowing | REST, PostgreSQL |
| **mqtt-service** | 8085 | MQTT Integration | Eclipse Paho, WebSocket STOMP |
| **notification-service** | 8087 | Async Notifications | RabbitMQ, STOMP |
| **practice-service** | 8084 | Exercises & Exams | PostgreSQL, student reports |
| **storage-service** | 8086 | File Management | S3-like API, local/cloud storage |
| **Frontend** | 4000 | React UI | Vite, TailwindCSS, Ant Design |

### Communication Flows

**REST API**: Frontend → API Gateway (`:8088/api/v1/*`) → Eureka discovery → Services

**MQTT Realtime**:
```
IoT Device → MQTT Broker → mqtt-service → PostgreSQL + WebSocket `/topic/sensorData/{deviceId}`
```

**Async**: Services → RabbitMQ → notification-service → WebSocket `/notification/ws`

**Service-to-Service**: Spring Cloud Discovery (Eureka)

### Code Structure (Java Services)

```
<service>/src/main/java/com/ptit/
  ├─ *Application.java          (@SpringBootApplication entry point)
  ├─ config/                    (Spring configs: SecurityConfig, MqttConfig, etc.)
  ├─ controller/                (REST endpoints, @RestController)
  ├─ entity/                    (JPA models, @Entity)
  ├─ exception/                 (Custom exceptions, @RestControllerAdvice)
  ├─ repository/                (JPA Repository interfaces)
  ├─ response/                  (DTOs for API responses)
  ├─ service/                   (Business logic, @Service)
  └─ util/                      (Helper utils)
```

### Frontend Structure (React + TypeScript)

```
src/
  ├─ assets/                    (images, icons)
  ├─ components/                (reusable UI components)
  ├─ config/                    (API endpoints, constants)
  ├─ constants/                 (enum-like data)
  ├─ contexts/                  (React Context state)
  ├─ hooks/                     (custom React hooks)
  ├─ lib/                       (utility libraries)
  ├─ pages/                     (page-level components)
  ├─ services/                  (API client functions)
  └─ App.tsx / main.tsx         (root entry)
```

---

## Code Standards & Conventions

### Backend (Java/Spring Boot)

**Naming**:
- Services: `UserService`, `DeviceService` (noun-based, singular)
- Controllers: `UserController` with `@RequestMapping("/api/users")`
- Repositories: `UserRepository extends JpaRepository<User, Long>`
- DTOs: `UserResponse`, `CreateUserRequest` (Request/Response suffix)

**Dependency Injection**: Use constructor injection (Lombok `@RequiredArgsConstructor`)
```java
@Service
@RequiredArgsConstructor
public class UserService {
    private final UserRepository repository;  // final, no @Autowired
}
```

**Error Handling**: 
- Custom exceptions in `exception/` package
- Use `@RestControllerAdvice` for global exception handling
- Return structured response with error code + message

**Security**:
- JWT validation happens in API Gateway
- Downstream services receive validated `Authorization: Bearer <token>` headers
- Use `@PreAuthorize` sparingly; trust gateway validation

### Frontend (React + TypeScript)

**Naming**:
- Components: PascalCase (`UserProfile.tsx`, `DeviceList.tsx`)
- Hooks: camelCase starting with `use` (`useUserAuth`, `useFetchDevices`)
- Services/API: `userService.ts`, `deviceService.ts` with exported named functions
- Styles: Tailwind utility classes + module CSS where needed

**Component Pattern**:
```typescript
// Functional components with hooks
export const MyComponent: React.FC<Props> = ({ prop1, prop2 }) => {
  const [state, setState] = useState<Type>(initialValue);
  return <div>...</div>;
};
```

**API Calls**:
- Centralized in `services/` folder (e.g., `userService.ts`)
- Use fetch or axios with typed responses
- Handle errors consistently

---

## Common Development Workflows

### Adding a New Feature

1. **API Endpoint** (backend):
   - Create/update controller in `<service>/controller/`
   - Add service method in `<service>/service/`
   - Handle errors with custom exceptions
   - Test endpoint via Postman/curl

2. **Frontend Page** (React):
   - Create component in `src/pages/` or `src/components/`
   - Add API service function in `src/services/`
   - Use hooks for state + data fetching
   - Integrate with existing layout/navigation

3. **Bridge via API Gateway**:
   - Verify endpoint is routed through API Gateway (`:8088/api/v1/*`)
   - JWT token is validated in gateway; downstream services trust headers

### Fixing a Bug

1. **Backend bug**: Locate failing service → reproduce with logs → fix in service → rebuild JAR → test
2. **Frontend bug**: Open DevTools → check network requests → verify API response → fix component/state → rebuild
3. **Integration bug**: Trace flow through API Gateway → check Eureka service registration → verify MQTT/WebSocket connections

### Debugging Tips

**Backend**:
- Service logs: `logs/*.log` after running `./start.sh`
- Eureka UI: http://localhost:8761
- API Gateway health: `curl http://localhost:8088/health`
- Check port conflicts: `netstat -an | findstr LISTEN`

**Frontend**:
- Browser DevTools → Network tab to inspect API calls
- React DevTools extension for component state
- Vite dev server logs in terminal

---

## Critical Issues & Known Inconsistencies

### ⚠️ Java Version Mismatch
- **Root pom.xml**: `java.version=17`
- **Individual services**: `java.version=1.8` (outdated)
- **Action**: Standardize all services to Java 17; update all `pom.xml` in each service directory

### ⚠️ PostgreSQL Schema Management
- No Flyway/Liquibase migration tool found
- Each service manages schema independently
- **Action**: Document schema initialization steps for each service

### ⚠️ Missing Swagger/OpenAPI
- No auto-generated API docs
- **Action**: Add Springdoc OpenAPI dependency for auto-documentation

### ⚠️ SSL Hardcoded in Nginx
- Production nginx.conf has hardcoded SSL paths
- **Action**: Use environment variables or Kubernetes secrets for SSL cert injection

### 🔍 Development Pitfalls

| Issue | Symptom | Fix |
|-------|---------|-----|
| Port already in use | "Address already in use" | `netstat -an \| findstr LISTEN` to find & kill process |
| Eureka not registering services | Services unreachable from gateway | Wait 5-10s, check `EUREKA_URI` env var |
| MQTT connection refused | mqtt-service startup fails | Verify `MQTT_BROKER_URL` env var; check MQTT broker running |
| Frontend can't reach API | 404 on `/api/v1/*` calls | Verify API Gateway health, check CORS settings |

---

## File References & Documentation

### Key Files to Know

**Backend Configuration**:
- [Root pom.xml](IoTLab-WebApp-PTIT-BE/pom.xml) — global dependencies, Java version
- [API Gateway application.yml](IoTLab-WebApp-PTIT-BE/api-gateway/src/main/resources/application.yml) — routing, JWT config
- [docker-compose.yml](IoTLab-WebApp-PTIT-BE/docker-compose.yml) — full stack definition

**Frontend Configuration**:
- [vite.config.ts](IoTLab-WebApp-PTIT-FE/vite.config.ts) — bundler settings, proxy config
- [tailwind.config.js](IoTLab-WebApp-PTIT-FE/tailwind.config.js) — CSS framework
- [package.json](IoTLab-WebApp-PTIT-FE/package.json) — dependencies, build scripts

**Deployment**:
- [deploy-all.sh](IoTLab-WebApp-PTIT-BE/deploy-all.sh) — full CI/CD pipeline
- [start.sh](IoTLab-WebApp-PTIT-BE/start.sh) — local development startup

**Documentation**:
- [Backend README](IoTLab-WebApp-PTIT-BE/README.md) — requirements, getting started
- [Frontend README](IoTLab-WebApp-PTIT-FE/README.md) — tech stack, features
- [USE_CASES.md](IoTLab-WebApp-PTIT-BE/docs/USE_CASES.md) — 12 use cases with service mappings

---

## When to Ask for Clarification

I will ask questions when:
- **Ambiguous behavior**: "Should this validation run client-side or server-side?"
- **Cross-service impact**: "This change affects the API contract; confirm if backward-compatible?"
- **Infrastructure decisions**: "Deploy new service to Docker or Kubernetes?"
- **Security concerns**: "This exposes PII; should we add encryption or PII masking?"

---

## Quick Links

- 📖 [Backend README](IoTLab-WebApp-PTIT-BE/README.md)
- 📖 [Frontend README](IoTLab-WebApp-PTIT-FE/README.md)
- 📋 [Use Cases](IoTLab-WebApp-PTIT-BE/docs/USE_CASES.md)
- 🐳 [docker-compose.yml](IoTLab-WebApp-PTIT-BE/docker-compose.yml)
- ⚙️ [StorageService.java](IoTLab-WebApp-PTIT-BE/storage-service/src/main/java/com/ptit/service/service/StorageService.java) (current file context)
