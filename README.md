# 🛍️ Ecommerce Microservices Platform

Una plataforma de ecommerce profesional construida con **Spring Boot 3.3**, **Java 21** y arquitectura de **microservicios**. El proyecto está diseñado para ser escalable, mantenible y con las mejores prácticas de la industria.

## 📋 Tabla de Contenidos

- [Características](#características)
- [Stack Tecnológico](#stack-tecnológico)
- [Arquitectura](#arquitectura)
- [Requisitos Previos](#requisitos-previos)
- [Instalación y Configuración](#instalación-y-configuración)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Ejecución](#ejecución)
- [API Endpoints](#api-endpoints)
- [Características Profesionales](#características-profesionales)
- [Próximas Mejoras](#próximas-mejoras)

## ✨ Características

### Microservicios Implementados

1. **🚪 API Gateway** (Puerto 8080)
   - Punto de entrada único para todos los servicios
   - Enrutamiento inteligente de solicitudes
   - Autenticación centralizada
   - Rate limiting

2. **👥 User Service** (Puerto 8081) - PostgreSQL
   - Gestión de usuarios
   - Autenticación con JWT
   - Validación de datos
   - Gestión de perfiles

3. **📦 Product Service** (Puerto 8082) - MongoDB
   - Catálogo de productos
   - Gestión de inventario
   - Búsqueda y filtrado
   - Publicación de eventos

4. **📝 Order Service** (Puerto 8083) - PostgreSQL
   - Procesamiento de pedidos
   - Seguimiento de órdenes
   - Comunicación con otros servicios
   - Cola de eventos (RabbitMQ)

5. **💳 Payment Service** (Puerto 8084) - PostgreSQL
   - Procesamiento de pagos
   - Validación de transacciones
   - Manejo de eventos asíncronos
   - Integración con RabbitMQ

## 🛠️ Stack Tecnológico

```
├── Backend Framework
│   ├── Java 21
│   ├── Spring Boot 3.3.0
│   ├── Spring Cloud 2023.0.0
│   └── Maven 3.9+
│
├── Base de Datos
│   ├── PostgreSQL 16 (Usuarios, Órdenes, Pagos)
│   └── MongoDB 7.0 (Productos)
│
├── Mensajería & Eventos
│   └── RabbitMQ 3.12
│
├── Observabilidad
│   ├── Spring Cloud Sleuth (Distributed Tracing)
│   ├── Micrometer (Métricas)
│   └── Logback (Logging centralizado)
│
├── Documentación
│   └── OpenAPI 3.0 (Swagger UI)
│
└── Contenedorización
    ├── Docker
    └── Docker Compose
```

## 🏗️ Arquitectura

### Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                    Cliente (REST)                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  API Gateway (8080)                         │
│              Enrutamiento - Autenticación              │
└──────────────┬──────────────┬────────────────┬─────────────┘
               │              │                │
       ┌───────▼───┐   ┌──────▼──────┐  ┌────▼──────────┐
       │ User       │   │ Product      │  │ Order         │
       │ Service    │   │ Service      │  │ Service       │
       │ (8081)     │   │ (8082)       │  │ (8083)        │
       │ PostgreSQL │   │ MongoDB      │  │ PostgreSQL    │
       └───────┬────┘   └──────┬───────┘  └────┬──────────┘
               │                │              │
               │                └──────┬───────┘
               │                       │
               │       ┌───────────────┼────────────┐
               │       │               │            │
               ▼       ▼               ▼            ▼
┌──────────┐ ┌──────────────┐  ┌──────────────┐
│PostgreSQL│ │   RabbitMQ   │  │   Payment    │
│  Cluster │ │   (5672)     │  │  Service     │
├──────────┤ ├──────────────┤  │  (8084)      │
│ user_db  │ │   Events &   │  │ PostgreSQL   │
│ order_db │ │   Messages   │  └──────────────┘
│ payment_ │ └──────────────┘
│ db       │
└──────────┘

┌─────────────────────────────────────────────────────────────┐
│                   Observabilidad (Sleuth)                    │
│                  Tracing Distribuido & Logs                 │
└─────────────────────────────────────────────────────────────┘
```

## 📦 Requisitos Previos

- **Java 21** o superior
- **Maven 3.9+**
- **Docker 20.10+**
- **Docker Compose 2.0+**
- **PostgreSQL 16** (si deseas ejecutar sin Docker)
- **MongoDB 7.0** (si deseas ejecutar sin Docker)
- **RabbitMQ 3.12** (si deseas ejecutar sin Docker)

### Instalación en Windows

```powershell
# Verificar Java 21
java -version

# Verificar Maven
mvn -version

# Verificar Docker
docker --version
docker-compose --version
```

## 🚀 Instalación y Configuración

### Opción 1: Con Docker Compose (Recomendado)

```bash
# 1. Clonar el repositorio
cd ecommerce

# 2. Construir todas las imágenes
docker-compose build

# 3. Iniciar todos los servicios
docker-compose up -d

# 4. Verificar el estado
docker-compose ps
```

### Opción 2: Ejecución Local (Desarrollo)

```bash
# 1. Instalar PostgreSQL y MongoDB localmente
# Windows: usar instaladores o WSL 2

# 2. Iniciar las bases de datos
# PostgreSQL: puerto 5432
# MongoDB: puerto 27017
# RabbitMQ: puerto 5672

# 3. Compilar el proyecto padre
mvn clean install -DskipTests

# 4. Ejecutar cada servicio en diferentes terminales
cd api-gateway && mvn spring-boot:run
cd user-service && mvn spring-boot:run
cd product-service && mvn spring-boot:run
cd order-service && mvn spring-boot:run
cd payment-service && mvn spring-boot:run
```

## 📁 Estructura del Proyecto

```
ecommerce/
├── api-gateway/                          # API Gateway (Spring Cloud Gateway)
│   ├── src/main/java/com/ecommerce/gateway/
│   │   ├── ApiGatewayApplication.java
│   │   └── config/
│   │       └── GatewayConfig.java
│   ├── pom.xml
│   └── Dockerfile
│
├── common/                               # Librerías compartidas
│   ├── src/main/java/com/ecommerce/common/
│   │   ├── exception/
│   │   │   └── ResourceNotFoundException.java
│   │   └── config/
│   │       └── LoggingConfig.java
│   └── pom.xml
│
├── user-service/                         # Gestión de Usuarios
│   ├── src/main/java/com/ecommerce/user/
│   │   ├── UserServiceApplication.java
│   │   ├── entity/
│   │   │   └── User.java
│   │   ├── repository/
│   │   │   └── UserRepository.java
│   │   ├── service/
│   │   │   └── UserService.java
│   │   ├── controller/
│   │   │   └── UserController.java
│   │   ├── dto/
│   │   │   ├── CreateUserRequest.java
│   │   │   └── UserResponse.java
│   │   └── config/
│   │       └── SecurityConfig.java
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── logback-spring.xml
│   ├── pom.xml
│   └── Dockerfile
│
├── product-service/                      # Gestión de Productos
│   ├── src/main/java/com/ecommerce/product/
│   │   └── ProductServiceApplication.java
│   ├── src/main/resources/
│   │   └── application.yml
│   ├── pom.xml
│   └── Dockerfile
│
├── order-service/                        # Procesamiento de Órdenes
│   ├── src/main/java/com/ecommerce/order/
│   │   └── OrderServiceApplication.java
│   ├── src/main/resources/
│   │   └── application.yml
│   ├── pom.xml
│   └── Dockerfile
│
├── payment-service/                      # Procesamiento de Pagos
│   ├── src/main/java/com/ecommerce/payment/
│   │   └── PaymentServiceApplication.java
│   ├── src/main/resources/
│   │   └── application.yml
│   ├── pom.xml
│   └── Dockerfile
│
├── pom.xml                               # POM Padre
├── docker-compose.yml                    # Orquestación de contenedores
├── init-db.sql                           # Scripts de inicialización
└── README.md                             # Este archivo
```

## 🏃 Ejecución

### Verificar que todo está funcionando

```bash
# 1. Verificar estado de los contenedores
docker-compose ps

# 2. Ver logs de un servicio específico
docker-compose logs -f user-service

# 3. Acceder a RabbitMQ Management
http://localhost:15672
# Usuario: guest / Contraseña: guest

# 4. Acceder a MongoDB Express (opcional)
# http://localhost:8081

# 5. Verificar salud de los servicios
curl http://localhost:8080/actuator/health
curl http://localhost:8081/actuator/health
curl http://localhost:8082/actuator/health
curl http://localhost:8083/actuator/health
curl http://localhost:8084/actuator/health
```

## 📡 API Endpoints

### User Service (Puerto 8081)

```bash
# Crear usuario
POST /api/users
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "secure_password",
  "firstName": "Juan",
  "lastName": "Pérez",
  "phone": "+34666666666"
}

# Obtener usuario por ID
GET /api/users/{id}

# Obtener usuario por email
GET /api/users/email/{email}

# Documentación interactiva
http://localhost:8081/swagger-ui.html
```

### Product Service (Puerto 8082)

```bash
# Documentación
http://localhost:8082/swagger-ui.html
```

### Order Service (Puerto 8083)

```bash
# Documentación
http://localhost:8083/swagger-ui.html
```

### Payment Service (Puerto 8084)

```bash
# Documentación
http://localhost:8084/swagger-ui.html
```

## ✅ Características Profesionales Implementadas

- ✅ **Arquitectura de Microservicios**: 5 servicios independientes
- ✅ **API Gateway**: Punto de entrada único con enrutamiento
- ✅ **Persistencia Poliglota**: PostgreSQL + MongoDB
- ✅ **Mensajería Asíncrona**: RabbitMQ para eventos
- ✅ **Autenticación JWT**: Seguridad en los servicios
- ✅ **Distributed Tracing**: Spring Cloud Sleuth
- ✅ **Logging Centralizado**: Logback con rolling logs
- ✅ **Documentación OpenAPI**: Swagger UI en cada servicio
- ✅ **Docker & Docker Compose**: Infraestructura containerizada
- ✅ **Validación de Datos**: Bean Validation
- ✅ **Manejo de Excepciones**: Centralizado
- ✅ **Health Checks**: Actuator endpoints
- ✅ **Desarrollo Ágil**: Spring Boot DevTools

## 🆕 Próximas Mejoras (Roadmap)

### Fase 1 - Servicios Mejorados
- [ ] Implementar modelos completos de Productos, Órdenes y Pagos
- [ ] Agregar endpoints CRUD completos en todos los servicios
- [ ] Implementar validaciones avanzadas

### Fase 2 - Resiliencia & Seguridad
- [ ] **Circuit Breakers**: Resilience4j para fallos en cascada
- [ ] **Retry Logic**: Reintentos automáticos
- [ ] **Rate Limiting**: Protección contra abuso
- [ ] **OAuth2 / OpenID Connect**: Autenticación avanzada
- [ ] **CORS**: Configuración de dominios permitidos

### Fase 3 - Almacenamiento & Caché
- [ ] **Redis**: Caching distribuido
- [ ] **Elasticsearch**: Búsqueda full-text
- [ ] **S3/MinIO**: Almacenamiento de archivos

### Fase 4 - Patrones Avanzados
- [ ] **Saga Pattern**: Transacciones distribuidas
- [ ] **Event Sourcing**: Historial de eventos
- [ ] **CQRS**: Separación de lectura/escritura

### Fase 5 - Monitoreo & Métricas
- [ ] **Prometheus**: Recopilación de métricas
- [ ] **Grafana**: Dashboards de visualización
- [ ] **ELK Stack Completo**: Elasticsearch + Logstash + Kibana
- [ ] **Jaeger**: Distributed Tracing avanzado

### Fase 6 - Testing & CI/CD
- [ ] **Unit Tests**: Cobertura completa
- [ ] **Integration Tests**: Tests de servicios
- [ ] **Contract Tests**: Pacts para comunicación entre servicios
- [ ] **GitHub Actions**: CI/CD pipeline
- [ ] **SonarQube**: Análisis de código

### Fase 7 - Performance & Escalabilidad
- [ ] **Load Balancing**: Nginx/HAProxy
- [ ] **Horizontal Scaling**: Kubernetes
- [ ] **Performance Testing**: JMeter/Gatling
- [ ] **Database Optimization**: Indexing, query optimization

### Fase 8 - Documentación & DevOps
- [ ] **Postman Collections**: API collections
- [ ] **API Documentation**: AsyncAPI para mensajes
- [ ] **Terraform**: Infrastructure as Code
- [ ] **Helm Charts**: Kubernetes deployment

## 🔧 Configuración por Ambiente

### Development (Local)
- Sin Docker
- Bases de datos locales
- Logs en consola
- Debug habilitado

### Docker
- Todos los servicios containerizados
- Redes de Docker
- Volúmenes persistentes
- Health checks automáticos

### Production (Futuro)
- Kubernetes
- ConfigMaps y Secrets
- Persistent Volumes para datos
- Ingress para acceso externo

## 📝 Convenciones de Código

### Estructura de Packages

```
com.ecommerce.{service-name}
├── config/           # Configuraciones de Spring
├── controller/       # REST Controllers
├── service/          # Lógica de negocio
├── repository/       # Acceso a datos
├── entity/           # Entidades JPA/MongoDB
├── dto/              # Data Transfer Objects
├── exception/        # Excepciones personalizadas
├── event/            # Eventos para mensajería
└── util/             # Utilidades
```

### Nombres de Variables

- **Entidades**: Nombres en singular, PascalCase
- **Métodos**: camelCase, verbos descriptivos
- **Constantes**: UPPERCASE_WITH_UNDERSCORES
- **URLs**: kebab-case

## 🤝 Contribuciones

Para contribuir al proyecto:

1. Crear una rama desde `main`
2. Hacer commits atomicos con mensajes claros
3. Seguir las convenciones de código
4. Enviar Pull Request con descripción

## 📄 Licencia

Este proyecto está bajo licencia MIT.

## 👤 Autor

Desenvolvido como proyecto de aprendizaje en conceptos de microservicios con Spring Boot.

---

**Última actualización**: Marzo 2026

Para más información o reportar issues, contacta al equipo de desarrollo.
