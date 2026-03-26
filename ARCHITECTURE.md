# 🏗️ Arquitectura - Ecommerce Microservices

## 📚 Tabla de Contenidos

- [Principios Arquitectónicos](#principios-arquitectónicos)
- [Componentes Principales](#componentes-principales)
- [Comunicación Entre Servicios](#comunicación-entre-servicios)
- [Persistencia de Datos](#persistencia-de-datos)
- [Seguridad](#seguridad)
- [Observabilidad](#observabilidad)
- [Escalabilidad](#escalabilidad)
- [Diagramas](#diagramas)

## 🎯 Principios Arquitectónicos

### 1. Domain-Driven Design (DDD)
Cada microservicio es un dominio independiente con su propio modelo de datos.

```
┌─────────────────────┐
│   User Domain       │
│  (Identidad)        │
└─────────────────────┘

┌─────────────────────┐
│  Product Domain     │
│  (Catálogo)         │
└─────────────────────┘

┌─────────────────────┐
│   Order Domain      │
│  (Transacciones)    │
└─────────────────────┘
```

### 2. Single Responsibility Principle (SRP)
Cada servicio tiene una responsabilidad única y bien definida.

### 3. Independence
Los servicios son desplegables independientemente sin afectar otros servicios.

### 4. Resilience
El sistema maneja fallos gracefully mediante timeouts y circuit breakers.

## 🔧 Componentes Principales

### 1. API Gateway (Puerto 8080)

**Responsabilidades:**
- Punto de entrada único (Single Entry Point)
- Enrutamiento de solicitudes
- Autenticación centralizada JWT
- Rate limiting
- Request/Response transformation

**Tecnología:**
- Spring Cloud Gateway
- Spring Security

**Configuración:**
```java
Route Mapping:
/api/users/**       → user-service:8081
/api/products/**    → product-service:8082
/api/orders/**      → order-service:8083
/api/payments/**    → payment-service:8084
```

### 2. User Service (Puerto 8081) - PostgreSQL

**Responsabilidades:**
- Gestión de usuarios
- Validación de credenciales
- Generación de tokens JWT
- Perfil de usuario

**Endpoints:**
```
POST   /api/users                    - Crear usuario
GET    /api/users/{id}               - Obtener usuario por ID
GET    /api/users/email/{email}      - Obtener usuario por email
PUT    /api/users/{id}               - Actualizar usuario
DELETE /api/users/{id}               - Eliminar usuario
POST   /api/users/login              - Login
POST   /api/users/validate-token     - Validar token JWT
```

**Entidades:**
```
User
├── id (PK)
├── email (UNIQUE)
├── password (hashed)
├── firstName
├── lastName
├── phone
├── active
├── createdAt
└── updatedAt
```

### 3. Product Service (Puerto 8082) - MongoDB

**Responsabilidades:**
- Catálogo de productos
- Información de inventario
- Búsqueda y filtrado
- Publicación de eventos de cambio

**Endpoints:**
```
GET    /api/products                 - Listar productos
GET    /api/products/{id}            - Obtener producto
POST   /api/products                 - Crear producto
PUT    /api/products/{id}            - Actualizar producto
DELETE /api/products/{id}            - Eliminar producto
GET    /api/products/search          - Búsqueda avanzada
GET    /api/products/{id}/inventory  - Consultar inventario
```

**Documentos:**
```
Product
├── _id (ObjectId)
├── name
├── description
├── price
├── currency
├── category
├── tags
├── inventory
│   ├── quantity
│   ├── sku
│   └── warehouse
├── images []
├── createdAt
└── updatedAt
```

### 4. Order Service (Puerto 8083) - PostgreSQL

**Responsabilidades:**
- Procesamiento de pedidos
- Seguimiento de estado
- Comunicación con Product y Payment Services
- Gestión de eventos

**Endpoints:**
```
POST   /api/orders                  - Crear orden
GET    /api/orders/{id}             - Obtener orden
GET    /api/orders/user/{userId}    - Órdenes del usuario
PUT    /api/orders/{id}/status      - Cambiar estado
GET    /api/orders/{id}/items       - Items de la orden
POST   /api/orders/{id}/cancel      - Cancelar orden
```

**Entidades:**
```
Order
├── id (PK)
├── userId (FK)
├── status (PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED)
├── totalAmount
├── currency
├── items[] (OrderItem)
├── shippingAddress
├── billingAddress
├── createdAt
└── updatedAt

OrderItem
├── id (PK)
├── orderId (FK)
├── productId
├── quantity
├── price
└── discount
```

### 5. Payment Service (Puerto 8084) - PostgreSQL

**Responsabilidades:**
- Procesamiento de pagos
- Validación de transacciones
- Gestión de estados de pago
- Integración con proveedores (futuro)

**Endpoints:**
```
POST   /api/payments                 - Crear pago
GET    /api/payments/{id}            - Obtener pago
GET    /api/payments/order/{orderId} - Pagos de orden
PUT    /api/payments/{id}/status     - Cambiar estado
POST   /api/payments/{id}/refund     - Reembolso
```

**Entidades:**
```
Payment
├── id (PK)
├── orderId (FK)
├── amount
├── currency
├── status (PENDING, PROCESSING, SUCCESS, FAILED, REFUNDED)
├── method (CREDIT_CARD, PAYPAL, etc)
├── transactionId
├── createdAt
└── updatedAt
```

## 🔄 Comunicación Entre Servicios

### 1. Comunicación Síncrona (REST + OpenFeign)

Usada para consultas que requieren respuesta inmediata:

```
Order Service → Product Service
├─ Consultar disponibilidad de producto
├─ Validar precios
└─ Verificar inventario

Order Service → User Service
├─ Validar usuario
└─ Obtener dirección de envío
```

**Implementación OpenFeign:**
```java
@FeignClient(name = "product-service", url = "http://localhost:8082")
public interface ProductServiceClient {
    @GetMapping("/api/products/{id}")
    Product getProduct(@PathVariable Long id);
    
    @GetMapping("/api/products/{id}/inventory")
    Inventory getInventory(@PathVariable Long id);
}
```

### 2. Comunicación Asíncrona (RabbitMQ)

Usada para eventos que no requieren respuesta inmediata:

```
Event Flow:
┌──────────────────┐
│ Order Created    │ → RabbitMQ Topic: order.created
├──────────────────┤
│ Listeners:       │
│ - Payment Service│
│ - Inventory      │
│ - Notification   │
└──────────────────┘
```

**Topics RabbitMQ:**
```
order.created          - Cuando se crea una orden
order.confirmed        - Cuando se confirma orden
order.shipped          - Cuando se envía
order.completed        - Cuando se completa

payment.created        - Cuando se inicia un pago
payment.successful     - Pago exitoso
payment.failed         - Pago fallido

product.inventory.low  - Inventario bajo
product.out.of.stock   - Sin stock
```

**Configuración:**
```java
@Configuration
public class RabbitMQConfig {
    
    static final String ORDER_EXCHANGE = "order.exchange";
    static final String ORDER_QUEUE = "order.created.queue";
    static final String ORDER_ROUTING_KEY = "order.created";
    
    @Bean
    public TopicExchange orderExchange() {
        return new TopicExchange(ORDER_EXCHANGE, true, false);
    }
    
    @Bean
    public Queue orderQueue() {
        return new Queue(ORDER_QUEUE, true);
    }
    
    @Bean
    public Binding binding() {
        return BindingBuilder
            .bind(orderQueue())
            .to(orderExchange())
            .with(ORDER_ROUTING_KEY);
    }
}
```

## 💾 Persistencia de Datos

### PostgreSQL (Usuarios, Órdenes, Pagos)

Características:
- ACID compliance
- Transacciones distribuidas
- Integridad referencial
- Backup y recuperación

**Bases de datos:**
```
user_db
├── users
├── user_preferences
└── audit_logs

order_db
├── orders
├── order_items
└── shipments

payment_db
├── payments
├── payment_methods
└── refunds
```

### MongoDB (Productos)

Características:
- Esquema flexible
- Alta velocidad de lectura
- Almacenamiento de documentos ricos
- Sharding horizontal

**Colecciones:**
```
product_db
├── products (índices: name, category, tags)
├── reviews
├── categories
└── inventory_snapshots
```

## 🔐 Seguridad

### Autenticación JWT

```
Client Request Flow:
1. POST /api/users/login
   ├─ username/email
   └─ password

2. User Service valida credenciales
   └─ Usuario encontrado y contraseña correcta

3. Generar JWT Token
   ├─ Header: {
   │     "alg": "HS256",
   │     "typ": "JWT"
   │  }
   ├─ Payload: {
   │     "sub": "user_id",
   │     "email": "user@example.com",
   │     "roles": ["USER"],
   │     "iat": 1234567890,
   │     "exp": 1234571490
   │  }
   └─ Signature: HMACSHA256(header + payload + secret)

4. Cliente recibe token
   └─ Authorization: Bearer <token>

5. API Gateway valida token
   ├─ Verifica firma
   ├─ Verifica expiración
   └─ Permite o rechaza request
```

### CORS (Cross-Origin Resource Sharing)

```java
@Configuration
public class WebSecurityConfig {
    
    @Bean
    public WebSecurityCustomizer webSecurityCustomizer() {
        return (web) -> web
            .ignoring()
            .requestMatchers("/swagger-ui/**", "/v3/api-docs/**");
    }
    
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) {
        return http
            .addFilterBefore(jwtAuthFilter(), UsernamePasswordAuthenticationFilter.class)
            .build();
    }
}
```

## 📊 Observabilidad

### Distributed Tracing (Spring Cloud Sleuth)

```
Request Flow con Trace ID:
┌─ Client
│  └─ [Trace ID: abc123, Span ID: 1]
│
├─ API Gateway
│  └─ [Trace ID: abc123, Span ID: 2]
│
├─ User Service
│  └─ [Trace ID: abc123, Span ID: 3]
│
├─ Product Service  
│  └─ [Trace ID: abc123, Span ID: 4]
│
└─ Database
   └─ [Trace ID: abc123, Span ID: 5]
```

**Logs con Trace:**
```
2024-03-26 14:30:45.123 [user-service] INFO 
[abc123,2,true] com.ecommerce.user.UserService - User created
```

### Métricas (Micrometer)

```
Métricas disponibles:
- http.server.requests (latencia HTTP)
- db.client.connections (conexiones BD)
- jvm.memory.usage (memoria JVM)
- jvm.threads.live (threads activos)
- process.uptime (tiempo de ejecución)
```

### Logging Centralizado

```
Configuración Logback:
├── Console Appender
│  └─ Output a consola con colores
├── File Appender
│  ├── Rolling por tamaño (10MB)
│  ├── Rolling por fecha (diario)
│  └── Retención de 30 días
└── Niveles por package
   ├── com.ecommerce: DEBUG
   ├── org.springframework: INFO
   └── root: WARN
```

## 📈 Escalabilidad

### Horizontal Scaling (Futuro)

```
Load Balancer (Nginx)
│
├─ User Service Instance 1
├─ User Service Instance 2
├─ User Service Instance 3
│
└─ Shared Database (PostgreSQL)
   └─ Replication & Failover
```

### Database Replication

```
Primary DB
├─ Writes
└─ Replication Stream
   │
   ├─ Replica 1 (Read-only)
   ├─ Replica 2 (Read-only)
   └─ Backup
```

### Caching (Futuro - Redis)

```
Request Flow con Cache:
1. Request llega
2. Verificar Redis cache
3. Si hit: retornar cached data
4. Si miss: consultar BD, cachear, retornar
```

## 📋 Diagramas

### C4 Model - Context Diagram

```
┌─────────────┐
│   User      │
│  (Browser)  │
└──────┬──────┘
       │
       │ HTTPS REST
       │
┌──────▼──────────────────┐
│   Ecommerce Platform    │
│  (Microservices)        │
└──────┬───────────────────┘
       │
       ├─ PostgreSQL (Users, Orders, Payments)
       ├─ MongoDB (Products)
       ├─ RabbitMQ (Events)
       └─ Redis (Cache - Futuro)
```

### Component Diagram - API Gateway

```
┌────────────────────────┐
│    API Gateway         │
├────────────────────────┤
│ Request Handler        │
│ ├─ CORS Middleware     │
│ ├─ Auth Middleware     │
│ ├─ Logging Middleware  │
│ └─ Rate Limit Filter   │
├────────────────────────┤
│ Route Locator          │
│ ├─ Rule 1: /users/...  │
│ ├─ Rule 2: /products/..│
│ ├─ Rule 3: /orders/... │
│ └─ Rule 4: /payments/..│
└────────────────────────┘
```

### Sequence Diagram - Create Order

```
Client → API Gateway → Order Service → Product Service
   │           │              │              │
   │           │              │ ✓ Validate   │
   │           │ ✓ Auth       │  product     │
   │ POST ──────>             |◄─────────────┤
   │           │ ✓ Forward    │              │
   │           |──────────────>              │
   │           │              │ ✓ Create     │
   │           │ ✓ Return     |  order       │
   │ 201 ◄──────────────────────              │
   │
```

---

## 📚 Referencias de Patrones

- **Event Sourcing**: Guardar todos los cambios como eventos
- **CQRS**: Command Query Responsibility Segregation
- **Saga Pattern**: Transacciones distribuidas
- **Circuit Breaker**: Evitar cascadas de fallos
- **API Gateway**: Punto de entrada único
- **Service Registry**: Descubrimiento dinámico de servicios

---

**Última actualización**: Marzo 2026
