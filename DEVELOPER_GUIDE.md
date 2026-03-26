# 👨‍💻 Guía de Desarrollo - Ecommerce Microservices

## 📚 Tabla de Contenidos

- [Primeros Pasos](#primeros-pasos)
- [Configuración del Entorno](#configuración-del-entorno)
- [Estructura de Código](#estructura-de-código)
- [Desarrollo Local](#desarrollo-local)
- [Debugging](#debugging)
- [Testing](#testing)
- [Buenas Prácticas](#buenas-prácticas)
- [Troubleshooting](#troubleshooting)

## 🚀 Primeros Pasos

### 1. Clonar el Repositorio

```bash
git clone <repository-url>
cd ecommerce
```

### 2. Instalar Dependencias Base

```bash
# Java 21
java -version
# Debe mostrar: openjdk version "21..."

# Maven 3.9+
mvn --version

# Docker
docker --version
docker-compose --version
```

### 3. Compilar el Proyecto

```bash
# Desde la raíz del proyecto
mvn clean install -DskipTests

# O si deseas ejecutar tests
mvn clean install
```

## ⚙️ Configuración del Entorno

### Variables de Entorno

```bash
# Crear archivo .env (copia de .env.example)
cp .env.example .env

# Editar con tus valores locales
code .env
```

### Base de Datos PostgreSQL

#### En Windows con WSL 2

```bash
# Instalar PostgreSQL en WSL 2
sudo apt-get update
sudo apt-get install postgresql postgresql-contrib

# Iniciar el servicio
sudo service postgresql start

# Crear usuario postgres (si no existe)
sudo -u postgres psql
# En psql:
CREATE ROLE postgres WITH SUPERUSER CREATEDB CREATEROLE LOGIN PASSWORD 'postgres';

# Crear bases de datos
CREATE DATABASE user_db;
CREATE DATABASE order_db;
CREATE DATABASE payment_db;
```

#### Con Docker

```bash
docker run -d \
  --name postgres \
  -e POSTGRES_PASSWORD=postgres \
  -v postgres_data:/var/lib/postgresql/data \
  -p 5432:5432 \
  postgres:16-alpine

# Conectar y crear bases de datos
docker exec -it postgres psql -U postgres -c "CREATE DATABASE user_db;"
docker exec -it postgres psql -U postgres -c "CREATE DATABASE order_db;"
docker exec -it postgres psql -U postgres -c "CREATE DATABASE payment_db;"
```

### MongoDB

#### En Windows

```bash
# Descargar MongoDB Community
# https://www.mongodb.com/try/download/community

# O usar Docker
docker run -d \
  --name mongodb \
  -e MONGO_INITDB_ROOT_USERNAME=root \
  -e MONGO_INITDB_ROOT_PASSWORD=root \
  -v mongodb_data:/data/db \
  -p 27017:27017 \
  mongo:7.0
```

### RabbitMQ

```bash
docker run -d \
  --name rabbitmq \
  -e RABBITMQ_DEFAULT_USER=guest \
  -e RABBITMQ_DEFAULT_PASS=guest \
  -p 5672:5672 \
  -p 15672:15672 \
  rabbitmq:3.12-management-alpine
```

## 🗂️ Estructura de Código

### Naming Conventions

#### Entidades (JPA/MongoDB)

```java
// ✅ Correcto
@Entity
@Table(name = "users")
public class User {
    @Id
    private Long id;
}

// ❌ Incorrecto
public class UserEntity { }
public class Users { }
```

#### DTOs

```java
// ✅ Correcto
public class CreateUserRequest { }
public class UserResponse { }
public class UpdateUserRequest { }

// ❌ Incorrecto
public class UserDTO { }
public class User { }
```

#### Services

```java
// ✅ Correcto
@Service
public class UserService {
    public UserResponse createUser(CreateUserRequest request) { }
    public UserResponse getUserById(Long id) { }
}

// ❌ Incorrecto
public class UserServiceImpl { }
public class UserManager { }
```

#### Controllers

```java
// ✅ Correcto
@RestController
@RequestMapping("/api/users")
public class UserController {
    @PostMapping
    public ResponseEntity<UserResponse> createUser(...) { }
}

// ❌ Incorrecto
@RestController
public class UserRestController { }
```

### Estructura de Carpetas

```
user-service/
├── src/main/java/com/ecommerce/user/
│   ├── UserServiceApplication.java          # Clase principal
│   │
│   ├── config/                              # Configuración
│   │   ├── SecurityConfig.java
│   │   ├── WebConfig.java
│   │   └── JpaConfig.java
│   │
│   ├── controller/                          # REST Controllers
│   │   └── UserController.java
│   │
│   ├── service/                             # Lógica de negocio
│   │   ├── UserService.java
│   │   └── AuthService.java
│   │
│   ├── repository/                          # Acceso a datos
│   │   └── UserRepository.java
│   │
│   ├── entity/                              # Modelos de datos
│   │   └── User.java
│   │
│   ├── dto/                                 # Transfer Objects
│   │   ├── CreateUserRequest.java
│   │   ├── UpdateUserRequest.java
│   │   └── UserResponse.java
│   │
│   ├── exception/                           # Excepciones
│   │   └── UserAlreadyExistsException.java
│   │
│   ├── event/                               # Eventos (RabbitMQ)
│   │   ├── UserCreatedEvent.java
│   │   └── UserEventPublisher.java
│   │
│   ├── filter/                              # Filtros
│   │   └── JwtAuthenticationFilter.java
│   │
│   └── util/                                # Utilidades
│       ├── JwtTokenProvider.java
│       └── DateTimeUtils.java
│
├── src/main/resources/
│   ├── application.yml                      # Configuración
│   ├── application-docker.yml               # Config Docker
│   ├── application-dev.yml                  # Config Desarrollo
│   ├── logback-spring.xml                   # Logging
│   └── db/
│       └── migration/
│           └── V1__Initial_schema.sql
│
├── src/test/java/com/ecommerce/user/
│   ├── service/
│   │   └── UserServiceTest.java
│   ├── controller/
│   │   └── UserControllerTest.java
│   └── integration/
│       └── UserIntegrationTest.java
│
└── pom.xml
```

## 🖥️ Desarrollo Local

### Ejecutar un Servicio Individual

```bash
# Terminal 1 - User Service
cd user-service
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev"

# Terminal 2 - Product Service
cd product-service
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev"

# Terminal 3 - Order Service
cd order-service
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev"

# Terminal 4 - Payment Service
cd payment-service
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev"

# Terminal 5 - API Gateway
cd api-gateway
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=dev"
```

### Ejecutar Todo con Docker Compose

```bash
# Construir imágenes
docker-compose build

# Iniciar servicios
docker-compose up -d

# Ver logs
docker-compose logs -f

# Detener servicios
docker-compose down

# Detener y limpiar volúmenes
docker-compose down -v
```

### Hot Reload en Desarrollo

Spring Boot DevTools está configurado para recompilación automática:

```bash
# Los cambios se recargan automáticamente:
1. Editar archivo.java
2. Compilar (Ctrl+Shift+F9 en IntelliJ)
3. La aplicación se reinicia automáticamente
```

## 🐛 Debugging

### Debugging Remoto en IntelliJ IDEA

```bash
# 1. Agregar a startup.sh o maven command:
-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=5005

# 2. En IntelliJ:
Run > Edit Configurations > New > Remote
Host: localhost
Port: 5005
```

### Logs y Tracing

#### Activar Debug Logging

```yaml
# application.yml
logging:
  level:
    root: INFO
    com.ecommerce: DEBUG
    org.springframework.web: DEBUG
    org.hibernate: DEBUG
```

#### Ver Logs de un Contenedor

```bash
docker-compose logs -f user-service
docker logs user-service --tail=100
```

#### Acceder a Sleuth Traces

```bash
# Los traces se incluyen automáticamente en logs con X-Trace-Id
# También se pueden enviar a Zipkin (configuración futura)

# Buscar en logs:
grep "X-Trace-Id" logs/user-service.log
```

## 🧪 Testing

### Unit Tests

```java
@SpringBootTest
class UserServiceTest {

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private UserService userService;

    @Test
    void testCreateUser() {
        // Arrange
        CreateUserRequest request = new CreateUserRequest(
            "user@example.com",
            "password",
            "Juan",
            "Pérez",
            "+34666666666"
        );

        // Act
        UserResponse response = userService.createUser(request);

        // Assert
        assertNotNull(response.getId());
        assertEquals("user@example.com", response.getEmail());
    }
}
```

### Integration Tests

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class UserIntegrationTest {

    @Autowired
    private TestRestTemplate restTemplate;

    @Test
    void testCreateUserEndpoint() {
        // Arrange
        CreateUserRequest request = new CreateUserRequest(...);

        // Act
        ResponseEntity<UserResponse> response = restTemplate.postForEntity(
            "/api/users",
            request,
            UserResponse.class
        );

        // Assert
        assertEquals(HttpStatus.CREATED, response.getStatusCode());
        assertNotNull(response.getBody().getId());
    }
}
```

### Ejecutar Tests

```bash
# Todos los tests
mvn test

# Tests de un módulo
cd user-service && mvn test

# Tests específicos
mvn test -Dtest=UserServiceTest

# Con cobertura
mvn test jacoco:report
```

## ✅ Buenas Prácticas

### 1. Validación de Entrada

```java
// ✅ Correcto
@PostMapping
public ResponseEntity<UserResponse> createUser(
    @Valid @RequestBody CreateUserRequest request
) {
    return ResponseEntity.status(HttpStatus.CREATED)
        .body(userService.createUser(request));
}

// ❌ Incorrecto - Sin validación
public UserResponse createUser(CreateUserRequest request) {
    return userService.createUser(request);
}
```

### 2. Manejo de Excepciones

```java
// ✅ Correcto
@ExceptionHandler(ResourceNotFoundException.class)
public ResponseEntity<ErrorResponse> handleNotFound(ResourceNotFoundException ex) {
    return ResponseEntity.status(HttpStatus.NOT_FOUND)
        .body(new ErrorResponse(ex.getMessage(), HttpStatus.NOT_FOUND.value()));
}

// ❌ Incorrecto - Sin manejo
public User getUser(Long id) {
    return userRepository.findById(id).get(); // NPE!
}
```

### 3. Logging

```java
// ✅ Correcto
@Service
@Slf4j
public class UserService {
    public UserResponse createUser(CreateUserRequest request) {
        log.info("Creating user with email: {}", request.getEmail());
        // ...
        log.debug("User created with id: {}", user.getId());
    }
}

// ❌ Incorrecto
public class UserService {
    public UserResponse createUser(CreateUserRequest request) {
        System.out.println("Creating user...");
    }
}
```

### 4. Transacciones

```java
// ✅ Correcto
@Service
@Transactional
public class UserService {
    public UserResponse createUser(CreateUserRequest request) {
        // Toda la operación es una transacción
    }
}

// ❌ Incorrecto - Sin transacciones
public UserResponse createUser(CreateUserRequest request) {
    // Sin control de transacciones
}
```

### 5. DTOs - Nunca expongas Entidades

```java
// ✅ Correcto
@GetMapping("/{id}")
public ResponseEntity<UserResponse> getUser(@PathVariable Long id) {
    return ResponseEntity.ok(userService.getUserById(id));
}

// ❌ Incorrecto
@GetMapping("/{id}")
public ResponseEntity<User> getUser(@PathVariable Long id) {
    return ResponseEntity.ok(userRepository.findById(id).get());
}
```

## 🆘 Troubleshooting

### Problema: "Connection refused" a PostgreSQL

```bash
# Solución 1: Verificar si PostgreSQL está corriendo
docker ps | grep postgres

# Solución 2: Iniciar PostgreSQL
docker-compose up -d postgres

# Solución 3: Verificar credenciales en application.yml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/user_db
    username: postgres
    password: postgres
```

### Problema: "Cannot connect to MongoDB"

```bash
# Solución 1: Verificar si MongoDB está corriendo
docker ps | grep mongodb

# Solución 2: Iniciar MongoDB
docker run -d --name mongodb -p 27017:27017 mongo:7.0

# Solución 3: Verificar URI en application.yml
spring:
  data:
    mongodb:
      uri: mongodb://localhost:27017/product_db
```

### Problema: Puerto ya está en uso

```bash
# Windows
netstat -ano | findstr :8081
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :8081
kill -9 <PID>
```

### Problema: Out of Memory

```bash
# Aumentar memoria de la JVM
export JAVA_OPTS="-Xmx2048m -Xms1024m"
mvn spring-boot:run
```

### Problema: Tests fallan en Docker

```bash
# Usar perfil docker en tests
mvn test -Dspring.profiles.active=docker

# O crear application-test.yml
spring:
  datasource:
    url: jdbc:h2:mem:testdb
    driver-class-name: org.h2.Driver
```

---

## 📚 Referencias

- [Spring Boot 3.3 Documentation](https://spring.io/projects/spring-boot)
- [Spring Cloud Documentation](https://spring.io/projects/spring-cloud)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [RabbitMQ Documentation](https://www.rabbitmq.com/documentation.html)
- [Docker Documentation](https://docs.docker.com/)

## 🤔 Preguntas Frecuentes

**P: ¿Puedo desarrollar sin Docker?**
R: Sí, instala PostgreSQL, MongoDB y RabbitMQ localmente.

**P: ¿Cómo agrego un nuevo microservicio?**
R: Crea una carpeta con la estructura de Maven, agrega al pom.xml padre y configura en docker-compose.yml.

**P: ¿Dónde veo los logs distribuidos?**
R: En logs/ con el nombre del servicio, también en docker-compose logs.

---

**Última actualización**: Marzo 2026
