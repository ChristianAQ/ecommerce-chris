# 🚀 Deployment Guide - Ecommerce Microservices

## 📋 Tabla de Contenidos

- [Opciones de Deployment](#opciones-de-deployment)
- [Docker & Docker Compose](#docker--docker-compose)
- [Kubernetes](#kubernetes-futuro)
- [CI/CD Pipeline](#cicd-pipeline)
- [Monitoreo en Producción](#monitoreo-en-producción)
- [Rollback & Recovery](#rollback--recovery)

## 🎯 Opciones de Deployment

### Local Development
- ✅ Ejecutando servicios localmente
- ✅ Bases de datos locales

### Docker Compose (Actual)
- ✅ Desarrollo avanzado
- ✅ Testing pre-producción
- ✅ Demo en local
- ❌ No para producción crítica

### Kubernetes (Próxima Fase)
- ✅ Orquestación en producción
- ✅ Auto-scaling
- ✅ Self-healing
- ✅ Declarative configuration

### Cloud Platforms (Futuro)
- AWS ECS/Kubernetes
- Google Cloud Run
- Azure Kubernetes Service
- Heroku

## 🐳 Docker & Docker Compose

### Compilación de Imágenes

```bash
# Build individual service
docker build -t ecommerce/user-service:1.0.0 ./user-service

# Build all services
docker-compose build

# Build without cache
docker-compose build --no-cache

# Build specific service
docker-compose build user-service
```

### Deployment Local con Docker Compose

```bash
# 1. Iniciar todos los servicios
docker-compose up -d

# 2. Verificar estado
docker-compose ps

# 3. Ver logs
docker-compose logs -f

# 4. Acceder a servicios
- API Gateway: http://localhost:8080
- User Service Swagger: http://localhost:8081/swagger-ui.html
- RabbitMQ Management: http://localhost:15672

# 5. Detener servicios
docker-compose down

# 6. Detener y limpiar volúmenes
docker-compose down -v
```

### Dockerfile Multi-stage (Optimizado)

```dockerfile
# Actualizar los Dockerfiles existentes para producción

# Stage 1: Build
FROM maven:3.9-eclipse-temurin-21 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:resolve
COPY . .
RUN mvn clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:21-jre-alpine
RUN apk add --no-cache curl
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD curl -f http://localhost:8080/actuator/health || exit 1
ENTRYPOINT ["java", "-Xmx512m", "-XX:+UseG1GC", "-jar", "app.jar"]
```

### Docker Compose para Producción

```yaml
# docker-compose.prod.yml
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    restart: always
    environment:
      POSTGRES_USER: ${DB_USER}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - ecommerce-prod
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  user-service:
    image: ecommerce/user-service:${VERSION}
    restart: always
    depends_on:
      postgres:
        condition: service_healthy
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/user_db
      SPRING_DATASOURCE_USERNAME: ${DB_USER}
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD}
      SPRING_PROFILES_ACTIVE: prod
    # ... más configuración
```

## ☸️ Kubernetes (Futuro)

### Preparación para Kubernetes

```bash
# 1. Crear imágenes Docker
docker build -t ecommerce/user-service:1.0.0 ./user-service
docker push ecommerce/user-service:1.0.0

# 2. Crear Helm chart (futuro)
helm create ecommerce-chart

# 3. Deploy a Kubernetes
kubectl apply -f kubernetes/
```

### Estructura Kubernetes (Ejemplo)

```yaml
# kubernetes/user-service-deployment.yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: user-service
  template:
    metadata:
      labels:
        app: user-service
    spec:
      containers:
      - name: user-service
        image: ecommerce/user-service:1.0.0
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_DATASOURCE_URL
          value: jdbc:postgresql://postgres:5432/user_db
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /actuator/health
            port: 8081
          initialDelaySeconds: 30
          periodSeconds: 10
```

## 🔄 CI/CD Pipeline

### GitHub Actions (Recomendado)

```yaml
# .github/workflows/deploy.yml
name: Deploy Microservices

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up JDK 21
      uses: actions/setup-java@v3
      with:
        java-version: '21'
        distribution: 'temurin'
        cache: maven
    
    - name: Build with Maven
      run: mvn clean install
    
    - name: Run tests
      run: mvn test
    
    - name: Build Docker images
      run: |
        docker build -t ecommerce/user-service:${{ github.sha }} ./user-service
        docker build -t ecommerce/product-service:${{ github.sha }} ./product-service
    
    - name: Push to Docker Registry
      run: |
        echo ${{ secrets.DOCKER_PASSWORD }} | docker login -u ${{ secrets.DOCKER_USERNAME }} --password-stdin
        docker push ecommerce/user-service:${{ github.sha }}
        docker push ecommerce/product-service:${{ github.sha }}
    
    - name: Deploy to production
      run: |
        # kubectl commands or docker-compose deploy
        echo "Deploying to production..."
```

### Pipeline GitLab CI (Alternativa)

```yaml
# .gitlab-ci.yml
stages:
  - build
  - test
  - package
  - deploy

variables:
  DOCKER_DRIVER: overlay2
  DOCKER_TLS_CERTDIR: ""

build:
  stage: build
  script:
    - mvn clean compile

test:
  stage: test
  script:
    - mvn test

package:
  stage: package
  script:
    - mvn package
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA

deploy:
  stage: deploy
  script:
    - kubectl set image deployment/user-service user-service=$CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
```

## 📊 Monitoreo en Producción

### Prometheus + Grafana (Futuro)

```yaml
# docker-compose con Prometheus
prometheus:
  image: prom/prometheus:latest
  ports:
    - "9090:9090"
  volumes:
    - ./prometheus.yml:/etc/prometheus/prometheus.yml
  command:
    - '--config.file=/etc/prometheus/prometheus.yml'

grafana:
  image: grafana/grafana:latest
  ports:
    - "3000:3000"
  environment:
    - GF_SECURITY_ADMIN_PASSWORD=admin
```

### Prometheus Configuration

```yaml
# prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'user-service'
    static_configs:
      - targets: ['localhost:8081']
    metrics_path: '/actuator/prometheus'
  
  - job_name: 'product-service'
    static_configs:
      - targets: ['localhost:8082']
    metrics_path: '/actuator/prometheus'
```

### ELK Stack (Elasticsearch, Logstash, Kibana)

```yaml
# docker-compose.elk.yml
elasticsearch:
  image: docker.elastic.co/elasticsearch/elasticsearch:8.0.0
  environment:
    - discovery.type=single-node
  ports:
    - "9200:9200"

logstash:
  image: docker.elastic.co/logstash/logstash:8.0.0
  volumes:
    - ./logstash.conf:/usr/share/logstash/pipeline/logstash.conf
  depends_on:
    - elasticsearch

kibana:
  image: docker.elastic.co/kibana/kibana:8.0.0
  ports:
    - "5601:5601"
  depends_on:
    - elasticsearch
```

### Configuración de Logs en Application

```xml
<!-- logback-spring.xml adicional -->
<appender name="LOGSTASH" class="net.logstash.logback.appender.LogstashTcpSocketAppender">
  <destination>logstash:5000</destination>
</appender>

<root level="INFO">
  <appender-ref ref="LOGSTASH"/>
</root>
```

## 🔐 Seguridad en Producción

### Variables de Entorno Sensibles

```bash
# .env.prod (NUNCA commitear)
DB_USER=prod_user
DB_PASSWORD=SUPER_SECURE_PASSWORD_HERE
JWT_SECRET=very_long_random_secret_string_never_share
RABBITMQ_PASSWORD=rabbitmq_prod_password

# Usar en docker:
docker-compose --env-file .env.prod up
```

### Secrets en Kubernetes

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: ecommerce-secrets
type: Opaque
stringData:
  db-password: ${DB_PASSWORD}
  jwt-secret: ${JWT_SECRET}
  rabbitmq-password: ${RABBITMQ_PASSWORD}
```

### SSL/TLS (Futuro)

```yaml
# Configurar certificados SSL
nginx:
  volumes:
    - ./certs/:/etc/nginx/certs/
  environment:
    - SSL_CERT=/etc/nginx/certs/cert.pem
    - SSL_KEY=/etc/nginx/certs/key.pem
```

## 🔄 Rollback & Recovery

### Rollback de Versión

```bash
# Docker Compose
docker-compose pull ecommerce/user-service:1.0.0  # Versión anterior
docker-compose up -d

# Kubernetes
kubectl rollout history deployment/user-service
kubectl rollout undo deployment/user-service

# O especificar versión
kubectl rollout undo deployment/user-service --to-revision=2
```

### Database Migration Rollback

```bash
# Flyway/Liquibase rollback
mvn flyway:undo

# O manual en PostgreSQL
psql -d user_db -c "
  DROP TABLE IF EXISTS order_items CASCADE;
  DROP TABLE IF EXISTS orders CASCADE;
"
```

### Backup & Recovery

```bash
# Backup PostgreSQL
docker exec postgres pg_dump -U postgres user_db > backup_$(date +%Y%m%d_%H%M%S).sql

# Restore
docker exec -i postgres psql -U postgres user_db < backup_20240326_143000.sql

# Backup MongoDB
docker exec mongodb mongodump --out=/backup

# Restore MongoDB
docker exec -i mongodb mongorestore /backup
```

## 📈 Performance Tuning

### JVM Tuning

```bash
# Dockerfile
ENV JAVA_OPTS="-Xms512m -Xmx2048m -XX:+UseG1GC -XX:MaxGCPauseMillis=200"
```

### Database Tuning

```sql
-- PostgreSQL indexes
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- MongoDB indexes
db.products.createIndex({ "name": 1 })
db.products.createIndex({ "category": 1, "price": -1 })
```

### Connection Pooling

```yaml
# application.yml
spring:
  datasource:
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      max-lifetime: 1800000
      connection-timeout: 30000
```

## ✅ Checklist de Producción

- [ ] Todas las variables de entorno configuradas
- [ ] Certificados SSL/TLS configurados
- [ ] Backups automáticos configurados
- [ ] Monitoreo y alertas activos
- [ ] Logs centralizados (ELK/Loki)
- [ ] Rate limiting habilitado
- [ ] CORS configurado correctamente
- [ ] Secretos no en código (usar vaults)
- [ ] Load balancer configurado
- [ ] Health checks funcionando
- [ ] Circuit breakers configurados
- [ ] Performance testing completado
- [ ] Documentación de deployment actualizada
- [ ] Rollback procedure probado
- [ ] Disaster recovery plan en lugar

---

**Última actualización**: Marzo 2026
