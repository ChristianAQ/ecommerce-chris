# ⚡ Quick Start - Ecommerce Microservices

## 🚀 5 Minutos para Empezar

### Opción 1: Docker Compose (Recomendado - Más Fácil)

```bash
# 1. Clonar/ir al directorio
cd ecommerce

# 2. Iniciar todo (primera vez descargará imágenes)
docker-compose up -d

# ✅ ¡Listo! Los servicios están corriendo

# Endpoints disponibles:
# - API Gateway: http://localhost:8080
# - User Service API: http://localhost:8081/swagger-ui.html
# - Product Service API: http://localhost:8082/swagger-ui.html
# - Order Service API: http://localhost:8083/swagger-ui.html
# - Payment Service API: http://localhost:8084/swagger-ui.html
# - RabbitMQ Admin: http://localhost:15672 (usuario: guest, contraseña: guest)

# Ver logs
docker-compose logs -f

# Detener todo
docker-compose down
```

### Opción 2: Ejecución Local (Desarrollo)

**Requisitos Previos:**
```bash
# Verificar Java 21
java -version

# Verificar Maven
mvn --version
```

**Pasos:**

```bash
# 1. Compilar proyecto
mvn clean install -DskipTests

# 2. En diferentes terminales, ejecutar cada servicio:

# Terminal 1 - API Gateway (Puerto 8080)
cd api-gateway
mvn spring-boot:run

# Terminal 2 - User Service (Puerto 8081)
cd user-service
mvn spring-boot:run

# Terminal 3 - Product Service (Puerto 8082)
cd product-service
mvn spring-boot:run

# Terminal 4 - Order Service (Puerto 8083)
cd order-service
mvn spring-boot:run

# Terminal 5 - Payment Service (Puerto 8084)
cd payment-service
mvn spring-boot:run
```

Para esto necesitas tener:
- PostgreSQL corriendo en localhost:5432
- MongoDB corriendo en localhost:27017
- RabbitMQ corriendo en localhost:5672

## 🧪 Probar un Endpoint

### Usar cURL (Terminal o PowerShell)

```bash
# 1. Crear un usuario
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test1234!",
    "firstName": "Juan",
    "lastName": "Pérez",
    "phone": "+34666666666"
  }'

# Respuesta esperada:
# {
#   "id": 1,
#   "email": "test@example.com",
#   "firstName": "Juan",
#   "lastName": "Pérez",
#   "phone": "+34666666666",
#   "active": true,
#   "createdAt": "2024-03-26T14:30:45.123456",
#   "updatedAt": "2024-03-26T14:30:45.123456"
# }

# 2. Obtener usuario
curl http://localhost:8080/api/users/1

# 3. Obtener usuario por email
curl "http://localhost:8080/api/users/email/test@example.com"
```

### Usar Postman o Thunder Client

1. **Importar colección:**
   - [Descargar postman-collection.json](./postman-collection.json) (futuro)

2. **O crear manualmente:**
   - Method: `POST`
   - URL: `http://localhost:8080/api/users`
   - Headers: `Content-Type: application/json`
   - Body:
     ```json
     {
       "email": "user@example.com",
       "password": "Password123!",
       "firstName": "Juan",
       "lastName": "Pérez",
       "phone": "+34666666666"
     }
     ```

### Usar Swagger UI

Abrir en navegador:
- User Service: http://localhost:8081/swagger-ui.html
- Product Service: http://localhost:8082/swagger-ui.html
- Order Service: http://localhost:8083/swagger-ui.html
- Payment Service: http://localhost:8084/swagger-ui.html

Desde ahí puedes testear todos los endpoints directamente.

## 🐛 Verificar que Todo Funciona

```bash
# 1. Ver todos los contenedores corriendo
docker-compose ps

# Deberías ver:
# user-service          Up
# product-service       Up
# order-service         Up
# payment-service       Up
# api-gateway           Up
# postgres              Up
# mongodb               Up
# rabbitmq              Up

# 2. Verificar health de servicios
curl http://localhost:8080/actuator/health
curl http://localhost:8081/actuator/health
curl http://localhost:8082/actuator/health
curl http://localhost:8083/actuator/health
curl http://localhost:8084/actuator/health

# 3. Ver logs
docker-compose logs -f user-service

# 4. Acceder a RabbitMQ Management
# Abre: http://localhost:15672
# Usuario: guest
# Contraseña: guest
```

## 📁 Estructura Rápida

```
ecommerce/
├── api-gateway/              ← Puerto 8080 (Puerta de entrada)
├── user-service/             ← Puerto 8081 (Gestión de usuarios)
├── product-service/          ← Puerto 8082 (Catálogo de productos)
├── order-service/            ← Puerto 8083 (Órdenes)
├── payment-service/          ← Puerto 8084 (Pagos)
├── common/                   ← Código compartido
├── docker-compose.yml        ← Orquestación de contenedores
├── pom.xml                   ← Configuración Maven
├── README.md                 ← Documentación completa
├── DEVELOPER_GUIDE.md        ← Guía de desarrollo
├── ARCHITECTURE.md           ← Explicación arquitectura
└── DEPLOYMENT.md             ← Guía de deployment
```

