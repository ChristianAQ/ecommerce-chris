# Ecommerce Microservices Project

## Stack Tecnológico
- **Java 21 + Spring Boot 3.3.x**
- **PostgreSQL + MongoDB** (Polyglot Persistence)
- **RabbitMQ** para comunicación asíncrona
- **Docker Compose** para orquestación de contenedores
- **Distributed Tracing** con Spring Cloud Sleuth
- **Logging centralizado** con logback

## Estructura del Proyecto
```
ecommerce/
├── api-gateway/              # API Gateway (Spring Cloud Gateway)
├── user-service/             # Servicio de Usuarios (PostgreSQL)
├── product-service/          # Servicio de Productos (MongoDB)
├── order-service/            # Servicio de Órdenes (PostgreSQL)
├── payment-service/          # Servicio de Pagos (PostgreSQL)
├── common/                    # Librerías compartidas
├── docker-compose.yml        # Configuración de contenedores
├── pom.xml                   # POM padre
└── README.md
```

## Microservicios Implementados
1. **API Gateway**: Punto de entrada único, enrutamiento inteligente
2. **User Service**: Gestión de usuarios y autenticación (JWT)
3. **Product Service**: Catálogo de productos y gestión de inventario
4. **Order Service**: Procesamiento de pedidos
5. **Payment Service**: Procesamiento de pagos

## Características Profesionales
- ✅ Spring Cloud Config para configuración centralizada
- ✅ OpenFeign para comunicación síncrona entre servicios
- ✅ RabbitMQ para eventos asíncronos
- ✅ Spring Data JPA + MongoDB
- ✅ Spring Security con JWT
- ✅ Validación con Bean Validation
- ✅ Manejo centralizado de excepciones
- ✅ Logging distribuido
- ✅ Docker Compose con todos los servicios
- ✅ Documentación OpenAPI (Swagger)

## Próximas Mejoras
- Implementar circuit breakers (Resilience4j)
- Agregar caching distribuido (Redis)
- Implementar saga pattern para transacciones distribuidas
- Agregar tests de integración
- Implementar health checks y métricas (Micrometer)