## 🔧 Comandos Útiles

### Docker Compose

```bash
# Iniciar servicios
docker-compose up -d

# Ver logs en tiempo real
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f user-service

# Ver últimas 100 líneas
docker-compose logs --tail=100

# Detener servicios
docker-compose down

# Detener y limpiar datos
docker-compose down -v

# Reconstruir imágenes
docker-compose build

# Reconstruir sin caché
docker-compose build --no-cache

# Reiniciar un servicio
docker-compose restart user-service

# Ver estado
docker-compose ps

# Ejecutar comando en contenedor
docker-compose exec user-service bash

# Ver logs combinados
docker-compose logs --timestamps
```

### Maven

```bash
# Compilar todo
mvn clean install

# Compilar sin tests
mvn clean install -DskipTests

# Ejecutar solo tests
mvn test

# Ejecutar un servicio
cd user-service && mvn spring-boot:run

# Limpiar caché
mvn clean
```

## 🎯 Primeros Pasos en Desarrollo

1. **Entender la estructura:**
   - Lee [README.md](./README.md) (5 min)

2. **Entender la arquitectura:**
   - Lee [ARCHITECTURE.md](./ARCHITECTURE.md) (10 min)

3. **Conocer la guía de desarrollo:**
   - Lee [DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md) (15 min)

4. **Hacer tu primer cambio:**
   - Modifica [UserService.java](./user-service/src/main/java/com/ecommerce/user/service/UserService.java)
   - Reinicia el servicio (devtools lo hace automático)
   - Prueba el endpoint

5. **Agregar tu propia funcionalidad:**
   - Crea una entidad en `entity/`
   - Crea un repository en `repository/`
   - Crea un servicio en `service/`
   - Crea un controller en `controller/`
   - Crea DTOs en `dto/`

## ❓ Problemas Comunes

### "Connection refused"
```bash
# Verificar que Docker está corriendo
docker ps

# Iniciar Docker Desktop / Docker Daemon
```

### "Puerto ya está en uso"
```bash
# Detener contenedores
docker-compose down

# En Windows, matar proceso:
netstat -ano | findstr :8081
taskkill /PID <PID> /F
```

### "Out of Memory"
```bash
# Aumentar memoria en Docker Desktop:
Settings > Resources > Memory: 4GB+
```

### Permisos en Linux/Mac
```bash
# Ejecutar con sudo si es necesario
sudo docker-compose up -d
```

## 📚 Documentación Completa

| Documento | Descripción |
|-----------|------------|
| [README.md](./README.md) | Referencia general del proyecto |
| [DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md) | Guía detallada para desarrolladores |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Explicación de la arquitectura |
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Cómo deployar a producción |

## 🔗 Enlaces Útiles

### Local
- **API Gateway**: http://localhost:8080
- **User Service Docs**: http://localhost:8081/swagger-ui.html
- **Product Service Docs**: http://localhost:8082/swagger-ui.html
- **Order Service Docs**: http://localhost:8083/swagger-ui.html
- **Payment Service Docs**: http://localhost:8084/swagger-ui.html
- **RabbitMQ Admin**: http://localhost:15672
- **MongoDB Express**: http://localhost:8081 (si está configurado)

### Documentación Oficial
- [Spring Boot 3.3 Docs](https://spring.io/projects/spring-boot)
- [Spring Cloud Gateway](https://spring.io/projects/spring-cloud-gateway)
- [Docker Documentation](https://docs.docker.com/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
- [MongoDB Docs](https://docs.mongodb.com/)

## ⏭️ Próximos Pasos

1. **Implementar Productos:**
   - Crear entidad Product en product-service
   - Crear endpoints CRUD
   - Crear eventos para cambios

2. **Implementar Órdenes:**
   - Crear lógica de creación de órdenes
   - Integrar con product-service
   - Comunicación asíncrona con RabbitMQ

3. **Implementar Pagos:**
   - Crear procesamiento de pagos
   - Validar transacciones
   - Publicar eventos

4. **Agregar Seguridad:**
   - Implementar JWT completo
   - Rate limiting
   - CORS

5. **Monitoreo:**
   - Prometheus + Grafana
   - ELK Stack
   - Health checks

## 💡 Tips

- 💾 **DevTools**: Los cambios en código se recargan automáticamente
- 📊 **Swagger UI**: Excelente para testear endpoints
- 🔍 **Logs**: Siempre revisa los logs cuando algo no funciona
- 🐳 **Docker**: Úsalo desde el inicio para evitar problemas de "en mi máquina funciona"
- 🧪 **Tests**: Escriba tests mientras desarrollas
- 📝 **Documentación**: Mantén la documentación actualizada

---

¡**Listo! Ahora tienes un ecommerce profesional con microservicios corriendo.**

**¿Necesitas ayuda?**
- Ve a [DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md) para respuestas detalladas
- Revisa los logs: `docker-compose logs -f`
- Lee los comentarios en el código

**Última actualización**: Marzo 2026
